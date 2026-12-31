#include "godai_e5.h"
#if defined(__aarch64__)
#include <arm_neon.h>
#include <algorithm>
#include <atomic>
#include <cmath>
#include <cstring>
#include <fcntl.h>
#include <new>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>

namespace {
constexpr int D = 384, N = 128, V = 250037, H = 32;
constexpr size_t layerHalf = 12 * D * D + 13 * D;
constexpr size_t bytes = 16 + V * 240 + 2 * (516 * D + 12 * layerHalf);
using Half = float16_t;
using Vec = float32x4_t;

// Eight outputs, up to eight tokens; reuse each FP16 weight. No FP16 ISA extension.
template<int Rows>
void tile(const Half *w, const Half *bias, const float *x, float *y, int width, int out) {
    Vec lo[Rows], hi[Rows];
    for (int j = 0; j < Rows; ++j) {
        lo[j] = vcvt_f32_f16(vld1_f16(bias));
        hi[j] = vcvt_f32_f16(vld1_f16(bias + 4));
    }
    for (int k = 0; k < width; ++k) {
        const auto weights = vld1q_f16(w + 8 * k);
        const Vec a = vcvt_f32_f16(vget_low_f16(weights));
        const Vec b = vcvt_f32_f16(vget_high_f16(weights));
        for (int j = 0; j < Rows; ++j) {
            float v = x[j * width + k];
            lo[j] = vfmaq_n_f32(lo[j], a, v);
            hi[j] = vfmaq_n_f32(hi[j], b, v);
        }
    }
    for (int j = 0; j < Rows; ++j) {
        vst1q_f32(y + j * out, lo[j]);
        vst1q_f32(y + j * out + 4, hi[j]);
    }
}

void dense(const Half *&p, const float *x, float *y, int n, int width = D, int out = D) {
    const auto bias = p + width * out;
    for (int col = 0; col < out; col += 8) {
        int i = 0;
        for (; i + 8 <= n; i += 8)
            tile<8>(p, bias + col, x + width*i, y + out*i + col, width, out);
        for (; i + 4 <= n; i += 4)
            tile<4>(p, bias + col, x + width*i, y + out*i + col, width, out);
        for (; i + 2 <= n; i += 2)
            tile<2>(p, bias + col, x + width*i, y + out*i + col, width, out);
        for (; i < n; ++i)
            tile<1>(p, bias + col, x + width*i, y + out*i + col, width, out);
        p += width * 8;
    }
    p += out;
}

void normalize(const Half *&p, float *x, const float *skip, int n) {
    for (int i = 0; i < n; ++i, x += D) {
        float mean = 0, variance = 0;
        for (int k = 0; k < D; ++k) {
            if (skip) x[k] += skip[i*D+k];
            mean += x[k];
        }
        mean /= D;
        for (int k = 0; k < D; ++k) variance += (x[k]-mean)*(x[k]-mean);
        float inv = 1.f / std::sqrt(variance / D + 1e-12f);
        for (int k = 0; k < D; ++k) x[k] = (x[k]-mean)*inv*p[k] + p[D+k];
    }
    p += 2*D;
}

void attend(const float *q, const float *k, const float *v, float *y, int n) {
    float scores[N];
    for (int t = 0; t < n; ++t) for (int h = 0; h < D; h += H) {
        int offset = t*D + h;
        float maximum = -INFINITY;
        for (int i = 0; i < n; ++i) {
            Vec dot = vdupq_n_f32(0);
            for (int j = 0; j < H; j += 4)
                dot = vfmaq_f32(dot, vld1q_f32(q+offset+j), vld1q_f32(k+i*D+h+j));
            scores[i] = vaddvq_f32(dot) / std::sqrt(float(H));
            maximum = std::max(maximum, scores[i]);
        }
        float sum = 0;
        for (int i = 0; i < n; ++i) sum += (scores[i] = std::exp(scores[i]-maximum));
        for (int j = 0; j < H; j += 4) {
            Vec weighted = vdupq_n_f32(0);
            for (int i = 0; i < n; ++i)
                weighted = vfmaq_n_f32(weighted, vld1q_f32(v+i*D+h+j), scores[i]);
            vst1q_f32(y+offset+j, vmulq_n_f32(weighted, 1.f/sum));
        }
    }
}
} // namespace

struct godai_e5 {
    const uint8_t *base;
    std::atomic<bool> cancelled{false};
};

extern "C" godai_e5 *godai_e5_open(const char *path) {
    if (!path) return nullptr;
    int fd = open(path, O_RDONLY | O_CLOEXEC | O_NOFOLLOW | O_NONBLOCK);
    if (fd < 0) return nullptr;
    struct stat st{};
    bool ok = fstat(fd, &st) == 0 && S_ISREG(st.st_mode) && st.st_size == off_t(bytes);
    void *base = ok ? mmap(nullptr, bytes, PROT_READ, MAP_PRIVATE, fd, 0) : MAP_FAILED;
    close(fd);
    if (base == MAP_FAILED) return nullptr;
    godai_e5 *model = nullptr;
    if (std::memcmp(base, "GODAI-E5-W4H-v1", 16) == 0)
        model = new(std::nothrow) godai_e5{static_cast<const uint8_t *>(base)};
    if (!model) munmap(base, bytes);
    return model;
}

extern "C" void godai_e5_cancel(godai_e5 *model) {
    if (model) model->cancelled.store(true);
}

extern "C" void godai_e5_close(godai_e5 *model) {
    if (!model) return;
    munmap(const_cast<uint8_t *>(model->base), bytes);
    delete model;
}

extern "C" int godai_e5_encode(godai_e5 *model, const int32_t *ids, int n, float *output) {
    if (!output) return -1;
    std::fill_n(output, D, 0.f);
    if (!model || !ids || n < 3 || n > N || ids[0] != 0 || ids[n-1] != 2) return -1;
    for (int i = 1; i < n-1; ++i) if (ids[i] < 3 || ids[i] >= V) return -1;
    if (model->cancelled.load()) return -2;

    // Reuse the attention buffers for the feed-forward expansion. No session cache.
    const int size = D*n;
    struct Scratch {
        float *data;
        int count;
        ~Scratch() {
            if (!data) return;
            volatile float *wipe = data;
            for (int i = 0; i < count; ++i) wipe[i] = 0;
            delete[] data;
        }
    } scratch{new(std::nothrow) float[6*size], 6*size};
    float *x = scratch.data;
    if (!x) return -3;
    float *y = x+size, *q = y+size, *k = q+size, *v = k+size, *mix = v+size;
    const auto words = model->base + 16;
    const auto scales = reinterpret_cast<const float *>(words + V*192);
    const auto positions = reinterpret_cast<const Half *>(scales + V*12);
    const auto type = positions + 512*D;
    const Half *p = type + 2*D;
    for (int t = 0; t < n; ++t) {
        const auto row = words + ids[t]*192;
        for (int j = 0; j < D; ++j) {
            int value = ((row[j/2] >> ((j%2)*4)) & 15) - 8;
            x[t*D+j] = value * scales[ids[t]*12+j/32] + positions[t*D+j] + type[j];
        }
    }
    normalize(p, x, nullptr, n);
    for (int layer = 0; layer < 12; ++layer) {
        if (model->cancelled.load()) return -2;
        dense(p, x, q, n);
        dense(p, x, k, n);
        dense(p, x, v, n);
        attend(q, k, v, mix, n);
        dense(p, mix, y, n);
        normalize(p, y, x, n);
        if (model->cancelled.load()) return -2;
        dense(p, y, q, n, D, 4*D);
        for (int j = 0; j < 4*size; ++j) q[j] *= .5f*(1.f + std::erf(q[j]*.70710678f));
        dense(p, q, x, n, 4*D, D);
        normalize(p, x, y, n);
    }
    float norm = 0;
    for (int j = 0; j < D; ++j) {
        for (int t = 1; t < n; ++t) x[j] += x[t*D+j];
        norm += x[j]*x[j];
    }
    if (!std::isfinite(norm) || norm <= 0) return -4;
    if (model->cancelled.load()) return -2;
    const float inverse = 1.f/std::sqrt(norm);
    for (int j = 0; j < D; ++j) output[j] = x[j]*inverse;
    return 0;
}
#else
godai_e5 *godai_e5_open(const char *) { return nullptr; }
void godai_e5_close(godai_e5 *) {}
void godai_e5_cancel(godai_e5 *) {}
int godai_e5_encode(godai_e5 *, const int32_t *, int, float *) { return -1; }
#endif
