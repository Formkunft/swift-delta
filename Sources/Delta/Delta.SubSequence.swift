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

extension Delta {
	public enum SubSequence {
		case empty(Index)
		case delta(Delta)
	}
}

extension Delta.SubSequence {
	/// Returns the source and target element as a tuple.
	@inlinable
	public var elements: (source: Element?, target: Element?) {
		switch self {
		case .empty(_):
			(nil, nil)
		case .delta(let delta):
			delta.elements
		}
	}
}

extension Delta.SubSequence: RandomAccessCollection {
	public typealias Index = Delta.Index
	public typealias SubSequence = Self
	public typealias Iterator = Delta<Element>.Iterator
	
	@inlinable
	public func makeIterator() -> Iterator {
		Iterator(base: self, index: self.startIndex)
	}
	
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
			switch delta {
			case .source(_): .source
			case .target(_): .target
			case .pair(source: _, target: _): .source
			}
		}
	}
	
	@inlinable
	public var endIndex: Index {
		switch self {
		case .empty(let index):
			index
		case .delta(let delta):
			switch delta {
			case .source(_): .target
			case .target(_): .sentinel
			case .pair(source: _, target: _): .sentinel
			}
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
	
	@inlinable
	public subscript(unbounded: UnboundedRange) -> SubSequence {
		self
	}
}
