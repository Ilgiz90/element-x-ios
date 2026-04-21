//
// Copyright 2026 Element Creations Ltd.
//
// SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-Element-Commercial.
// Please see LICENSE files in the repository root for full details.
//

import Combine
import SwiftUI
import UIKit

typealias BugReportPreflightScreenViewModelType = StateStoreViewModelV2<BugReportPreflightScreenViewState, BugReportPreflightScreenViewAction>

@MainActor
protocol PasteboardWriting: AnyObject {
    var stringContent: String? { get set }
}

extension UIPasteboard: PasteboardWriting {
    var stringContent: String? {
        get { string }
        set { string = newValue }
    }
}

class BugReportPreflightScreenViewModel: BugReportPreflightScreenViewModelType, BugReportPreflightScreenViewModelProtocol {
    private let diagnosticsProvider: DiagnosticsProviding
    private let pasteboard: PasteboardWriting

    private let actionsSubject = PassthroughSubject<BugReportPreflightScreenViewModelAction, Never>()
    var actions: AnyPublisher<BugReportPreflightScreenViewModelAction, Never> {
        actionsSubject.eraseToAnyPublisher()
    }

    @CancellableTask private var diagnosticsTask: Task<Void, Never>?

    init(diagnosticsProvider: DiagnosticsProviding,
         pasteboard: PasteboardWriting = UIPasteboard.general) {
        self.diagnosticsProvider = diagnosticsProvider
        self.pasteboard = pasteboard

        super.init(initialViewState: .init(isLoadingDiagnostics: true,
                                           bindings: BugReportPreflightScreenViewStateBindings()))

        loadDiagnostics()
    }

    override func process(viewAction: BugReportPreflightScreenViewAction) {
        switch viewAction {
        case .copyToClipboard:
            pasteboard.stringContent = state.formattedReport
            actionsSubject.send(.copiedToClipboard)
        case .share:
            state.bindings.shareItem = ShareableReport(text: state.formattedReport)
        case .dismissShare:
            state.bindings.shareItem = nil
        case .stopDiagnostics:
            diagnosticsTask = nil
            state.isLoadingDiagnostics = false
        }
    }

    private func loadDiagnostics() {
        diagnosticsTask = Task { [weak self] in
            guard let self else { return }
            defer { state.isLoadingDiagnostics = false }

            do {
                let diagnostics = try await diagnosticsProvider.makeDiagnostics()
                try Task.checkCancellation()
                state.diagnostics = diagnostics
            } catch is CancellationError {
                MXLog.verbose("Diagnostics task cancelled")
            } catch {
                MXLog.error("Failed to load diagnostics: \(error)")
            }
        }
    }
}
