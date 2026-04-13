import Foundation
import MetalKit
import QuartzCore
import simd

final class MetalGradientRenderer: NSObject, MTKViewDelegate {
    private let device: MTLDevice
    private let commandQueue: MTLCommandQueue
    private let pipelineState: MTLRenderPipelineState
    private let startTime = CACurrentMediaTime()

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

    func draw(in view: MTKView) {
        guard
            let passDescriptor = view.currentRenderPassDescriptor,
            let drawable = view.currentDrawable,
            let commandBuffer = commandQueue.makeCommandBuffer(),
            let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: passDescriptor)
        else {
            return
        }

        let elapsed = Float(CACurrentMediaTime() - startTime)
        let duration = max(configuration.cycleDuration, 0.1)
        let phase = (elapsed.truncatingRemainder(dividingBy: duration)) / duration

        var uniforms = GradientUniforms(
            resolution: SIMD2(Float(view.drawableSize.width), Float(view.drawableSize.height)),
            time: elapsed,
            cycleProgress: phase,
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
