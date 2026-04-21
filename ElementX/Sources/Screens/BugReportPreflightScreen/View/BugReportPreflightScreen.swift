//
// Copyright 2026 Element Creations Ltd.
//
// SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-Element-Commercial.
// Please see LICENSE files in the repository root for full details.
//

import Compound
import SwiftUI

struct BugReportPreflightScreen: View {
    @Bindable var context: BugReportPreflightScreenViewModel.Context

    var body: some View {
        Form {
            templateSection(title: BugReportPreflightStrings.summaryTitle,
                            placeholder: BugReportPreflightStrings.summaryPlaceholder,
                            text: $context.summary,
                            identifier: A11yIdentifiers.bugReportPreflightScreen.summary,
                            footer: BugReportPreflightStrings.intro)
            templateSection(title: BugReportPreflightStrings.stepsTitle,
                            placeholder: BugReportPreflightStrings.stepsPlaceholder,
                            text: $context.steps,
                            identifier: A11yIdentifiers.bugReportPreflightScreen.steps)
            templateSection(title: BugReportPreflightStrings.expectedTitle,
                            placeholder: BugReportPreflightStrings.expectedPlaceholder,
                            text: $context.expected,
                            identifier: A11yIdentifiers.bugReportPreflightScreen.expected)
            templateSection(title: BugReportPreflightStrings.actualTitle,
                            placeholder: BugReportPreflightStrings.actualPlaceholder,
                            text: $context.actual,
                            identifier: A11yIdentifiers.bugReportPreflightScreen.actual)
            diagnosticsSection
            previewSection
        }
        .compoundList()
        .navigationTitle(BugReportPreflightStrings.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbar }
        .onDisappear {
            context.send(viewAction: .stopDiagnostics)
        }
        .sheet(item: $context.shareItem) { item in
            AppActivityView(activityItems: [item.text],
                            onCancel: { context.send(viewAction: .dismissShare) },
                            onComplete: { _ in context.send(viewAction: .dismissShare) })
        }
    }

    private func templateSection(title: String,
                                 placeholder: String,
                                 text: Binding<String>,
                                 identifier: String,
                                 footer: String? = nil) -> some View {
        Section {
            ListRow(label: .plain(title: placeholder),
                    kind: .textField(text: text, axis: .vertical))
                .lineLimit(3, reservesSpace: true)
                .accessibilityIdentifier(identifier)
        } header: {
            Text(title)
        } footer: {
            if let footer {
                Text(footer).compoundListSectionFooter()
            }
        }
    }

    private var diagnosticsSection: some View {
        Section {
            ListRow(label: .plain(title: BugReportPreflightStrings.redactToggle),
                    kind: .toggle($context.redactSensitiveData))
                .accessibilityIdentifier(A11yIdentifiers.bugReportPreflightScreen.redactToggle)
        } header: {
            Text(BugReportPreflightStrings.diagnosticsTitle)
        } footer: {
            Text(BugReportPreflightStrings.redactFooter)
                .compoundListSectionFooter()
        }
    }

    private var previewSection: some View {
        Section {
            ListRow(kind: .custom {
                Group {
                    if context.viewState.isLoadingDiagnostics {
                        ProgressView()
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 12)
                    } else {
                        Text(context.viewState.formattedReport)
                            .font(.compound.bodySM.monospaced())
                            .foregroundStyle(.compound.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 12)
                            .padding(.horizontal, ListRowPadding.horizontal)
                            .accessibilityIdentifier(A11yIdentifiers.bugReportPreflightScreen.diagnostics)
                            .textSelection(.enabled)
                    }
                }
            })
        } header: {
            Text(BugReportPreflightStrings.previewTitle)
        }
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItemGroup(placement: .primaryAction) {
            Button {
                context.send(viewAction: .share)
            } label: {
                CompoundIcon(\.shareIos)
            }
            .accessibilityLabel(L10n.actionShare)
            .accessibilityIdentifier(A11yIdentifiers.bugReportPreflightScreen.share)
            .disabled(context.viewState.isLoadingDiagnostics)

            Button {
                context.send(viewAction: .copyToClipboard)
            } label: {
                CompoundIcon(\.copy)
            }
            .accessibilityLabel(L10n.actionCopy)
            .accessibilityIdentifier(A11yIdentifiers.bugReportPreflightScreen.copy)
            .disabled(context.viewState.isLoadingDiagnostics)
        }
    }
}

// MARK: - Previews

struct BugReportPreflightScreen_Previews: PreviewProvider, TestablePreview {
    static let viewModel = BugReportPreflightScreenViewModel(diagnosticsProvider: DiagnosticsProvidingMock(.init()))

    static var previews: some View {
        ElementNavigationStack {
            BugReportPreflightScreen(context: viewModel.context)
        }
        .snapshotPreferences(expect: viewModel.context.observe(\.viewState.diagnostics).map { $0 != nil })
        .previewDisplayName("Loaded")
    }
}
