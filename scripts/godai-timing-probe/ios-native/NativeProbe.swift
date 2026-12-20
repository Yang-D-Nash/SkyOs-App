import UIKit

@main
final class ProbeAppDelegate: UIResponder, UIApplicationDelegate {}

final class ProbeSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: scene)
        window.rootViewController = TimingProbeViewController()
        self.window = window
        window.makeKeyAndVisible()
    }
}

@MainActor
final class TimingProbeViewController: UIViewController {
    private let titleLabel = UILabel()
    private let stateLabel = UILabel()
    private let resultLabel = UILabel()
    private var started = false
    private var rows: [String] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.06, green: 0.08, blue: 0.10, alpha: 1)
        titleLabel.text = "Godai · Timing Probe"
        titleLabel.textColor = .white
        titleLabel.font = .preferredFont(forTextStyle: .title1)
        titleLabel.accessibilityTraits = .header
        stateLabel.textColor = UIColor(red: 0.71, green: 0.82, blue: 0.92, alpha: 1)
        stateLabel.font = .preferredFont(forTextStyle: .headline)
        resultLabel.textColor = .white
        resultLabel.font = .preferredFont(forTextStyle: .body)
        let stack = UIStackView(arrangedSubviews: [titleLabel, stateLabel, resultLabel])
        stack.axis = .vertical
        stack.spacing = 16
        for label in [titleLabel, stateLabel, resultLabel] {
            label.numberOfLines = 0
            label.adjustsFontForContentSizeCategory = true
        }
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 28),
            stack.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -28),
            stack.topAnchor.constraint(equalTo: guide.topAnchor, constant: 32),
        ])
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !started else { return }
        started = true
        Task { await run() }
    }

    private func run() async {
        do {
            try await runBatch(named: "first")
            try await Task.sleep(for: .milliseconds(500))
            try await runBatch(named: "reused")
            stateLabel.text = "Probe abgeschlossen"
            resultLabel.text = "Streaming, Komplettantwort und Abbruch wurden lokal protokolliert."
        } catch {
            stateLabel.text = "Protokoll konnte nicht gespeichert werden"
        }
    }

    private func runBatch(named batch: String) async throws {
        let clock = ContinuousClock()
        rows.removeAll(keepingCapacity: true)
        for (scenario, streaming) in [("Streaming", true), ("Komplettantwort", false), ("Abbruch", true)] {
            let timing = GodaiTextDebugTiming(streaming: streaming, now: { clock.now }, record: { self.rows.append($0) })
            let origin = clock.now
            try await clock.sleep(until: origin.advanced(by: .milliseconds(5)))
            stateLabel.text = scenario + " · Anfrage läuft"
            resultLabel.text = "Synthetische Antwort – kein Netzwerk"
            timing.markFeedback()

            switch scenario {
            case "Streaming":
                try await clock.sleep(until: origin.advanced(by: .milliseconds(80)))
                resultLabel.text = "Erstes Fragment"
                timing.markFirstText(source: .delta)
                try await clock.sleep(until: origin.advanced(by: .milliseconds(110)))
                resultLabel.text = "Erstes Fragment · zweites Fragment"
                timing.markFirstText(source: .delta)
                try await clock.sleep(until: origin.advanced(by: .milliseconds(150)))
                stateLabel.text = scenario + " · abgeschlossen"
                timing.finish(.completed)
            case "Komplettantwort":
                try await clock.sleep(until: origin.advanced(by: .milliseconds(110)))
                resultLabel.text = "Vollständige synthetische Antwort"
                timing.markFirstText(source: .final)
                try await clock.sleep(until: origin.advanced(by: .milliseconds(125)))
                stateLabel.text = scenario + " · abgeschlossen"
                timing.finish(.completed)
            default:
                try await clock.sleep(until: origin.advanced(by: .milliseconds(45)))
                stateLabel.text = scenario + " · gestoppt"
                timing.finish(.cancelled)
                try await clock.sleep(until: origin.advanced(by: .milliseconds(75)))
                timing.markFirstText(source: .delta)
                timing.finish(.completed)
            }
        }
        let output = try FileManager.default.url(for: .documentDirectory, in: .userDomainMask,
            appropriateFor: nil, create: true).appendingPathComponent("godai-\(batch).log")
        try (rows.joined(separator: "\n") + "\n").write(to: output, atomically: true, encoding: .utf8)
    }
}
