#include "GodaiMobile.h"
#include <jni.h>

// Use standard UTF-8 bytes throughout, never JNI modified UTF-8.
extern "C" JNIEXPORT jbyteArray JNICALL
Java_de_skydown_godai_sdk_Godai_resolveNative(JNIEnv* env, jobject, jbyteArray bytes, jint flags) {
    if (!bytes) return nullptr;
    const auto count = env->GetArrayLength(bytes);
    if (count > 2048) return nullptr;
    uint8_t input[2048], packet[GODAI_MOBILE_CAPACITY];
    if (count) env->GetByteArrayRegion(bytes, 0, count, reinterpret_cast<jbyte*>(input));
    if (env->ExceptionCheck()) return nullptr;
    const auto size = godai_mobile_resolve(input, count, flags, packet, sizeof packet);
    if (!size || size > sizeof packet) return nullptr;
    const auto length = static_cast<jsize>(size);
    auto result = env->NewByteArray(length);
    if (result) env->SetByteArrayRegion(result, 0, length, reinterpret_cast<const jbyte*>(packet));
    return result;
}

extern "C" JNIEXPORT jint JNICALL
Java_de_skydown_godai_sdk_Godai_reviewNative(JNIEnv*, jobject, jint kind, jint grants, jint first, jint second) {
    return godai_mobile_review(kind, grants, first, second);
}

namespace {
struct ModelCall {
    JNIEnv* env;
    jobject turn;
    jmethodID stop, verify, output;
};
bool cancelled(void* state) {
    auto& t = *static_cast<ModelCall*>(state);
    return t.env->ExceptionCheck() || t.env->CallBooleanMethod(t.turn, t.stop) || t.env->ExceptionCheck();
}
bool verifyWeights(void* state, int fd, const char* hash) {
    auto& t = *static_cast<ModelCall*>(state);
    auto pin = t.env->NewStringUTF(hash);
    if (!pin) return false;
    const bool ok = t.env->CallBooleanMethod(t.turn, t.verify, fd, pin);
    t.env->DeleteLocalRef(pin);
    return ok && !t.env->ExceptionCheck();
}
bool acceptText(void* state, const uint8_t* bytes, size_t count) {
    auto& t = *static_cast<ModelCall*>(state);
    if (cancelled(state) || count > 768 * 1024) return false;
    const auto length = static_cast<jsize>(count);
    auto data = t.env->NewByteArray(length);
    if (!data) return false;
    t.env->SetByteArrayRegion(data, 0, length, reinterpret_cast<const jbyte*>(bytes));
    const bool ok = !t.env->ExceptionCheck() && t.env->CallBooleanMethod(t.turn, t.output, data);
    t.env->DeleteLocalRef(data);
    return ok && !t.env->ExceptionCheck();
}
}

extern "C" JNIEXPORT jstring JNICALL
Java_de_skydown_godai_sdk_Godai_filenameNative(JNIEnv* env, jobject, jint tier) {
    const auto name = godai_mobile_filename(tier);
    return name ? env->NewStringUTF(name) : nullptr;
}
extern "C" JNIEXPORT jint JNICALL
Java_de_skydown_godai_sdk_Godai_probeNative(JNIEnv*, jobject, jint tier, jint fd) {
    return godai_mobile_probe(tier, fd);
}
extern "C" JNIEXPORT jint JNICALL
Java_de_skydown_godai_sdk_Godai_generateNative(JNIEnv* env, jobject, jint tier, jint fd,
                                               jbyteArray input, jobject turn) {
    if (!turn || !input) return 6;
    auto cls = env->GetObjectClass(turn);
    if (!cls) return 5;
    auto stop = env->GetMethodID(cls, "cancelled", "()Z");
    if (!stop) return 5;
    auto verify = env->GetMethodID(cls, "verify", "(ILjava/lang/String;)Z");
    if (!verify) return 5;
    auto output = env->GetMethodID(cls, "accept", "([B)Z");
    if (!output) return 5;
    ModelCall call{env, turn, stop, verify, output};
    const auto size = env->GetArrayLength(input);
    if (!size) return 6;
    if (size > 2048) return 4;
    uint8_t bytes[2048];
    env->GetByteArrayRegion(input, 0, size, reinterpret_cast<jbyte*>(bytes));
    if (env->ExceptionCheck()) return 5;
    return godai_mobile_generate(tier, fd, bytes, size, &call, cancelled, verifyWeights, acceptText);
}
