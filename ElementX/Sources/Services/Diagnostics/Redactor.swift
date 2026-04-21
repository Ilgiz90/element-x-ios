//
// Copyright 2026 Element Creations Ltd.
//
// SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-Element-Commercial.
// Please see LICENSE files in the repository root for full details.
//

import Foundation

struct Redactor: Sendable {
    enum Placeholder {
        static let url = "[REDACTED:url]"
        static let matrixID = "[REDACTED:matrix_id]"
        static let email = "[REDACTED:email]"
    }

    let isEnabled: Bool

    static let enabled = Redactor(isEnabled: true)
    static let disabled = Redactor(isEnabled: false)

    func redact(_ text: String) -> String {
        guard isEnabled, !text.isEmpty else { return text }

        // Order matters: URLs may contain "@", emails require a local part before "@",
        // anything else starting with "@" is treated as a Matrix ID.
        var result = text
        result.replace(Self.urlRegex, with: Placeholder.url)
        result.replace(Self.emailRegex, with: Placeholder.email)
        result.replace(Self.matrixIDRegex, with: Placeholder.matrixID)
        return result
    }

    private static let urlRegex = /https?:\/\/[^\s]+/
    private static let emailRegex = /[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}/
    private static let matrixIDRegex = /@[A-Za-z0-9._=\/+\-]+:[A-Za-z0-9.\-]+(?::[0-9]+)?/
}
