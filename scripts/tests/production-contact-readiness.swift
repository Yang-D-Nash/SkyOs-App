import Foundation

@main enum ProductionContactReadinessChecks {
    static func main() {
        precondition(ProductionContactReadiness.evaluate(name: " \n", email: "", acceptsContact: false) == .name)
        precondition(ProductionContactReadiness.evaluate(name: "Name", email: "", acceptsContact: false) == .email)
        precondition(ProductionContactReadiness.evaluate(name: "Name", email: "a@b.c", acceptsContact: false) == .consent)
        precondition(ProductionContactReadiness.evaluate(name: "Name", email: "a@b.c", acceptsContact: true) == .ready)
        for email in ["a@b.c", "artist+studio@example.test", " name@example.test \n", "名字@例子.测试"] {
            precondition(ProductionContactReadiness.isEmailValid(email), email)
        }
        for email in ["", "name", "@example.test", "name@", "name@@example.test", "name@example", "name@domain.",
                      "name@.test", "na me@example.test", "name@exa\nmple.test", "name@exa\u{00a0}mple.test"] {
            precondition(!ProductionContactReadiness.isEmailValid(email), email)
            precondition(ProductionContactReadiness.evaluate(name: "Name", email: email, acceptsContact: true) == .email)
        }
        precondition(ProductionContactReadiness.evaluate(name: "Name", email: "a@@b.c", acceptsContact: true) == .email)
        precondition(ProductionContactReadiness.evaluate(name: "Name", email: "a@b.c", acceptsContact: true) == .ready)
        precondition(ProductionContactReadiness.evaluate(name: "", email: "a@b.c", acceptsContact: true) == .name)
        precondition(ProductionContactReadiness.evaluate(name: "Name", email: "a@b.c", acceptsContact: false) == .consent)
        let serverWhitespace = [9, 10, 11, 12, 13, 32, 160, 5760] + Array(8192...8202) + [8232, 8233, 8239, 8287, 12288, 65279]
        for code in serverWhitespace {
            let space = String(UnicodeScalar(code)!)
            precondition(!ProductionContactReadiness.isEmailValid("na\(space)me@example.test"))
            precondition(ProductionContactReadiness.isEmailValid("\(space)name@example.test\(space)"))
        }
        precondition(ProductionContactReadiness.isEmailValid("na\u{0085}me@example.test"))
        precondition(ProductionContactReadiness.isEmailValid("na\u{180e}me@example.test"))
        print("Production contact readiness: next-input order, ordinary-address fixtures, 25 server whitespace scalars and correction passed. No UI, delivery or booking tested.")
    }
}
