public import Cardinal

extension Search where Pattern: Swift.Collection, Pattern.Element: Hashable {

    @frozen
    public struct Approximation {
        public let search: Search
        public let errors: Cardinal
        @usableFromInline let length: Int
        @usableFromInline let positions: [Pattern.Element: [UInt64]]
        @usableFromInline let absent: [UInt64]

        @inlinable
        public init(_ search: Search, errors: Cardinal) {
            let length = search.pattern.count
            let absent = [UInt64](repeating: 0, count: length / 64 + (length % 64 == 0 ? 0 : 1))
            var positions: [Pattern.Element: [UInt64]] = [:]
            for (offset, element) in search.pattern.enumerated() {
                positions[element, default: absent][offset / 64] |= 1 << (offset % 64)
            }
            self.search = search
            self.errors = errors
            self.length = length
            self.positions = positions
            self.absent = absent
        }
    }
}

extension Search where Pattern: Swift.Collection, Pattern.Element: Hashable {

    @inlinable
    public func allowing(errors: Cardinal) -> Approximation { Approximation(self, errors: errors) }
}

extension Search.Approximation {

    @inlinable
    public func occurrences(in text: some Swift.Sequence<Pattern.Element>) -> [Search.Occurrence] {
        var occurrences: [Search.Occurrence] = []
        scan(text) { occurrence in
            if occurrence.errors <= errors { occurrences.append(occurrence) }
            return true
        }
        return occurrences
    }

    @inlinable
    public func best(in text: some Swift.Sequence<Pattern.Element>) throws(Search<Pattern>.Error) -> Search.Occurrence {
        var best: Search.Occurrence?
        scan(text) { occurrence in
            if occurrence.errors <= errors, occurrence.errors < best?.errors ?? .max { best = occurrence }
            return best?.errors != .zero
        }
        guard let best else { throw .notFound }
        return best
    }

    @inlinable
    func scan(_ text: some Swift.Sequence<Pattern.Element>, visit: (Search.Occurrence) -> Bool) {
        var column = [(rises: UInt64, falls: UInt64)](repeating: (.max, 0), count: absent.count)
        let last: UInt64 = 1 << ((length % 64 + 63) % 64)
        var end: UInt = 0
        var distance = UInt(length)
        if !visit(Search.Occurrence(end: Cardinal(end), errors: Cardinal(distance))) { return }
        for element in text {
            let equal = positions[element] ?? absent
            var carry = 0
            for index in column.indices {
                let (rises, falls) = column[index]
                var match = equal[index]
                let vertical = match | falls
                if carry < 0 { match |= 1 }
                let diagonal = (((match & rises) &+ rises) ^ rises) | match
                var increases = falls | ~(diagonal | rises)
                var decreases = rises & diagonal
                let row: UInt64 = index == column.indices.last ? last : 1 << 63
                let next = increases & row != 0 ? 1 : decreases & row != 0 ? -1 : 0
                increases <<= 1
                decreases <<= 1
                if carry > 0 { increases |= 1 }
                if carry < 0 { decreases |= 1 }
                column[index] = (decreases | ~(vertical | increases), increases & vertical)
                carry = next
            }
            end += 1
            if carry > 0 { distance &+= 1 }
            if carry < 0 { distance &-= 1 }
            if !visit(Search.Occurrence(end: Cardinal(end), errors: Cardinal(distance))) { return }
        }
    }
}

extension Search.Approximation: Sendable where Pattern: Sendable, Pattern.Element: Sendable {}

extension Search.Approximation: Equatable where Pattern: Equatable {}

extension Search.Approximation: Hashable where Pattern: Hashable {}
