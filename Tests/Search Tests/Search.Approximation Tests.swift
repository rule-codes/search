import Cardinal
import Search
import Testing

@Suite
struct `Search.Approximation Tests` {

    @Test
    func `short patterns agree for every number of errors`() {
        var generator = Generator(state: 1)
        for _ in 0..<500 {
            let length = Int.random(in: 0...12, using: &generator)
            let (pattern, text) = Self.sample(length: length, using: &generator)
            Self.expect(pattern, in: text)
        }
    }

    @Test(arguments: [63, 64, 65, 127, 128, 129, 200])
    func `patterns at and above the width of a word agree`(length: Int) {
        var generator = Generator(state: UInt64(length))
        for _ in 0..<4 {
            let (pattern, text) = Self.sample(length: length, using: &generator)
            Self.expect(pattern, in: text)
        }
    }

    @Test
    func `a pattern longer than the text agrees`() {
        Self.expect([1, 2, 3, 4, 5], in: [2, 3])
        Self.expect(Array(repeating: 1, count: 70), in: [1, 1, 1])
        Self.expect([1, 2, 3], in: [])
    }

    @Test
    func `an empty pattern occurs at every place with no error`() {
        Self.expect([], in: [1, 2, 3])
        Self.expect([], in: [])
        #expect(Search([Int]()).allowing(errors: 0).occurrences(in: [1, 2]).map(\.end) == [0, 1, 2] as [Cardinal])
    }

    @Test
    func `no error finds what exact search finds`() {
        var generator = Generator(state: 2)
        for _ in 0..<500 {
            let length = Int.random(in: 1...6, using: &generator)
            let (pattern, text) = Self.sample(length: length, using: &generator)
            var exact: [Cardinal] = []
            for position in text.indices {
                do throws(Search<[Int]>.Error) {
                    let match = try Search(pattern).first(
                        from: position,
                        advance: { _ in nil },
                        matching: { pattern, position in
                            text[position...].starts(with: pattern) ? position + pattern.count : nil
                        }
                    )
                    exact.append(Cardinal(UInt(match.end)))
                } catch {}
            }
            #expect(Search(pattern).allowing(errors: 0).occurrences(in: text).map(\.end) == exact)
        }
    }

    @Test
    func `the reversed search finds where the best occurrence starts`() throws {
        let text = "a needle in a haystack"
        let end = try Search("haystak").allowing(errors: 1).best(in: text)
        let start = try Search("katsyah").allowing(errors: 1).best(in: text.reversed())
        let skipped = text.count - (try Int(start.end))
        #expect(String(text.prefix(try Int(end.end)).dropFirst(skipped)) == "haysta")
    }

    @Test
    func `a search made directly keeps the pattern and the number of errors`() throws {
        let search = Search<String>.Approximation(Search("abc"), errors: 1)
        #expect(search.search == Search("abc"))
        #expect(search.errors == 1)
        #expect(try search.best(in: "xxabxx") == Search<String>.Occurrence(end: 4, errors: 1))
    }

    @Test
    func `equal searches are equal and sendable`() {
        func sendable<T: Sendable>(_ value: T) -> T { value }
        #expect(sendable(Search("ab").allowing(errors: 1)) == Search("ab").allowing(errors: 1))
        #expect(Search("ab").allowing(errors: 1) != Search("ab").allowing(errors: 2))
        #expect(Set([Search("ab").allowing(errors: 1), Search("ab").allowing(errors: 1)]).count == 1)
    }
}

extension `Search.Approximation Tests` {

    struct Generator: RandomNumberGenerator {
        var state: UInt64

        mutating func next() -> UInt64 {
            state &+= 0x9E37_79B9_7F4A_7C15
            var mixed = state
            mixed = (mixed ^ (mixed >> 30)) &* 0xBF58_476D_1CE4_E5B9
            mixed = (mixed ^ (mixed >> 27)) &* 0x94D0_49BB_1331_11EB
            return mixed ^ (mixed >> 31)
        }
    }

    static func distances(_ pattern: [Int], _ text: [Int]) -> [Search<[Int]>.Occurrence] {
        var column = Array(0...pattern.count)
        var result = [Search<[Int]>.Occurrence(end: 0, errors: Cardinal(UInt(pattern.count)))]
        for (offset, element) in text.enumerated() {
            var next = [0]
            for row in column.indices.dropFirst() {
                let substitution = column[row - 1] + (pattern[row - 1] == element ? 0 : 1)
                next.append(Swift.min(substitution, column[row] + 1, next[row - 1] + 1))
            }
            column = next
            result.append(Search<[Int]>.Occurrence(end: Cardinal(UInt(offset + 1)), errors: Cardinal(UInt(column[pattern.count]))))
        }
        return result
    }

    static func sample(length: Int, using generator: inout Generator) -> (pattern: [Int], text: [Int]) {
        let alphabet = 0..<Int.random(in: 2...5, using: &generator)
        func random(_ count: Int) -> [Int] { (0..<count).map { _ in Int.random(in: alphabet, using: &generator) } }
        let pattern = random(length)
        var copy = pattern
        for _ in 0..<Int.random(in: 0...4, using: &generator) {
            let offset = Int.random(in: 0...copy.count, using: &generator)
            switch Int.random(in: 0..<3, using: &generator) {
            case 0: copy.insert(contentsOf: random(1), at: offset)
            case 1: if offset < copy.count { copy.remove(at: offset) }
            default: if offset < copy.count { copy[offset] = random(1)[0] }
            }
        }
        let before = random(Int.random(in: 0...20, using: &generator))
        let after = random(Int.random(in: 0...20, using: &generator))
        return (pattern, before + copy + after)
    }

    static func expect(_ pattern: [Int], in text: [Int]) {
        let distances = distances(pattern, text)
        for errors in 0...pattern.count {
            let errors = Cardinal(UInt(errors))
            let search = Search(pattern).allowing(errors: errors)
            let expected = distances.filter { $0.errors <= errors }
            #expect(search.occurrences(in: text) == expected, "\(pattern) in \(text) with \(errors)")
            let best = expected.min { ($0.errors, $0.end) < ($1.errors, $1.end) }
            let found: Search<[Int]>.Occurrence?
            do throws(Search<[Int]>.Error) { found = try search.best(in: text) } catch { found = nil }
            #expect(found == best, "\(pattern) in \(text) with \(errors)")
        }
    }
}
