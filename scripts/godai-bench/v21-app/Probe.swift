import Foundation

@main struct Probe {
    static func main() async {
        while let row = readLine() {
            let fields = row.components(separatedBy: "\t")
            let turns = stride(from: 1, to: fields.count - 1, by: 2).map { (fields[$0], fields[$0+1]) }
            let filtered = fields[0] == "filtered" ? [] : turns
            let start = DispatchTime.now().uptimeNanoseconds
            let selected = await GodaiV21Context.select(fields.last!, turns, filtered)
            let ns = DispatchTime.now().uptimeNanoseconds - start
            precondition(selected.count <= filtered.count &&
                zip(selected, filtered.suffix(selected.count)).allSatisfy { $0 == $1 })
            print(fields[0], selected.count, ns)
        }
    }
}
