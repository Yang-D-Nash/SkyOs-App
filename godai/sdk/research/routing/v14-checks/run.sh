set -eu
shasum -a 256 -c quality-v6/sources.sha256
shasum -a 256 -c v14-checks/frozen.sha256
shasum -a 256 -c v14-checks/inputs.sha256
: "${JAVA_HOME:?}" "${GODAI_INCLUDE:?}"
compiler="/Applications/Android Studio.app/Contents/plugins/Kotlin/kotlinc/bin/kotlinc"
common=(GodaiRouter GodaiClarifier GodaiContext GodaiDialogue GodaiEntityGraph GodaiCoreference GodaiTopics GodaiLocalEmbedding GodaiQuestionWeights GodaiEmbeddingWeights)
compile_drivers() {
    local version="$1" dir="$2" base="$3"
    swiftc -module-cache-path ./quality-cache -I "$GODAI_INCLUDE" -I . -L . -lGodaiSDK -lcore \
      "${common[@]/%/.swift}" "GodaiEmbedding$version.swift" "$dir/main.swift" -o "${base}Run"
    "$compiler" "${common[@]/%/.kt}" "GodaiEmbedding$version.kt" "$dir/Exec.kt" \
      -classpath "classes.jar:$HOME/Library/Android/sdk/platforms/android-37.0/android.jar" -include-runtime -d "$base.jar"
}
compile_drivers V14 v14-checks v14Quality
compile_drivers V14 v14-checks/state v14State
compile_drivers V13 v13-checks v13Quality
PYTHONDONTWRITEBYTECODE=1 python3 v14-checks/verify.py
