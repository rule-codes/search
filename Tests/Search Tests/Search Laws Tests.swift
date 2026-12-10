import Search_Test_Support
import Testing

enum `Search Laws Tests` {}

extension `Search Laws Tests` {
    @Suite
    struct `Search laws` {
        private static let text = Array("abcabc")

        private static func advance(_ position: Int) -> Int? { position + 1 < text.count ? position + 1 : nil }

        private static func forward(_ pattern: Character, _ position: Int) -> Int? {
            text[position] == pattern ? position + 1 : nil
        }

        private static func backward(_ pattern: Character, _ position: Int) -> Int? {
            text[position] == pattern ? position - 1 : nil
        }

        private static func empty(_ pattern: Character, _ position: Int) -> Int? {
            text[position] == pattern ? position : nil
        }

        private static let cases: [(Character, Int)] = [("a", 0), ("a", 1), ("c", 3), ("b", 5), ("z", 0), ("c", 5)]

        private static var matchings: [(Character, Int) -> Int?] { [forward, backward, empty] }

        @Test(arguments: cases)
        func `every law holds for every matching`(pattern: Character, start: Int) {
            let search = Search(pattern)
            for matching in Self.matchings {
                #expect(Search<Character>.Laws.start(search, from: start, advance: Self.advance, matching: matching))
                #expect(Search<Character>.Laws.linear(search, from: start, advance: Self.advance, matching: matching))
                #expect(Search<Character>.Laws.first(search, from: start, advance: Self.advance, matching: matching))
                #expect(Search<Character>.Laws.exhaustion(search, from: start, advance: Self.advance, matching: matching))
                #expect(Search<Character>.Laws.span(search, from: start, advance: Self.advance, matching: matching))
                #expect(Search<Character>.Laws.uncached(search, from: start, advance: Self.advance, matching: matching))
                #expect(Search<Character>.Laws.selection(search, from: start, advance: Self.advance, matching: matching))
            }
            #expect(Search<Character>.Laws.delimiter(search))
        }

        @Test
        func `equality compares every stored property`() {
            #expect(Search<Int>.Laws.equality(Search(1), Search(1)))
            #expect(Search<Int>.Laws.equality(Search(1), Search(2)))
            #expect(Search<Int>.Laws.equality(Search(1).selecting(.end), Search(1).selecting(.end)))
            #expect(Search<Int>.Laws.equality(Search(1).selecting(.end), Search(1).selecting(.start)))
            #expect(Search<Int>.Laws.equality(Search(1).selecting(.end), Search(2).selecting(.end)))
            #expect(Search<Int>.Laws.equality(Search<Int>.Match(start: 1, end: 2), Search<Int>.Match(start: 1, end: 2)))
            #expect(Search<Int>.Laws.equality(Search<Int>.Match(start: 1, end: 2), Search<Int>.Match(start: 0, end: 2)))
            #expect(Search<Int>.Laws.equality(Search<Int>.Match(start: 1, end: 2), Search<Int>.Match(start: 1, end: 3)))
        }
    }
}
