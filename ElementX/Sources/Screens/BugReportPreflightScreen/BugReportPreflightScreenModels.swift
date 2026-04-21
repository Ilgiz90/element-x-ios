//
// Copyright 2026 Element Creations Ltd.
//
// SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-Element-Commercial.
// Please see LICENSE files in the repository root for full details.
//

import Foundation

enum BugReportPreflightScreenViewModelAction: Equatable {
    case copiedToClipboard
}

struct BugReportPreflightScreenViewState: BindableState {
    var diagnostics: Diagnostics?
    var isLoadingDiagnostics: Bool
    var bindings: BugReportPreflightScreenViewStateBindings

    var report: PreflightReport {
        PreflightReport(summary: bindings.summary,
                        stepsToReproduce: bindings.steps,
                        expected: bindings.expected,
                        actual: bindings.actual,
                        diagnostics: diagnostics)
    }

    var formattedReport: String {
        report.formatted(redactor: bindings.redactSensitiveData ? .enabled : .disabled)
    }
}

struct BugReportPreflightScreenViewStateBindings {
    var summary = ""
    var steps = ""
    var expected = ""
    var actual = ""
    var redactSensitiveData = true
    var shareItem: ShareableReport?
}

struct ShareableReport: Identifiable {
    let id = UUID()
    let text: String
}

enum BugReportPreflightScreenViewAction {
    case copyToClipboard
    case share
    case dismissShare
    case stopDiagnostics
}
