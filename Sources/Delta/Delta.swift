//
//  Copyright 2024 Florian Pircher
//
//  Licensed under the Apache License, Version 2.0 (the "License");
//  you may not use this file except in compliance with the License.
//  You may obtain a copy of the License at
//
//      https://www.apache.org/licenses/LICENSE-2.0
//
//  Unless required by applicable law or agreed to in writing, software
//  distributed under the License is distributed on an "AS IS" BASIS,
//  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
//  See the License for the specific language governing permissions and
//  limitations under the License.
//

/// A type representing a source element, a target element, or both a source and a target element.
@frozen
public enum Delta<Element: ~Copyable & ~Escapable>: ~Copyable, ~Escapable {
	/// The type of the elements.
	public typealias Element = Element
	
	/// A source element.
	///
	/// Conceptually, this case represents a value where the element was deleted and thus no target element is available.
	case source(Element)
	/// A target element.
	///
	/// Conceptually, this case represents a value where the element was added and thus no source element is available.
	case target(Element)
	/// The combination of a source element and a target element.
	///
	/// Conceptually, this case represents a value where an element was modified or kept the same and thus both a source and a target element are available.
	case pair(source: Element, target: Element)
}

extension Delta where Element: ~Copyable & ~Escapable {
	/// Creates a pair delta.
	@inlinable @inline(__always)
	@_lifetime(copy source, copy target)
	public init(source: consuming Element, target: consuming Element) {
		self = .pair(source: source, target: target)
	}
	
	/// Creates a target delta if `source` is `nil`; otherwise, creates a pair delta.
	@inlinable
	@_lifetime(copy source, copy target)
	public init(source: consuming Element?, target: consuming Element) {
		if let source {
			self = .pair(source: source, target: target)
		}
		else {
			self = .target(target)
		}
	}
	
	/// Creates a source delta if `target` is `nil`; otherwise, creates a pair delta.
	@inlinable
	@_lifetime(copy source, copy target)
	public init(source: consuming Element, target: consuming Element?) {
		if let target {
			self = .pair(source: source, target: target)
		}
		else {
			self = .source(source)
		}
	}
	
	/// Creates a delta when one or both elements are non-`nil`; otherwise, returns `nil`.
	///
	/// - If both the source and target are non-`nil`, creates a pair delta.
	/// - Else, if the source is non-`nil`, creates a source delta.
	/// - Else, if the target is non-`nil`, creates a target delta.
	/// - Otherwise, returns `nil`.
	@inlinable
	@_lifetime(copy source, copy target)
	public init?(source: consuming Element?, target: consuming Element?) {
		if let source {
			if let target {
				self = .pair(source: source, target: target)
			}
			else {
				self = .source(source)
			}
		}
		else if let target {
			self = .target(target)
		}
		else {
			return nil
		}
	}
	
	/// Returns a pair delta with the elements of the given pair.
	@inlinable
	public init(_ pair: consuming Pair<Element>) {
		self = .pair(source: pair.source, target: pair.target)
	}
	
	/// Returns the side for source and target deltas and `nil` for pair deltas.
	@inlinable
	public var side: Side? {
		switch self {
		case .source(_): .source
		case .target(_): .target
		case .pair(source: _, target: _): nil
		}
	}
	
	/// The source element if present, otherwise the target element.
	@inlinable
	public var first: Element {
		@_lifetime(copy self)
		_read {
			switch self {
			case .source(let source): yield source
			case .target(let target): yield target
			case .pair(let source, _): yield source
			}
		}
	}
	
	/// The target element if present, otherwise the source element.
	@inlinable
	public var last: Element {
		@_lifetime(copy self)
		_read {
			switch self {
			case .source(let source): yield source
			case .target(let target): yield target
			case .pair(_, let target): yield target
			}
		}
	}
	
	/// Swaps the source and target sides of the delta in place.
	///
	/// - A source delta becomes a target delta.
	/// - A target delta becomes a source delta.
	/// - A pair delta has its source and target elements swapped.
	@inlinable
	public mutating func reverse() {
		self = (consume self).reversed()
	}
	
	/// Returns a delta with the source and target sides swapped.
	///
	/// - A source delta becomes a target delta.
	/// - A target delta becomes a source delta.
	/// - A pair delta has its source and target elements swapped.
	@inlinable
	public consuming func reversed() -> Delta {
		switch consume self {
		case .source(let element):
			.target(element)
		case .target(let element):
			.source(element)
		case .pair(let source, let target):
			.pair(source: target, target: source)
		}
	}
	
	/// Returns a delta containing the results of mapping the given closure over the delta’s elements.
	@inlinable
	@_lifetime(copy self)
	public consuming func map<E, T: ~Copyable & ~Escapable>(
		_ transform: @_lifetime(copy element) (_ element: consuming Element) throws(E) -> T,
	) throws(E) -> Delta<T> {
		switch consume self {
		case .source(let source):
			.source(try transform(source))
		case .target(let target):
			.target(try transform(target))
		case .pair(let source, let target):
			.pair(source: try transform(source), target: try transform(target))
		}
	}
	
	/// Returns a delta containing the results of mapping the given closure over the delta’s elements, or `nil`, if the closure returns `nil` for all elements.
	///
	/// Instead of passing the identity function, `{ $0 }`, consider using the equivalent ``compacted()`` instead.
	@inlinable
	@_lifetime(copy self)
	public consuming func mapAny<E, T: ~Copyable & ~Escapable>(
		_ transform: @_lifetime(copy element) (_ element: consuming Element) throws(E) -> T?,
	) throws(E) -> Delta<T>? {
		switch consume self {
		case .source(let source):
			guard let source = try transform(source) else {
				return nil
			}
			return .source(source)
		case .target(let target):
			guard let target = try transform(target) else {
				return nil
			}
			return .target(target)
		case .pair(let source, let target):
			let source = try transform(source)
			let target = try transform(target)
			
			return if let source {
				if let target {
					.pair(source: source, target: target)
				}
				else {
					.source(source)
				}
			}
			else if let target {
				.target(target)
			}
			else {
				nil
			}
		}
	}
	
	/// Returns a delta containing the results of mapping the given closure over the delta’s elements, or `nil`, if the closure returns `nil` for any element.
	@inlinable
	@_lifetime(copy self)
	public consuming func mapAll<E, T: ~Copyable & ~Escapable>(
		_ transform: @_lifetime(copy element) (_ element: consuming Element) throws(E) -> T?,
	) throws(E) -> Delta<T>? {
		switch consume self {
		case .source(let source):
			guard let source = try transform(source) else {
				return nil
			}
			return .source(source)
		case .target(let target):
			guard let target = try transform(target) else {
				return nil
			}
			return .target(target)
		case .pair(let source, let target):
			guard let source = try transform(source),
			      let target = try transform(target) else {
				return nil
			}
			return .pair(source: source, target: target)
		}
	}
	
	/// Removes `nil` elements from a delta with optional elements, returning `nil` if no elements remain.
	///
	/// - A source delta with a `nil` element returns `nil`.
	/// - A target delta with a `nil` element returns `nil`.
	/// - A pair delta with one `nil` element becomes a source or target delta.
	/// - A pair delta with both elements `nil` returns `nil`.
	///
	/// This is equivalent to ``mapAny(_:)`` with the identity function `{ $0 }` as its argument.
	/// ``Pair/init(expanding:)`` acts as an inverse to this method.
	@inlinable
	public consuming func compacted<T: ~Copyable & ~Escapable>() -> Delta<T>? where Element == T? {
		switch consume self {
		case .source(let source):
			guard let source else {
				return nil
			}
			return .source(source)
		case .target(let target):
			guard let target else {
				return nil
			}
			return .target(target)
		case .pair(let source, let target):
			if let source {
				if let target {
					return .pair(source: source, target: target)
				}
				else {
					return .source(source)
				}
			}
			else if let target {
				return .target(target)
			}
			else {
				return nil
			}
		}
	}
	
	/// Applies a transformation to the elements in source–target order and returns the first non-`nil` result.
	///
	/// Returns `nil` when the transformation returns `nil` for all elements.
	@inlinable
	@_lifetime(copy self)
	public func firstNonNilMap<E, T: ~Copyable & ~Escapable>(
		_ transform: @_lifetime(copy element) (_ element: borrowing Element) throws(E) -> T?,
	) throws(E) -> T? {
		switch self {
		case .source(let element):
			try transform(element)
		case .target(let element):
			try transform(element)
		case .pair(source: let source, target: let target):
			if let result = try transform(source) {
				result
			}
			else {
				try transform(target)
			}
		}
	}
	
	/// Applies a transformation to the elements in target–source order and returns the first non-`nil` result.
	///
	/// Returns `nil` when the transformation returns `nil` for all elements.
	@inlinable
	@_lifetime(copy self)
	public func lastNonNilMap<E, T: ~Copyable & ~Escapable>(
		_ transform: @_lifetime(copy element) (_ element: borrowing Element) throws(E) -> T?,
	) throws(E) -> T? {
		switch self {
		case .source(let element):
			try transform(element)
		case .target(let element):
			try transform(element)
		case .pair(source: let source, target: let target):
			if let result = try transform(target) {
				result
			}
			else {
				try transform(source)
			}
		}
	}
	
	/// Resolves the delta to a single element, favoring the element on the given side.
	///
	/// If the favored element is not available, the other element is returned.
	@inlinable
	public consuming func resolve(favoring side: Side) -> Element {
		switch side {
		case .source:
			switch consume self {
			case .source(let source): source
			case .target(let target): target
			case .pair(let source, _): source
			}
		case .target:
			switch consume self {
			case .source(let source): source
			case .target(let target): target
			case .pair(_, let target): target
			}
		}
	}
	
	/// Resolves the delta to a single element, merging the source and target elements in the pair case.
	///
	/// `merge` is called only in the pair case.
	@inlinable
	public consuming func coalesce<E>(
		_ merge: @_lifetime(copy source, copy target) (_ source: consuming Element, _ target: consuming Element) throws(E) -> Element,
	) throws(E) -> Element {
		switch consume self {
		case .source(let source):
			source
		case .target(let target):
			target
		case .pair(let source, let target):
			try merge(source, target)
		}
	}
	
	/// Returns a delta with the elements of `self` but the case of `other`.
	///
	/// Returns `nil` when `self` does not have elements for all sides of `other`.
	/// Thus, a pair delta never returns `nil`.
	///
	/// Only the case and not the elements of `other` are considered.
	@inlinable
	@_lifetime(copy self)
	public consuming func subsetted(toSidesOf other: borrowing Delta<some ~Copyable & ~Escapable>) -> Self? {
		switch consume self {
		case .source(let source):
			switch other {
			case .source(_):
				.source(source)
			default:
				nil
			}
		case .target(let target):
			switch other {
			case .target(_):
				.target(target)
			default:
				nil
			}
		case .pair(let source, let target):
			switch other {
			case .source(_):
				.source(source)
			case .target(_):
				.target(target)
			case .pair(source: _, target: _):
				.pair(source: source, target: target)
			}
		}
	}
	
	/// Modifies the delta by providing mutable access to its elements using a function.
	///
	/// For a source or target delta, the function is called once with the single element.
	/// For a pair delta, the function is called twice: first with the source element, then with the target element.
	@inlinable
	public mutating func update(
		_ code: (_ element: inout Element) -> (),
	) {
		switch consume self {
		case .source(var source):
			code(&source)
			self = .source(source)
		case .target(var target):
			code(&target)
			self = .target(target)
		case .pair(var source, var target):
			code(&source)
			code(&target)
			self = .pair(source: source, target: target)
		}
	}
	
	/// Modifies the delta by providing mutable access to its elements using a function.
	///
	/// For a source or target delta, the function is called once with the single element and its side.
	/// For a pair delta, the function is called twice: first with the source element, then with the target element.
	@inlinable
	public mutating func update(
		_ code: (_ element: inout Element, _ side: Delta.Side) -> (),
	) {
		switch consume self {
		case .source(var source):
			code(&source, .source)
			self = .source(source)
		case .target(var target):
			code(&target, .target)
			self = .target(target)
		case .pair(var source, var target):
			code(&source, .source)
			code(&target, .target)
			self = .pair(source: source, target: target)
		}
	}
	
	/// Returns whether the delta is of the pair case and a predicate is true given the source and target elements.
	///
	/// A source delta or target delta always returns `false` without invoking `predicate`.
	///
	/// This is the inverse of ``isChange(by:)`` such that `isIdentity(by: { ... })` is equivalent to `!isChange(by: { !... })`.
	///
	/// - Parameter predicate: The return value of this function is returned by `isIdentity(by:)`.
	///
	/// ### Examples
	///
	/// ```swift
	/// let delta = Delta.identity(5)
	/// assert(delta.isIdentity { $0 == $1 })
	/// ```
	///
	/// ```swift
	/// let delta = Delta.pair(source: -5, target: 5)
	/// assert(delta.isIdentity { abs($0) == abs($1) })
	/// ```
	///
	/// ```swift
	/// let delta = Delta.target(5)
	/// assert(!delta.isIdentity { $0 == $1 })
	/// ```
	@inlinable
	public func isIdentity<E>(
		by predicate: (_ source: borrowing Element, _ target: borrowing Element) throws(E) -> Bool,
	) throws(E) -> Bool {
		switch self {
		case .source(_):
			false
		case .target(_):
			false
		case .pair(let source, let target):
			try predicate(source, target)
		}
	}
	
	/// Returns `true` for a source or target delta, or when a predicate returns `true` for a pair delta.
	///
	/// A source delta or target delta always returns `true` without invoking `predicate`.
	///
	/// This is the inverse of ``isIdentity(by:)`` such that `isChange(by: { ... })` is equivalent to `!isIdentity(by: { !... })`.
	///
	/// - Parameter predicate: The return value of this function is returned by `isChange(by:)`.
	///
	/// ### Examples
	///
	/// ```swift
	/// let delta = Delta.source(3)
	/// assert(delta.isChange { $0 != $1 })
	/// ```
	///
	/// ```swift
	/// let delta = Delta.pair(source: -5, target: 5)
	/// assert(delta.isChange { $0 != $1 })
	/// ```
	///
	/// ```swift
	/// let delta = Delta.pair(source: -5, target: 5)
	/// assert(!delta.isChange { abs($0) != abs($1) })
	/// ```
	@inlinable
	public func isChange<E>(
		by predicate: (_ source: borrowing Element, _ target: borrowing Element) throws(E) -> Bool,
	) throws(E) -> Bool {
		switch self {
		case .source(_):
			true
		case .target(_):
			true
		case .pair(let source, let target):
			try predicate(source, target)
		}
	}
	
	/// Returns the result of processing an intermediate delta.
	///
	/// Within `intermediateContext`, `transform` must be called with an intermediate element.
	/// An intermediate delta is created from this element (or elements, in the pair case, where `intermediateContext` is called a second time nested in the first call).
	/// `process` is passed this intermediate delta and its return value is in turn returned by this method.
	///
	/// This mapping to an intermediate delta is helpful in cases where regular mapping would violate the lifetime of an element.
	///
	/// For example, mapping a `Delta<[UInt8]>` to a `Delta<UnsafeRawBufferPointer>` is normally a programming error as the pointer is only valid for the duration of the closure’s execution:
	///
	/// ```swift
	/// let arrayDelta = Delta<[UInt8]>.source([0x00, 0x01, 0x02])
	/// let pointerDelta = arrayDelta.map { array in
	///     return array.withUnsafeBytes { $0 }
	/// }
	/// // processing `pointerDelta` is a programming error:
	/// // not safe to use its elements outside `withUnsafeBytes`
	/// ```
	///
	/// Instead, use this method to safely map a delta to a delta with intermediate elements.
	///
	/// ```swift
	/// arrayDelta.withIntermediate { array, transform in
	///     return array.withUnsafeBytes { transform($0) }
	/// } process: { pointerDelta in
	///     // processing `pointerDelta` here is OK
	/// }
	/// ```
	///
	/// The argument to `process` is valid only for the duration of the closure’s execution.
	///
	/// - Throws: Errors thrown by either `intermediateContext` or `process` are rethrown.
	@inlinable
	public func withIntermediate<E, I: ~Escapable, T>(
		_ intermediateContext: (
			_ element: borrowing Element,
			_ transform: (I) throws(E) -> T,
		) throws(E) -> T,
		process: (borrowing Delta<I>) throws(E) -> T,
	) throws(E) -> T {
		// `withoutActuallyEscaping` is needed to work around the Non-Escaping Parameter Call Restriction (NPCR) <https://github.com/swiftlang/swift-evolution/blob/main/proposals/0176-enforce-exclusive-access-to-memory.md#restrictions-on-recursive-uses-of-non-escaping-closures>
		try withoutActuallyEscaping(intermediateContext) { intermediateContext throws(E) in
			switch self {
			case .source(let element):
				try intermediateContext(element) { intermediate throws(E) in
					try process(.source(intermediate))
				}
			case .target(let element):
				try intermediateContext(element) { intermediate throws(E) in
					try process(.target(intermediate))
				}
			case .pair(source: let source, target: let target):
				try intermediateContext(source) { sourceIntermediate throws(E) in
					try intermediateContext(target) { targetIntermediate throws(E) in
						try process(.pair(source: sourceIntermediate, target: targetIntermediate))
					}
				}
			}
		}
	}
}

// MARK: - Escapable & Copyable

extension Delta: Escapable where Element: ~Copyable & Escapable {}

extension Delta: Copyable where Element: Copyable & ~Escapable {
	/// Returns a pair delta where both the source and target share the same element.
	@inlinable
	public static func identity(_ element: Element) -> Self {
		.pair(source: element, target: element)
	}
	
	/// The source element, if available; otherwise, `nil`.
	@inlinable
	public var source: Element? {
		switch self {
		case .source(let source): source
		case .target(_): nil
		case .pair(let source, _): source
		}
	}
	
	/// The target element, if available; otherwise, `nil`.
	@inlinable
	public var target: Element? {
		switch self {
		case .source(_): nil
		case .target(let target): target
		case .pair(_, let target): target
		}
	}
	
	/// Returns the source and target element as a tuple.
	@inlinable
	public var elements: (source: Element?, target: Element?) {
		@_lifetime(copy self)
		get {
			switch self {
			case .source(let s):
				(source: s, target: nil)
			case .target(let t):
				(source: nil, target: t)
			case .pair(let s, let t):
				(source: s, target: t)
			}
		}
	}
	
	/// Returns the element at the specified side, if available; otherwise, `nil`.
	@inlinable
	public subscript(_ side: Side) -> Element? {
		switch side {
		case .source:
			self.source
		case .target:
			self.target
		}
	}
	
	// plain getters let the optimizer inline reads of copyable elements
	@inlinable
	public var first: Element {
		switch self {
		case .source(let source):
			source
		case .target(let target):
			target
		case .pair(source: let source, target: _):
			source
		}
	}
	
	// plain getters let the optimizer inline reads of copyable elements
	@inlinable
	public var last: Element {
		switch self {
		case .source(let source):
			source
		case .target(let target):
			target
		case .pair(source: _, target: let target):
			target
		}
	}
	
	/// Returns a new delta composed of the elements of the two deltas, provided both are of the same case.
	///
	/// If both `self` and `other` are of the same case, their elements are paired and returned in a new delta.
	/// Otherwise, `nil` is returned.
	@inlinable
	@_lifetime(copy self, copy other)
	public func composed<T: ~Escapable>(
		with other: Delta<T>,
	) -> Delta<(Element, T)>? {
		switch self {
		case .source(let s1):
			guard case .source(let s2) = other else {
				return nil
			}
			return .source((s1, s2))
		case .target(let t1):
			guard case .target(let t2) = other else {
				return nil
			}
			return .target((t1, t2))
		case .pair(let s1, let t1):
			guard case .pair(source: let s2, target: let t2) = other else {
				return nil
			}
			return .pair(source: (s1, s2), target: (t1, t2))
		}
	}
	
	/// Returns a new delta composed of the elements of the deltas, provided all are of the same case.
	///
	/// If `self` and all `other` deltas are of the same case, their elements are packed in tuples and returned in a new delta.
	/// Otherwise, `nil` is returned.
	@_disfavoredOverload
	@inlinable
	public func composed<each T>(
		with other: repeat Delta<each T>,
	) -> Delta<(Element, repeat each T)>? where Element: Escapable {
		switch self {
		case .source(let s):
			for delta in repeat each other {
				guard case .source(_) = delta else {
					return nil
				}
			}
			return .source((s, unsafe repeat (each other).source.unsafelyUnwrapped))
		case .target(let t):
			for delta in repeat each other {
				guard case .target(_) = delta else {
					return nil
				}
			}
			return .target((t, unsafe repeat (each other).target.unsafelyUnwrapped))
		case .pair(let s, let t):
			for delta in repeat each other {
				guard case .pair(source: _, target: _) = delta else {
					return nil
				}
			}
			return .pair(
				source: (s, unsafe repeat (each other).source.unsafelyUnwrapped),
				target: (t, unsafe repeat (each other).target.unsafelyUnwrapped))
		}
	}
	
	/// Returns a new delta composed of the elements of the two deltas, provided `other` covers the sides of `self`.
	///
	/// If `other` has elements for at least the same sides as `self`, those elements are paired and returned in a new delta.
	/// Otherwise, when `other` has no element for a side of `self`, `nil` is returned.
	@_disfavoredOverload
	@inlinable
	public func composed<T>(subsetting other: Delta<T>) -> Delta<(Element, T)>? where Element: Escapable {
		self._composed(subsetting: other)
	}
	
	/// Pairs corresponding elements if `other` covers all sides of `self`, or returns `nil`.
	@_disfavoredOverload
	@inlinable
	@_lifetime(copy self, copy other)
	public func composed<T: ~Escapable>(subsetting other: Delta<T>) -> Delta<(Element, T)>? {
		self._composed(subsetting: other)
	}
	
	@inlinable
	@_lifetime(copy self, copy other)
	func _composed<T: ~Escapable>(subsetting other: Delta<T>) -> Delta<(Element, T)>? {
		switch self {
		case .source(let s1):
			guard let s2 = other.source else {
				return nil
			}
			return .source((s1, s2))
		case .target(let t1):
			guard let t2 = other.target else {
				return nil
			}
			return .target((t1, t2))
		case .pair(let s1, let t1):
			guard case .pair(source: let s2, target: let t2) = other else {
				return nil
			}
			return .pair(source: (s1, s2), target: (t1, t2))
		}
	}
	
	/// Returns a new delta composed of the elements of the deltas, provided all other deltas cover the sides of `self`.
	///
	/// If all `other` deltas have elements for at least the same sides as `self`, `self`’s and their elements are packed in tuples and returned in a new delta.
	/// Otherwise, when any `other` delta has no element for a side of `self`, `nil` is returned.
	@_disfavoredOverload
	@inlinable
	public func composed<each T>(
		subsetting other: repeat Delta<each T>,
	) -> Delta<(Element, repeat each T)>? where Element: Escapable {
		switch self {
		case .source(let s):
			for delta in repeat each other {
				if case .target(_) = delta {
					return nil
				}
			}
			return .source((s, unsafe repeat (each other).source.unsafelyUnwrapped))
		case .target(let t):
			for delta in repeat each other {
				if case .source(_) = delta {
					return nil
				}
			}
			return .target((t, unsafe repeat (each other).target.unsafelyUnwrapped))
		case .pair(let s, let t):
			for delta in repeat each other {
				guard case .pair(source: _, target: _) = delta else {
					return nil
				}
			}
			return .pair(
				source: (s, unsafe repeat (each other).source.unsafelyUnwrapped),
				target: (t, unsafe repeat (each other).target.unsafelyUnwrapped))
		}
	}
	
	/// Returns a new delta composed of the elements of the delta and the pair.
	///
	/// The returned delta is of the same case as `self`.
	///
	/// This operation also works as an intersection since a pair always covers both sides.
	@inlinable
	public func composed<T>(subsetting pair: Pair<T>) -> Delta<(Element, T)> where Element: Escapable {
		self._composed(subsetting: pair)
	}
	
	/// Pairs each element of the delta with the corresponding element of the pair.
	@inlinable
	@_lifetime(copy self, copy pair)
	public func composed<T: ~Escapable>(subsetting pair: Pair<T>) -> Delta<(Element, T)> {
		self._composed(subsetting: pair)
	}
	
	/// Pairs each element of the delta with the corresponding element of the pair.
	@inlinable
	@_lifetime(copy self, copy pair)
	func _composed<T: ~Escapable>(subsetting pair: Pair<T>) -> Delta<(Element, T)> {
		switch self {
		case .source(let s):
			.source((s, pair.source))
		case .target(let t):
			.target((t, pair.target))
		case .pair(let s, let t):
			.pair(source: (s, pair.source), target: (t, pair.target))
		}
	}
	
	/// Returns a new delta composed of the elements of the delta and the pairs.
	///
	/// The returned delta is of the same case as `self`.
	///
	/// This operation also works as an intersection since pairs always cover both sides.
	@inlinable
	public func composed<each T>(
		subsetting pair: repeat Pair<each T>,
	) -> Delta<(Element, repeat each T)> where Element: Escapable {
		switch self {
		case .source(let s):
			.source((s, repeat (each pair).source))
		case .target(let t):
			.target((t, repeat (each pair).target))
		case .pair(let s, let t):
			.pair(
				source: (s, repeat (each pair).source),
				target: (t, repeat (each pair).target))
		}
	}
	
	/// Returns a new delta composed of the elements of the two deltas, limited to the sides both deltas have in common.
	///
	/// The returned delta has elements for those sides for which both `self` and `other` have elements.
	/// Otherwise, when `other` covers no side of `self`, `nil` is returned.
	@inlinable
	@_lifetime(copy self, copy other)
	public func composed<T: ~Escapable>(intersecting other: Delta<T>) -> Delta<(Element, T)>? {
		switch self {
		case .source(let s1):
			guard let s2 = other.source else {
				return nil
			}
			return .source((s1, s2))
		case .target(let t1):
			guard let t2 = other.target else {
				return nil
			}
			return .target((t1, t2))
		case .pair(let s1, let t1):
			switch other {
			case .source(let s2):
				return .source((s1, s2))
			case .target(let t2):
				return .target((t1, t2))
			case .pair(source: let s2, target: let t2):
				return .pair(source: (s1, s2), target: (t1, t2))
			}
		}
	}
	
	/// Returns a new delta composed of the elements of the deltas, limited to the sides all deltas have in common.
	///
	/// The returned delta has elements for those sides for which `self` and all `other` deltas have elements.
	/// Otherwise, when no side of `self` is covered by all `other` deltas, `nil` is returned.
	@_disfavoredOverload
	@inlinable
	public func composed<each T>(
		intersecting other: repeat Delta<each T>,
	) -> Delta<(Element, repeat each T)>? where Element: Escapable {
		switch self {
		case .source(let s):
			for delta in repeat each other {
				if case .target(_) = delta {
					return nil
				}
			}
			return .source((s, unsafe repeat (each other).source.unsafelyUnwrapped))
		case .target(let t):
			for delta in repeat each other {
				if case .source(_) = delta {
					return nil
				}
			}
			return .target((t, unsafe repeat (each other).target.unsafelyUnwrapped))
		case .pair(let s, let t):
			var hasSource = true
			var hasTarget = true
			
			for delta in repeat each other {
				switch delta {
				case .source(_):
					if !hasSource {
						return nil
					}
					hasTarget = false
				case .target(_):
					if !hasTarget {
						return nil
					}
					hasSource = false
				case .pair(source: _, target: _):
					continue
				}
			}
			
			if hasSource {
				if hasTarget {
					return .pair(
						source: (s, unsafe repeat (each other).source.unsafelyUnwrapped),
						target: (t, unsafe repeat (each other).target.unsafelyUnwrapped))
				}
				else {
					return .source((s, unsafe repeat (each other).source.unsafelyUnwrapped))
				}
			}
			else {
				return .target((t, unsafe repeat (each other).target.unsafelyUnwrapped))
			}
		}
	}
}

extension Delta {
	#if !$Embedded
	/// Returns a delta containing the results of mapping the given closure over the delta’s elements.
	///
	/// In the pair case, both elements are transformed concurrently.
	@available(macOS 10.15, iOS 13, tvOS 13, visionOS 1, watchOS 6, *)
	@inlinable
	public func asyncMap<E, T>(
		_ transform: @Sendable (Element) async throws(E) -> T,
	) async throws(E) -> Delta<T> where Element: Sendable {
		switch self {
		case .source(let source):
			return .source(try await transform(source))
		case .target(let target):
			return .target(try await transform(target))
		case .pair(let source, let target):
			do {
				async let transformedSource = transform(source)
				async let transformedTarget = transform(target)
				return try await .pair(source: transformedSource, target: transformedTarget)
			}
			catch let error as E {
				throw error
			}
			catch {
				preconditionFailure()
			}
		}
	}
	
	/// Returns a delta containing the results of mapping the given closure over the delta’s elements, or `nil`, if the closure returns `nil` for all elements.
	///
	/// In the pair case, both elements are transformed concurrently.
	@available(macOS 10.15, iOS 13, tvOS 13, visionOS 1, watchOS 6, *)
	@inlinable
	public func asyncMapAny<E, T>(
		_ transform: @Sendable (Element) async throws(E) -> T?,
	) async throws(E) -> Delta<T>? where Element: Sendable {
		switch self {
		case .source(let source):
			guard let source = try await transform(source) else {
				return nil
			}
			return .source(source)
		case .target(let target):
			guard let target = try await transform(target) else {
				return nil
			}
			return .target(target)
		case .pair(let source, let target):
			do {
				async let source = transform(source)
				async let target = transform(target)
				
				if let source = try await source {
					if let target = try await target {
						return .pair(source: source, target: target)
					}
					else {
						return .source(source)
					}
				}
				else if let target = try await target {
					return .target(target)
				}
				else {
					return nil
				}
			}
			catch let error as E {
				throw error
			}
			catch {
				preconditionFailure()
			}
		}
	}
	
	/// Returns a delta containing the results of mapping the given closure over the delta’s elements, or `nil`, if the closure returns `nil` for any element.
	///
	/// In the pair case, both elements are transformed concurrently.
	@available(macOS 10.15, iOS 13, tvOS 13, visionOS 1, watchOS 6, *)
	@inlinable
	public func asyncMapAll<E, T>(
		_ transform: @Sendable (Element) async throws(E) -> T?,
	) async throws(E) -> Delta<T>? where Element: Sendable {
		switch self {
		case .source(let source):
			guard let source = try await transform(source) else {
				return nil
			}
			return .source(source)
		case .target(let target):
			guard let target = try await transform(target) else {
				return nil
			}
			return .target(target)
		case .pair(let source, let target):
			do {
				async let source = transform(source)
				async let target = transform(target)
				guard let source = try await source,
				      let target = try await target else {
					return nil
				}
				return .pair(source: source, target: target)
			}
			catch let error as E {
				throw error
			}
			catch {
				preconditionFailure()
			}
		}
	}
	#endif
}

// MARK: - Basic Protocols

extension Delta: Sendable where Element: Sendable & ~Copyable & ~Escapable {}

extension Delta: BitwiseCopyable where Element: BitwiseCopyable & ~Escapable {}

extension Delta: Equatable where Element: Equatable & ~Copyable & ~Escapable {
	@inlinable
	public static func == (lhs: borrowing Self, rhs: borrowing Self) -> Bool {
		switch lhs {
		case .source(let s1):
			switch rhs {
			case .source(let s2): s1 == s2
			default: false
			}
		case .target(let t1):
			switch rhs {
			case .target(let t2): t1 == t2
			default: false
			}
		case .pair(let s1, let t1):
			switch rhs {
			case .pair(let s2, let t2): s1 == s2 && t1 == t2
			default: false
			}
		}
	}
	
	/// Returns whether the delta is of the pair case with the source element equal to the target element.
	///
	/// Whether this is an identity delta is determined using the equality of `Equatable`, not reference identity (`===`).
	///
	/// A source delta or target delta always returns `false`.
	///
	/// ### Examples
	///
	/// ```swift
	/// let delta = Delta.identity(5)
	/// assert(delta.isIdentity())
	/// ```
	///
	/// ```swift
	/// let delta = Delta.pair(source: 5, target: 5)
	/// assert(delta.isIdentity())
	/// ```
	///
	/// ```swift
	/// let delta = Delta.target(5)
	/// assert(!delta.isIdentity())
	/// ```
	@inlinable
	public func isIdentity() -> Bool {
		switch self {
		case .source(_):
			false
		case .target(_):
			false
		case .pair(source: let source, target: let target):
			source == target
		}
	}
}

extension Delta: Hashable where Element: Hashable & ~Copyable & ~Escapable {}

// MARK: - String Convertible

extension Delta: CustomStringConvertible where Element: CustomStringConvertible {
	public var description: String {
		switch self {
		case .source(let source):
			"\(source.description)|"
		case .target(let target):
			"|\(target.description)"
		case .pair(let source, let target):
			"\(source.description)|\(target.description)"
		}
	}
}

extension Delta: CustomDebugStringConvertible {
	public var debugDescription: String {
		var result = "Delta("
		#if !$Embedded
		switch self {
		case .source(let source):
			result += "source: "
			debugPrint(source, terminator: "", to: &result)
		case .target(let target):
			result += "target: "
			debugPrint(target, terminator: "", to: &result)
		case .pair(let source, let target):
			result += "source: "
			debugPrint(source, terminator: "", to: &result)
			result += ", target: "
			debugPrint(target, terminator: "", to: &result)
		}
		#else
		"cannot print source/target in embedded Swift".write(to: &result)
		#endif
		result += ")"
		return result
	}
}

// MARK: - Codable

#if !$Embedded
extension Delta where Element: ~Copyable {
	public enum CodingKeys: String, CodingKey {
		case source = "a"
		case target = "b"
	}
}

// MARK: Encodable

extension Delta: Encodable where Element: Encodable {
	public func encode(to encoder: any Encoder) throws {
		switch self {
		case .source(let source):
			var container = encoder.container(keyedBy: CodingKeys.self)
			try container.encode(source, forKey: .source)
		case .target(let target):
			var container = encoder.container(keyedBy: CodingKeys.self)
			try container.encode(target, forKey: .target)
		case .pair(let source, let target):
			var container = encoder.container(keyedBy: CodingKeys.self)
			try container.encode(source, forKey: .source)
			try container.encode(target, forKey: .target)
		}
	}
}

#if TraitFoundation
import Foundation

@available(macOS 12, iOS 15, tvOS 15, visionOS 1, watchOS 8, *)
extension Delta: EncodableWithConfiguration where Element: EncodableWithConfiguration {
	public typealias EncodingConfiguration = Element.EncodingConfiguration
	
	public func encode(to encoder: any Encoder, configuration: Element.EncodingConfiguration) throws {
		switch self {
		case .source(let source):
			var container = encoder.container(keyedBy: CodingKeys.self)
			try container.encode(source, forKey: .source, configuration: configuration)
		case .target(let target):
			var container = encoder.container(keyedBy: CodingKeys.self)
			try container.encode(target, forKey: .target, configuration: configuration)
		case .pair(let source, let target):
			var container = encoder.container(keyedBy: CodingKeys.self)
			try container.encode(source, forKey: .source, configuration: configuration)
			try container.encode(target, forKey: .target, configuration: configuration)
		}
	}
}
#endif

// MARK: Decodable

extension Delta: Decodable where Element: Decodable {
	public init(from decoder: any Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		let source = try container.decodeIfPresent(Element.self, forKey: .source)
		let target = try container.decodeIfPresent(Element.self, forKey: .target)
		
		if let source, let target {
			self = .pair(source: source, target: target)
		}
		else if let source {
			self = .source(source)
		}
		else if let target {
			self = .target(target)
		}
		else {
			throw DecodingError.dataCorrupted(DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "No source or target value."))
		}
	}
}

#if TraitFoundation
import Foundation

@available(macOS 12, iOS 15, tvOS 15, visionOS 1, watchOS 8, *)
extension Delta: DecodableWithConfiguration where Element: DecodableWithConfiguration {
	public typealias DecodingConfiguration = Element.DecodingConfiguration
	
	public init(from decoder: any Decoder, configuration: Element.DecodingConfiguration) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		let source = try container.decodeIfPresent(Element.self, forKey: .source, configuration: configuration)
		let target = try container.decodeIfPresent(Element.self, forKey: .target, configuration: configuration)
		
		if let source, let target {
			self = .pair(source: source, target: target)
		}
		else if let source {
			self = .source(source)
		}
		else if let target {
			self = .target(target)
		}
		else {
			throw DecodingError.dataCorrupted(DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "No source or target value."))
		}
	}
}
#endif
#endif

// MARK: - Collection

extension Delta where Element: ~Copyable & ~Escapable {
	public typealias Index = _DeltaIndex
	
	/// A delta is never empty as it always has either 1 or 2 elements.
	@inlinable
	public var isEmpty: Bool {
		false
	}
	
	/// The number of elements in the delta.
	///
	/// The value is always either 1 or 2.
	@inlinable
	public var count: Int {
		switch self {
		case .source(_): 1
		case .target(_): 1
		case .pair(source: _, target: _): 2
		}
	}
	
	@inlinable
	public var underestimatedCount: Int {
		self.count
	}
	
	@inlinable
	public var startIndex: Index {
		switch self {
		case .source(_): .source
		case .target(_): .target
		case .pair(source: _, target: _): .source
		}
	}
	
	@inlinable
	public var endIndex: Index {
		switch self {
		case .source(_): .target
		case .target(_): .sentinel
		case .pair(source: _, target: _): .sentinel
		}
	}
	
	@inlinable
	public func index(after i: Index) -> Index {
		i.successor
	}
	
	@inlinable
	public func index(before i: Index) -> Index {
		i.predecessor
	}
	
	@_disfavoredOverload
	@inlinable
	public subscript(position: Index) -> Element {
		@_lifetime(copy self)
		_read {
			switch self {
			case .source(let source):
				precondition(position == .source, "index out of bounds")
				yield source
			case .target(let target):
				precondition(position == .target, "index out of bounds")
				yield target
			case .pair(let source, let target):
				switch position {
				case .source: yield source
				case .target: yield target
				default: preconditionFailure("index out of bounds")
				}
			}
		}
	}
}

extension Delta where Element: ~Escapable {
	@_disfavoredOverload
	@inlinable
	public subscript(position: Index) -> Element {
		switch position {
		case .source:
			if let source {
				return source
			}
		case .target:
			if let target {
				return target
			}
		default:
			break
		}
		preconditionFailure("index out of bounds")
	}
	
	@inlinable
	public subscript(bounds: Range<Index>) -> SubSequence {
		guard bounds.lowerBound != bounds.upperBound else {
			return .empty(bounds.lowerBound)
		}
		switch (bounds.lowerBound, bounds.upperBound) {
		case (.source, .target):
			guard let source = self.source else {
				preconditionFailure("range out of bounds")
			}
			return .delta(.source(source))
		case (.target, .sentinel):
			guard let target = self.target else {
				preconditionFailure("range out of bounds")
			}
			return .delta(.target(target))
		case (.source, .sentinel):
			guard case .pair(source: let source, target: let target) = self else {
				preconditionFailure("range out of bounds")
			}
			return .delta(.pair(source: source, target: target))
		default:
			preconditionFailure("invalid range")
		}
	}
	
	@inlinable
	public subscript(unbounded: UnboundedRange) -> SubSequence {
		.delta(self)
	}
}

extension Delta: RandomAccessCollection {
	public typealias Iterator = _DeltaIterator<Element>
	
	@inlinable
	public func makeIterator() -> Iterator {
		Iterator(base: .delta(self), index: self.startIndex)
	}
}
