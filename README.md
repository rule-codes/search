# search

Use this package to find the first place a pattern occurs when you define the positions yourself: you supply how to step from one position to the next and how to test the pattern at a position.

Class: atom.

## Products

- `Search` (library)
- `Search Test Support` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Search

- `Search` (struct)
- `Search.Boundary` (enum)
- `Search.Error` (enum)
- `Search.Match` (struct)
- `Search.Selection` (struct)

## Laws

- `Search.Laws.delimiter(_:)`
- `Search.Laws.equality(_:_:)`
- `Search.Laws.exhaustion(_:from:advance:matching:)`
- `Search.Laws.first(_:from:advance:matching:)`
- `Search.Laws.linear(_:from:advance:matching:)`
- `Search.Laws.selection(_:from:advance:matching:)`
- `Search.Laws.span(_:from:advance:matching:)`
- `Search.Laws.start(_:from:advance:matching:)`
- `Search.Laws.uncached(_:from:advance:matching:)`
