//
// Copyright 2026 Element Creations Ltd.
//
// SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-Element-Commercial.
// Please see LICENSE files in the repository root for full details.
//

import Foundation

struct PreflightReport: Equatable, Sendable {
    let summary: String
    let stepsToReproduce: String
    let expected: String
    let actual: String
    let diagnostics: Diagnostics?

    func formatted(redactor: Redactor = .enabled,
                   timestampFormatter: ISO8601DateFormatter = .preflightDefault) -> String {
        let blocks: [String] = [
            section(title: "Summary", body: summary),
            section(title: "Steps to Reproduce", body: stepsToReproduce),
            section(title: "Expected", body: expected),
            section(title: "Actual", body: actual),
            diagnosticsSection(formatter: timestampFormatter)
        ]
        return redactor.redact(blocks.joined(separator: "\n\n"))
    }

    private func section(title: String, body: String) -> String {
        let trimmed = body.trimmingCharacters(in: .whitespacesAndNewlines)
        return "## \(title)\n\(trimmed.isEmpty ? "_not provided_" : trimmed)"
    }

    private func diagnosticsSection(formatter: ISO8601DateFormatter) -> String {
        var lines = ["## Diagnostics"]

        guard let diagnostics else {
            lines.append("_collecting…_")
            return lines.joined(separator: "\n")
        }

        lines.append("### App")
        lines.append("- Version: \(diagnostics.app.version) (\(diagnostics.app.buildNumber))")
        lines.append("- Locale: \(diagnostics.app.locale)")

        lines.append("### Device")
        lines.append("- OS: \(diagnostics.device.osVersion)")
        lines.append("- Model: \(diagnostics.device.model)")
        lines.append("- Timestamp: \(formatter.string(from: diagnostics.device.timestamp))")

        if let session = diagnostics.session {
            lines.append("### Session")
            lines.append("- User: \(session.userID)")
            if let deviceID = session.deviceID {
                lines.append("- Device ID: \(deviceID)")
            }
            if let homeserver = session.homeserver {
                lines.append("- Homeserver: \(homeserver)")
            }
            if let ed = session.ed25519Fingerprint {
                lines.append("- Ed25519: \(ed)")
            }
            if let curve = session.curve25519Fingerprint {
                lines.append("- Curve25519: \(curve)")
            }
        }

        return lines.joined(separator: "\n")
    }
}

extension ISO8601DateFormatter {
    static let preflightDefault: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter
    }()
}
