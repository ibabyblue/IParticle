import CoreGraphics
import Foundation

/// The visual form assigned to one SwiftUI atmosphere sparkle.
enum IParticleAtmosphereSparkleKind: Equatable {
    /// A compact circular point of light.
    case dot
    /// A slender four-point star.
    case fourPoint
}

/// The canvas edge region assigned to one SwiftUI atmosphere bubble.
enum IParticleAtmosphereBubbleEdge: CaseIterable, Hashable {
    /// The left-edge region.
    case left
    /// The right-edge region.
    case right
    /// The lower-edge region.
    case bottom
    /// Either upper corner region.
    case topCorner
}

/// Immutable normalized values for one SwiftUI atmosphere sparkle.
struct IParticleAtmosphereSparklePlan {
    /// The base position expressed as fractions of canvas width and height.
    let normalizedBasePosition: CGPoint
    /// Whether the sparkle owns the central-upper placement role.
    let usesCentralUpperZone: Bool
    /// The representative sparkle side length in points.
    let size: CGFloat
    /// The package color assigned to the sparkle.
    let color: IParticleColor
    /// The rendered sparkle form.
    let kind: IParticleAtmosphereSparkleKind
    /// The initial twinkle phase in radians.
    let phase: CGFloat
    /// The twinkle angular speed in radians per second.
    let twinkleSpeed: CGFloat
    /// The maximum unscaled opacity.
    let baseAlpha: CGFloat
    /// The initial drift phase in radians.
    let driftPhase: CGFloat
    /// The horizontal and vertical drift amplitudes in points.
    let driftAmplitude: CGVector
}

/// Immutable normalized values for one SwiftUI atmosphere bubble.
struct IParticleAtmosphereBubblePlan {
    /// The edge region that owns the bubble.
    let edge: IParticleAtmosphereBubbleEdge
    /// The base position expressed as fractions of canvas width and height.
    let normalizedBasePosition: CGPoint
    /// The bubble radius in points.
    let radius: CGFloat
    /// The maximum unscaled opacity.
    let baseAlpha: CGFloat
    /// The initial drift phase in radians.
    let phase: CGFloat
    /// The horizontal and vertical drift amplitudes in points.
    let driftAmplitude: CGVector
    /// The horizontal and vertical angular frequencies in radians per second.
    let driftFrequency: CGVector
    /// The initial breathing phase in radians.
    let breathingPhase: CGFloat
    /// The breathing angular speed in radians per second.
    let breathingSpeed: CGFloat
}

/// A deterministic immutable SwiftUI atmosphere scene.
struct IParticleAtmospherePlan: Identifiable {
    /// The identity of this concrete plan instance.
    let id: UUID
    /// The seed reused when geometry changes.
    let seed: UInt64
    /// The time origin for deterministic frame simulation.
    let startDate: Date
    /// The finite public configuration.
    let configuration: IParticleResolvedAtmosphereConfiguration
    /// Stable normalized sparkle values.
    let sparkles: [IParticleAtmosphereSparklePlan]
    /// Stable normalized bubble values.
    let bubbles: [IParticleAtmosphereBubblePlan]

    /// Creates one deterministic plan for a positive canvas.
    static func make(
        configuration: IParticleResolvedAtmosphereConfiguration,
        canvasSize: CGSize,
        startDate: Date,
        seed: UInt64
    ) -> IParticleAtmospherePlan {
        guard canvasSize.width.isFinite,
              canvasSize.height.isFinite,
              canvasSize.width > 0,
              canvasSize.height > 0 else {
            return IParticleAtmospherePlan(
                id: UUID(), seed: seed, startDate: startDate,
                configuration: configuration, sparkles: [], bubbles: []
            )
        }
        let area = canvasSize.width * canvasSize.height
        let sparkleCount = min(320, max(0, Int(floor(area / 4_500 * configuration.sparkleDensity))))
        let bubbleCount = min(32, max(0, Int(floor((10 + area / 40_000) * configuration.bubbleDensity))))
        var random = IParticleSeededRandomSource(seed: seed)
        let centralCount = Int(ceil(CGFloat(sparkleCount) * 0.75))
        let sparkles = (0..<sparkleCount).map { index in
            makeSparkle(
                isCentral: index < centralCount,
                configuration: configuration,
                random: &random
            )
        }
        let bubbles = (0..<bubbleCount).map { index in
            makeBubble(index: index, count: bubbleCount, random: &random)
        }
        return IParticleAtmospherePlan(
            id: UUID(), seed: seed, startDate: startDate,
            configuration: configuration, sparkles: sparkles, bubbles: bubbles
        )
    }

    /// Creates a one-sparkle, one-bubble deterministic simulation fixture.
    static func fixture(breathingDuration: TimeInterval = 5) -> IParticleAtmospherePlan {
        let configuration = IParticleAtmosphereConfiguration(
            glowColor: .init(red: 0.8, green: 0.2, blue: 0.4),
            sparkleColors: [.palePink],
            breathingDuration: breathingDuration
        ).resolved
        return IParticleAtmospherePlan(
            id: UUID(), seed: 1,
            startDate: Date(timeIntervalSinceReferenceDate: 100),
            configuration: configuration,
            sparkles: [
                IParticleAtmosphereSparklePlan(
                    normalizedBasePosition: CGPoint(x: 0.4, y: 0.3),
                    usesCentralUpperZone: true,
                    size: 2, color: .palePink, kind: .fourPoint,
                    phase: 0.2, twinkleSpeed: 1, baseAlpha: 0.8,
                    driftPhase: 0.4,
                    driftAmplitude: CGVector(dx: 5, dy: 3)
                ),
            ],
            bubbles: [
                IParticleAtmosphereBubblePlan(
                    edge: .left,
                    normalizedBasePosition: CGPoint(x: 0.1, y: 0.5),
                    radius: 60, baseAlpha: 0.2, phase: 0.3,
                    driftAmplitude: CGVector(dx: 40, dy: 25),
                    driftFrequency: CGVector(dx: 0.15, dy: 0.1),
                    breathingPhase: 0.5, breathingSpeed: 0.25
                ),
            ]
        )
    }

    /// Creates an element-free deterministic simulation fixture.
    static func fixtureWithoutElements() -> IParticleAtmospherePlan {
        let fixture = fixture()
        return IParticleAtmospherePlan(
            id: fixture.id, seed: fixture.seed, startDate: fixture.startDate,
            configuration: fixture.configuration, sparkles: [], bubbles: []
        )
    }

    /// Samples one central or sparse sparkle.
    private static func makeSparkle(
        isCentral: Bool,
        configuration: IParticleResolvedAtmosphereConfiguration,
        random: inout IParticleSeededRandomSource
    ) -> IParticleAtmosphereSparklePlan {
        let xRange: ClosedRange<CGFloat> = isCentral ? 0.10...0.90 : 0...1
        let yRange: ClosedRange<CGFloat> = isCentral ? 0.05...0.80 : 0...1
        return IParticleAtmosphereSparklePlan(
            normalizedBasePosition: CGPoint(
                x: sample(xRange, random: &random),
                y: sample(yRange, random: &random)
            ),
            usesCentralUpperZone: isCentral,
            size: sample(0.8...3.3, random: &random),
            color: sampleColor(configuration.sparkleColors, random: &random),
            kind: unit(&random) < 0.55 ? .fourPoint : .dot,
            phase: sample(0...(2 * .pi), random: &random),
            twinkleSpeed: sample(0.4...1.6, random: &random),
            baseAlpha: sample(0.5...1, random: &random),
            driftPhase: sample(0...(2 * .pi), random: &random),
            driftAmplitude: CGVector(
                dx: sample(2.5...8.5, random: &random),
                dy: sample(1.5...5.5, random: &random)
            )
        )
    }

    /// Samples one bubble after assigning a deterministic edge quota.
    private static func makeBubble(
        index: Int,
        count: Int,
        random: inout IParticleSeededRandomSource
    ) -> IParticleAtmosphereBubblePlan {
        let quota = (CGFloat(index) + 0.5) / CGFloat(max(count, 1))
        let edge: IParticleAtmosphereBubbleEdge
        let position: CGPoint
        switch quota {
        case ..<0.28:
            edge = .left
            position = CGPoint(x: sample(-0.05...0.22, random: &random), y: sample(0...1, random: &random))
        case ..<0.56:
            edge = .right
            position = CGPoint(x: sample(0.78...1.05, random: &random), y: sample(0...1, random: &random))
        case ..<0.78:
            edge = .bottom
            position = CGPoint(x: sample(0...1, random: &random), y: sample(0.65...1.05, random: &random))
        default:
            edge = .topCorner
            let xRange: ClosedRange<CGFloat> = unit(&random) < 0.5 ? 0...0.20 : 0.80...1
            position = CGPoint(x: sample(xRange, random: &random), y: sample(-0.04...0.25, random: &random))
        }
        return IParticleAtmosphereBubblePlan(
            edge: edge,
            normalizedBasePosition: position,
            radius: sample(38...118, random: &random),
            baseAlpha: sample(0.05...0.25, random: &random),
            phase: sample(0...(2 * .pi), random: &random),
            driftAmplitude: CGVector(
                dx: sample(28...83, random: &random),
                dy: sample(18...56, random: &random)
            ),
            driftFrequency: CGVector(
                dx: sample(0.08...0.23, random: &random),
                dy: sample(0.06...0.18, random: &random)
            ),
            breathingPhase: sample(0...(2 * .pi), random: &random),
            breathingSpeed: sample(0.15...0.45, random: &random)
        )
    }

    /// Selects a palette color with the default reference ratio.
    private static func sampleColor(
        _ colors: [IParticleColor],
        random: inout IParticleSeededRandomSource
    ) -> IParticleColor {
        guard colors.count > 1 else { return colors[0] }
        if colors.count == 2 { return unit(&random) < 0.20 ? colors[1] : colors[0] }
        let index = min(Int(floor(unit(&random) * CGFloat(colors.count))), colors.count - 1)
        return colors[index]
    }

    /// Samples one closed floating-point range.
    private static func sample(
        _ range: ClosedRange<CGFloat>,
        random: inout IParticleSeededRandomSource
    ) -> CGFloat {
        range.lowerBound + (range.upperBound - range.lowerBound) * unit(&random)
    }

    /// Returns one clamped normalized random value.
    private static func unit(_ random: inout IParticleSeededRandomSource) -> CGFloat {
        min(max(random.nextUnitInterval(), 0), 1)
    }
}
