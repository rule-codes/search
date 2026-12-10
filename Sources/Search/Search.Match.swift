extension Search {

    @frozen
    public struct Match<Position> {
        public let start: Position
        public let end: Position

        @inlinable
        public init(start: Position, end: Position) {
            self.start = start
            self.end = end
        }
    }
}

extension Search.Match: Sendable where Position: Sendable {}

extension Search.Match: Equatable where Position: Equatable {}

extension Search.Match: Hashable where Position: Hashable {}
