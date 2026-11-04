import CoreFoundation
import Foundation

/// Decodes only the bounded envelope produced by our bundled wrapper, not a web navigation payload.
struct YouTubeResumeMessage {
    let sample: YouTubePlaybackSample
    let requestID: String?
    let tracked: Bool

    static func decode(_ body: Any, videoID: String, token: String) -> Self? {
        guard let text = body as? String, let data = text.data(using: .utf8), data.count <= 2_048,
              let value = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              number(value["version"]) == 1, value["videoID"] as? String == videoID,
              value["token"] as? String == token,
              let sequence = number(value["sequence"]), sequence >= 1, sequence <= 2_147_483_647,
              sequence.rounded(.towardZero) == sequence,
              let rawState = value["state"] as? String, let state = YouTubePlaybackState(rawValue: rawState),
              value["tracked"] == nil || boolean(value["tracked"]) != nil,
              validTime(value["seconds"]), validTime(value["duration"]),
              value["requestID"] == nil || value["requestID"] is NSNull || value["requestID"] is String else { return nil }
        let requestID = value["requestID"] as? String
        if let requestID {
            guard !requestID.isEmpty, requestID.utf8.count <= 128,
                  requestID.utf8.allSatisfy({ (33...126).contains($0) }) else { return nil }
        }
        return .init(sample: .init(sequence: Int64(sequence), state: state,
            seconds: number(value["seconds"]), duration: number(value["duration"])), requestID: requestID,
            tracked: boolean(value["tracked"]) ?? true)
    }

    private static func boolean(_ raw: Any?) -> Bool? {
        guard let number = raw as? NSNumber, CFGetTypeID(number) == CFBooleanGetTypeID() else { return nil }
        return number.boolValue
    }

    private static func number(_ raw: Any?) -> Double? {
        guard let number = raw as? NSNumber, CFGetTypeID(number) != CFBooleanGetTypeID(),
              number.doubleValue.isFinite else { return nil }
        return number.doubleValue
    }

    private static func validTime(_ raw: Any?) -> Bool {
        if raw == nil || raw is NSNull { return true }
        guard let value = number(raw) else { return false }
        return (0...86_400).contains(value)
    }
}
