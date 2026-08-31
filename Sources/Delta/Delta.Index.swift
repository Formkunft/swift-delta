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
	public typealias Index = _DeltaIndex
}

public struct _DeltaIndex: Hashable, Sendable, BitwiseCopyable {
	@usableFromInline
	let rawValue: Int8
	
	@usableFromInline
	init(rawValue: Int8) {
		self.rawValue = rawValue
	}
	
	/// The index of the source element.
	@inlinable
	public static var source: Self { Self(rawValue: 0) }
	/// The index of the target element.
	@inlinable
	public static var target: Self { Self(rawValue: 1) }
	/// The index past the target element.
	@inlinable
	public static var sentinel: Self { Self(rawValue: 2) }
	
	@inlinable
	public static func == (lhs: Self, rhs: Self) -> Bool {
		lhs.rawValue == rhs.rawValue
	}
	
	@inlinable
	public var successor: Self {
		switch self {
		case .source:
			.target
		case .target:
			.sentinel
		default:
			preconditionFailure("index overflow")
		}
	}
	
	@inlinable
	public var predecessor: Self {
		switch self {
		case .target:
			.source
		case .sentinel:
			.target
		default:
			preconditionFailure("index underflow")
		}
	}
}

extension _DeltaIndex: Comparable {
	@inlinable
	public static func < (lhs: Self, rhs: Self) -> Bool {
		lhs.rawValue < rhs.rawValue
	}
}

extension _DeltaIndex: Strideable {
	public typealias Stride = Int
	
	@inlinable
	public func distance(to other: Delta.Index) -> Stride {
		Int(other.rawValue - self.rawValue)
	}
	
	@inlinable
	public func advanced(by n: Stride) -> Delta.Index {
		let rawValue = self.rawValue + Int8(n)
		precondition(rawValue >= 0 && rawValue <= 2, "index out of bounds")
		return Self(rawValue: rawValue)
	}
}

