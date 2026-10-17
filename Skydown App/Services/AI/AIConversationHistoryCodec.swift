import Foundation
import FirebaseFirestore

/// Shared serialization only; no queries, writes or history-window ownership.
struct AIConversationHistoryCodec {
    func encodeSession(_ session: AIScriptHistorySession) -> [String: Any] {
        [
            "source": session.source.rawValue,
            "title": session.title,
            "createdAt": Timestamp(date: session.createdAt),
            "updatedAt": Timestamp(date: session.updatedAt)
        ]
    }

    func encodeEntry(_ entry: AIScriptHistoryEntry) -> [String: Any] {
        [
            "sessionId": entry.sessionID?.uuidString ?? "",
            "source": entry.source.rawValue,
            "prompt": entry.prompt,
            "response": entry.response,
            "resultType": entry.resultType,
            "automationMessage": entry.automationMessage,
            "workflowName": entry.workflowName,
            "agentRunId": entry.agentRunID,
            "results": entry.structuredResults.map { result in
                [
                    "type": result.type,
                    "text": result.text,
                    "url": result.url,
                    "title": result.title,
                    "mimeType": result.mimeType,
                    "fileName": result.fileName,
                    "html": result.html,
                    "columns": result.columns,
                    "rows": result.rows,
                    "workflowName": result.workflowName,
                    "status": result.status,
                    "summary": result.summary,
                    "runId": result.runID
                ]
            },
            "createdAt": Timestamp(date: entry.createdAt)
        ]
    }

    func decodeSession(
        _ document: QueryDocumentSnapshot,
        expectedSource: AIScriptHistorySource,
        userID: String
    ) -> AIScriptHistorySession? {
        guard let sessionID = UUID(uuidString: document.documentID) else { return nil }
        let data = document.data()
        guard (data["source"] as? String) == expectedSource.rawValue else { return nil }

        let rawTitle = (data["title"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let title = rawTitle.isEmpty ? AIScriptHistoryStore.defaultSessionTitle : rawTitle
        let createdAt = (data["createdAt"] as? Timestamp)?.dateValue() ?? .now
        let updatedAt = (data["updatedAt"] as? Timestamp)?.dateValue() ?? createdAt

        return AIScriptHistorySession(
            id: sessionID,
            userKey: userID.lowercased(),
            source: expectedSource,
            title: title,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }

    func decodeEntry(
        _ document: QueryDocumentSnapshot,
        expectedSource: AIScriptHistorySource,
        userID: String
    ) -> AIScriptHistoryEntry? {
        guard let entryID = UUID(uuidString: document.documentID) else { return nil }
        let data = document.data()
        guard (data["source"] as? String) == expectedSource.rawValue,
              let sessionIDString = data["sessionId"] as? String,
              let sessionID = UUID(uuidString: sessionIDString) else {
            return nil
        }

        let prompt = (data["prompt"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let response = (data["response"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !prompt.isEmpty, !response.isEmpty else { return nil }
        let resultType = (data["resultType"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? "text"
        let automationMessage = (data["automationMessage"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let workflowName = (data["workflowName"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let agentRunID = (data["agentRunId"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let structuredResults: [AIScriptHistoryResultEntry] = (data["results"] as? [Any])?.compactMap { raw in
            let result = raw as? [String: Any]
            guard let result else { return nil }
            return AIScriptHistoryResultEntry(
                type: (result["type"] as? String) ?? "text",
                text: (result["text"] as? String) ?? "",
                url: (result["url"] as? String) ?? "",
                title: (result["title"] as? String) ?? "",
                mimeType: (result["mimeType"] as? String) ?? "",
                fileName: (result["fileName"] as? String) ?? "",
                html: (result["html"] as? String) ?? "",
                columns: (result["columns"] as? [String]) ?? [],
                rows: (result["rows"] as? [[String]]) ?? [],
                workflowName: (result["workflowName"] as? String) ?? "",
                status: (result["status"] as? String) ?? "",
                summary: (result["summary"] as? String) ?? "",
                runID: (result["runId"] as? String) ?? ""
            )
        } ?? []

        return AIScriptHistoryEntry(
            id: entryID,
            userKey: userID.lowercased(),
            source: expectedSource,
            sessionID: sessionID,
            prompt: prompt,
            response: response,
            imageFileName: nil,
            resultType: resultType.isEmpty ? "text" : resultType,
            automationMessage: automationMessage,
            workflowName: workflowName,
            agentRunID: agentRunID,
            structuredResults: structuredResults,
            createdAt: (data["createdAt"] as? Timestamp)?.dateValue() ?? .now
        )
    }

    func normalizedSessions(
        from sessions: [AIScriptHistorySession],
        entries: [AIScriptHistoryEntry],
        userID: String,
        source: AIScriptHistorySource
    ) -> [AIScriptHistorySession] {
        var knownSessions: [UUID: AIScriptHistorySession] = [:]
        for session in sessions {
            knownSessions[session.id] = session
        }
        let groupedEntries = Dictionary(grouping: entries) { $0.sessionID }

        for (maybeSessionID, sessionEntries) in groupedEntries {
            guard let sessionID = maybeSessionID else { continue }
            if knownSessions[sessionID] != nil { continue }

            let newestDate = sessionEntries.map(\.createdAt).max() ?? .now
            let oldestDate = sessionEntries.map(\.createdAt).min() ?? newestDate
            let previewTitle = suggestedSessionTitle(from: sessionEntries.last?.prompt ?? "")
            knownSessions[sessionID] = AIScriptHistorySession(
                id: sessionID,
                userKey: userID.lowercased(),
                source: source,
                title: previewTitle,
                createdAt: oldestDate,
                updatedAt: newestDate
            )
        }

        return Array(knownSessions.values)
    }

    private func suggestedSessionTitle(from prompt: String) -> String {
        let collapsedPrompt = prompt
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !collapsedPrompt.isEmpty else { return AIScriptHistoryStore.defaultSessionTitle }
        return String(collapsedPrompt.prefix(38))
    }
}
