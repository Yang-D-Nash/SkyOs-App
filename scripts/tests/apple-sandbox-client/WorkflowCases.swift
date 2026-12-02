import Foundation

@MainActor func workflowCases(_ cases: LocalCases) async {
    await cases.run("sealed default performs zero gateway or storage writes", group: "workflow") {
        let h = Harness(), s = h.makeStore(sealedAuthorization: true)
        await s.prepare(); await s.purchaseConfirmed(); await s.recover()
        try expect(!s.ready && s.buildSealed && h.gateway.inspectCalls == 0 && h.gateway.purchaseCalls == 0 && h.files.writeCount == 0)
    }
    await cases.run("successful fake capture persists before finish", group: "workflow") {
        let h = Harness(), s = h.makeStore()
        h.gateway.finishHook = { _ in
            try expect(h.files.writeCount == 1)
            try expect(try AttemptJournal(storage: h.attempts).isReserved(h.run.context))
        }
        await s.prepare(); try expect(s.ready)
        await s.purchaseConfirmed()
        try expect(s.captured && !s.ready && !s.busy && h.gateway.purchaseCalls == 1 && h.gateway.finishCalls == 1)
    }
    await cases.run("purchase without preflight cannot reserve", group: "workflow") {
        let h = Harness(), s = h.makeStore(); await s.purchaseConfirmed()
        try expect(h.gateway.purchaseCalls == 0 && !(try AttemptJournal(storage: h.attempts).isReserved(h.run.context)))
    }
    await cases.run("buyer withdrawal blocks before gateway", group: "workflow") {
        let h = Harness(), s = h.makeStore(); s.buyerConfirmed = false
        await s.prepare(); await s.purchaseConfirmed()
        try expect(!s.ready && h.gateway.inspectCalls == 0 && h.gateway.purchaseCalls == 0)
    }
    for age in [-1.0, 60.0, 61.0] {
        await cases.run("preflight age boundary \(Int(age))", group: "workflow") {
            let h = Harness(), s = h.makeStore(); await s.prepare()
            h.run.now = h.run.now.addingTimeInterval(age); await s.purchaseConfirmed()
            try expect(h.gateway.purchaseCalls == (age == 60 ? 1 : 0))
        }
    }
    for stage in ["environment", "existing"] {
        await cases.run("slow \(stage) cannot use stale preflight", group: "workflow") {
            let h = Harness(), s = h.makeStore(); await s.prepare()
            if stage == "environment" { h.gateway.environmentHook = { h.run.now = h.run.now.addingTimeInterval(61) } }
            else { h.gateway.existingHook = { h.run.now = h.run.now.addingTimeInterval(61) } }
            await s.purchaseConfirmed()
            try expect(h.gateway.purchaseCalls == 0 && !(try AttemptJournal(storage: h.attempts).isReserved(h.run.context)))
        }
    }
    await cases.run("expired run cannot recover or start", group: "workflow") {
        let h = Harness(), s = h.makeStore(); await s.prepare()
        h.run.now = h.run.context.approvedUntil
        await s.purchaseConfirmed(); await s.recover()
        try expect(h.gateway.purchaseCalls == 0 && h.gateway.recoveryCalls == 0)
    }
    await cases.run("wrong product descriptor never becomes ready", group: "workflow") {
        let h = Harness(), s = h.makeStore()
        h.gateway.descriptor = SandboxProduct(id: "SYNTHETIC_OTHER_PRODUCT", displayPrice: "TEST ONLY")
        await s.prepare(); await s.purchaseConfirmed()
        try expect(!s.ready && s.displayPrice == nil && h.gateway.existingCalls == 0 && h.gateway.purchaseCalls == 0)
    }
    await cases.run("run expiry during environment check prevents reservation", group: "workflow") {
        let h = Harness(), s = h.makeStore(); await s.prepare()
        h.gateway.environmentHook = { h.run.now = h.run.context.approvedUntil }
        await s.purchaseConfirmed()
        try expect(h.gateway.purchaseCalls == 0 && !(try AttemptJournal(storage: h.attempts).isReserved(h.run.context)))
    }
    await cases.run("recovery without a reserved attempt performs no gateway IO", group: "workflow") {
        let h = Harness(), s = h.makeStore(); await s.recover()
        try expect(!s.captured && h.gateway.environmentCalls == 0 && h.gateway.recoveryCalls == 0 && h.files.writeCount == 0)
    }
    await cases.run("foreign recovered evidence never writes or finishes", group: "workflow") {
        let h = Harness(), s = h.makeStore(); try AttemptJournal(storage: h.attempts).reserve(h.run.context)
        h.gateway.recoveryHook = { context in var receipt = syntheticReceipt(context); receipt.appAccountToken = UUID(); return receipt }
        await s.recover()
        try expect(!s.captured && h.gateway.purchaseCalls == 0 && h.gateway.finishCalls == 0 && h.files.writeCount == 0)
    }
    await cases.run("double preparation coalesced while suspended", group: "workflow") {
        let h = Harness(), s = h.makeStore(), pause = Pause()
        defer { pause.release() }
        h.gateway.inspectHook = { await pause.wait() }
        let first = Task { await s.prepare() }; try await waitFor { pause.reached }
        await s.prepare(); try expect(h.gateway.inspectCalls == 1 && s.busy)
        pause.release(); await first.value; try expect(s.ready && !s.busy)
    }
    await cases.run("double tap dispatches one purchase", group: "workflow") {
        let h = Harness(), s = h.makeStore(), pause = Pause(); defer { pause.release() }
        await s.prepare()
        h.gateway.purchaseHook = { context in await pause.wait(); return .captured(syntheticReceipt(context)) }
        let first = Task { await s.purchaseConfirmed() }; try await waitFor { pause.reached }
        await s.purchaseConfirmed(); try expect(h.gateway.purchaseCalls == 1)
        pause.release(); await first.value; try expect(h.gateway.finishCalls == 1)
    }
    await cases.run("two store owners share one atomic reservation", group: "workflow") {
        let h = Harness(), a = h.makeStore(), b = h.makeStore(), pause = Pause(); defer { pause.release() }
        await a.prepare(); await b.prepare()
        h.gateway.purchaseHook = { context in await pause.wait(); return .captured(syntheticReceipt(context)) }
        let first = Task { await a.purchaseConfirmed() }; try await waitFor { pause.reached }
        await b.purchaseConfirmed(); try expect(h.gateway.purchaseCalls == 1)
        pause.release(); await first.value
    }
    for outcome in ["pending", "cancelled", "unknown", "timeout"] {
        await cases.run("\(outcome) retains reservation and prevents retry", group: "workflow") {
            let h = Harness(), s = h.makeStore(); await s.prepare()
            h.gateway.purchaseHook = { _ in
                switch outcome {
                case "pending": return .pending
                case "cancelled": return .cancelled
                case "unknown": return .unknown
                default: throw LocalTestFailure(reason: "SENSITIVE_FAKE_SDK_PAYLOAD")
                }
            }
            await s.purchaseConfirmed(); await s.prepare(); await s.purchaseConfirmed()
            try expect(h.gateway.purchaseCalls == 1 && h.gateway.finishCalls == 0 && !s.status.contains("SENSITIVE_FAKE"))
            try expect(try AttemptJournal(storage: h.attempts).isReserved(h.run.context))
        }
    }
    await cases.run("pending survives store reconstruction and only recovers", group: "workflow") {
        let h = Harness(), s = h.makeStore(); await s.prepare()
        h.gateway.purchaseHook = { _ in .pending }; await s.purchaseConfirmed()
        let next = h.makeStore(); await next.prepare(); try expect(!next.ready)
        await next.recover()
        try expect(next.captured && h.gateway.purchaseCalls == 1 && h.gateway.recoveryCalls == 1 && h.gateway.finishCalls == 1)
    }
    await cases.run("storage failure never finishes a purchase", group: "workflow") {
        let h = Harness(), s = h.makeStore(); await s.prepare(); h.files.setFault("write")
        await s.purchaseConfirmed()
        try expect(!s.captured && h.gateway.purchaseCalls == 1 && h.gateway.finishCalls == 0)
        h.files.setFault(nil); let next = h.makeStore(); await next.recover()
        try expect(next.captured && h.gateway.purchaseCalls == 1 && h.gateway.finishCalls == 1)
    }
    await cases.run("failed readback never finishes", group: "workflow") {
        let h = Harness(), s = h.makeStore(); await s.prepare(); h.files.setFault("readback")
        await s.purchaseConfirmed(); try expect(!s.captured && h.gateway.finishCalls == 0)
    }
    await cases.run("finish failure recovers same evidence without overwrite", group: "workflow") {
        let h = Harness(), s = h.makeStore(); await s.prepare()
        h.gateway.finishHook = { _ in throw LocalTestFailure(reason: "SENSITIVE_FINISH_ERROR") }
        await s.purchaseConfirmed(); try expect(s.captured && h.files.writeCount == 1)
        h.gateway.finishHook = nil; let next = h.makeStore(); await next.recover()
        try expect(next.captured && h.gateway.purchaseCalls == 1 && h.gateway.finishCalls == 2 && h.files.writeCount == 1)
    }
    await cases.run("background A-active to background to active rejects late proof", group: "workflow") {
        let h = Harness(), s = h.makeStore(), pause = Pause(); defer { pause.release() }; await s.prepare()
        h.gateway.purchaseHook = { context in await pause.wait(); return .captured(syntheticReceipt(context)) }
        let first = Task { await s.purchaseConfirmed() }; try await waitFor { pause.reached }
        s.setVisibility(active: false, backgrounded: true); s.setVisibility(active: true, backgrounded: false)
        pause.release(); await first.value
        try expect(!s.captured && h.files.writeCount == 0 && h.gateway.finishCalls == 0)
        await s.recover(); try expect(s.captured && h.gateway.purchaseCalls == 1)
    }
    await cases.run("temporary system-sheet inactivity preserves operation identity", group: "workflow") {
        let h = Harness(), s = h.makeStore(), pause = Pause(); defer { pause.release() }; await s.prepare()
        h.gateway.purchaseHook = { context in await pause.wait(); return .captured(syntheticReceipt(context)) }
        let first = Task { await s.purchaseConfirmed() }; try await waitFor { pause.reached }
        s.setVisibility(active: false, backgrounded: false); s.setVisibility(active: true, backgrounded: false)
        pause.release(); await first.value; try expect(s.captured && h.gateway.finishCalls == 1)
    }
    await cases.run("buyer A to withdrawn to A rejects late preflight", group: "workflow") {
        let h = Harness(), s = h.makeStore(), pause = Pause(); defer { pause.release() }
        h.gateway.inspectHook = { await pause.wait() }
        let first = Task { await s.prepare() }; try await waitFor { pause.reached }
        s.buyerConfirmed = false; s.buyerConfirmed = true; pause.release(); await first.value
        try expect(!s.ready && s.displayPrice == nil && h.gateway.existingCalls == 0)
    }
    await cases.run("changed run rejects late response", group: "workflow") {
        let h = Harness(), s = h.makeStore(), pause = Pause(); defer { pause.release() }
        h.gateway.inspectHook = { await pause.wait() }
        let first = Task { await s.prepare() }; try await waitFor { pause.reached }
        h.run.context = CaptureContext(runID: UUID(), approvedUntil: h.run.context.approvedUntil)
        pause.release(); await first.value; try expect(!s.ready && s.displayPrice == nil)
    }
    await cases.run("cancelled preflight does not continue IO", group: "workflow") {
        let h = Harness(), s = h.makeStore(), pause = Pause(); defer { pause.release() }
        h.gateway.inspectHook = { await pause.wait() }
        let first = Task { await s.prepare() }; try await waitFor { pause.reached }
        first.cancel(); pause.release(); await first.value
        try expect(!s.ready && h.gateway.existingCalls == 0 && h.gateway.purchaseCalls == 0)
    }
    for stage in ["prepare", "journal", "environment", "existing", "foreignReceipt"] {
        await cases.run("\(stage) rejection is fail closed", group: "workflow") {
            let h = Harness(), s = h.makeStore()
            if stage == "prepare" { h.files.setFault("prepare") }
            if stage == "journal" { h.attempts.setUnavailable(true) }
            await s.prepare()
            if stage == "environment" { h.gateway.environmentHook = { throw CaptureFailure.environment } }
            if stage == "existing" { h.gateway.existingHook = { throw CaptureFailure.existingEntitlement } }
            if stage == "foreignReceipt" {
                h.gateway.purchaseHook = { context in var r = syntheticReceipt(context); r.environment = "Production"; return .captured(r) }
            }
            await s.purchaseConfirmed()
            try expect(!s.captured && h.gateway.finishCalls == 0 && h.gateway.purchaseCalls == (stage == "foreignReceipt" ? 1 : 0))
        }
    }
}
