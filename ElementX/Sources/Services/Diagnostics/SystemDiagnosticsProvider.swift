//
// Copyright 2026 Element Creations Ltd.
//
// SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-Element-Commercial.
// Please see LICENSE files in the repository root for full details.
//

import Foundation
import UIKit

final class SystemDiagnosticsProvider: DiagnosticsProviding {
    private let infoPlist: InfoPlistReader
    private let processInfo: ProcessInfo
    private let locale: Locale
    private let sessionInfoProvider: SessionInfoProviding
    private let now: @Sendable () -> Date

    init(infoPlist: InfoPlistReader = .main,
         processInfo: ProcessInfo = .processInfo,
         locale: Locale = .current,
         sessionInfoProvider: SessionInfoProviding = NullSessionInfoProvider(),
         now: @escaping @Sendable () -> Date = { Date() }) {
        self.infoPlist = infoPlist
        self.processInfo = processInfo
        self.locale = locale
        self.sessionInfoProvider = sessionInfoProvider
        self.now = now
    }

    func makeDiagnostics() async throws -> Diagnostics {
        try Task.checkCancellation()

        async let session = sessionInfoProvider.makeSessionInfo()
        let device = await currentDevice()

        try Task.checkCancellation()

        return await Diagnostics(app: .init(version: infoPlist.bundleShortVersionString,
                                            buildNumber: infoPlist.bundleVersion,
                                            locale: locale.identifier),
                                 device: device,
                                 session: session)
    }

    private func currentDevice() async -> Diagnostics.Device {
        let osVersion = "iOS \(processInfo.operatingSystemVersionString)"
        let model = await MainActor.run { UIDevice.current.model }
        return Diagnostics.Device(osVersion: osVersion, model: model, timestamp: now())
    }
}

// Default for callers that don't have a logged-in session (e.g. previews, screens before login).
struct NullSessionInfoProvider: SessionInfoProviding {
    func makeSessionInfo() async -> Diagnostics.Session? { nil }
}
