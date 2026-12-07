import Search
import Testing

@Test func `scalar search returns both boundaries`() throws {
    let result = try Search(42).first(
        from: 0,
        advance: { $0 < 3 ? $0 + 1 : nil },
        matching: { pattern, position in
            pattern == 42 && position == 2 ? 5 : nil
        }
    )
    #expect(result.start == 2)
    #expect(result.end == 5)
}
@Test func `empty search can match terminal position`() throws {
    let result = try Search(()).first(from: 0, advance: { _ in nil }, matching: { _, p in p })
    #expect(result.start == result.end)
}
@Test func `missing search fails`() {
    #expect(throws: Search<Int>.Error.notFound) {
        _ = try Search(42).first(from: 0, advance: { _ in nil }, matching: { _, _ in nil })
    }
}
@Test func `search, selection and match are sendable for sendable parameters`() {
    func sendable<T: Sendable>(_ value: T) -> T { value }
    let search = sendable(Search(42))
    #expect(sendable(search.selecting(.end)).boundary == .end)
    #expect(sendable(Search<Int>.Match(start: 1, end: 2)).end == 2)
}
