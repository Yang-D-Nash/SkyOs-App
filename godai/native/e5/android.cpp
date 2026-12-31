#include "godai_e5.h"
#include <jni.h>
#include <limits.h>
#include <cstring>

static godai_e5 *model(jlong handle) { return reinterpret_cast<godai_e5 *>(handle); }

extern "C" JNIEXPORT jintArray JNICALL
Java_godai_local_GodaiE5_tokenize(JNIEnv *env, jclass, jbyteArray file, jbyteArray text) {
    if (!file || !text) return nullptr;
    int f = env->GetArrayLength(file), n = env->GetArrayLength(text);
    if (f < 1 || f >= PATH_MAX || n < 1 || n > 256) return nullptr;
    char path[PATH_MAX]{}, input[257]{};
    env->GetByteArrayRegion(file, 0, f, reinterpret_cast<jbyte *>(path));
    if (env->ExceptionCheck()) return nullptr;
    env->GetByteArrayRegion(text, 0, n, reinterpret_cast<jbyte *>(input));
    if (env->ExceptionCheck() || std::memchr(path, 0, f) || std::memchr(input, 0, n)) return nullptr;
    jint ids[128];
    int count = godai_e5_tokens(path, input, ids);
    if (!count) return nullptr;
    auto output = env->NewIntArray(count);
    if (output) env->SetIntArrayRegion(output, 0, count, ids);
    return output;
}

extern "C" JNIEXPORT jlong JNICALL
Java_godai_local_GodaiE5_openModel(JNIEnv *env, jclass, jbyteArray path) {
    if (!path) return 0;
    int n = env->GetArrayLength(path);
    if (n <= 0 || n >= PATH_MAX) return 0;
    char buffer[PATH_MAX]{};
    env->GetByteArrayRegion(path, 0, n, reinterpret_cast<jbyte *>(buffer));
    if (env->ExceptionCheck() || buffer[0] != '/' || std::memchr(buffer, 0, n)) return 0;
    return reinterpret_cast<jlong>(godai_e5_open(buffer));
}

extern "C" JNIEXPORT jfloatArray JNICALL
Java_godai_local_GodaiE5_runModel(JNIEnv *env, jclass, jlong handle, jintArray input) {
    if (!input || !handle) return nullptr;
    int n = env->GetArrayLength(input);
    if (n < 3 || n > 128) return nullptr;
    jint ids[128];
    float result[384];
    env->GetIntArrayRegion(input, 0, n, ids);
    if (env->ExceptionCheck() || godai_e5_encode(model(handle), ids, n, result)) return nullptr;
    jfloatArray output = env->NewFloatArray(384);
    if (output) env->SetFloatArrayRegion(output, 0, 384, result);
    return output;
}

extern "C" JNIEXPORT void JNICALL
Java_godai_local_GodaiE5_cancelModel(JNIEnv *, jclass, jlong handle) {
    godai_e5_cancel(model(handle));
}

extern "C" JNIEXPORT void JNICALL
Java_godai_local_GodaiE5_closeModel(JNIEnv *, jclass, jlong handle) {
    godai_e5_close(model(handle));
}
