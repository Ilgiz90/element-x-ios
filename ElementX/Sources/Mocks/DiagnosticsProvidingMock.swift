//
// Copyright 2026 Element Creations Ltd.
//
// SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-Element-Commercial.
// Please see LICENSE files in the repository root for full details.
//

import Foundation

extension Diagnostics {
    static let mock = Diagnostics(app: .init(version: "26.4",
                                             buildNumber: "100",
                                             locale: "en_GB"),
                                  device: .init(osVersion: "iOS 19.0",
                                                model: "iPhone",
                                                timestamp: Date(timeIntervalSince1970: 1_800_000_000)),
                                  session: .init(userID: "@alice:example.org",
                                                 deviceID: "ABCDEFGH",
                                                 homeserver: "https://example.org",
                                                 ed25519Fingerprint: "EDFINGERPRINT",
                                                 curve25519Fingerprint: "CURVEFINGERPRINT"))
}

extension DiagnosticsProvidingMock {
    struct Configuration {
        var diagnostics: Diagnostics = .mock
        var error: Error?
        var delay: Duration = .zero
    }

    convenience init(_ configuration: Configuration) {
        self.init()

        makeDiagnosticsClosure = {
            if configuration.delay > .zero {
                try await Task.sleep(for: configuration.delay)
            }
            if let error = configuration.error {
                throw error
            }
            return configuration.diagnostics
        }
    }
}

extension SessionInfoProvidingMock {
    struct Configuration {
        var session: Diagnostics.Session? = Diagnostics.mock.session
    }

    convenience init(_ configuration: Configuration = .init()) {
        self.init()
        let session = configuration.session
        makeSessionInfoClosure = { session }
    }
}
