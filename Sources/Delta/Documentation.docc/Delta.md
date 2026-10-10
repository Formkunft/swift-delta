# ``Delta/Delta``

## Topics

### Enumeration Cases

- ``source(_:)``
- ``target(_:)``
- ``pair(source:target:)``

### Initializers

- ``init(source:target:)-(Element,Element)``
- ``init(source:target:)-(Element,Element?)``
- ``init(source:target:)-(Element?,Element)``
- ``init(source:target:)-(Element?,Element?)``

### Elements

- ``source``
- ``target``
- ``elements``
- ``subscript(_:)->Element?``

### Delta Side

- ``side``
- ``Delta/Side``

### Identity Delta

- ``identity(_:)``
- ``isIdentity()``
- ``isIdentity(by:)``
- ``isChange(by:)``

### Delta Pair

- ``init(_:)``
- ``Pair``

### Resolving to a Single Element

- ``first``
- ``last``
- ``resolve(favoring:)``
- ``coalesce(_:)``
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
- ``withIntermediate(_:process:)-7xgl9``

### Composition

- ``composed(with:)-5zitw``
- ``composed(with:)-4ykey``
- ``composed(subsetting:)-37qbp``
- ``composed(subsetting:)-oyun``
- ``composed(subsetting:)-3kbms``
- ``composed(subsetting:)-70zzw``
- ``composed(intersecting:)-3ua3z``
- ``composed(intersecting:)-459xp``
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
