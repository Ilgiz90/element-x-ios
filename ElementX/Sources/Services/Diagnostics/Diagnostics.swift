//
// Copyright 2026 Element Creations Ltd.
//
// SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-Element-Commercial.
// Please see LICENSE files in the repository root for full details.
//

import Foundation

struct Diagnostics: Equatable, Sendable {
    let app: App
    let device: Device
    let session: Session?

    struct App: Equatable, Sendable {
        let version: String
        let buildNumber: String
        let locale: String
    }

    struct Device: Equatable, Sendable {
        let osVersion: String
        let model: String
        let timestamp: Date
    }

    struct Session: Equatable, Sendable {
        let userID: String
        let deviceID: String?
        let homeserver: String?
        let ed25519Fingerprint: String?
        let curve25519Fingerprint: String?
    }
}
