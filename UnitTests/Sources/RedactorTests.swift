//
// Copyright 2026 Element Creations Ltd.
//
// SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-Element-Commercial.
// Please see LICENSE files in the repository root for full details.
//

@testable import ElementX
import Testing

struct RedactorTests {
    @Test
    func redactsEmailAddresses() {
        let input = "Please contact alice.bob+test@example.co.uk for help."
        #expect(Redactor.enabled.redact(input) == "Please contact \(Redactor.Placeholder.email) for help.")
    }

    @Test
    func redactsURLs() {
        let input = "See logs at https://logs.example.com/path?id=42 for details."
        #expect(Redactor.enabled.redact(input) == "See logs at \(Redactor.Placeholder.url) for details.")
    }

    @Test
    func redactsMatrixIDs() {
        let input = "Reported by @alice:matrix.org on the bridge."
        #expect(Redactor.enabled.redact(input) == "Reported by \(Redactor.Placeholder.matrixID) on the bridge.")
    }

    @Test
    func redactsCombinedSensitiveData() {
        let input = "User @bob:matrix.org (bob@corp.com) opened https://example.com/issue/1 today"
        let expected = "User \(Redactor.Placeholder.matrixID) (\(Redactor.Placeholder.email)) opened \(Redactor.Placeholder.url) today"
        #expect(Redactor.enabled.redact(input) == expected)
    }

    @Test
    func preservesUnrelatedText() {
        let input = "App crashed when tapping the send button. No data captured."
        #expect(Redactor.enabled.redact(input) == input)
    }

    @Test
    func disabledRedactorIsPassthrough() {
        let input = "Reach me at user@example.com or @user:matrix.org."
        #expect(Redactor.disabled.redact(input) == input)
    }
}
