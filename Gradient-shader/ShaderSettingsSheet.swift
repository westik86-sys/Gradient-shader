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
                    slider("Cycle Duration", description: "Длительность одного полного цикла анимации кольца.", value: $settings.configuration.cycleDuration, range: 4...20)
                    slider("Intro Start", description: "Момент, когда кольцо начинает появляться после тапа.", value: $settings.configuration.introStart, range: 0...0.5)
                    slider("Intro End", description: "Момент, к которому появление кольца становится полностью видимым.", value: $settings.configuration.introEnd, range: 0.05...0.6)
                    slider("Expand Start", description: "Момент, когда кольцо начинает активно расширяться.", value: $settings.configuration.expandStart, range: 0...0.8)
                    slider("Expand End", description: "Момент, к которому расширение кольца достигает максимума.", value: $settings.configuration.expandEnd, range: 0.2...1.0)
                    slider("Fade Start", description: "Момент, когда кольцо начинает растворяться.", value: $settings.configuration.fadeStart, range: 0.4...1.0)
                    slider("Fade End", description: "Момент, к которому кольцо полностью исчезает.", value: $settings.configuration.fadeEnd, range: 0.6...1.0)
                }

                Section("Ring") {
                    slider("Radius Min", description: "Начальный радиус кольца сразу после запуска эффекта.", value: $settings.configuration.radiusMin, range: 0.02...0.6)
                    slider("Radius Max", description: "Максимальный радиус, до которого расходится кольцо.", value: $settings.configuration.radiusMax, range: 0.4...1.6)
                    slider("Thickness Min", description: "Минимальная толщина светящейся полосы кольца.", value: $settings.configuration.thicknessMin, range: 0.01...0.2)
                    slider("Thickness Max", description: "Максимальная толщина светящейся полосы кольца.", value: $settings.configuration.thicknessMax, range: 0.03...0.3)
                }

                Section("Stripes") {
                    slider("Stripe Angle", description: "Угол наклона диагональных преломляющих полос.", value: $settings.configuration.stripeAngleDeg, range: 0...90)
                    slider("Wave Frequency", description: "Частота волны внутри полос: выше значение, мельче мерцание.", value: $settings.configuration.stripeWaveFrequency, range: 8...120)
                    slider("Stripe Density", description: "Количество преломляющих полос в кольце.", value: $settings.configuration.stripeDensity, range: 3...36)
                    slider("Shadow Frequency", description: "Частота теневых полос на фоне.", value: $settings.configuration.shadowStripeFrequency, range: 4...60)
                    slider("Shadow Strength", description: "Сила затемнения от фоновых теневых полос.", value: $settings.configuration.shadowStripeStrength, range: 0...1)
                }

                Section("Refraction") {
                    slider("Refract Main", description: "Основная сила смещения света в полосах.", value: $settings.configuration.refractMain, range: 0...0.06)
                    slider("Refract Jitter", description: "Случайная вариация преломления между соседними полосами.", value: $settings.configuration.refractJitter, range: 0...0.05)
                    slider("Micro Shift", description: "Мелкое движение полос, добавляющее живое дрожание.", value: $settings.configuration.microShift, range: 0...0.02)
                }

                Section("Prism") {
                    slider("Prism Base", description: "Базовая яркость призматического окрашивания.", value: $settings.configuration.prismBase, range: 0...1.2)
                    slider("Prism Highlight", description: "Сила светлых бликов на гранях полос.", value: $settings.configuration.prismHighlight, range: 0...1.2)
                    slider("Prism Shadow", description: "Сила темных участков на гранях полос.", value: $settings.configuration.prismShadow, range: 0...1.2)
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
            Text("Current shader settings are saved and will be restored on next launch or reinstall.")
        }
    }

    @ViewBuilder
    private func slider(_ title: String, description: String, value: Binding<Float>, range: ClosedRange<Float>) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text(title)
                Spacer()
                Text(String(format: "%.3f", value.wrappedValue))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            Text(description)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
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
