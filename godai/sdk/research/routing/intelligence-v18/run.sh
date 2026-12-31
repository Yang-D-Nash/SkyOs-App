set -eu
shasum -a 256 -c quality-v6/sources.sha256
shasum -a 256 -c v18-checks/frozen.sha256
shasum -a 256 -c v18-checks/inputs.sha256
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
shasum -a 256 -c intelligence-v18/frozen.sha256
compile_drivers V18 v18-checks v18Quality
python3 -B intelligence-v18/benchmark.py
python3 -B intelligence-v18/diagnostic.py
python3 -B intelligence-v18/topics.py
