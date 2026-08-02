// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "IParticle",
    platforms: [.iOS(.v15)],
    products: [
        .library(
            name: "IParticleView",
            targets: ["IParticleView"]
        ),
        .library(
            name: "IParticleAnimator",
            targets: ["IParticleAnimator"]
        ),
    ],
    targets: [
        .target(name: "IParticleView"),
        .target(name: "IParticleAnimator"),
        .testTarget(
            name: "IParticleViewTests",
            dependencies: ["IParticleView"]
        ),
        .testTarget(
            name: "IParticleAnimatorTests",
            dependencies: ["IParticleAnimator"]
        ),
    ]
)
