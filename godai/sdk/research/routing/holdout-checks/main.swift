import Foundation
let session = GodaiTopics()
while let line = readLine() {
    let a = line.components(separatedBy: "|")
    switch a[0] {
    case "encode":
        print(GodaiLocalEmbedding.encode(a[1])?.map {String($0)}.joined(separator: ",") ?? "-")
    case "clear":
        session.clear()
        print("ok")
    case "add":
        guard case .switched = session.begin("New topic: " + a[1], language: .en),
              session.setEmbeddedProfile(a[1], description: a[2]) else { fatalError() }
        print("ok")
    case "ask":
        _ = session.beginEmbedded(a[2], language: a[1] == "de" ? .de : .en)
        print(session.current ?? "-")
    default: fatalError()
    }
}
