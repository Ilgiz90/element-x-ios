//
// Copyright 2026 Element Creations Ltd.
//
// SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-Element-Commercial.
// Please see LICENSE files in the repository root for full details.
//

import Combine
import SwiftUI

struct BugReportPreflightScreenCoordinatorParameters {
    let diagnosticsProvider: DiagnosticsProviding
    let userIndicatorController: UserIndicatorControllerProtocol?
}

enum BugReportPreflightScreenCoordinatorAction {
    case dismiss
}

final class BugReportPreflightScreenCoordinator: CoordinatorProtocol {
    private let parameters: BugReportPreflightScreenCoordinatorParameters
    private let viewModel: BugReportPreflightScreenViewModelProtocol
    private var cancellables = Set<AnyCancellable>()

    private let actionsSubject = PassthroughSubject<BugReportPreflightScreenCoordinatorAction, Never>()
    var actions: AnyPublisher<BugReportPreflightScreenCoordinatorAction, Never> {
        actionsSubject.eraseToAnyPublisher()
    }

    init(parameters: BugReportPreflightScreenCoordinatorParameters) {
        self.parameters = parameters
        viewModel = BugReportPreflightScreenViewModel(diagnosticsProvider: parameters.diagnosticsProvider)
    }

    func start() {
        viewModel.actions
            .sink { [weak self] action in
                guard let self else { return }
                switch action {
                case .copiedToClipboard:
                    parameters.userIndicatorController?.submitIndicator(UserIndicator(title: L10n.commonCopiedToClipboard))
                }
            }
            .store(in: &cancellables)
    }

    func toPresentable() -> AnyView {
        AnyView(BugReportPreflightScreen(context: viewModel.context))
    }
}
