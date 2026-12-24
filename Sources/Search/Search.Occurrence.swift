public import Cardinal

extension Search {

    @frozen
    public struct Occurrence: Hashable {
        public let end: Cardinal
        public let errors: Cardinal

        @inlinable
        public init(end: Cardinal, errors: Cardinal) {
            self.end = end
            self.errors = errors
        }
    }
}
