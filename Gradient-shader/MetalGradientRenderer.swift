import Foundation
import MetalKit
import QuartzCore
import simd

final class MetalGradientRenderer: NSObject, MTKViewDelegate {
    private let device: MTLDevice
    private let commandQueue: MTLCommandQueue
    private let pipelineState: MTLRenderPipelineState
    private let startTime = CACurrentMediaTime()
    private var ringStartTime: CFTimeInterval?
    private var ringTouchPosition = SIMD2<Float>(0.5, 0.5)

    var configuration = ShaderConfiguration()

    init?(mtkView: MTKView) {
        guard let device = mtkView.device else { return nil }
        guard let commandQueue = device.makeCommandQueue() else { return nil }
        guard let library = device.makeDefaultLibrary() else { return nil }
        guard let vertexFunction = library.makeFunction(name: "gradientVertex") else { return nil }
        guard let fragmentFunction = library.makeFunction(name: "gradientFragment") else { return nil }

        let descriptor = MTLRenderPipelineDescriptor()
        descriptor.vertexFunction = vertexFunction
        descriptor.fragmentFunction = fragmentFunction
        descriptor.colorAttachments[0].pixelFormat = mtkView.colorPixelFormat

        guard let pipelineState = try? device.makeRenderPipelineState(descriptor: descriptor) else { return nil }

        self.device = device
        self.commandQueue = commandQueue
        self.pipelineState = pipelineState
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func triggerRing(at point: CGPoint, in size: CGSize) {
        let width = max(size.width, 1)
        let height = max(size.height, 1)
        ringTouchPosition = SIMD2(
            Float(point.x / width),
            Float(1.0 - point.y / height)
        )
        ringStartTime = CACurrentMediaTime()
    }

    func draw(in view: MTKView) {
        guard
            let passDescriptor = view.currentRenderPassDescriptor,
            let drawable = view.currentDrawable,
            let commandBuffer = commandQueue.makeCommandBuffer(),
            let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: passDescriptor)
        else {
            return
        }

        let now = CACurrentMediaTime()
        let elapsed = Float(now - startTime)
        let duration = max(configuration.cycleDuration, 0.1)
        let ringElapsed = ringStartTime.map { Float(now - $0) }
        let ringIsActive = ringElapsed.map { $0 <= duration } ?? false
        let phase = min(max((ringElapsed ?? duration) / duration, 0), 1)

        var uniforms = GradientUniforms(
            resolution: SIMD2(Float(view.drawableSize.width), Float(view.drawableSize.height)),
            touchPosition: ringTouchPosition,
            time: elapsed,
            effectTime: ringElapsed ?? 0,
            cycleProgress: phase,
            touchActive: ringIsActive ? 1 : 0,
            radiusMin: configuration.radiusMin,
            radiusMax: configuration.radiusMax,
            thicknessMin: configuration.thicknessMin,
            thicknessMax: configuration.thicknessMax,
            introStart: configuration.introStart,
            introEnd: configuration.introEnd,
            expandStart: configuration.expandStart,
            expandEnd: configuration.expandEnd,
            fadeStart: configuration.fadeStart,
            fadeEnd: configuration.fadeEnd,
            stripeAngleDeg: configuration.stripeAngleDeg,
            stripeWaveFrequency: configuration.stripeWaveFrequency,
            stripeDensity: configuration.stripeDensity,
            refractMain: configuration.refractMain,
            refractJitter: configuration.refractJitter,
            microShift: configuration.microShift,
            prismBase: configuration.prismBase,
            prismHighlight: configuration.prismHighlight,
            prismShadow: configuration.prismShadow,
            shadowStripeFrequency: configuration.shadowStripeFrequency,
            shadowStripeStrength: configuration.shadowStripeStrength
        )

        encoder.setRenderPipelineState(pipelineState)
        encoder.setFragmentBytes(&uniforms, length: MemoryLayout<GradientUniforms>.stride, index: 0)
        encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
        encoder.endEncoding()

        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
}
