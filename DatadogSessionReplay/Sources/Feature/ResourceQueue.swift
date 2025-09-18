/*
 * Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
 * This product includes software developed at Datadog (https://www.datadoghq.com/).
 * Copyright 2019-Present Datadog, Inc.
 */

#if os(iOS)
import Foundation
import DatadogInternal

/// Protocol for manually adding resources to SessionReplay processing pipeline
public protocol SessionReplayResourceQueue {
    func addResource(identifier: String, data: Data, mimeType: String)
    func isResourceKnown(identifier: String) -> Bool
}

/// Implementation of resource queue that integrates with the resource processing pipeline
internal class ResourceQueueImpl: SessionReplayResourceQueue {
    private let resourceProcessor: ResourceProcessing
    private let featureScope: FeatureScope

    init(resourceProcessor: ResourceProcessing, featureScope: FeatureScope) {
        self.resourceProcessor = resourceProcessor
        self.featureScope = featureScope
    }

    func addResource(identifier: String, data: Data, mimeType: String) {
        // Only process if not already known
        if !resourceProcessor.isResourceKnown(identifier: identifier) {
            let resource = ManualResource(identifier: identifier, data: data, mimeType: mimeType)

            // Get the RUM application ID from current context (just like normal flow)
            featureScope.context { context in
                if let rumContext = context.additionalContext(ofType: RUMCoreContext.self) {
                    let resourceContext = EnrichedResource.Context(rumContext.applicationID)
                    print("Application ID: \(rumContext.applicationID)")
                    self.resourceProcessor.process(resources: [resource], context: resourceContext)
                }
            }
        }
    }

    func isResourceKnown(identifier: String) -> Bool {
        return resourceProcessor.isResourceKnown(identifier: identifier)
    }
}

/// A manually created resource that can be processed by the resource pipeline
internal struct ManualResource: Resource {
    let identifier: String
    let data: Data
    let mimeType: String

    func calculateIdentifier() -> String {
        return identifier
    }

    func calculateData() -> Data {
        return data
    }
}

/// Protocol for internal callback to expose resource queue functionality
public protocol SessionReplayInternalCallback: AnyObject {
    func setResourceQueue(_ resourceQueue: SessionReplayResourceQueue)
}
#endif
