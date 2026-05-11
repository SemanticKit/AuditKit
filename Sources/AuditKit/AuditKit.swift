import Foundation

public struct AuditRecord: Sendable, Equatable, Codable {
    public let timestamp: Date
    public let actorID: String
    public let action: String
    public let resourceID: String
    public let outcome: String
    public let traceID: String
    public let metadata: [String: String]

    public init(
        timestamp: Date,
        actorID: String,
        action: String,
        resourceID: String,
        outcome: String,
        traceID: String,
        metadata: [String: String] = [:]
    ) {
        self.timestamp = timestamp
        self.actorID = actorID
        self.action = action
        self.resourceID = resourceID
        self.outcome = outcome
        self.traceID = traceID
        self.metadata = metadata
    }
}

public enum AuditEncodingError: Error {
    case invalidUTF8
}

public struct AuditRecordEncoder: Sendable {
    private let encoder: JSONEncoder

    public init() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.sortedKeys]
        self.encoder = encoder
    }

    public func encodeJSONLine(_ record: AuditRecord) throws -> String {
        let payload = try encoder.encode(record)
        guard var line = String(data: payload, encoding: .utf8) else {
            throw AuditEncodingError.invalidUTF8
        }
        line.append("\n")
        return line
    }
}

public struct AuditTraceSpan: Sendable, Equatable {
    public let traceID: String
    public let spanID: String
    public let parentSpanID: String?
    public let name: String
    public let startedAt: Date
    public let endedAt: Date?
    public let attributes: [String: String]

    public init(
        traceID: String,
        spanID: String,
        parentSpanID: String? = nil,
        name: String,
        startedAt: Date,
        endedAt: Date? = nil,
        attributes: [String: String] = [:]
    ) {
        self.traceID = traceID
        self.spanID = spanID
        self.parentSpanID = parentSpanID
        self.name = name
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.attributes = attributes
    }
}

public final class InMemoryAuditTracer: @unchecked Sendable {
    private let lock = NSLock()
    private var spansStorage: [AuditTraceSpan] = []

    public init() {}

    public func startSpan(
        traceID: String,
        spanID: String,
        parentSpanID: String? = nil,
        name: String,
        startedAt: Date,
        attributes: [String: String] = [:]
    ) {
        lock.lock()
        defer { lock.unlock() }
        spansStorage.append(
            AuditTraceSpan(
                traceID: traceID,
                spanID: spanID,
                parentSpanID: parentSpanID,
                name: name,
                startedAt: startedAt,
                endedAt: nil,
                attributes: attributes
            )
        )
    }

    public func endSpan(traceID: String, spanID: String, endedAt: Date) {
        lock.lock()
        defer { lock.unlock() }

        guard let idx = spansStorage.lastIndex(where: { $0.traceID == traceID && $0.spanID == spanID }) else {
            return
        }

        let old = spansStorage[idx]
        spansStorage[idx] = AuditTraceSpan(
            traceID: old.traceID,
            spanID: old.spanID,
            parentSpanID: old.parentSpanID,
            name: old.name,
            startedAt: old.startedAt,
            endedAt: endedAt,
            attributes: old.attributes
        )
    }

    public func spans() -> [AuditTraceSpan] {
        lock.lock()
        defer { lock.unlock() }
        return spansStorage
    }
}
