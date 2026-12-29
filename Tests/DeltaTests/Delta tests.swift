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

import Testing
import Delta

#if TraitFoundation
import Foundation
#endif

@Suite
struct `Delta tests` {
	@Test func `init source target`() {
		let d = Delta(source: 1, target: 2)
		#expect(d == .pair(source: 1, target: 2))
	}
	
	@Test func `init optional source`() {
		let d1 = Delta(source: nil as Int?, target: 2)
		#expect(d1 == .target(2))
		
		let d2 = Delta(source: 1 as Int?, target: 2)
		#expect(d2 == .pair(source: 1, target: 2))
	}
	
	@Test func `init optional target`() {
		let d1 = Delta(source: 1, target: nil as Int?)
		#expect(d1 == .source(1))
		
		let d2 = Delta(source: 1, target: 2 as Int?)
		#expect(d2 == .pair(source: 1, target: 2))
	}
	
	@Test func `init both optional`() {
		let d1 = Delta(source: nil as Int?, target: nil as Int?)
		#expect(d1 == nil)
		
		let d2 = Delta(source: 1 as Int?, target: nil as Int?)
		#expect(d2 == .source(1))
		
		let d3 = Delta(source: nil as Int?, target: 2 as Int?)
		#expect(d3 == .target(2))
		
		let d4 = Delta(source: 1 as Int?, target: 2 as Int?)
		#expect(d4 == .pair(source: 1, target: 2))
	}
	
	@Test func reversed() {
		#expect(Delta.source(3).reversed() == .target(3))
		#expect(Delta.target(5).reversed() == .source(5))
		#expect(Delta.pair(source: 3, target: 5).reversed() == .pair(source: 5, target: 3))
	}
	
	@Test func reverse() {
		var d1 = Delta.source(3)
		d1.reverse()
		#expect(d1 == .target(3))
		
		var d2 = Delta.target(5)
		d2.reverse()
		#expect(d2 == .source(5))
		
		var d3 = Delta.pair(source: 3, target: 5)
		d3.reverse()
		#expect(d3 == .pair(source: 5, target: 3))
	}
	
	@Test func `first non-nil map`() {
		let d1 = Delta.source(3)
		#expect(d1.firstNonNilMap({ "\($0)" }) == "3")
		#expect(d1.firstNonNilMap({ _ -> String? in nil }) == nil)
		
		let d2 = Delta.target(5)
		#expect(d2.firstNonNilMap({ "\($0)" }) == "5")
		#expect(d2.firstNonNilMap({ _ -> String? in nil }) == nil)
		
		let d3 = Delta.pair(source: 3, target: 5)
		// both non-nil: returns source (first)
		#expect(d3.firstNonNilMap({ "\($0)" }) == "3")
		// source nil, target non-nil: returns target
		#expect(d3.firstNonNilMap({ $0 > 4 ? "\($0)" : nil }) == "5")
		// source non-nil, target nil: returns source
		#expect(d3.firstNonNilMap({ $0 < 4 ? "\($0)" : nil }) == "3")
		// both nil
		#expect(d3.firstNonNilMap({ _ -> String? in nil }) == nil)
	}
	
	@Test func `last non-nil map`() {
		let d1 = Delta.source(3)
		#expect(d1.lastNonNilMap({ "\($0)" }) == "3")
		#expect(d1.lastNonNilMap({ _ -> String? in nil }) == nil)
		
		let d2 = Delta.target(5)
		#expect(d2.lastNonNilMap({ "\($0)" }) == "5")
		#expect(d2.lastNonNilMap({ _ -> String? in nil }) == nil)
		
		let d3 = Delta.pair(source: 3, target: 5)
		// both non-nil: returns target (last)
		#expect(d3.lastNonNilMap({ "\($0)" }) == "5")
		// target nil, source non-nil: returns source
		#expect(d3.lastNonNilMap({ $0 < 4 ? "\($0)" : nil }) == "3")
		// target non-nil, source nil: returns target
		#expect(d3.lastNonNilMap({ $0 > 4 ? "\($0)" : nil }) == "5")
		// both nil
		#expect(d3.lastNonNilMap({ _ -> String? in nil }) == nil)
	}
	
	@Test func resolve() {
		let element1 = Delta.source(3).resolve(favoring: .source)
		#expect(element1 == 3)
		
		let element2 = Delta.source(3).resolve(favoring: .target)
		#expect(element2 == 3)
		
		let element3 = Delta.target(5).resolve(favoring: .source)
		#expect(element3 == 5)
		
		let element4 = Delta.target(5).resolve(favoring: .target)
		#expect(element4 == 5)
		
		let element5 = Delta.pair(source: 3, target: 5).resolve(favoring: .source)
		#expect(element5 == 3)
		
		let element6 = Delta.pair(source: 3, target: 5).resolve(favoring: .target)
		#expect(element6 == 5)
	}
	
	@Test func coalesce() {
		let element1 = Delta.source(3).coalesce { $0 + $1 }
		#expect(element1 == 3)
		
		let element2 = Delta.target(5).coalesce { $0 + $1 }
		#expect(element2 == 5)
		
		let element3 = Delta.pair(source: 3, target: 5).coalesce { $0 + $1 }
		#expect(element3 == 8)
	}
	
	@Test func subsetting() {
		let ds = Delta.source(0.3)
		let dt = Delta.target(0.5)
		let dp = Delta.pair(source: 0.3, target: 0.5)
		
		let d1 = Delta.source(3)
		#expect(d1.subsetted(toSidesOf: ds) == .source(3))
		#expect(d1.subsetted(toSidesOf: dt) == nil)
		#expect(d1.subsetted(toSidesOf: dp) == nil)
		
		let d2 = Delta.target(5)
		#expect(d2.subsetted(toSidesOf: ds) == nil)
		#expect(d2.subsetted(toSidesOf: dt) == .target(5))
		#expect(d2.subsetted(toSidesOf: dp) == nil)
		
		let d3 = Delta.pair(source: 3, target: 5)
		#expect(d3.subsetted(toSidesOf: ds) == .source(3))
		#expect(d3.subsetted(toSidesOf: dt) == .target(5))
		#expect(d3.subsetted(toSidesOf: dp) == .pair(source: 3, target: 5))
	}
	
	@Test func compose() {
		let delta1 = Delta.source(3).composed(with: .source(5))
		#expect(delta1 != nil)
		#expect(delta1!.source! == (3, 5))
		
		let delta2 = Delta.source(3).composed(with: .source("some string"))
		#expect(delta2 != nil)
		#expect(delta2!.source! == (3, "some string"))
		
		let delta3 = Delta.source(3).composed(with: .target(3))
		#expect(delta3 == nil)
		
		let delta4 = Delta.source(3).composed(with: .pair(source: 3, target: 3))
		#expect(delta4 == nil)
		
		let delta5 = Delta.target(3).composed(with: .source(3))
		#expect(delta5 == nil)
		
		let delta6 = Delta.pair(source: 3, target: 3).composed(with: .source(3))
		#expect(delta6 == nil)
	}
	
	@Test func `compose multiple`() {
		let delta1 = Delta.source(3).composed(with: .source(5), .source(7))
		#expect(delta1 != nil)
		#expect(delta1!.source! == (3, 5, 7))
		
		let delta2 = Delta.source(3).composed(with: .source("some string"), .source([3.14, 1.41]))
		#expect(delta2 != nil)
		#expect(delta2!.source! == (3, "some string", [3.14, 1.41]))
		
		let delta3 = Delta.source(3).composed(with: .source(3), .target(3))
		#expect(delta3 == nil)
		
		let delta4 = Delta.source(3).composed(with: .target(3), .source(3))
		#expect(delta4 == nil)
		
		let delta5 = Delta.source(3).composed(with: .source(3), .pair(source: 3, target: 3))
		#expect(delta5 == nil)
		
		let delta6 = Delta.source(3).composed(with: .pair(source: 3, target: 3), .source(3))
		#expect(delta6 == nil)
		
		let delta7 = Delta.target(3).composed(with: .target(3), .source(3))
		#expect(delta7 == nil)
		
		let delta8 = Delta.target(3).composed(with: .source(3), .target(3))
		#expect(delta8 == nil)
		
		let delta9 = Delta.pair(source: 3, target: 3).composed(with: .pair(source: 3, target: 3), .source(3))
		#expect(delta9 == nil)
		
		let delta10 = Delta.pair(source: 3, target: 3).composed(with: .source(3), .pair(source: 3, target: 3))
		#expect(delta10 == nil)
	}
	
	@Test func `compose subsetting`() {
		let delta1 = Delta.source(3).composed(subsetting: .source(5))
		#expect(delta1 != nil)
		#expect(delta1!.source! == (3, 5))
		
		let delta2 = Delta.source(3).composed(subsetting: .source("some string"))
		#expect(delta2 != nil)
		#expect(delta2!.source! == (3, "some string"))
		
		// pair covers the source side
		let delta3 = Delta.source(3).composed(subsetting: .pair(source: 5, target: 7))
		#expect(delta3 != nil)
		#expect(delta3!.source! == (3, 5))
		
		let delta4 = Delta.source(3).composed(subsetting: .target(5))
		#expect(delta4 == nil)
		
		let delta5 = Delta.target(3).composed(subsetting: .target(5))
		#expect(delta5 != nil)
		#expect(delta5!.target! == (3, 5))
		
		// pair covers the target side
		let delta6 = Delta.target(3).composed(subsetting: .pair(source: 5, target: 7))
		#expect(delta6 != nil)
		#expect(delta6!.target! == (3, 7))
		
		let delta7 = Delta.target(3).composed(subsetting: .source(5))
		#expect(delta7 == nil)
		
		let delta8 = Delta.pair(source: 3, target: 5).composed(subsetting: .pair(source: 7, target: 11))
		#expect(delta8 != nil)
		#expect(delta8!.source! == (3, 7))
		#expect(delta8!.target! == (5, 11))
		
		// a pair is not covered by a single side
		let delta9 = Delta.pair(source: 3, target: 5).composed(subsetting: .source(7))
		#expect(delta9 == nil)
		
		let delta10 = Delta.pair(source: 3, target: 5).composed(subsetting: .target(7))
		#expect(delta10 == nil)
		
		let delta11 = Delta.pair(source: 3, target: 5).composed(subsetting: Delta.identity(7))
		#expect(delta11 != nil)
		#expect(delta11!.source! == (3, 7))
		#expect(delta11!.target! == (5, 7))
	}
	
	@Test func `compose subsetting multiple`() {
		let delta1 = Delta.source(3).composed(subsetting: .source(5), .source(7))
		#expect(delta1 != nil)
		#expect(delta1!.source! == (3, 5, 7))
		
		let delta2 = Delta.source(3).composed(subsetting: .source("some string"), .source([3.14, 1.41]))
		#expect(delta2 != nil)
		#expect(delta2!.source! == (3, "some string", [3.14, 1.41]))
		
		// pairs cover the source side
		let delta3 = Delta.source(3).composed(subsetting: .source(5), .pair(source: 7, target: 11))
		#expect(delta3 != nil)
		#expect(delta3!.source! == (3, 5, 7))
		
		let delta4 = Delta.source(3).composed(subsetting: .pair(source: 5, target: 7), .pair(source: 11, target: 13))
		#expect(delta4 != nil)
		#expect(delta4!.source! == (3, 5, 11))
		
		let delta5 = Delta.source(3).composed(subsetting: .source(5), .target(7))
		#expect(delta5 == nil)
		
		let delta6 = Delta.source(3).composed(subsetting: .target(5), .source(7))
		#expect(delta6 == nil)
		
		let delta7 = Delta.target(3).composed(subsetting: .target(5), .target(7))
		#expect(delta7 != nil)
		#expect(delta7!.target! == (3, 5, 7))
		
		// pairs cover the target side
		let delta8 = Delta.target(3).composed(subsetting: .target(5), .pair(source: 7, target: 11))
		#expect(delta8 != nil)
		#expect(delta8!.target! == (3, 5, 11))
		
		let delta9 = Delta.target(3).composed(subsetting: .target(5), .source(7))
		#expect(delta9 == nil)
		
		let delta10 = Delta.target(3).composed(subsetting: .source(5), .target(7))
		#expect(delta10 == nil)
		
		let delta11 = Delta.pair(source: 3, target: 5).composed(subsetting: .pair(source: 7, target: 11), .pair(source: 13, target: 17))
		#expect(delta11 != nil)
		#expect(delta11!.source! == (3, 7, 13))
		#expect(delta11!.target! == (5, 11, 17))
		
		// a pair is not covered by a single side
		let delta12 = Delta.pair(source: 3, target: 5).composed(subsetting: .pair(source: 7, target: 11), .source(13))
		#expect(delta12 == nil)
		
		let delta13 = Delta.pair(source: 3, target: 5).composed(subsetting: .target(7), .pair(source: 11, target: 13))
		#expect(delta13 == nil)
	}
	
	@Test func `compose subsetting pair`() {
		// a pair covers every side, so the result is never nil
		let delta1 = Delta.source(3).composed(subsetting: Pair(source: 5, target: 7))
		#expect(delta1.source! == (3, 5))
		
		let delta2 = Delta.target(3).composed(subsetting: Pair(source: 5, target: 7))
		#expect(delta2.target! == (3, 7))
		
		let delta3 = Delta.pair(source: 3, target: 5).composed(subsetting: Pair(source: 7, target: 11))
		#expect(delta3.source! == (3, 7))
		#expect(delta3.target! == (5, 11))
		
		let delta4 = Delta.source(3).composed(subsetting: Pair(source: "some string", target: "other string"))
		#expect(delta4.source! == (3, "some string"))
	}
	
	@Test func `compose subsetting pair multiple`() {
		let delta1 = Delta.source(3).composed(subsetting: Pair(source: 5, target: 7), Pair(source: 11, target: 13))
		#expect(delta1.source! == (3, 5, 11))
		
		let delta2 = Delta.target(3).composed(subsetting: Pair(source: 5, target: 7), Pair(source: 11, target: 13))
		#expect(delta2.target! == (3, 7, 13))
		
		let delta3 = Delta.pair(source: 3, target: 5).composed(subsetting: Pair(source: 7, target: 11), Pair(source: 13, target: 17))
		#expect(delta3.source! == (3, 7, 13))
		#expect(delta3.target! == (5, 11, 17))
		
		let delta4 = Delta.source(3).composed(subsetting: Pair(source: "some string", target: "other string"), Pair(source: [3.14], target: [1.41]))
		#expect(delta4.source! == (3, "some string", [3.14]))
	}
	
	@Test func `compose intersecting`() {
		let delta1 = Delta.source(3).composed(intersecting: .source(5))
		#expect(delta1 != nil)
		#expect(delta1!.source! == (3, 5))
		
		let delta2 = Delta.source(3).composed(intersecting: .source("some string"))
		#expect(delta2 != nil)
		#expect(delta2!.source! == (3, "some string"))
		
		let delta3 = Delta.source(3).composed(intersecting: .pair(source: 5, target: 7))
		#expect(delta3 != nil)
		#expect(delta3!.source! == (3, 5))
		
		// no side in common
		let delta4 = Delta.source(3).composed(intersecting: .target(5))
		#expect(delta4 == nil)
		
		let delta5 = Delta.target(3).composed(intersecting: .target(5))
		#expect(delta5 != nil)
		#expect(delta5!.target! == (3, 5))
		
		let delta6 = Delta.target(3).composed(intersecting: .pair(source: 5, target: 7))
		#expect(delta6 != nil)
		#expect(delta6!.target! == (3, 7))
		
		// no side in common
		let delta7 = Delta.target(3).composed(intersecting: .source(5))
		#expect(delta7 == nil)
		
		let delta8 = Delta.pair(source: 3, target: 5).composed(intersecting: .pair(source: 7, target: 11))
		#expect(delta8 != nil)
		#expect(delta8!.source! == (3, 7))
		#expect(delta8!.target! == (5, 11))
		
		// a pair is narrowed down to the side of the other delta
		let delta9 = Delta.pair(source: 3, target: 5).composed(intersecting: .source(7))
		#expect(delta9 != nil)
		#expect(delta9!.source! == (3, 7))
		#expect(delta9!.target == nil)
		
		let delta10 = Delta.pair(source: 3, target: 5).composed(intersecting: .target(7))
		#expect(delta10 != nil)
		#expect(delta10!.target! == (5, 7))
		#expect(delta10!.source == nil)
	}
	
	@Test func `compose intersecting multiple`() {
		let delta1 = Delta.source(3).composed(intersecting: .source(5), .source(7))
		#expect(delta1 != nil)
		#expect(delta1!.source! == (3, 5, 7))
		
		let delta2 = Delta.source(3).composed(intersecting: .source("some string"), .source([3.14, 1.41]))
		#expect(delta2 != nil)
		#expect(delta2!.source! == (3, "some string", [3.14, 1.41]))
		
		let delta3 = Delta.source(3).composed(intersecting: .pair(source: 5, target: 7), .source(11))
		#expect(delta3 != nil)
		#expect(delta3!.source! == (3, 5, 11))
		
		// no side in common
		let delta4 = Delta.source(3).composed(intersecting: .source(5), .target(7))
		#expect(delta4 == nil)
		
		let delta5 = Delta.target(3).composed(intersecting: .target(5), .pair(source: 7, target: 11))
		#expect(delta5 != nil)
		#expect(delta5!.target! == (3, 5, 11))
		
		// no side in common
		let delta6 = Delta.target(3).composed(intersecting: .pair(source: 5, target: 7), .source(11))
		#expect(delta6 == nil)
		
		let delta7 = Delta.pair(source: 3, target: 5).composed(intersecting: .pair(source: 7, target: 11), .pair(source: 13, target: 17))
		#expect(delta7 != nil)
		#expect(delta7!.source! == (3, 7, 13))
		#expect(delta7!.target! == (5, 11, 17))
		
		// a pair is narrowed down to the sides shared by all deltas
		let delta8 = Delta.pair(source: 3, target: 5).composed(intersecting: .pair(source: 7, target: 11), .source(13))
		#expect(delta8 != nil)
		#expect(delta8!.source! == (3, 7, 13))
		#expect(delta8!.target == nil)
		
		let delta9 = Delta.pair(source: 3, target: 5).composed(intersecting: .target(7), .pair(source: 11, target: 13))
		#expect(delta9 != nil)
		#expect(delta9!.target! == (5, 7, 13))
		#expect(delta9!.source == nil)
		
		let delta10 = Delta.pair(source: 3, target: 5).composed(intersecting: .source(7), .source(11))
		#expect(delta10 != nil)
		#expect(delta10!.source! == (3, 7, 11))
		#expect(delta10!.target == nil)
		
		// no side in common
		let delta11 = Delta.pair(source: 3, target: 5).composed(intersecting: .source(7), .target(11))
		#expect(delta11 == nil)
		
		let delta12 = Delta.pair(source: 3, target: 5).composed(intersecting: .target(7), .source(11))
		#expect(delta12 == nil)
	}
	
	@Test func map() {
		let delta1 = Delta.source(3).map { $0 * 2 }
		#expect(delta1 == .source(6))
		
		let delta2 = Delta.target(5).map { $0 + 1 }
		#expect(delta2 == .target(6))
		
		let delta3 = Delta.pair(source: 3, target: 5).map { $0 - 1 }
		#expect(delta3 == .pair(source: 2, target: 4))
	}
	
	@Test func `async map`() async {
		let delta1 = await Delta.source(3).asyncMap { $0 * 2 }
		#expect(delta1 == .source(6))
		
		let delta2 = await Delta.target(5).asyncMap { $0 + 1 }
		#expect(delta2 == .target(6))
		
		let delta3 = await Delta.pair(source: 3, target: 5).asyncMap { $0 - 1 }
		#expect(delta3 == .pair(source: 2, target: 4))
	}
	
	@Test func `map any`() {
		let delta1 = Delta.source(3).mapAny {
			if $0 > 0 { $0 * 2 } else { nil }
		}
		#expect(delta1 == .source(6))
		
		let delta2 = Delta.source(3).mapAny {
			if $0 > 10 { $0 + 2 } else { nil }
		}
		#expect(delta2 == nil)
		
		let delta3 = Delta.target(5).mapAny {
			if $0 > 0 { $0 + 1 } else { nil }
		}
		#expect(delta3 == .target(6))
		
		let delta4 = Delta.target(5).mapAny {
			if $0 > 10 { $0 + 1 } else { nil }
		}
		#expect(delta4 == nil)
		
		let delta5 = Delta.pair(source: 3, target: 5).mapAny {
			if $0 > 0 { $0 - 1 } else { nil }
		}
		#expect(delta5 == .pair(source: 2, target: 4))
		
		let delta6 = Delta.pair(source: 3, target: 5).mapAny {
			if $0 > 4 { $0 - 1 } else { nil }
		}
		#expect(delta6 == .target(4))
		
		let delta7 = Delta.pair(source: 3, target: 5).mapAny {
			if $0 < 4 { $0 - 1 } else { nil }
		}
		#expect(delta7 == .source(2))
		
		let delta8 = Delta.pair(source: 3, target: 5).mapAny {
			if $0 > 10 { $0 - 1 } else { nil }
		}
		#expect(delta8 == nil)
	}
	
	@Test func `async map any`() async {
		let delta1 = await Delta.source(3).asyncMapAny {
			if $0 > 0 { $0 * 2 } else { nil }
		}
		#expect(delta1 == .source(6))
		
		let delta2 = await Delta.source(3).asyncMapAny {
			if $0 > 10 { $0 + 2 } else { nil }
		}
		#expect(delta2 == nil)
		
		let delta3 = await Delta.target(5).asyncMapAny {
			if $0 > 0 { $0 + 1 } else { nil }
		}
		#expect(delta3 == .target(6))
		
		let delta4 = await Delta.target(5).asyncMapAny {
			if $0 > 10 { $0 + 1 } else { nil }
		}
		#expect(delta4 == nil)
		
		let delta5 = await Delta.pair(source: 3, target: 5).asyncMapAny {
			if $0 > 0 { $0 - 1 } else { nil }
		}
		#expect(delta5 == .pair(source: 2, target: 4))
		
		let delta6 = await Delta.pair(source: 3, target: 5).asyncMapAny {
			if $0 > 4 { $0 - 1 } else { nil }
		}
		#expect(delta6 == .target(4))
		
		let delta7 = await Delta.pair(source: 3, target: 5).asyncMapAny {
			if $0 < 4 { $0 - 1 } else { nil }
		}
		#expect(delta7 == .source(2))
		
		let delta8 = await Delta.pair(source: 3, target: 5).asyncMapAny {
			if $0 > 10 { $0 - 1 } else { nil }
		}
		#expect(delta8 == nil)
	}
	
	@Test func `map all`() {
		let delta1 = Delta.source(3).mapAll {
			if $0 > 0 { $0 * 2 } else { nil }
		}
		#expect(delta1 == .source(6))
		
		let delta2 = Delta.source(3).mapAll {
			if $0 > 10 { $0 + 2 } else { nil }
		}
		#expect(delta2 == nil)
		
		let delta3 = Delta.target(5).mapAll {
			if $0 > 0 { $0 + 1 } else { nil }
		}
		#expect(delta3 == .target(6))
		
		let delta4 = Delta.target(5).mapAll {
			if $0 > 10 { $0 + 1 } else { nil }
		}
		#expect(delta4 == nil)
		
		let delta5 = Delta.pair(source: 3, target: 5).mapAll {
			if $0 > 0 { $0 - 1 } else { nil }
		}
		#expect(delta5 == .pair(source: 2, target: 4))
		
		let delta6 = Delta.pair(source: 3, target: 5).mapAll {
			if $0 > 4 { $0 - 1 } else { nil }
		}
		#expect(delta6 == nil)
		
		let delta7 = Delta.pair(source: 3, target: 5).mapAll {
			if $0 < 4 { $0 - 1 } else { nil }
		}
		#expect(delta7 == nil)
		
		let delta8 = Delta.pair(source: 3, target: 5).mapAll {
			if $0 > 10 { $0 - 1 } else { nil }
		}
		#expect(delta8 == nil)
	}
	
	@Test func compacted() {
		// source
		#expect(Delta.source(3 as Int?).compacted() == .source(3))
		#expect(Delta.source(nil as Int?).compacted() == nil)
		
		// target
		#expect(Delta.target(5 as Int?).compacted() == .target(5))
		#expect(Delta.target(nil as Int?).compacted() == nil)
		
		// pair: both non-nil
		#expect(Delta.pair(source: 3 as Int?, target: 5 as Int?).compacted() == .pair(source: 3, target: 5))
		// pair: source nil
		#expect(Delta.pair(source: nil as Int?, target: 5 as Int?).compacted() == .target(5))
		// pair: target nil
		#expect(Delta.pair(source: 3 as Int?, target: nil as Int?).compacted() == .source(3))
		// pair: both nil
		#expect(Delta.pair(source: nil as Int?, target: nil as Int?).compacted() == nil)
	}
	
	@Test func `async map all`() async {
		let delta1 = await Delta.source(3).asyncMapAll {
			if $0 > 0 { $0 * 2 } else { nil }
		}
		#expect(delta1 == .source(6))
		
		let delta2 = await Delta.source(3).asyncMapAll {
			if $0 > 10 { $0 + 2 } else { nil }
		}
		#expect(delta2 == nil)
		
		let delta3 = await Delta.target(5).asyncMapAll {
			if $0 > 0 { $0 + 1 } else { nil }
		}
		#expect(delta3 == .target(6))
		
		let delta4 = await Delta.target(5).asyncMapAll {
			if $0 > 10 { $0 + 1 } else { nil }
		}
		#expect(delta4 == nil)
		
		let delta5 = await Delta.pair(source: 3, target: 5).asyncMapAll {
			if $0 > 0 { $0 - 1 } else { nil }
		}
		#expect(delta5 == .pair(source: 2, target: 4))
		
		let delta6 = await Delta.pair(source: 3, target: 5).asyncMapAll {
			if $0 > 4 { $0 - 1 } else { nil }
		}
		#expect(delta6 == nil)
		
		let delta7 = await Delta.pair(source: 3, target: 5).asyncMapAll {
			if $0 < 4 { $0 - 1 } else { nil }
		}
		#expect(delta7 == nil)
		
		let delta8 = await Delta.pair(source: 3, target: 5).asyncMapAll {
			if $0 > 10 { $0 - 1 } else { nil }
		}
		#expect(delta8 == nil)
	}
	
	@Test func `equality with noncopyable nonescapable elements`() {
		enum Value: ~Copyable, ~Escapable, Equatable {
			case a
			case b
		}
		
		func checkEquality<T: Equatable & ~Copyable & ~Escapable>(
			_ lhs: borrowing T, _ rhs: borrowing T, expected: Bool,
			sourceLocation: SourceLocation = #_sourceLocation,
		) {
			let result = lhs == rhs
			#expect(result == expected, sourceLocation: sourceLocation)
		}
		
		let source = Delta<Value>.source(.a)
		let target = Delta<Value>.target(.a)
		let pair = Delta<Value>.pair(source: .a, target: .b)
		
		checkEquality(source, .source(.a), expected: true)
		checkEquality(source, .source(.b), expected: false)
		checkEquality(target, .target(.a), expected: true)
		checkEquality(target, .target(.b), expected: false)
		checkEquality(pair, .pair(source: .a, target: .b), expected: true)
		checkEquality(pair, .pair(source: .b, target: .b), expected: false)
		checkEquality(pair, .pair(source: .a, target: .a), expected: false)
		checkEquality(source, target, expected: false)
		checkEquality(target, pair, expected: false)
		checkEquality(pair, source, expected: false)
		let isIdentity = pair.isIdentity()
		#expect(!isIdentity)
	}
	
	@Test func `is identity`() {
		let delta1 = Delta.identity(5)
		#expect(delta1.isIdentity { $0 == $1 })
		
		let delta2 = Delta.pair(source: -5, target: 5)
		#expect(delta2.isIdentity { abs($0) == abs($1) })
		
		let delta3 = Delta.target(5)
		#expect(!delta3.isIdentity { $0 == $1 })
		
		let delta4 = Delta.identity(5)
		#expect(delta4.isIdentity())
		
		let delta5 = Delta.pair(source: 5, target: 5)
		#expect(delta5.isIdentity())
		
		let delta6 = Delta.target(5)
		#expect(!delta6.isIdentity())
	}
	
	@Test func `is change`() {
		let delta1 = Delta.source(3)
		#expect(delta1.isChange { $0 != $1 })
		
		let delta2 = Delta.pair(source: -5, target: 5)
		#expect(delta2.isChange { $0 != $1 })
		
		let delta3 = Delta.pair(source: -5, target: 5)
		#expect(!delta3.isChange { abs($0) != abs($1) })
	}
	
	@Test func `with intermediate`() {
		let delta1 = Delta<[UInt8]>.source([0x00, 0x01, 0x02])
		#expect(delta1.withIntermediate(bytes, process: { $0.map { $0.count } }) == [3])
		
		let delta2 = Delta<[UInt8]>.target([0x00, 0x01, 0x02])
		#expect(delta2.withIntermediate(bytes, process: { $0.map { $0.count } }) == [3])
		
		let delta3 = Delta<[UInt8]>.pair(source: [0x00], target: [0x01, 0x02])
		#expect(delta3.withIntermediate(bytes, process: { $0.map { $0.count } }) == [1, 2])
	}
	
	@Test func `with intermediate throwing`() {
		let delta = Delta<[UInt8]>.pair(source: [0x00], target: [0x01, 0x02])
		
		#expect(throws: IntermediateError.self) {
			try delta.withIntermediate { element, transform throws(IntermediateError) in
				try transform(element.count)
			} process: { _ throws(IntermediateError) -> Int in
				throw IntermediateError()
			}
		}
		
		#expect(throws: IntermediateError.self) {
			try delta.withIntermediate { element, transform throws(IntermediateError) -> Int in
				guard element.count == 1 else {
					throw IntermediateError()
				}
				return try transform(element.count)
			} process: { delta throws(IntermediateError) -> Int in
				delta.first
			}
		}
	}
	
	@Test func elements() {
		let (source1, target1) = Delta.source(3).elements
		#expect(source1 == 3)
		#expect(target1 == nil)
		
		let (source2, target2) = Delta.target(5).elements
		#expect(source2 == nil)
		#expect(target2 == 5)
		
		let (source3, target3) = Delta.pair(source: 3, target: 5).elements
		#expect(source3 == 3)
		#expect(target3 == 5)
	}
	
	@Test func `first and last`() {
		let d1 = Delta.source(3)
		#expect(d1.first == 3)
		#expect(d1.last == 3)
		
		let d2 = Delta.target(5)
		#expect(d2.first == 5)
		#expect(d2.last == 5)
		
		let d3 = Delta.pair(source: 3, target: 5)
		#expect(d3.first == 3)
		#expect(d3.last == 5)
	}
	
	#if TraitFoundation
	@Test func encoding() async throws {
		let encoder = JSONEncoder()
		encoder.outputFormatting = .sortedKeys
		
		let jsonDataDeleted = try encoder.encode(Delta.source(3))
		let jsonDeleted = String(decoding: jsonDataDeleted, as: UTF8.self)
		#expect(jsonDeleted == #"{"a":3}"#)
		
		let jsonDataAdded = try encoder.encode(Delta.target(5))
		let jsonAdded = String(decoding: jsonDataAdded, as: UTF8.self)
		#expect(jsonAdded == #"{"b":5}"#)
		
		let jsonDataModified = try encoder.encode(Delta.pair(source: 3, target: 5))
		let jsonModified = String(decoding: jsonDataModified, as: UTF8.self)
		#expect(jsonModified == #"{"a":3,"b":5}"#)
	}
	
	@Test func decoding() async throws {
		let decoder = JSONDecoder()
		
		let jsonDataDeleted = Data(#"{"a":3}"#.utf8)
		let deltaDeleted = try decoder.decode(Delta<Int>.self, from: jsonDataDeleted)
		#expect(deltaDeleted == .source(3))
		
		let jsonDataAdded = Data(#"{"b":5}"#.utf8)
		let deltaAdded = try decoder.decode(Delta<Int>.self, from: jsonDataAdded)
		#expect(deltaAdded == .target(5))
		
		let jsonDataModified = Data(#"{"a":3,"b":5}"#.utf8)
		let deltaModified = try decoder.decode(Delta<Int>.self, from: jsonDataModified)
		#expect(deltaModified == .pair(source: 3, target: 5))
		
		let jsonDataEmpty = Data("{}".utf8)
		#expect(throws: DecodingError.self, performing: { try decoder.decode(Delta<Int>.self, from: jsonDataEmpty) })
	}
	#endif
	
	@Test func sequence() {
		let d1 = Delta.source(3)
		#expect(Array(d1) == [3])
		
		let d2 = Delta.target(5)
		#expect(Array(d2) == [5])
		
		let d3 = Delta.pair(source: 3, target: 5)
		#expect(Array(d3) == [3, 5])
		#expect(d3.starts(with: d1))
	}
	
	@Test func collection() {
		let d1 = Delta.source(3)
		#expect(d1.first == 3)
		#expect(d1[d1.startIndex] == 3)
		
		let d2 = Delta.target(5)
		#expect(d2.first == 5)
		#expect(d2[d2.startIndex] == 5)
		
		let d3 = Delta.pair(source: 3, target: 5)
		#expect(d3.first == 3)
		#expect(d3[d3.startIndex] == 3)
		#expect(d3[d3.index(after: d3.startIndex)] == 5)
	}
	
	@Test func `distance to`() {
		let d1 = Delta.source(3)
		#expect(d1.startIndex.distance(to: d1.endIndex) == 1)
		#expect(d1.endIndex.distance(to: d1.startIndex) == -1)
		
		let d2 = Delta.target(5)
		#expect(d2.startIndex.distance(to: d2.endIndex) == 1)
		#expect(d2.endIndex.distance(to: d2.startIndex) == -1)
		
		let d3 = Delta.pair(source: 3, target: 5)
		#expect(d3.startIndex.distance(to: d3.endIndex) == 2)
		#expect(d3.endIndex.distance(to: d3.startIndex) == -2)
		#expect(d3.startIndex.distance(to: d3.index(after: d3.startIndex)) == 1)
	}
	
	@Test func `bidirectional collection`() {
		let d1 = Delta.source(3)
		#expect(d1.last == 3)
		#expect(d1[d1.index(before: d1.endIndex)] == 3)
		
		let d2 = Delta.target(5)
		#expect(d2.last == 5)
		#expect(d2[d2.index(before: d2.endIndex)] == 5)
		
		let d3 = Delta.pair(source: 3, target: 5)
		#expect(d3.last == 5)
		#expect(d3[d3.index(before: d3.endIndex)] == 5)
		#expect(d3[d3.index(before: d3.index(before: d3.endIndex))] == 3)
	}
	
	@Test func subsequence() {
		let d1 = Delta.source(3)
		let t1: [(Range<Delta.Index>, (Int?, Int?))] = [
			(d1.startIndex ..< d1.startIndex, (nil, nil)),
			(d1.endIndex ..< d1.endIndex, (nil, nil)),
			(d1.startIndex ..< d1.endIndex, (3, nil)),
		]
		for (range, elements) in t1 {
			#expect(d1[range].elements == elements)
			#expect(d1[range][range].elements == elements)
			#expect(d1[range][range][range].elements == elements)
		}
		#expect(d1[...].elements == (3, nil))
		#expect(d1[...][...].elements == (3, nil))
		#expect(d1[...][...][...].elements == (3, nil))
		
		let d2 = Delta.target(5)
		let t2: [(Range<Delta.Index>, (Int?, Int?))] = [
			(d2.startIndex ..< d2.startIndex, (nil, nil)),
			(d2.endIndex ..< d2.endIndex, (nil, nil)),
			(d2.startIndex ..< d2.endIndex, (nil, 5)),
		]
		for (range, elements) in t2 {
			#expect(d2[range].elements == elements)
			#expect(d2[range][range].elements == elements)
			#expect(d2[range][range][range].elements == elements)
		}
		#expect(d2[...].elements == (nil, 5))
		#expect(d2[...][...].elements == (nil, 5))
		#expect(d2[...][...][...].elements == (nil, 5))
		
		let d3 = Delta.pair(source: 3, target: 5)
		let t3: [(Range<Delta.Index>, (Int?, Int?))] = [
			(d3.startIndex ..< d3.startIndex, (nil, nil)),
			(d3.endIndex ..< d3.endIndex, (nil, nil)),
			(d3.startIndex ..< d3.index(after: d3.startIndex), (3, nil)),
			(d3.index(after: d3.startIndex) ..< d3.endIndex, (nil, 5)),
			(d3.startIndex ..< d3.endIndex, (3, 5)),
		]
		for (range, elements) in t3 {
			#expect(d3[range].elements == elements)
			#expect(d3[range][range].elements == elements)
			#expect(d3[range][range][range].elements == elements)
		}
		#expect(d3[...].elements == (3, 5))
		#expect(d3[...][...].elements == (3, 5))
		#expect(d3[...][...][...].elements == (3, 5))
	}
	
	@Test func `delta side init`() {
		#expect(DeltaSide("source") == .source)
		#expect(DeltaSide("target") == .target)
		#expect(DeltaSide("other") == nil)
		#expect(DeltaSide("") == nil)
		#expect(DeltaSide("Source") == nil)
	}
	
	@available(anyAppleOS 26, *)
	@Test func `subsequences of raw spans`() {
		let source: [UInt8] = [1]
		let target: [UInt8] = [2, 3]
		let pair = Pair(source: source.span.bytes, target: target.span.bytes)
		let full: Pair<RawSpan>.SubSequence = pair[...]
		let first = pair[.source ..< .target]
		let last = Delta(pair)[...][.target ..< .sentinel]
		
		#expect(full.count == 2)
		#expect(full[...][.target].byteCount == 2)
		#expect(first.elements.source?.byteCount == 1)
		#expect(last[last.startIndex].byteCount == 2)
		#expect(last.startIndex == .target)
		
		let empty = last[.target ..< .target]
		let isEmpty = empty.isEmpty
		#expect(isEmpty)
		#expect(empty.startIndex == .target)
		#expect(empty.endIndex == .target)
		#expect(empty[.target ..< .target].count == 0)
	}
	
	@available(anyAppleOS 26, *)
	@Test func `borrow noncopyable subsequence elements`() {
		var source = [1]
		var target = [2, 3]
		let delta = Delta(source: source.mutableSpan, target: target.mutableSpan)
		let slice = Delta<MutableSpan<Int>>.SubSequence.delta(delta)
		
		#expect(slice.count == 2)
		#expect(slice[slice.startIndex][0] == 1)
		#expect(slice[...][slice.index(before: slice.endIndex)][1] == 3)
		#expect(slice.index(after: slice.startIndex) == .target)
	}
}
