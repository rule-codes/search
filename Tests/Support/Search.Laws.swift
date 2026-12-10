public import Search

extension Search {

    @frozen
    public enum Laws {}
}

extension Search.Laws {

    @usableFromInline
    struct Trace<Position> {
        @usableFromInline let tried: [Position]
        @usableFromInline let answers: [Position?]
        @usableFromInline let advanced: [Position]
        @usableFromInline let steps: [Position?]
        @usableFromInline let result: Result<Search<Pattern>.Match<Position>, Search<Pattern>.Error>

        @inlinable
        init(
            _ search: Search<Pattern>,
            from start: Position,
            advance: (Position) -> Position?,
            matching: (Pattern, Position) -> Position?
        ) {
            var tried: [Position] = []
            var answers: [Position?] = []
            var advanced: [Position] = []
            var steps: [Position?] = []
            let result = Result { () throws(Search<Pattern>.Error) in
                try search.first(
                    from: start,
                    advance: { position in
                        let next = advance(position)
                        advanced.append(position)
                        steps.append(next)
                        return next
                    },
                    matching: { pattern, position in
                        let end = matching(pattern, position)
                        tried.append(position)
                        answers.append(end)
                        return end
                    }
                )
            }
            self.tried = tried
            self.answers = answers
            self.advanced = advanced
            self.steps = steps
            self.result = result
        }
    }
}

extension Search.Laws {

    @inlinable
    public static func start<Position: Equatable>(
        _ search: Search<Pattern>,
        from start: Position,
        advance: (Position) -> Position?,
        matching: (Pattern, Position) -> Position?
    ) -> Bool {
        let trace = Trace(search, from: start, advance: advance, matching: matching)
        guard trace.tried.first == start else { return false }
        guard case .some(.some) = trace.answers.first else { return true }
        guard case .success(let match) = trace.result else { return false }
        return match.start == start && trace.advanced.isEmpty
    }

    @inlinable
    public static func linear<Position: Equatable>(
        _ search: Search<Pattern>,
        from start: Position,
        advance: (Position) -> Position?,
        matching: (Pattern, Position) -> Position?
    ) -> Bool {
        let trace = Trace(search, from: start, advance: advance, matching: matching)
        let next = trace.steps.compactMap { $0 }
        return trace.advanced.elementsEqual(trace.tried.prefix(trace.advanced.count))
            && trace.tried.dropFirst().elementsEqual(next)
            && trace.tried.count == trace.advanced.count + (trace.steps.last == .some(nil) ? 0 : 1)
    }

    @inlinable
    public static func first<Position: Equatable>(
        _ search: Search<Pattern>,
        from start: Position,
        advance: (Position) -> Position?,
        matching: (Pattern, Position) -> Position?
    ) -> Bool {
        let trace = Trace(search, from: start, advance: advance, matching: matching)
        guard case .success(let match) = trace.result else { return true }
        return trace.answers.dropLast().allSatisfy { $0 == nil }
            && trace.tried.last == match.start
    }

    @inlinable
    public static func exhaustion<Position: Equatable>(
        _ search: Search<Pattern>,
        from start: Position,
        advance: (Position) -> Position?,
        matching: (Pattern, Position) -> Position?
    ) -> Bool {
        let trace = Trace(search, from: start, advance: advance, matching: matching)
        guard case .failure(let error) = trace.result else { return true }
        return error == .notFound
            && trace.answers.allSatisfy { $0 == nil }
            && trace.steps.last == .some(nil)
            && trace.tried.last == trace.advanced.last
    }

    @inlinable
    public static func span<Position: Equatable>(
        _ search: Search<Pattern>,
        from start: Position,
        advance: (Position) -> Position?,
        matching: (Pattern, Position) -> Position?
    ) -> Bool {
        let trace = Trace(search, from: start, advance: advance, matching: matching)
        guard case .success(let match) = trace.result else { return true }
        return trace.answers.last == .some(match.end)
    }

    @inlinable
    public static func uncached<Position: Equatable>(
        _ search: Search<Pattern>,
        from start: Position,
        advance: (Position) -> Position?,
        matching: (Pattern, Position) -> Position?
    ) -> Bool {
        let once = Trace(search, from: start, advance: advance, matching: matching)
        let twice = Trace(search, from: start, advance: advance, matching: matching)
        return once.tried == twice.tried
            && once.answers == twice.answers
            && once.advanced == twice.advanced
            && once.steps == twice.steps
            && once.result == twice.result
    }

    @inlinable
    public static func selection<Position: Equatable>(
        _ search: Search<Pattern>,
        from start: Position,
        advance: (Position) -> Position?,
        matching: (Pattern, Position) -> Position?
    ) -> Bool {
        let match = Result { () throws(Search<Pattern>.Error) in
            try search.first(from: start, advance: advance, matching: matching)
        }
        let lower = Result { () throws(Search<Pattern>.Error) in
            try search.selecting(.start).end(from: start, advance: advance, matching: matching)
        }
        let upper = Result { () throws(Search<Pattern>.Error) in
            try search.selecting(.end).end(from: start, advance: advance, matching: matching)
        }
        return lower == match.map(\.start) && upper == match.map(\.end)
    }
}

extension Search.Laws where Pattern: Equatable {

    @inlinable
    public static func delimiter(_ search: Search<Pattern>) -> Bool {
        search.selecting(.start).delimiter == search.pattern && search.selecting(.end).delimiter == search.pattern
    }

    @inlinable
    public static func equality(_ lhs: Search<Pattern>, _ rhs: Search<Pattern>) -> Bool {
        (lhs == rhs) == (lhs.pattern == rhs.pattern)
    }

    @inlinable
    public static func equality(_ lhs: Search<Pattern>.Selection, _ rhs: Search<Pattern>.Selection) -> Bool {
        (lhs == rhs) == (lhs.search == rhs.search && lhs.boundary == rhs.boundary)
    }

    @inlinable
    public static func equality<Position: Equatable>(
        _ lhs: Search<Pattern>.Match<Position>,
        _ rhs: Search<Pattern>.Match<Position>
    ) -> Bool {
        (lhs == rhs) == (lhs.start == rhs.start && lhs.end == rhs.end)
    }
}
