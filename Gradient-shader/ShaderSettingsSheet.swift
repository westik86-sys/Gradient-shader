import SwiftUI

struct ShaderSettingsSheet: View {
    @ObservedObject var settings: ShaderSettings
    @Environment(\.dismiss) private var dismiss
    @State private var saveSuccessMessage = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Preset") {
                    Button("Save Preset") {
                        settings.savePreset()
                        saveSuccessMessage = true
                    }
                    .fontWeight(.semibold)

                    Button("Reset to Default", role: .destructive) {
                        settings.resetToDefault()
                    }
                }

                Section("Timing") {
                    slider("Cycle Duration", value: $settings.configuration.cycleDuration, range: 4...20)
                    slider("Intro Start", value: $settings.configuration.introStart, range: 0...0.5)
                    slider("Intro End", value: $settings.configuration.introEnd, range: 0.05...0.6)
                    slider("Expand Start", value: $settings.configuration.expandStart, range: 0...0.8)
                    slider("Expand End", value: $settings.configuration.expandEnd, range: 0.2...1.0)
                    slider("Fade Start", value: $settings.configuration.fadeStart, range: 0.4...1.0)
                    slider("Fade End", value: $settings.configuration.fadeEnd, range: 0.6...1.0)
                }

                Section("Ring") {
                    slider("Radius Min", value: $settings.configuration.radiusMin, range: 0.02...0.6)
                    slider("Radius Max", value: $settings.configuration.radiusMax, range: 0.4...1.6)
                    slider("Thickness Min", value: $settings.configuration.thicknessMin, range: 0.01...0.2)
                    slider("Thickness Max", value: $settings.configuration.thicknessMax, range: 0.03...0.3)
                }

                Section("Stripes") {
                    slider("Stripe Angle", value: $settings.configuration.stripeAngleDeg, range: 0...90)
                    slider("Wave Frequency", value: $settings.configuration.stripeWaveFrequency, range: 8...120)
                    slider("Stripe Density", value: $settings.configuration.stripeDensity, range: 3...36)
                    slider("Shadow Frequency", value: $settings.configuration.shadowStripeFrequency, range: 4...60)
                    slider("Shadow Strength", value: $settings.configuration.shadowStripeStrength, range: 0...1)
                }

                Section("Refraction") {
                    slider("Refract Main", value: $settings.configuration.refractMain, range: 0...0.06)
                    slider("Refract Jitter", value: $settings.configuration.refractJitter, range: 0...0.05)
                    slider("Micro Shift", value: $settings.configuration.microShift, range: 0...0.02)
                }

                Section("Prism") {
                    slider("Prism Base", value: $settings.configuration.prismBase, range: 0...1.2)
                    slider("Prism Highlight", value: $settings.configuration.prismHighlight, range: 0...1.2)
                    slider("Prism Shadow", value: $settings.configuration.prismShadow, range: 0...1.2)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.black.ignoresSafeArea())
            .listRowBackground(Color(red: 0.08, green: 0.08, blue: 0.10))
            .foregroundStyle(.white)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
        .tint(.white)
        .presentationDetents([.medium, .large])
        .alert("Preset Saved", isPresented: $saveSuccessMessage) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Current shader settings are saved and will be restored on next launch.")
        }
    }

    @ViewBuilder
    private func slider(_ title: String, value: Binding<Float>, range: ClosedRange<Float>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                Spacer()
                Text(String(format: "%.3f", value.wrappedValue))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            Slider(value: value.doubleProxy, in: Double(range.lowerBound)...Double(range.upperBound))
        }
    }
}

private extension Binding where Value == Float {
    var doubleProxy: Binding<Double> {
        .init(
            get: { Double(wrappedValue) },
            set: { wrappedValue = Float($0) }
        )
    }
}
