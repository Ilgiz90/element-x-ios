//
// Copyright 2026 Element Creations Ltd.
//
// SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-Element-Commercial.
// Please see LICENSE files in the repository root for full details.
//

@testable import ElementX
import Foundation
import Testing

struct PreflightReportTests {
    private let diagnostics = Diagnostics.mock

    private func makeReport(summary: String = "Crash on send",
                            steps: String = "1. Open chat\n2. Tap send",
                            expected: String = "Message sent",
                            actual: String = "App crashes",
                            session: Diagnostics.Session? = Diagnostics.mock.session) -> PreflightReport {
        PreflightReport(summary: summary,
                        stepsToReproduce: steps,
                        expected: expected,
                        actual: actual,
                        diagnostics: Diagnostics(app: diagnostics.app,
                                                 device: diagnostics.device,
                                                 session: session))
    }

    @Test
    func formatIsDeterministicForIdenticalInput() {
        let first = makeReport().formatted(redactor: .disabled)
        let second = makeReport().formatted(redactor: .disabled)
        #expect(first == second)
    }

    @Test
    func formatHasStableSectionOrder() throws {
        let output = makeReport().formatted(redactor: .disabled)

        let summary = try #require(output.range(of: "## Summary"))
        let steps = try #require(output.range(of: "## Steps to Reproduce"))
        let expected = try #require(output.range(of: "## Expected"))
        let actual = try #require(output.range(of: "## Actual"))
        let diagnostics = try #require(output.range(of: "## Diagnostics"))
        let app = try #require(output.range(of: "### App"))
        let device = try #require(output.range(of: "### Device"))
        let session = try #require(output.range(of: "### Session"))

        #expect(summary.lowerBound < steps.lowerBound)
        #expect(steps.lowerBound < expected.lowerBound)
        #expect(expected.lowerBound < actual.lowerBound)
        #expect(actual.lowerBound < diagnostics.lowerBound)
        #expect(diagnostics.lowerBound < app.lowerBound)
        #expect(app.lowerBound < device.lowerBound)
        #expect(device.lowerBound < session.lowerBound)
    }

    @Test
    func emptyFieldsRenderPlaceholder() {
        let output = makeReport(summary: "  ", steps: "", expected: "Works", actual: "Broken")
            .formatted(redactor: .disabled)
        #expect(output.contains("## Summary\n_not provided_"))
        #expect(output.contains("## Steps to Reproduce\n_not provided_"))
    }

    @Test
    func diagnosticsBlockContainsAllSubsectionsInFixedOrder() {
        let output = makeReport().formatted(redactor: .disabled)
        let expected = """
        ## Diagnostics
        ### App
        - Version: 26.4 (100)
        - Locale: en_GB
        ### Device
        - OS: iOS 19.0
        - Model: iPhone
        - Timestamp: 2027-01-15T08:00:00Z
        ### Session
        - User: @alice:example.org
        - Device ID: ABCDEFGH
        - Homeserver: https://example.org
        - Ed25519: EDFINGERPRINT
        - Curve25519: CURVEFINGERPRINT
        """
        #expect(output.contains(expected))
    }

    @Test
    func sessionSectionAbsentWhenNoSession() {
        let output = makeReport(session: nil).formatted(redactor: .disabled)
        #expect(!output.contains("### Session"))
        #expect(output.contains("### App"))
        #expect(output.contains("### Device"))
    }

    @Test
    func enabledRedactorScrubsSessionAndUserContent() {
        let report = makeReport(summary: "Reach me at me@example.com",
                                steps: "Visit https://example.com/x",
                                expected: "OK",
                                actual: "Failure")
        let output = report.formatted(redactor: .enabled)

        #expect(!output.contains("me@example.com"))
        #expect(!output.contains("https://example.com/x"))
        #expect(!output.contains("@alice:example.org"))
        #expect(output.contains(Redactor.Placeholder.email))
        #expect(output.contains(Redactor.Placeholder.url))
        #expect(output.contains(Redactor.Placeholder.matrixID))
    }

    @Test
    func diagnosticsLoadingPlaceholderWhenAbsent() {
        let report = PreflightReport(summary: "x", stepsToReproduce: "y", expected: "z", actual: "w",
                                     diagnostics: nil)
        let output = report.formatted(redactor: .disabled)
        #expect(output.contains("## Diagnostics\n_collecting…_"))
    }
}
