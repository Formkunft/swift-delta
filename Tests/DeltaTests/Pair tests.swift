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

import Testing
import Delta

#if TraitFoundation
import Foundation
#endif

@Suite
struct `Pair tests` {
	@Test func `init`() {
		let p = Pair(source: 3, target: 5)
		#expect(p.source == 3)
		#expect(p.target == 5)
	}
	
	@Test func `init both optional`() {
		let p1 = Pair(source: 3 as Int?, target: 5 as Int?)
		#expect(p1 != nil)
		#expect(p1!.source == 3)
		#expect(p1!.target == 5)
		
		let p2 = Pair(source: nil as Int?, target: 5 as Int?)
		#expect(p2 == nil)
		
		let p3 = Pair(source: 3 as Int?, target: nil as Int?)
		#expect(p3 == nil)
		
		let p4 = Pair(source: nil as Int?, target: nil as Int?)
		#expect(p4 == nil)
	}
	
	@Test func `init expanding delta`() {
		let p1 = Pair(expanding: .pair(source: 3, target: 5))
		#expect(p1.source == 3)
		#expect(p1.target == 5)
		
		let p2 = Pair(expanding: .source(3))
		#expect(p2.source == 3)
		#expect(p2.target == nil)
		
		let p3 = Pair(expanding: .target(5))
		#expect(p3.source == nil)
		#expect(p3.target == 5)
	}
	
	@Test func reversed() {
		let p = Pair(source: 3, target: 5).reversed()
		#expect(p.source == 5)
		#expect(p.target == 3)
	}
	
	@Test func reverse() {
		var p = Pair(source: 3, target: 5)
		p.reverse()
		#expect(p.source == 5)
		#expect(p.target == 3)
	}
	
	@Test func map() {
		let p = Pair(source: 3, target: 5).map { $0 * 2 }
		#expect(p.source == 6)
		#expect(p.target == 10)
	}
	
	@Test func `map any`() {
		// both non-nil
		let d1 = Pair(source: 3, target: 5).mapAny {
			if $0 > 0 { $0 - 1 } else { nil }
		}
		#expect(d1 == .pair(source: 2, target: 4))
		
		// source nil
		let d2 = Pair(source: 3, target: 5).mapAny {
			if $0 > 4 { $0 - 1 } else { nil }
		}
		#expect(d2 == .target(4))
		
		// target nil
		let d3 = Pair(source: 3, target: 5).mapAny {
			if $0 < 4 { $0 - 1 } else { nil }
		}
		#expect(d3 == .source(2))
		
		// both nil
		let d4 = Pair(source: 3, target: 5).mapAny {
			if $0 > 10 { $0 - 1 } else { nil }
		}
		#expect(d4 == nil)
	}
	
	@Test func `map all`() {
		// both non-nil
		let p1 = Pair(source: 3, target: 5).mapAll {
			if $0 > 0 { $0 - 1 } else { nil }
		}
		#expect(p1 != nil)
		#expect(p1!.source == 2)
		#expect(p1!.target == 4)
		
		// source nil
		let p2 = Pair(source: 3, target: 5).mapAll {
			if $0 > 4 { $0 - 1 } else { nil }
		}
		#expect(p2 == nil)
		
		// target nil
		let p3 = Pair(source: 3, target: 5).mapAll {
			if $0 < 4 { $0 - 1 } else { nil }
		}
		#expect(p3 == nil)
		
		// both nil
		let p4 = Pair(source: 3, target: 5).mapAll {
			if $0 > 10 { $0 - 1 } else { nil }
		}
		#expect(p4 == nil)
	}
	
	@Test func compacted() {
		// both non-nil
		let p1 = Pair<Int?>(source: 3, target: 5).compacted()
		#expect(p1 != nil)
		#expect(p1!.source == 3)
		#expect(p1!.target == 5)
		
		// source nil
		let p2 = Pair<Int?>(source: nil, target: 5).compacted()
		#expect(p2 == nil)
		
		// target nil
		let p3 = Pair<Int?>(source: 3, target: nil).compacted()
		#expect(p3 == nil)
		
		// both nil
		let p4 = Pair<Int?>(source: nil, target: nil).compacted()
		#expect(p4 == nil)
	}
	
	@Test func `first non-nil map`() {
		// both non-nil: returns source (first)
		#expect(Pair(source: "3", target: "5").firstNonNilMap(Int.init) == 3)
		// source nil, target non-nil: returns target
		#expect(Pair(source: "x", target: "5").firstNonNilMap(Int.init) == 5)
		// source non-nil, target nil: returns source
		#expect(Pair(source: "3", target: "y").firstNonNilMap(Int.init) == 3)
		// both nil
		#expect(Pair(source: "x", target: "y").firstNonNilMap(Int.init) == nil)
	}
	
	@Test func `last non-nil map`() {
		// both non-nil: returns target (last)
		#expect(Pair(source: "3", target: "5").lastNonNilMap(Int.init) == 5)
		// source nil, target non-nil: returns target
		#expect(Pair(source: "x", target: "5").lastNonNilMap(Int.init) == 5)
		// source non-nil, target nil: returns source
		#expect(Pair(source: "3", target: "y").lastNonNilMap(Int.init) == 3)
		// both nil
		#expect(Pair(source: "x", target: "y").lastNonNilMap(Int.init) == nil)
	}
	
	@Test func subsetting() {
		let ds = Delta.source(0.3)
		let dt = Delta.target(0.5)
		let dp = Delta.pair(source: 0.3, target: 0.5)
		
		let pair = Pair(source: 3, target: 5)
		#expect(pair.subsetted(toSidesOf: ds) == .source(3))
		#expect(pair.subsetted(toSidesOf: dt) == .target(5))
		#expect(pair.subsetted(toSidesOf: dp) == .pair(source: 3, target: 5))
	}
	
	@Test func `is identity`() {
		let p1 = Pair.identity(5)
		#expect(p1.isIdentity { $0 == $1 })
		#expect(p1.isIdentity())
		
		let p2 = Pair(source: -5, target: 5)
		#expect(p2.isIdentity { abs($0) == abs($1) })
		#expect(!p2.isIdentity())
		
		let p3 = Pair(source: 3, target: 5)
		#expect(!p3.isIdentity())
	}
	
	@Test func `is change`() {
		let p1 = Pair.identity(5)
		#expect(!p1.isChange { $0 != $1 })
		
		let p2 = Pair(source: -5, target: 5)
		#expect(!p2.isChange { abs($0) != abs($1) })
		
		let p3 = Pair(source: 3, target: 5)
		#expect(p3.isChange { $0 != $1 })
	}
	
	@Test func `with intermediate`() {
		let pair = Pair<[UInt8]>(source: [0x00], target: [0x01, 0x02])
		#expect(pair.withIntermediate(bytes, process: { $0.map { $0.count } }) == [1, 2])
	}
	
	@Test func `with intermediate throwing`() {
		let pair = Pair<[UInt8]>(source: [0x00], target: [0x01, 0x02])
		
		#expect(throws: IntermediateError.self) {
			try pair.withIntermediate { element, transform throws(IntermediateError) in
				try transform(element.count)
			} process: { _ throws(IntermediateError) -> Int in
				throw IntermediateError()
			}
		}
		
		#expect(throws: IntermediateError.self) {
			try pair.withIntermediate { element, transform throws(IntermediateError) -> Int in
				guard element.count == 1 else {
					throw IntermediateError()
				}
				return try transform(element.count)
			} process: { pair throws(IntermediateError) -> Int in
				pair.source + pair.target
			}
		}
	}
	
	@Test func identity() {
		let p = Pair.identity(5)
		#expect(p.source == 5)
		#expect(p.target == 5)
	}
	
	@Test func delta() {
		let p = Pair(source: 3, target: 5)
		#expect(Delta(p) == .pair(source: 3, target: 5))
	}
	
	@Test func elements() {
		let p = Pair(source: 3, target: 5)
		let (source, target) = p.elements
		#expect(source == 3)
		#expect(target == 5)
	}
	
	@Test func `subscript side get`() {
		let p = Pair(source: 3, target: 5)
		#expect(p[.source] == 3)
		#expect(p[.target] == 5)
	}
	
	@Test func `subscript side set`() {
		var p = Pair(source: 3, target: 5)
		
		p[.source] = 7
		#expect(p[.source] == 7)
		#expect(p[.target] == 5)
		
		p[.target] = 9
		#expect(p[.source] == 7)
		#expect(p[.target] == 9)
	}
	
	@Test func `side subscript preserves unique storage during mutation`() {
		final class Storage {}
		var pair = Pair(source: Storage(), target: Storage())
		for side in [DeltaSide.source, .target] {
			let unique = isKnownUniquelyReferenced(&pair[side])
			#expect(unique)
		}
	}
	
	@Test func compose() {
		let p = Pair(source: 3, target: 5)
			.composed(with: .init(source: 7, target: 9))
		#expect(p.source == (3, 7))
		#expect(p.target == (5, 9))
	}
	
	@Test func `compose multiple`() {
		let p = Pair(source: 3, target: 5)
			.composed(with: .init(source: 7, target: 9), .init(source: 11, target: 13))
		#expect(p.source == (3, 7, 11))
		#expect(p.target == (5, 9, 13))
	}
	
	@Test func `async map`() async {
		let p = await Pair(source: 3, target: 5).asyncMap { $0 * 2 }
		#expect(p.source == 6)
		#expect(p.target == 10)
	}
	
	@Test func `async map any`() async {
		// both non-nil
		let d1 = await Pair(source: 3, target: 5).asyncMapAny {
			if $0 > 0 { $0 - 1 } else { nil }
		}
		#expect(d1 == .pair(source: 2, target: 4))
		
		// source nil
		let d2 = await Pair(source: 3, target: 5).asyncMapAny {
			if $0 > 4 { $0 - 1 } else { nil }
		}
		#expect(d2 == .target(4))
		
		// target nil
		let d3 = await Pair(source: 3, target: 5).asyncMapAny {
			if $0 < 4 { $0 - 1 } else { nil }
		}
		#expect(d3 == .source(2))
		
		// both nil
		let d4 = await Pair(source: 3, target: 5).asyncMapAny {
			if $0 > 10 { $0 - 1 } else { nil }
		}
		#expect(d4 == nil)
	}
	
	@Test func `async map all`() async {
		// both non-nil
		let p1 = await Pair(source: 3, target: 5).asyncMapAll {
			if $0 > 0 { $0 - 1 } else { nil }
		}
		#expect(p1 != nil)
		#expect(p1!.source == 2)
		#expect(p1!.target == 4)
		
		// source nil
		let p2 = await Pair(source: 3, target: 5).asyncMapAll {
			if $0 > 4 { $0 - 1 } else { nil }
		}
		#expect(p2 == nil)
		
		// target nil
		let p3 = await Pair(source: 3, target: 5).asyncMapAll {
			if $0 < 4 { $0 - 1 } else { nil }
		}
		#expect(p3 == nil)
		
		// both nil
		let p4 = await Pair(source: 3, target: 5).asyncMapAll {
			if $0 > 10 { $0 - 1 } else { nil }
		}
		#expect(p4 == nil)
	}
	
	#if TraitFoundation
	@Test func encoding() throws {
		let encoder = JSONEncoder()
		encoder.outputFormatting = .sortedKeys
		
		let jsonData = try encoder.encode(Pair(source: 3, target: 5))
		let json = String(decoding: jsonData, as: UTF8.self)
		#expect(json == #"{"a":3,"b":5}"#)
	}
	
	@Test func decoding() throws {
		let decoder = JSONDecoder()
		
		let jsonData = Data(#"{"a":3,"b":5}"#.utf8)
		let pair = try decoder.decode(Pair<Int>.self, from: jsonData)
		#expect(pair.source == 3)
		#expect(pair.target == 5)
		
		let jsonDataMissing = Data(#"{"a":3}"#.utf8)
		#expect(throws: DecodingError.self, performing: { try decoder.decode(Pair<Int>.self, from: jsonDataMissing) })
		
		let jsonDataEmpty = Data("{}".utf8)
		#expect(throws: DecodingError.self, performing: { try decoder.decode(Pair<Int>.self, from: jsonDataEmpty) })
	}
	#endif
	
	@Test func sequence() {
		let p = Pair(source: 3, target: 5)
		#expect(Array(p) == [3, 5])
	}
	
	@Test func collection() {
		let p = Pair(source: 3, target: 5)
		#expect(p.first == 3)
		#expect(p[p.startIndex] == 3)
		#expect(p[p.index(after: p.startIndex)] == 5)
	}
	
	@Test func `distance to`() {
		let p = Pair(source: 3, target: 5)
		#expect(p.startIndex.distance(to: p.endIndex) == 2)
		#expect(p.endIndex.distance(to: p.startIndex) == -2)
		#expect(p.startIndex.distance(to: p.index(after: p.startIndex)) == 1)
	}
	
	@Test func `bidirectional collection`() {
		let p = Pair(source: 3, target: 5)
		#expect(p.last == 5)
		#expect(p[p.index(before: p.endIndex)] == 5)
		#expect(p[p.index(before: p.index(before: p.endIndex))] == 3)
	}
	
	@Test func subsequence() {
		let p = Pair(source: 3, target: 5)
		let tests = [
			(p.startIndex ..< p.startIndex, []),
			(p.endIndex ..< p.endIndex, []),
			(p.startIndex ..< p.index(after: p.startIndex), [3]),
			(p.index(after: p.startIndex) ..< p.endIndex, [5]),
			(p.startIndex ..< p.endIndex, [3, 5]),
		]
		for (range, elements) in tests {
			#expect(p[range].elementsEqual(elements))
			#expect(p[range][range].elementsEqual(elements))
			#expect(p[range][range][range].elementsEqual(elements))
		}
		#expect(p[...].elementsEqual([3, 5]))
		#expect(p[...][...].elementsEqual([3, 5]))
		#expect(p[...][...][...].elementsEqual([3, 5]))
	}
	
	@available(anyAppleOS 26, *)
	@Test func `raw spans`() {
		let source: [UInt8] = [1]
		let target: [UInt8] = [2, 3]
		var pair = Pair<RawSpan>(source: source.span.bytes, target: target.span.bytes)
		pair.reverse()
		#expect(pair[.source].byteCount == 2)
		#expect(pair.elements.target.byteCount == 1)
		
		let delta = Delta(pair)
		#expect(Pair(delta)?.source.byteCount == 2)
		let composed = delta.composed(subsetting: pair.reversed())
		#expect(composed.first.0.byteCount == 2)
		#expect(composed.first.1.byteCount == 1)
	}
	
	@available(anyAppleOS 26, *)
	@Test func `map typed spans to raw spans`() {
		let source: [UInt8] = [1]
		let target: [UInt8] = [2, 3]
		let spans = Pair(source: source.span, target: target.span)
		let bytes: Pair<RawSpan> = spans.map { $0.bytes }
		#expect(bytes.map { $0.byteCount } == Pair(source: 1, target: 2))
		let last = bytes.lastNonNilMap { $0 }
		#expect(last?.byteCount == 2)
	}
	
	@available(anyAppleOS 26, *)
	@Test func `noncopyable mutable spans`() {
		var source = [1]
		var target = [2]
		do {
			let pair = Pair(source: source.mutableSpan, target: target.mutableSpan)
			var delta = Delta(pair)
			delta.update { $0[0] += 1 }
		}
		#expect(source == [2])
		#expect(target == [3])
	}
	
	@available(anyAppleOS 26, *)
	@Test func `borrow pair and delta elements`() {
		var source = [1]
		var target = [2, 3]
		let pair = Pair(source: source.mutableSpan, target: target.mutableSpan)
		#expect(pair[.source][0] == 1)
		#expect(pair[.target][1] == 3)
		#expect(pair[pair.startIndex].count == 1)
		#expect(pair[pair.index(before: pair.endIndex)].count == 2)
		
		let delta = Delta(pair)
		#expect(delta.first[0] == 1)
		#expect(delta.last[1] == 3)
	}
}
