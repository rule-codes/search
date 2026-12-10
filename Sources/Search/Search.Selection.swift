extension Search {

    @frozen
    public struct Selection {
        public let search: Search
        public let boundary: Boundary

        @inlinable
        public init(_ search: Search, boundary: Boundary) {
            self.search = search
            self.boundary = boundary
        }
    }
}

extension Search {

    @inlinable
    public func selecting(_ boundary: Boundary) -> Selection { Selection(self, boundary: boundary) }
}

extension Search.Selection {

    @inlinable
    public var delimiter: Pattern { search.pattern }

    @inlinable
    public func end<Position>(
        from start: Position,
        advance: (Position) -> Position?,
        matching: (Pattern, Position) -> Position?
    ) throws(Search<Pattern>.Error) -> Position {
        let match = try search.first(from: start, advance: advance, matching: matching)
        switch boundary {
        case .start: return match.start
        case .end: return match.end
        }
    }
}

extension Search.Selection: Sendable where Pattern: Sendable {}

extension Search.Selection: Equatable where Pattern: Equatable {}

extension Search.Selection: Hashable where Pattern: Hashable {}
