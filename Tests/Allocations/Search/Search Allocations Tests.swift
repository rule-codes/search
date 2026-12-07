#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Search
    import Testing

    extension Allocations {
        static let search = Search<Int>(3)
        static let selection = Search<Int>.Selection(search, boundary: .end)
        static let start = 0

        static func advance(_ position: Int) -> Int? { position < 8 ? position + 1 : nil }
        static func matching(_ pattern: Int, _ position: Int) -> Int? { position == pattern ? position + 1 : nil }

        @Test
        func `Search.Selection.init(_:boundary:) makes no allocation`() {
            Self.record("Search.Selection.init(_:boundary:)", expected: 0) {
                Benchmark.consume(Search<Int>.Selection(Self.search, boundary: .start))
            }
        }

        @Test
        func `Search.selecting(_:) makes no allocation`() {
            Self.record("Search.selecting(_:)", expected: 0) { Benchmark.consume(Self.search.selecting(.end)) }
        }

        @Test
        func `Search.Selection.delimiter makes no allocation`() {
            Self.record("Search.Selection.delimiter", expected: 0) { Benchmark.consume(Self.selection.delimiter) }
        }

        @Test
        func `Search.Selection.end(from:advance:matching:) makes no allocation`() {
            Self.record("Search.Selection.end(from:advance:matching:)", expected: 0) {
                do throws(Search<Int>.Error) {
                    Benchmark.consume(try Self.selection.end(from: Self.start, advance: Self.advance, matching: Self.matching))
                } catch {}
            }
        }

        @Test
        func `Search.first(from:advance:matching:) makes no allocation`() {
            Self.record("Search.first(from:advance:matching:)", expected: 0) {
                do throws(Search<Int>.Error) {
                    Benchmark.consume(try Self.search.first(from: Self.start, advance: Self.advance, matching: Self.matching))
                } catch {}
            }
        }
    }
#endif
