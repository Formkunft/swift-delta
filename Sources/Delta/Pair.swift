//
//  Copyright 2026 Florian Pircher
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

/// A type representing both a source and a target element.
@frozen
public struct Pair<Element: ~Copyable & ~Escapable>: ~Copyable, ~Escapable {
	/// The type of the elements.
	public typealias Element = Element
	
	/// A source element.
	public var source: Element
	/// A target element.
	public var target: Element
	
	/// Creates a pair.
	@inlinable
	@_lifetime(copy source, copy target)
	public init(source: consuming Element, target: consuming Element) {
		self.source = source
		self.target = target
	}
}

extension Pair where Element: ~Copyable & ~Escapable {
	/// Creates a pair when `source` is non-`nil`; otherwise, returns `nil`.
	@inlinable
	@_lifetime(copy source, copy target)
	public init?(source: consuming Element?, target: consuming Element) {
		guard let source else {
			return nil
		}
		self.init(source: source, target: target)
	}
	
	/// Creates a pair when `target` is non-`nil`; otherwise, returns `nil`.
	@inlinable
	@_lifetime(copy source, copy target)
	public init?(source: consuming Element, target: consuming Element?) {
		guard let target else {
			return nil
		}
		self.init(source: source, target: target)
	}
	
	/// Creates a pair when both elements are non-`nil`; otherwise, returns `nil`.
	@inlinable
	@_lifetime(copy source, copy target)
	public init?(source: consuming Element?, target: consuming Element?) {
		guard let source, let target else {
			return nil
		}
		self.init(source: source, target: target)
	}
	
	/// Returns a pair with the source and target elements, in the pair case; otherwise, `nil`.
	@inlinable
	public init?(_ delta: consuming Delta<Element>) {
		switch consume delta {
		case .source(_):
			return nil
		case .target(_):
			return nil
		case .pair(source: let source, target: let target):
			self = Pair(source: source, target: target)
		}
	}
	
	/// Returns a pair with the optional source and target elements of the delta.
	///
	/// ``Delta/Delta/compacted()`` acts as an inverse to this initializer.
	@inlinable
	public init<T: ~Copyable & ~Escapable>(expanding delta: consuming Delta<T>) where Element == T? {
		switch consume delta {
		case .source(let source):
			self = Pair(source: source, target: nil)
		case .target(let target):
			self = Pair(source: nil, target: target)
		case .pair(source: let source, target: let target):
			self = Pair(source: source, target: target)
		}
	}
	
	/// Accesses the element at the specified side.
	@inlinable
	public subscript(_ side: Delta.Side) -> Element {
		@_lifetime(copy self)
		_read {
			switch side {
			case .source: yield self.source
			case .target: yield self.target
			}
		}
	}
	
	/// Swaps the source and target sides of the pair in place.
	@inlinable
	public mutating func reverse() {
		self = (consume self).reversed()
	}
	
	/// Returns a pair with the source and target sides swapped.
	@inlinable
	public consuming func reversed() -> Pair {
		Pair(source: self.target, target: self.source)
	}
	
	/// Returns a pair containing the results of mapping the given closure over the pair’s elements.
	@inlinable
	@_lifetime(copy self)
	public consuming func map<E, T: ~Copyable & ~Escapable>(
		_ transform: @_lifetime(copy element) (_ element: consuming Element) throws(E) -> T,
	) throws(E) -> Pair<T> {
		Pair<T>(
			source: try transform(self.source),
			target: try transform(self.target))
	}
	
	/// Returns a delta containing the results of mapping the given closure over the pair’s elements, or `nil`, if the closure returns `nil` for both elements.
	@inlinable
	@_lifetime(copy self)
	public consuming func mapAny<E, T: ~Copyable & ~Escapable>(
		_ transform: @_lifetime(copy element) (_ element: consuming Element) throws(E) -> T?,
	) throws(E) -> Delta<T>? {
		let source = try transform(self.source)
		let target = try transform(self.target)
		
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
	
	/// Returns a pair containing the results of mapping the given closure over the pair’s elements, or `nil`, if the closure returns `nil` for any element.
	///
	/// Instead of passing the identity function, `{ $0 }`, consider using the equivalent ``compacted()`` instead.
	@inlinable
	@_lifetime(copy self)
	public consuming func mapAll<E, T: ~Copyable & ~Escapable>(
		_ transform: @_lifetime(copy element) (_ element: consuming Element) throws(E) -> T?,
	) throws(E) -> Pair<T>? {
		guard let source = try transform(self.source),
		      let target = try transform(self.target) else {
			return nil
		}
		return Pair<T>(source: source, target: target)
	}
	
	/// Returns a pair with non-optional elements or `nil`, if any of the elements is `nil`.
	///
	/// This is equivalent to ``mapAll(_:)`` with the identity function `{ $0 }` as its argument.
	@inlinable
	public consuming func compacted<T: ~Copyable & ~Escapable>() -> Pair<T>? where T? == Element {
		guard let source, let target else {
			return nil
		}
		return Pair<T>(source: source, target: target)
	}
	
	/// Applies a transformation to the elements in source–target order and returns the first non-`nil` result.
	///
	/// Returns `nil` when the transformation returns `nil` for both elements.
	@inlinable
	@_lifetime(copy self)
	public func firstNonNilMap<E, T: ~Copyable & ~Escapable>(
		_ transform: @_lifetime(copy element) (_ element: borrowing Element) throws(E) -> T?,
	) throws(E) -> T? {
		if let result = try transform(self.source) {
			result
		}
		else {
			try transform(self.target)
		}
	}
	
	/// Applies a transformation to the elements in target–source order and returns the first non-`nil` result.
	///
	/// Returns `nil` when the transformation returns `nil` for both elements.
	@inlinable
	@_lifetime(copy self)
	public func lastNonNilMap<E, T: ~Copyable & ~Escapable>(
		_ transform: @_lifetime(copy element) (_ element: borrowing Element) throws(E) -> T?,
	) throws(E) -> T? {
		if let result = try transform(self.target) {
			result
		}
		else {
			try transform(self.source)
		}
	}
	
	/// Returns a delta with the elements of `self` but the case of `other`.
	///
	/// Only the case and not the elements of `other` are considered.
	@inlinable
	@_lifetime(copy self)
	public consuming func subsetted(toSidesOf other: borrowing Delta<some ~Copyable & ~Escapable>) -> Delta<Element> {
		switch other {
		case .source(_):
			.source(self.source)
		case .target(_):
			.target(self.target)
		case .pair(source: _, target: _):
			.pair(source: self.source, target: self.target)
		}
	}
	
	/// Modifies the pair by providing mutable access to both sides using a function.
	///
	/// The function is first called for the source and then for the target element.
	@inlinable
	public mutating func update(
		_ code: (_ element: inout Element) -> (),
	) {
		code(&self.source)
		code(&self.target)
	}
	
	/// Modifies the pair by providing mutable access to both sides using a function.
	///
	/// The function is first called for the source and then for the target element.
	@inlinable
	public mutating func update(
		_ code: (_ element: inout Element, _ side: Delta.Side) -> (),
	) {
		code(&self.source, .source)
		code(&self.target, .target)
	}
	
	/// Returns whether a predicate is true given the source and target elements.
	///
	/// This is the inverse of `isChange` such that `isIdentity(by: { ... })` is equivalent to `!isChange(by: { !... })`.
	///
	/// - Parameter predicate: The return value of this function is returned by `isIdentity(by:)`.
	@inlinable
	public func isIdentity<E>(
		by predicate: (_ source: borrowing Element, _ target: borrowing Element) throws(E) -> Bool,
	) throws(E) -> Bool {
		try predicate(self.source, self.target)
	}
	
	/// Returns whether the source and target elements differ according to a predicate.
	///
	/// This is the inverse of ``isIdentity(by:)`` such that `isChange(by: { ... })` is equivalent to `!isIdentity(by: { !... })`.
	///
	/// - Parameter predicate: The return value of this function is returned by `isChange(by:)`.
	@inlinable
	public func isChange<E>(
		by predicate: (_ source: borrowing Element, _ target: borrowing Element) throws(E) -> Bool,
	) throws(E) -> Bool {
		try predicate(self.source, self.target)
	}
	
	/// Returns the result of processing an intermediate pair.
	///
	/// Within `intermediateContext`, `transform` must be called with an intermediate element.
	/// `intermediateContext` is called twice, once for the source element and once, nested in the first call, for the target element.
	/// An intermediate pair is created from these elements.
	/// `process` is passed this intermediate pair and its return value is in turn returned by this method.
	///
	/// This mapping to an intermediate pair is helpful in cases where regular mapping would violate the lifetime of an element.
	///
	/// For example, mapping a `Pair<[UInt8]>` to a `Pair<UnsafeRawBufferPointer>` is normally a programming error as the pointer is only valid for the duration of the closure’s execution:
	///
	/// ```swift
	/// let arrayPair = Pair<[UInt8]>(source: [0x00], target: [0x00, 0x01])
	/// let pointerPair = arrayPair.map { array in
	///     return array.withUnsafeBytes { $0 }
	/// }
	/// // processing `pointerPair` is a programming error:
	/// // not safe to use its elements outside `withUnsafeBytes`
	/// ```
	///
	/// Instead, use this method to safely map a pair to a pair with intermediate elements.
	///
	/// ```swift
	/// arrayPair.withIntermediate { array, transform in
	///     return array.withUnsafeBytes { transform($0) }
	/// } process: { pointerPair in
	///     // processing `pointerPair` here is OK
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
		process: (borrowing Pair<I>) throws(E) -> T,
	) throws(E) -> T {
		// `withoutActuallyEscaping` is needed to work around the Non-Escaping Parameter Call Restriction (NPCR) <https://github.com/swiftlang/swift-evolution/blob/main/proposals/0176-enforce-exclusive-access-to-memory.md#restrictions-on-recursive-uses-of-non-escaping-closures>
		try withoutActuallyEscaping(intermediateContext) { intermediateContext throws(E) in
			try intermediateContext(self.source) { sourceIntermediate throws(E) in
				try intermediateContext(self.target) { targetIntermediate throws(E) in
					try process(Pair<I>(source: sourceIntermediate, target: targetIntermediate))
				}
			}
		}
	}
}

// MARK: - Escapable & Copyable

extension Pair: Escapable where Element: ~Copyable & Escapable {}

extension Pair: Copyable where Element: Copyable & ~Escapable {
	/// Returns a pair where both the source and target share the same element.
	@inlinable
	public static func identity(_ element: Element) -> Self {
		Pair(source: element, target: element)
	}
	
	/// Returns the source and target element as a tuple.
	@inlinable
	public var elements: (source: Element, target: Element) {
		@_lifetime(copy self)
		get {
			(source: self.source, target: self.target)
		}
	}
	
	// Use a setter so a replacement span's lifetime is tracked on the pair.
	/// Accesses the element at the specified side.
	@inlinable
	public subscript(_ side: Delta.Side) -> Element {
		set {
			switch side {
			case .source:
				self.source = newValue
			case .target:
				self.target = newValue
			}
		}
		get {
			switch side {
			case .source:
				self.source
			case .target:
				self.target
			}
		}
	}
	
	/// Returns a new pair composed of the elements of the two pairs.
	@inlinable
	@_lifetime(copy self, copy other)
	public func composed<T: ~Escapable>(
		with other: Pair<T>,
	) -> Pair<(Element, T)> {
		Pair<(Element, T)>(
			source: (self.source, other.source),
			target: (self.target, other.target))
	}
}

extension Pair {
	/// Accesses the element at the specified side, allowing in-place mutation.
	@inlinable
	public subscript(_ side: Delta.Side) -> Element {
		get {
			switch side {
			case .source: self.source
			case .target: self.target
			}
		}
		_modify {
			switch side {
			case .source: yield &self.source
			case .target: yield &self.target
			}
		}
	}
	
	/// Returns a new pair composed of the elements of the pairs.
	@_disfavoredOverload
	@inlinable
	public func composed<each T>(
		with other: repeat Pair<each T>,
	) -> Pair<(Element, repeat each T)> {
		Pair<(Element, repeat each T)>(
			source: (self.source, repeat (each other).source),
			target: (self.target, repeat (each other).target))
	}
	
	#if !$Embedded
	/// Returns a pair containing the results of mapping the given closure over the pair’s elements.
	///
	/// Both elements are transformed concurrently.
	@available(macOS 10.15, iOS 13, tvOS 13, visionOS 1, watchOS 6, *)
	@inlinable
	public func asyncMap<E, T>(
		_ transform: @Sendable (Element) async throws(E) -> T,
	) async throws(E) -> Pair<T> where Element: Sendable {
		do {
			async let transformedSource = transform(self.source)
			async let transformedTarget = transform(self.target)
			return try await Pair<T>(source: transformedSource, target: transformedTarget)
		}
		catch let error as E {
			throw error
		}
		catch {
			preconditionFailure()
		}
	}
	
	/// Returns a delta containing the results of mapping the given closure over the pair’s elements, or `nil`, if the closure returns `nil` for both elements.
	///
	/// Both elements are transformed concurrently.
	@available(macOS 10.15, iOS 13, tvOS 13, visionOS 1, watchOS 6, *)
	@inlinable
	public func asyncMapAny<E, T>(
		_ transform: @Sendable (Element) async throws(E) -> T?,
	) async throws(E) -> Delta<T>? where Element: Sendable {
		do {
			async let source = transform(self.source)
			async let target = transform(self.target)
			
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
	
	/// Returns a pair containing the results of mapping the given closure over the pair’s elements, or `nil`, if the closure returns `nil` for any element.
	///
	/// Both elements are transformed concurrently.
	@available(macOS 10.15, iOS 13, tvOS 13, visionOS 1, watchOS 6, *)
	@inlinable
	public func asyncMapAll<E, T>(
		_ transform: @Sendable (Element) async throws(E) -> T?,
	) async throws(E) -> Pair<T>? where Element: Sendable {
		do {
			async let source = transform(self.source)
			async let target = transform(self.target)
			guard let source = try await source,
			      let target = try await target else {
				return nil
			}
			return Pair<T>(source: source, target: target)
		}
		catch let error as E {
			throw error
		}
		catch {
			preconditionFailure()
		}
	}
	#endif
}

// MARK: - Basic Protocols

extension Pair: Sendable where Element: Sendable & ~Copyable & ~Escapable {}

extension Pair: BitwiseCopyable where Element: BitwiseCopyable & ~Escapable {}

extension Pair: Equatable where Element: Equatable & ~Copyable & ~Escapable {
	/// Returns whether the source element is equal to the target element.
	///
	/// Whether this is an identity pair is determined using the equality of `Equatable`, not reference identity (`===`).
	@inlinable
	public func isIdentity() -> Bool {
		self.source == self.target
	}
}

extension Pair: Hashable where Element: Hashable & ~Copyable & ~Escapable {}

// MARK: - String Convertible

extension Pair: CustomStringConvertible where Element: CustomStringConvertible {
	public var description: String {
		"\(self.source.description)|\(self.target.description)"
	}
}

extension Pair: CustomDebugStringConvertible {
	public var debugDescription: String {
		#if !$Embedded
		var result = "Pair(source: "
		debugPrint(self.source, terminator: "", to: &result)
		result += ", target: "
		debugPrint(self.target, terminator: "", to: &result)
		result += ")"
		return result
		#else
		return "Pair(cannot print source/target in embedded Swift)"
		#endif
	}
}

// MARK: - Codable

#if !$Embedded
extension Pair where Element: ~Copyable {
	public enum CodingKeys: String, CodingKey {
		case source = "a"
		case target = "b"
	}
}

// MARK: Encodable

extension Pair: Encodable where Element: Encodable {}

#if TraitFoundation
import Foundation

@available(macOS 12, iOS 15, tvOS 15, visionOS 1, watchOS 8, *)
extension Pair: EncodableWithConfiguration where Element: EncodableWithConfiguration {
	public typealias EncodingConfiguration = Element.EncodingConfiguration
	
	public func encode(to encoder: any Encoder, configuration: Element.EncodingConfiguration) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(self.source, forKey: .source, configuration: configuration)
		try container.encode(self.target, forKey: .target, configuration: configuration)
	}
}
#endif

// MARK: Decodable

extension Pair: Decodable where Element: Decodable {}

#if TraitFoundation
import Foundation

@available(macOS 12, iOS 15, tvOS 15, visionOS 1, watchOS 8, *)
extension Pair: DecodableWithConfiguration where Element: DecodableWithConfiguration {
	public typealias DecodingConfiguration = Element.DecodingConfiguration
	
	public init(from decoder: any Decoder, configuration: Element.DecodingConfiguration) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		let source = try container.decodeIfPresent(Element.self, forKey: .source, configuration: configuration)
		let target = try container.decodeIfPresent(Element.self, forKey: .target, configuration: configuration)
		
		guard let source, let target else {
			throw DecodingError.dataCorrupted(DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "No source or target value."))
		}
		
		self.init(source: source, target: target)
	}
}
#endif
#endif

// MARK: - Collection

extension Pair where Element: ~Copyable & ~Escapable {
	public typealias Index = _DeltaIndex
	public typealias SubSequence = Delta<Element>.SubSequence
	
	/// A pair is never empty as it always has 2 elements.
	@inlinable
	public var isEmpty: Bool {
		false
	}
	
	/// The number of elements in the pair.
	///
	/// The value is always 2.
	@inlinable
	public var count: Int {
		2
	}
	
	@inlinable
	public var underestimatedCount: Int {
		self.count
	}
	
	@inlinable
	public var startIndex: Index {
		.source
	}
	
	@inlinable
	public var endIndex: Index {
		.sentinel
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
			switch position {
			case .source: yield self.source
			case .target: yield self.target
			default: preconditionFailure("index out of bounds")
			}
		}
	}
}

extension Pair where Element: ~Escapable {
	@_disfavoredOverload
	@inlinable
	public subscript(position: Index) -> Element {
		switch position {
		case .source:
			self.source
		case .target:
			self.target
		default:
			preconditionFailure("index out of bounds")
		}
	}
	
	@inlinable
	public subscript(bounds: Range<Index>) -> SubSequence {
		guard bounds.lowerBound != bounds.upperBound else {
			return .empty(bounds.lowerBound)
		}
		switch (bounds.lowerBound, bounds.upperBound) {
		case (.source, .target):
			return .delta(.source(self.source))
		case (.target, .sentinel):
			return .delta(.target(self.target))
		case (.source, .sentinel):
			return .delta(.pair(source: self.source, target: self.target))
		default:
			preconditionFailure("invalid range")
		}
	}
	
	@inlinable
	public subscript(unbounded: UnboundedRange) -> SubSequence {
		.delta(Delta(self))
	}
}

extension Pair: RandomAccessCollection {
	public typealias Iterator = Delta<Element>.Iterator
	
	@inlinable
	public func makeIterator() -> Iterator {
		Iterator(base: .delta(Delta(self)), index: self.startIndex)
	}
}
