import Foundation

@main struct QuickStartReadingPositionChecks {
    static func main() {
        let cases = [(12, 3, 2), (-1, 3, 0), (1, 3, 1), (Int.max, 3, 2),
                     (Int.min, 3, 0), (12, 0, 0), (12, -1, 0), (12, 1, 0)]
        for (proposed, count, expected) in cases {
            precondition(quickStartReadingPage(proposed, count: count) == expected)
        }
        print("Quick-start production position: 8 restored/empty/boundary cases passed. No native view or gesture acceptance.")
    }
}
