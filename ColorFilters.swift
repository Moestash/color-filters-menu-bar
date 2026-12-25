import Combine
import SwiftUI

@MainActor
final class Filters: ObservableObject {
    private let color: UInt64 = 1
    private let colorTint: UInt64 = 16
    let range = kMADisplayFilterPrefSingleColorIntensityMin...kMADisplayFilterPrefSingleColorIntensityMax
    @Published private(set) var enabled = false
    @Published private(set) var intensity = 1.0
    @Published private(set) var tint = 0.0

    init() { refresh() }

    func refresh() {
        if MADisplayFilterPrefGetType(color) != colorTint {
            MADisplayFilterPrefSetType(color, colorTint)
        }
        let active = MADisplayFilterPrefGetCategoryEnabled(color) != 0
        let amount = MADisplayFilterPrefGetSingleColorIntensity()
        let hue = MADisplayFilterPrefGetSingleColorHue()
        if active != enabled { enabled = active }
        if amount != intensity { intensity = amount }
        if hue != tint { tint = hue }
    }

    func enable(_ value: Bool) {
        MADisplayFilterPrefSetCategoryEnabled(color, value ? 1 : 0)
        refresh()
    }

    func adjustIntensity(_ value: Double) {
        intensity = min(max(value, range.lowerBound), range.upperBound)
        MADisplayFilterPrefSetSingleColorIntensity(intensity)
    }

    func adjustTint(_ value: Double) {
        tint = min(max(value, 0), 1)
        MADisplayFilterPrefSetSingleColorHue(tint)
    }
}

// Keep native slider tracking, keyboard navigation and VoiceOver behavior.
final class SpectrumCell: NSSliderCell {
    private let spectrum = NSGradient(colors: (0...6).map {
        NSColor(hue: CGFloat($0) / 6, saturation: 1, brightness: 1, alpha: 1)
    })

    override func drawBar(inside rect: NSRect, flipped: Bool) {
        let track = NSRect(x: rect.minX, y: rect.midY - 3, width: rect.width, height: 6)
        let path = NSBezierPath(roundedRect: track, xRadius: 3, yRadius: 3)
        // Align the ends of the spectrum with the thumb's travel.
        let inset = knobRect(flipped: flipped).width / 2
        NSGraphicsContext.saveGraphicsState()
        path.addClip()
        spectrum?.draw(from: NSPoint(x: rect.minX + inset, y: rect.midY),
                       to: NSPoint(x: rect.maxX - inset, y: rect.midY),
                       options: [.drawsBeforeStartingLocation, .drawsAfterEndingLocation])
        NSGraphicsContext.restoreGraphicsState()
        NSColor.black.withAlphaComponent(0.12).setStroke()
        path.lineWidth = 0.5
        path.stroke()
    }
}

struct TintSlider: NSViewRepresentable {
    @ObservedObject var filters: Filters

    final class Coordinator: NSObject {
        let filters: Filters
        init(_ filters: Filters) { self.filters = filters }
        @MainActor @objc func changed(_ sender: NSSlider) {
            filters.adjustTint(sender.doubleValue)
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(filters) }

    func makeNSView(context: Context) -> NSSlider {
        let slider = NSSlider()
        slider.cell = SpectrumCell()
        slider.minValue = 0
        slider.maxValue = 1
        slider.isContinuous = true
        slider.target = context.coordinator
        slider.action = #selector(Coordinator.changed)
        slider.setAccessibilityLabel("Tint")
        return slider
    }

    func updateNSView(_ slider: NSSlider, context: Context) {
        if slider.doubleValue != filters.tint { slider.doubleValue = filters.tint }
    }
}

struct Panel: View {
    @ObservedObject var filters: Filters

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Color Filters").font(.headline)
                Spacer()
                Toggle("Color Filters", isOn: Binding(get: { filters.enabled }, set: filters.enable))
                    .labelsHidden()
                    .toggleStyle(.switch)
            }
            Divider()
            VStack(alignment: .leading, spacing: 4) {
                Text("Intensity")
                Slider(value: Binding(get: { filters.intensity }, set: filters.adjustIntensity),
                       in: filters.range)
                    .accessibilityLabel("Intensity")
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Tint")
                TintSlider(filters: filters).frame(height: 22)
            }
            Divider()
            Button("Quit Color Filters") { NSApp.terminate(nil) }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                .keyboardShortcut("q")
        }
        .padding(18)
        .frame(width: 292)
        .onAppear { filters.refresh() }
    }
}

@main
struct ColorFiltersApp: App {
    @StateObject private var filters = Filters()
    private let timer = Timer.publish(every: 1, tolerance: 0.2, on: .main, in: .common).autoconnect()

    var body: some Scene {
        MenuBarExtra {
            Panel(filters: filters)
        } label: {
            Label("Color Filters", systemImage: "camera.filters")
                .opacity(filters.enabled ? 1 : 0.55)
                .onReceive(timer) { _ in filters.refresh() }
        }
        .menuBarExtraStyle(.window)
    }
}