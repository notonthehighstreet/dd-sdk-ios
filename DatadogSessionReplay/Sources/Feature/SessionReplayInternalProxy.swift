/*
 * Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
 * This product includes software developed at Datadog (https://www.datadoghq.com/).
 * Copyright 2019-Present Datadog, Inc.
 */

#if os(iOS)
import Foundation
import DatadogInternal

/// Internal proxy class to expose advanced SessionReplay functionality to React Native and other integrations.
/// This class follows the same pattern as Android's _SessionReplayInternalProxy.
///
/// Usage:
/// ```swift
/// var configuration = SessionReplay.Configuration(...)
/// _SessionReplayInternalProxy(&configuration).setInternalCallback(myCallback)
/// ```
@_spi(Internal)
public class SessionReplayInternalProxy {
    private let configuration: UnsafeMutablePointer<SessionReplay.Configuration>

    /// Creates an internal proxy for the given configuration.
    /// - Parameter configuration: An inout reference to the SessionReplay configuration
    public init(_ configuration: inout SessionReplay.Configuration) {
        self.configuration = withUnsafeMutablePointer(to: &configuration) { $0 }
    }

    /// Sets an internal callback for session replay.
    ///
    /// - Parameter internalCallback: callback instance to override specific parts of the codebase.
    /// - Returns: Self instance for method chaining.
    @discardableResult
    public func setInternalCallback(
        _ internalCallback: SessionReplayInternalCallback
    ) -> SessionReplayInternalProxy {
        configuration.pointee._internalCallback = internalCallback
        return self
    }
}
#endif
