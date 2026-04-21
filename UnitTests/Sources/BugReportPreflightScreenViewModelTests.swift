//
// Copyright 2026 Element Creations Ltd.
//
// SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-Element-Commercial.
// Please see LICENSE files in the repository root for full details.
//

@testable import ElementX
import Foundation
import Testing

@MainActor
final class PasteboardSpy: PasteboardWriting {
    var stringContent: String?
}

@MainActor
struct BugReportPreflightScreenViewModelTests {
    @Test
    func diagnosticsArePopulatedAfterLoad() async throws {
        let viewModel = BugReportPreflightScreenViewModel(diagnosticsProvider: DiagnosticsProvidingMock(.init()),
                                                          pasteboard: PasteboardSpy())
        let context = viewModel.context

        try await deferFulfillment(context.observe(\.viewState.diagnostics)) { $0 != nil }.fulfill()

        #expect(context.viewState.diagnostics?.app.version == "26.4")
        #expect(context.viewState.isLoadingDiagnostics == false)
    }

    @Test
    func sessionInfoFromProviderEndsUpInFormattedReport() async throws {
        // Composes the real production stack except for the SDK shim, proving the seam works end-to-end.
        let sessionMock = SessionInfoProvidingMock(.init(session: .init(userID: "@bob:example.org",
                                                                        deviceID: "ZZZZ",
                                                                        homeserver: "https://example.org",
                                                                        ed25519Fingerprint: "ED",
                                                                        curve25519Fingerprint: "CU")))
        let provider = SystemDiagnosticsProvider(sessionInfoProvider: sessionMock) {
            Date(timeIntervalSince1970: 0)
        }
        let viewModel = BugReportPreflightScreenViewModel(diagnosticsProvider: provider,
                                                          pasteboard: PasteboardSpy())
        let context = viewModel.context

        try await deferFulfillment(context.observe(\.viewState.diagnostics)) { $0 != nil }.fulfill()

        context.redactSensitiveData = false
        let report = context.viewState.formattedReport
        #expect(report.contains("- User: @bob:example.org"))
        #expect(report.contains("- Device ID: ZZZZ"))
        #expect(report.contains("- Homeserver: https://example.org"))
        #expect(report.contains("- Ed25519: ED"))
        #expect(report.contains("- Curve25519: CU"))
        #expect(sessionMock.makeSessionInfoCallsCount == 1)
    }

    @Test
    func copyWritesRedactedReportAndEmitsAction() async throws {
        let pasteboard = PasteboardSpy()
        let viewModel = BugReportPreflightScreenViewModel(diagnosticsProvider: DiagnosticsProvidingMock(.init()),
                                                          pasteboard: pasteboard)
        let context = viewModel.context

        try await deferFulfillment(context.observe(\.viewState.diagnostics)) { $0 != nil }.fulfill()

        context.summary = "Contact me at me@example.com"

        let actionFired = deferFulfillment(viewModel.actions) { $0 == .copiedToClipboard }
        context.send(viewAction: .copyToClipboard)
        try await actionFired.fulfill()

        let copied = try #require(pasteboard.stringContent)
        #expect(copied.contains(Redactor.Placeholder.email))
        #expect(!copied.contains("me@example.com"))
        #expect(!copied.contains("@alice:example.org"))
    }

    @Test
    func disablingRedactionPreservesUserContent() async throws {
        let pasteboard = PasteboardSpy()
        let viewModel = BugReportPreflightScreenViewModel(diagnosticsProvider: DiagnosticsProvidingMock(.init()),
                                                          pasteboard: pasteboard)
        let context = viewModel.context

        try await deferFulfillment(context.observe(\.viewState.diagnostics)) { $0 != nil }.fulfill()

        context.summary = "Reach me at me@example.com"
        context.redactSensitiveData = false
        context.send(viewAction: .copyToClipboard)

        let copied = try #require(pasteboard.stringContent)
        #expect(copied.contains("me@example.com"))
        #expect(copied.contains("@alice:example.org"))
    }

    @Test
    func shareActionPopulatesShareItem() async throws {
        let viewModel = BugReportPreflightScreenViewModel(diagnosticsProvider: DiagnosticsProvidingMock(.init()),
                                                          pasteboard: PasteboardSpy())
        let context = viewModel.context

        try await deferFulfillment(context.observe(\.viewState.diagnostics)) { $0 != nil }.fulfill()

        context.send(viewAction: .share)
        #expect(context.shareItem != nil)

        context.send(viewAction: .dismissShare)
        #expect(context.shareItem == nil)
    }

    @Test
    func stopDiagnosticsCancelsBackgroundWork() async throws {
        let provider = DiagnosticsProvidingMock()
        provider.makeDiagnosticsClosure = {
            try await Task.sleep(for: .seconds(60))
            return .mock
        }
        let viewModel = BugReportPreflightScreenViewModel(diagnosticsProvider: provider,
                                                          pasteboard: PasteboardSpy())
        let context = viewModel.context
        #expect(context.viewState.isLoadingDiagnostics == true)

        let stopped = deferFulfillment(context.observe(\.viewState.isLoadingDiagnostics)) { $0 == false }
        context.send(viewAction: .stopDiagnostics)
        try await stopped.fulfill()
        #expect(context.viewState.diagnostics == nil)
    }
}
