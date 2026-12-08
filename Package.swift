// swift-tools-version: 6.3
import PackageDescription

let package = Package(
	name: "swift-delta",
	products: [
		.library(
			name: "Delta",
			targets: ["Delta"]),
	],
	traits: [
		.trait(
			name: "TraitFoundation",
			description: "Provides conformance to Foundation protocols"),
	],
	targets: [
		.target(
			name: "Delta",
			swiftSettings: [
				.enableExperimentalFeature("Lifetimes"),
				.strictMemorySafety(),
			]),
		.testTarget(
			name: "DeltaTests",
			dependencies: ["Delta"]),
	],
)

#if os(anyAppleOS)
package.traits.insert(.default(enabledTraits: ["TraitFoundation"]))
#endif
