# ``Pair``

## Topics

### Creating a Pair

- ``init(source:target:)-(Element,Element)``
- ``init(source:target:)-(Element?,Element)``
- ``init(source:target:)-(Element,Element?)``
- ``init(source:target:)-(Element?,Element?)``
- ``init(_:)``
- ``init(expanding:)``

### Elements

- ``source``
- ``target``
- ``elements``
- ``subscript(_:)-(Delta.Side)``

### Identity Pair

- ``identity(_:)``
- ``isIdentity()``
- ``isIdentity(by:)``
- ``isChange(by:)``

### Resolving to a Single Element

- ``firstNonNilMap(_:)``
- ``lastNonNilMap(_:)``

### Mapping

- ``map(_:)``
- ``mapAny(_:)``
- ``mapAll(_:)``
- ``asyncMap(_:)``
- ``asyncMapAny(_:)``
- ``asyncMapAll(_:)``
- ``compacted()``
- ``withIntermediate(_:process:)-7ivpt``

### Composition

- ``composed(with:)-75zhd``
- ``composed(with:)-5psz0``
- ``subsetted(toSidesOf:)``

### Updating

- ``update(_:)-((Element)->())``
- ``update(_:)-((Element,Delta.Side)->())``

### Reversing

- ``reverse()``
- ``reversed()``

### RandomAccessCollection

- ``isEmpty``
- ``count``
