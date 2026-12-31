#include <jni.h>
#include "godai.h"

namespace {
struct State {
    JNIEnv *env;
    jobject turn;
    jmethodID verify, stop, publish;
};

bool stopped(void *data) {
    auto& s = *static_cast<State *>(data);
    return s.env->ExceptionCheck() || s.env->CallBooleanMethod(s.turn, s.stop) || s.env->ExceptionCheck();
}

bool verify(void *data, int fd, const char *sha) {
    auto& s = *static_cast<State *>(data);
    auto pin = s.env->NewStringUTF(sha);
    if (!pin) return false;
    bool ok = s.env->CallBooleanMethod(s.turn, s.verify, fd, pin);
    s.env->DeleteLocalRef(pin);
    return ok && !s.env->ExceptionCheck();
}

bool publish(void *data, const char *text, size_t count) {
    auto& s = *static_cast<State *>(data);
    if (stopped(data) || count > 1024 * 768) return false;
    auto buffer = s.env->NewByteArray(static_cast<jsize>(count));
    if (!buffer) return false;
    s.env->SetByteArrayRegion(buffer, 0, static_cast<jsize>(count), reinterpret_cast<const jbyte *>(text));
    bool ok = !s.env->ExceptionCheck() && s.env->CallBooleanMethod(s.turn, s.publish, buffer);
    s.env->DeleteLocalRef(buffer);
    return ok && !s.env->ExceptionCheck();
}
} // namespace

extern "C" JNIEXPORT jstring JNICALL Java_godai_local_GodaiGGUF_filename(JNIEnv *env, jclass, jint tier) {
    const auto *name = godai_filename(tier);
    return name ? env->NewStringUTF(name) : nullptr;
}

extern "C" JNIEXPORT jint JNICALL Java_godai_local_GodaiGGUF_answerDialogue(
    JNIEnv *env, jobject turn, jint tier, jint fd, jbyteArray prompt, jobjectArray turns) {
    const int size = prompt ? env->GetArrayLength(prompt) : 0;
    if (prompt && (size < 1 || size > 2048)) return GODAI_INPUT_LIMIT;
    const auto cls = env->GetObjectClass(turn);
    if (!cls) return GODAI_ERROR;
    State s{env, turn, nullptr, nullptr, nullptr};
    s.verify = env->GetMethodID(cls, "verify", "(ILjava/lang/String;)Z");
    if (!s.verify) return GODAI_ERROR;
    s.stop = env->GetMethodID(cls, "cancelled", "()Z");
    if (!s.stop) return GODAI_ERROR;
    s.publish = env->GetMethodID(cls, "publish", "([B)Z");
    if (!s.publish) return GODAI_ERROR;
    if (!prompt && tier == 0) return godai_prepare_chi(fd, &s, verify, stopped);
    if (!prompt) return GODAI_INPUT_LIMIT;
    jbyte input[2048];
    env->GetByteArrayRegion(prompt, 0, size, input);
    if (env->ExceptionCheck()) return GODAI_ERROR;
    const auto length = turns ? env->GetArrayLength(turns) : 0;
    if (length > 2 * GODAI_MAX_EXCHANGES || length % 2) return GODAI_INPUT_LIMIT;
    jbyte fields[2 * GODAI_MAX_EXCHANGES][2048];
    godai_previous pairs[GODAI_MAX_EXCHANGES]{};
    for (int i = 0; i < length; ++i) {
        auto bytes = static_cast<jbyteArray>(env->GetObjectArrayElement(turns, i));
        if (!bytes || env->ExceptionCheck()) return GODAI_ERROR;
        const int n = env->GetArrayLength(bytes);
        if (n <= 0 || n > 2048) return GODAI_INPUT_LIMIT;
        env->GetByteArrayRegion(bytes, 0, n, fields[i]);
        env->DeleteLocalRef(bytes);
        if (env->ExceptionCheck()) return GODAI_ERROR;
        auto& pair = pairs[i / 2];
        const char *part = reinterpret_cast<const char *>(fields[i]);
        if (i % 2) { pair.reply = part; pair.reply_size = n; }
        else { pair.question = part; pair.question_size = n; }
    }
    return godai_dialogue(tier, fd, reinterpret_cast<const char *>(input), size, pairs,
                          length / 2, &s, verify, stopped, publish);
}
