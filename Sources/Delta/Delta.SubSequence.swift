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

extension Delta where Element: ~Copyable & ~Escapable {
	public enum SubSequence: ~Copyable, ~Escapable {
		case empty(Index)
		case delta(Delta)
	}
}

extension Delta.SubSequence: Escapable where Element: ~Copyable & Escapable {}

extension Delta.SubSequence: Copyable where Element: Copyable & ~Escapable {
	/// Returns the source and target element as a tuple.
	@inlinable
	public var elements: (source: Element?, target: Element?) {
		@_lifetime(copy self)
		get {
			switch self {
			case .empty(_):
				(nil, nil)
			case .delta(let delta):
				delta.elements
			}
		}
	}
}

// MARK: - Collection

extension Delta.SubSequence where Element: ~Copyable & ~Escapable {
	public typealias Index = Delta.Index
	public typealias SubSequence = Self
	
	@inlinable
	public var isEmpty: Bool {
		switch self {
		case .empty: true
		case .delta(_): false
		}
	}
	
	@inlinable
	public var count: Int {
		switch self {
		case .empty(_): 0
		case .delta(let delta): delta.count
		}
	}
	
	@inlinable
	public var underestimatedCount: Int {
		self.count
	}
	
	@inlinable
	public var startIndex: Index {
		switch self {
		case .empty(let index):
			index
		case .delta(let delta):
			delta.startIndex
		}
	}
	
	@inlinable
	public var endIndex: Index {
		switch self {
		case .empty(let index):
			index
		case .delta(let delta):
			delta.endIndex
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
	
	@inlinable
	public subscript(position: Index) -> Element {
		@_lifetime(copy self)
		_read {
			switch self {
			case .empty:
				preconditionFailure("index out of bounds")
			case .delta(let delta):
				yield delta[position]
			}
		}
	}
	
	@inlinable
	public subscript(unbounded: UnboundedRange) -> SubSequence {
		@_lifetime(copy self)
		_read {
			yield self
		}
	}
}

extension Delta.SubSequence where Element: ~Escapable {
	@inlinable
	public subscript(position: Index) -> Element {
		guard case .delta(let delta) = self else {
			preconditionFailure("index out of bounds")
		}
		return delta[position]
	}
	
	@inlinable
	public subscript(bounds: Range<Index>) -> SubSequence {
		switch self {
		case .empty(let index):
			guard index == bounds.lowerBound && index == bounds.upperBound else {
				preconditionFailure("range out of bounds")
			}
			return self
		case .delta(let delta):
			return delta[bounds]
		}
	}
}

extension Delta.SubSequence: RandomAccessCollection {
	public typealias Iterator = Delta<Element>.Iterator
	
	@inlinable
	public func makeIterator() -> Iterator {
		Iterator(base: self, index: self.startIndex)
	}
}
