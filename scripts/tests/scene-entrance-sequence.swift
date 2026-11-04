@main
struct SceneEntranceChecks {
    static func main() {
        var sequence = SkydownSceneEntranceSequence<String>()
        let a = sequence.begin(trigger: "A", active: true, reduceMotion: false)!
        precondition(a.initial && sequence.accepts(a))
        let b = sequence.begin(trigger: "B", active: true, reduceMotion: false)!
        let newA = sequence.begin(trigger: "A", active: true, reduceMotion: false)!
        precondition(!newA.initial && !sequence.accepts(a) && !sequence.accepts(b) && sequence.accepts(newA))
        sequence.cancel()
        precondition(!sequence.accepts(newA))
        precondition(sequence.begin(trigger: "A", active: true, reduceMotion: false) == nil)

        let next = sequence.begin(trigger: "new content", active: true, reduceMotion: false)!
        precondition(sequence.begin(trigger: "new content", active: true, reduceMotion: true) == nil)
        precondition(!sequence.accepts(next))
        precondition(sequence.begin(trigger: "new content", active: true, reduceMotion: false) == nil)
        precondition(sequence.begin(trigger: "hidden", active: false, reduceMotion: false) == nil)
        precondition(!sequence.accepts(next))

        var activation = SkydownSceneEntranceSequence<Bool>()
        precondition(activation.begin(trigger: false, active: false, reduceMotion: false) == nil)
        let visible = activation.begin(trigger: true, active: true, reduceMotion: false)!
        precondition(!visible.initial)
        precondition(activation.begin(trigger: false, active: false, reduceMotion: false) == nil)
        precondition(!activation.accepts(visible))
        let returned = activation.begin(trigger: true, active: true, reduceMotion: false)!
        precondition(activation.accepts(returned) && !activation.accepts(visible))

        var reducedFirst = SkydownSceneEntranceSequence<Int>()
        precondition(reducedFirst.begin(trigger: 1, active: true, reduceMotion: true) == nil)
        precondition(reducedFirst.begin(trigger: 1, active: true, reduceMotion: false) == nil)
        precondition(reducedFirst.begin(trigger: 2, active: true, reduceMotion: false) != nil)
        print("Scene entrance production sequence: initial/change, A→B→A, cancellation, inactive return, reduced-motion interruption and no replay on preference restoration passed. Not native animation acceptance.")
    }
}
