import MetalKit
import SwiftUI

struct MetalGradientView: UIViewRepresentable {
    var configuration: ShaderConfiguration

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> MTKView {
        let view = MTKView(frame: .zero, device: MTLCreateSystemDefaultDevice())
        view.framebufferOnly = true
        view.enableSetNeedsDisplay = false
        view.isPaused = false
        view.preferredFramesPerSecond = 60
        view.clearColor = MTLClearColor(red: 0.02, green: 0.03, blue: 0.06, alpha: 1)
        view.colorPixelFormat = .bgra8Unorm

        guard let renderer = MetalGradientRenderer(mtkView: view) else {
            return view
        }
        renderer.configuration = configuration
        context.coordinator.renderer = renderer
        view.delegate = renderer

        let tapRecognizer = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        tapRecognizer.cancelsTouchesInView = false
        view.addGestureRecognizer(tapRecognizer)

        return view
    }

    func updateUIView(_ uiView: MTKView, context: Context) {
        context.coordinator.renderer?.configuration = configuration
    }

    final class Coordinator: NSObject {
        var renderer: MetalGradientRenderer?

        @objc func handleTap(_ recognizer: UITapGestureRecognizer) {
            guard recognizer.state == .ended, let view = recognizer.view else { return }
            renderer?.triggerRing(at: recognizer.location(in: view), in: view.bounds.size)
        }
    }
}
