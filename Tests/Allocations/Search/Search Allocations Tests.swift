#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import Search
    import Testing

    extension Allocations {
        static let search = Search<Int>(3)
        static let selection = Search<Int>.Selection(search, boundary: .end)
        static let start = 0
        static let pattern = Search<[Int]>([1, 2, 3])
        static let approximation = pattern.allowing(errors: 1)
        static let text = [1, 2, 4, 3]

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

        @Test
        func `Search.Approximation.init(_:errors:) allocates its tables`() {
            Self.record("Search.Approximation.init(_:errors:)", expected: 6) { Benchmark.consume(Search<[Int]>.Approximation(Self.pattern, errors: 1)) }
        }

        @Test
        func `Search.allowing(errors:) allocates its tables`() {
            Self.record("Search.allowing(errors:)", expected: 6) { Benchmark.consume(Self.pattern.allowing(errors: 1)) }
        }

        @Test
        func `Search.Approximation.occurrences(in:) allocates its column and result`() {
            Self.record("Search.Approximation.occurrences(in:)", expected: 4) {
                Benchmark.consume(Self.approximation.occurrences(in: Self.text))
            }
        }

        @Test
        func `Search.Approximation.best(in:) allocates its column`() {
            Self.record("Search.Approximation.best(in:)", expected: 1) {
                do throws(Search<[Int]>.Error) {
                    Benchmark.consume(try Self.approximation.best(in: Self.text))
                } catch {}
            }
        }

        @Test
        func `Search.Occurrence.init(end:errors:) makes no allocation`() {
            Self.record("Search.Occurrence.init(end:errors:)", expected: 0) {
                Benchmark.consume(Search<[Int]>.Occurrence(end: 1, errors: 1))
            }
        }
    }
#endif
