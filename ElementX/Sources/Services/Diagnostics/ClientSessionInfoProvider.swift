//
// Copyright 2026 Element Creations Ltd.
//
// SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-Element-Commercial.
// Please see LICENSE files in the repository root for full details.
//

import Foundation

// Sole place in the diagnostics stack that talks to the Matrix Rust SDK.
// All future FFI / SDK API changes for session info land here — nowhere else.

final class ClientSessionInfoProvider: SessionInfoProviding, @unchecked Sendable {
    private let clientProxy: ClientProxyProtocol?

    init(clientProxy: ClientProxyProtocol?) {
        self.clientProxy = clientProxy
    }

    func makeSessionInfo() async -> Diagnostics.Session? {
        guard let clientProxy else { return nil }

        async let ed25519 = clientProxy.ed25519Base64()
        async let curve25519 = clientProxy.curve25519Base64()

        return await Diagnostics.Session(userID: clientProxy.userID,
                                         deviceID: clientProxy.deviceID,
                                         homeserver: clientProxy.homeserver,
                                         ed25519Fingerprint: ed25519,
                                         curve25519Fingerprint: curve25519)
    }
}
