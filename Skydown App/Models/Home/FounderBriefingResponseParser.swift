import Foundation

/// Pure response interpretation; no Firebase or network initialization.
enum FounderBriefingResponseParser {
    static func decode(_ rawData: Any, target: String) throws -> FounderBriefingResponse {
        guard let rootData = rawData as? [String: Any] else {
            throw NSError(
                domain: "HomeFounderBriefing",
                code: -1,
                userInfo: [
                    NSLocalizedDescriptionKey: AppLocalized.text(
                        "home.owner.founder.error_parse",
                        fallback: "Briefing response could not be read."
                    )
                ]
            )
        }
        let workflowData = (rootData["data"] as? [String: Any]) ?? rootData

        let workflowStatus = (workflowData["workflowStatus"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased() ?? ""
        if ["queued", "running", "pending"].contains(workflowStatus) {
            throw NSError(domain: "HomeFounderBriefing", code: -4, userInfo: [
                NSLocalizedDescriptionKey: AppLocalized.text(
                    "home.owner.founder.pending",
                    fallback: "The workflow is still processing. No finished briefing is available yet. Do not start it again immediately."
                )
            ])
        }
        if workflowStatus == "failed" {
            let message = (workflowData["message"] as? String)?
                .trimmingCharacters(in: .whitespacesAndNewlines)
            let resolvedMessage = (message?.isEmpty == false ? message : nil) ?? AppLocalized.text(
                "home.owner.founder.error_workflow_failed",
                fallback: "Workflow could not be completed."
            )
            throw NSError(
                domain: "HomeFounderBriefing",
                code: -2,
                userInfo: [NSLocalizedDescriptionKey: resolvedMessage]
            )
        }

        var resolved: [String: Any] = [:]
        var fallbackText: String?
        let bodyCandidate = workflowData["body"] ?? rootData["body"]
        var nestedBody = bodyCandidate as? [String: Any]
        let rawBodyText = (bodyCandidate as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if nestedBody == nil,
           !rawBodyText.isEmpty,
           let jsonData = rawBodyText.data(using: .utf8),
           let parsed = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any] {
            nestedBody = parsed
        }

        let topLevelPrivate = ((workflowData["private"] as? String) ??
            (rootData["private"] as? String) ??
            (nestedBody?["private"] as? String) ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let topLevelGroup = ((workflowData["group"] as? String) ??
            (rootData["group"] as? String) ??
            (nestedBody?["group"] as? String) ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if !topLevelPrivate.isEmpty {
            resolved["private"] = topLevelPrivate
            fallbackText = topLevelPrivate
        }
        if !topLevelGroup.isEmpty {
            resolved["group"] = topLevelGroup
            if fallbackText == nil {
                fallbackText = topLevelGroup
            }
        }
        let rawBodyPlainText = (nestedBody == nil) ? rawBodyText : ""
        if !rawBodyPlainText.isEmpty, target == "private" {
            if target == "private" {
                resolved["private"] = rawBodyPlainText
            } else {
                resolved["group"] = rawBodyPlainText
            }
            if fallbackText == nil {
                fallbackText = rawBodyPlainText
            }
        }

        let resultsSource = (workflowData["results"] as? [[String: Any]]) ?? (rootData["results"] as? [[String: Any]])
        if let results = resultsSource {
            for entry in results {
                let entryType = ((entry["type"] as? String) ?? "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .lowercased()
                guard entryType == "text" else { continue }
                let title = ((entry["title"] as? String) ?? "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .lowercased()
                let content = ((entry["content"] as? String) ?? (entry["text"] as? String) ?? "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                guard !content.isEmpty else { continue }
                if fallbackText == nil {
                    fallbackText = content
                }
                if title.contains("private") || title.contains("only me") || title.contains("nur") {
                    resolved["private"] = content
                } else if title.contains("group") || title.contains("gruppe") || title.contains("team") {
                    resolved["group"] = content
                }
            }
        }

        if resolved["private"] == nil, target == "private", let fallbackText {
            resolved["private"] = fallbackText
        }
        // A team briefing must be explicitly returned as group text. Never
        // silently substitute private intelligence into a shareable team result.

        if resolved.isEmpty {
            let message = (workflowData["message"] as? String)?
                .trimmingCharacters(in: .whitespacesAndNewlines)
            let resolvedMessage = (message?.isEmpty == false ? message : nil) ??
                AppLocalized.text(
                    "home.owner.founder.error_missing_text",
                    fallback: "Workflow ran, but no briefing text was returned."
                )
            throw NSError(
                domain: "HomeFounderBriefing",
                code: -3,
                userInfo: [NSLocalizedDescriptionKey: resolvedMessage]
            )
        }
        if let meta = (workflowData["briefingMeta"] as? [String: Any]) ?? (rootData["briefingMeta"] as? [String: Any]) {
            resolved["briefingMeta"] = meta
        }
        return FounderBriefingResponse(privateText: resolved["private"] as? String ?? "", groupText: resolved["group"] as? String ?? "", metaLine: metadataLine(resolved["briefingMeta"] as? [String: Any]))
    }

    private static func metadataLine(_ meta: [String: Any]?) -> String? {
        guard let meta, !meta.isEmpty else { return nil }
        var parts: [String] = []
        if let raw = meta["generatedAt"] as? String {
            let iso = ISO8601DateFormatter()
            iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            let date = iso.date(from: raw) ?? ISO8601DateFormatter().date(from: raw)
            if let date {
                let formatter = DateFormatter()
                formatter.dateStyle = .medium
                formatter.timeStyle = .short
                formatter.timeZone = TimeZone(secondsFromGMT: 0)
                parts.append(String(format: AppLocalized.text("home.owner.founder.meta_generated", fallback: "Report created %@ UTC"), formatter.string(from: date)))
            }
        }
        if let d = meta["businessDate"] as? String, !d.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let day = d.trimmingCharacters(in: .whitespacesAndNewlines)
            parts.append(String(
                format: AppLocalized.text("home.owner.founder.meta_report_day", fallback: "Report day %@"),
                day
            ))
        }
        if let qRaw = meta["dataQuality"] as? String {
            let q = qRaw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if !q.isEmpty {
                let label: String
                switch q {
                case "complete": label = AppLocalized.text("home.owner.founder.meta_data_complete", fallback: "Data complete")
                case "partial": label = AppLocalized.text("home.owner.founder.meta_data_partial", fallback: "Partial data")
                case "no_kpi_doc": label = AppLocalized.text("home.owner.founder.meta_kpi_doc_missing", fallback: "KPI document missing")
                default: label = q
                }
                parts.append(label)
            }
        }
        if let k = meta["kpiUpdatedAt"] as? String, !k.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let t = k.trimmingCharacters(in: .whitespacesAndNewlines)
            let short = t.count > 36 ? String(t.prefix(36)) + "…" : t
            parts.append(String(
                format: AppLocalized.text("home.owner.founder.meta_kpi_label", fallback: "KPI %@"),
                short
            ))
        }
        if parts.isEmpty { return nil }
        return parts.joined(separator: " · ")
    }

}
