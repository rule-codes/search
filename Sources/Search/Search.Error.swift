extension Search {
    public enum Error: Swift::Error, Equatable { case notFound }
}

extension Search.Selection {
    @available(*, deprecated, renamed: "Search.Error")
    public typealias Error = Search<Pattern>.Error
}
