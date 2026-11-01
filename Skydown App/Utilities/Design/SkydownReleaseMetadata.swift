import Foundation

/// Latest valid provider release, formatted without inventing missing date precision.
func skydownLatestReleaseDateText(_ values: [String?], locale: Locale = .current) -> String? {
    for raw in values.compactMap({ $0?.trimmingCharacters(in: .whitespacesAndNewlines) }).sorted(by: >) {
        if let display = skydownReleaseDateText(raw, locale: locale) { return display }
    }
    return nil
}

/// Presentation-only release dates shared by Home and Artist; no provider access.
func skydownReleaseDateText(_ value: String?, locale: Locale = .current) -> String? {
    guard let raw = value?.trimmingCharacters(in: .whitespacesAndNewlines),
          let year = Int(raw.prefix(4)), (1...9999).contains(year) else { return nil }

    let calendarText: String
    let precision: String
    if raw.range(of: "^[0-9]{4}$", options: .regularExpression) != nil {
        calendarText = raw + "-01-01"
        precision = "y"
    } else if raw.range(of: "^[0-9]{4}-[0-9]{2}$", options: .regularExpression) != nil {
        calendarText = raw + "-01"
        precision = "yMMM"
    } else if raw.range(of: "^[0-9]{4}-[0-9]{2}-[0-9]{2}$", options: .regularExpression) != nil {
        calendarText = raw
        precision = "day"
    } else if raw.range(
        of: "^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}(\\.[0-9]+)?(Z|[+-][0-9]{2}:[0-9]{2})$",
        options: .regularExpression
    ) != nil {
        let timestamp = ISO8601DateFormatter()
        timestamp.formatOptions = raw.contains(".")
            ? [.withInternetDateTime, .withFractionalSeconds] : [.withInternetDateTime]
        guard timestamp.date(from: raw) != nil else { return nil }
        // A release is a calendar date: do not shift it across days in another time zone.
        calendarText = String(raw.prefix(10))
        precision = "day"
    } else {
        return nil
    }

    let parser = DateFormatter()
    parser.locale = Locale(identifier: "en_US_POSIX")
    parser.calendar = Calendar(identifier: .gregorian)
    parser.timeZone = TimeZone(secondsFromGMT: 0)
    parser.dateFormat = "yyyy-MM-dd"
    parser.isLenient = false
    guard let date = parser.date(from: calendarText), parser.string(from: date) == calendarText else { return nil }

    let formatter = DateFormatter()
    formatter.locale = locale
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.timeZone = TimeZone(secondsFromGMT: 0)
    if precision == "day" {
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
    } else {
        formatter.setLocalizedDateFormatFromTemplate(precision)
    }
    return formatter.string(from: date)
}
