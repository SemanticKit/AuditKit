import Foundation
import Testing
@testable import AuditKit

@Test func recordEncoderProducesSortedJsonLine() throws {
    let encoder = AuditRecordEncoder()
    let record = AuditRecord(
        timestamp: Date(timeIntervalSince1970: 1_707_000_000),
        actorID: "alice",
        action: "write",
        resourceID: "https://pod.example/alice/private",
        outcome: "allow",
        traceID: "trace-1",
        metadata: ["module": "solid", "policy": "write-pod"]
    )

    let line = try encoder.encodeJSONLine(record)
    #expect(line.hasSuffix("\n"))
    #expect(line.contains("\"actorID\":\"alice\""))
    #expect(line.contains("\"traceID\":\"trace-1\""))
}

@Test func tracerStoresAndCompletesSpans() {
    let tracer = InMemoryAuditTracer()
    let started = Date(timeIntervalSince1970: 1_707_000_000)
    let ended = Date(timeIntervalSince1970: 1_707_000_123)

    tracer.startSpan(
        traceID: "trace-1",
        spanID: "span-1",
        name: "policy.evaluate",
        startedAt: started,
        attributes: ["resource": "pod:/alice/private"]
    )
    tracer.endSpan(traceID: "trace-1", spanID: "span-1", endedAt: ended)

    let spans = tracer.spans()
    #expect(spans.count == 1)
    #expect(spans[0].traceID == "trace-1")
    #expect(spans[0].name == "policy.evaluate")
    #expect(spans[0].endedAt == ended)
}

@Test func tracerIgnoresUnknownSpanEnd() {
    let tracer = InMemoryAuditTracer()
    tracer.endSpan(traceID: "missing", spanID: "missing", endedAt: Date())

    #expect(tracer.spans().isEmpty)
}
