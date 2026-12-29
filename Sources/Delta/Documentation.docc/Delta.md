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

- ``first-2doh8``
- ``first-8mogi``
- ``last-3m16q``
- ``last-6z1mx``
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
- ``withIntermediate(_:process:)``

### Composition

- ``composed(with:)-39y0z``
- ``composed(with:)-4ykey``
- ``composed(subsetting:)-37qbp``
- ``composed(subsetting:)-3x8oa``
- ``composed(subsetting:)-oyun``
- ``composed(subsetting:)-3kbms``
- ``composed(subsetting:)-2l1fs``
- ``composed(subsetting:)-70zzw``
- ``composed(intersecting:)-8rh6v``
- ``composed(intersecting:)-459xp``
- ``subsetted(toSidesOf:)``

### Updating

- ``update(_:)-3peuk``
- ``update(_:)-5y1sf``

### Reversing

- ``reverse()``
- ``reversed()``

### RandomAccessCollection 

- ``isEmpty``
- ``count``
