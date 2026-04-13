import Foundation
import Combine
import simd

struct ShaderConfiguration {
    var cycleDuration: Float = 11.0

    var introStart: Float = 0.02
    var introEnd: Float = 0.16
    var expandStart: Float = 0.10
    var expandEnd: Float = 0.72
    var fadeStart: Float = 0.83
    var fadeEnd: Float = 1.0

    var radiusMin: Float = 0.16
    var radiusMax: Float = 1.04
    var thicknessMin: Float = 0.085
    var thicknessMax: Float = 0.115

    var stripeAngleDeg: Float = 38.0
    var stripeWaveFrequency: Float = 66.0
    var stripeDensity: Float = 18.2

    var refractMain: Float = 0.028
    var refractJitter: Float = 0.015
    var microShift: Float = 0.006

    var prismBase: Float = 0.62
    var prismHighlight: Float = 0.58
    var prismShadow: Float = 0.34

    var shadowStripeFrequency: Float = 28.0
    var shadowStripeStrength: Float = 0.62
}

struct GradientUniforms {
    var resolution: SIMD2<Float>
    var touchPosition: SIMD2<Float>
    var time: Float
    var effectTime: Float
    var cycleProgress: Float
    var touchActive: Float

    var radiusMin: Float
    var radiusMax: Float
    var thicknessMin: Float
    var thicknessMax: Float

    var introStart: Float
    var introEnd: Float
    var expandStart: Float
    var expandEnd: Float
    var fadeStart: Float
    var fadeEnd: Float

    var stripeAngleDeg: Float
    var stripeWaveFrequency: Float
    var stripeDensity: Float
    var refractMain: Float
    var refractJitter: Float
    var microShift: Float

    var prismBase: Float
    var prismHighlight: Float
    var prismShadow: Float
    var shadowStripeFrequency: Float
    var shadowStripeStrength: Float
}

final class ShaderSettings: ObservableObject {
    private static let storageKey = "shader.configuration.v1"

    @Published var configuration = ShaderConfiguration()

    init() {
        loadPreset()
    }

    func resetToDefault() {
        configuration = ShaderConfiguration()
    }

    func savePreset() {
        let encoder = JSONEncoder()
        guard let data = try? encoder.encode(CodableConfiguration(from: configuration)) else { return }
        UserDefaults.standard.set(data, forKey: Self.storageKey)
    }

    func loadPreset() {
        guard let data = UserDefaults.standard.data(forKey: Self.storageKey) else { return }
        let decoder = JSONDecoder()
        guard let stored = try? decoder.decode(CodableConfiguration.self, from: data) else { return }
        configuration = stored.asRuntime()
    }
}

private struct CodableConfiguration: Codable {
    let cycleDuration: Float
    let introStart: Float
    let introEnd: Float
    let expandStart: Float
    let expandEnd: Float
    let fadeStart: Float
    let fadeEnd: Float
    let radiusMin: Float
    let radiusMax: Float
    let thicknessMin: Float
    let thicknessMax: Float
    let stripeAngleDeg: Float
    let stripeWaveFrequency: Float
    let stripeDensity: Float
    let refractMain: Float
    let refractJitter: Float
    let microShift: Float
    let prismBase: Float
    let prismHighlight: Float
    let prismShadow: Float
    let shadowStripeFrequency: Float
    let shadowStripeStrength: Float

    init(from runtime: ShaderConfiguration) {
        cycleDuration = runtime.cycleDuration
        introStart = runtime.introStart
        introEnd = runtime.introEnd
        expandStart = runtime.expandStart
        expandEnd = runtime.expandEnd
        fadeStart = runtime.fadeStart
        fadeEnd = runtime.fadeEnd
        radiusMin = runtime.radiusMin
        radiusMax = runtime.radiusMax
        thicknessMin = runtime.thicknessMin
        thicknessMax = runtime.thicknessMax
        stripeAngleDeg = runtime.stripeAngleDeg
        stripeWaveFrequency = runtime.stripeWaveFrequency
        stripeDensity = runtime.stripeDensity
        refractMain = runtime.refractMain
        refractJitter = runtime.refractJitter
        microShift = runtime.microShift
        prismBase = runtime.prismBase
        prismHighlight = runtime.prismHighlight
        prismShadow = runtime.prismShadow
        shadowStripeFrequency = runtime.shadowStripeFrequency
        shadowStripeStrength = runtime.shadowStripeStrength
    }

    func asRuntime() -> ShaderConfiguration {
        ShaderConfiguration(
            cycleDuration: cycleDuration,
            introStart: introStart,
            introEnd: introEnd,
            expandStart: expandStart,
            expandEnd: expandEnd,
            fadeStart: fadeStart,
            fadeEnd: fadeEnd,
            radiusMin: radiusMin,
            radiusMax: radiusMax,
            thicknessMin: thicknessMin,
            thicknessMax: thicknessMax,
            stripeAngleDeg: stripeAngleDeg,
            stripeWaveFrequency: stripeWaveFrequency,
            stripeDensity: stripeDensity,
            refractMain: refractMain,
            refractJitter: refractJitter,
            microShift: microShift,
            prismBase: prismBase,
            prismHighlight: prismHighlight,
            prismShadow: prismShadow,
            shadowStripeFrequency: shadowStripeFrequency,
            shadowStripeStrength: shadowStripeStrength
        )
    }
}
