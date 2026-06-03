import SwiftUI

struct TextStudioView: View {
    @StateObject private var vm = TextStudioViewModel()
    @State private var showTextEditor = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {

                    // MARK: Preset pills
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Array(vm.presets.enumerated()), id: \.offset) { idx, preset in
                                Button(preset.name) {
                                    vm.selectedPresetIndex = idx
                                    vm.applyPreset(preset)
                                }
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(vm.selectedPresetIndex == idx
                                    ? Color.accentColor : Color(.tertiarySystemFill))
                                .foregroundStyle(vm.selectedPresetIndex == idx
                                    ? .white : .primary)
                                .clipShape(Capsule())
                            }
                        }
                        .padding(.horizontal)
                    }

                    // MARK: CoreText Canvas
                    CoreTextCanvas(
                        attributedString: vm.buildAttributedString(),
                        showMetrics: vm.showMetricsOverlay,
                        metricsInfo: vm.metricsInfo()
                    )
                    .frame(height: 320)
                    .padding(.horizontal)

                    // MARK: Metrics legend
                    if vm.showMetricsOverlay {
                        MetricsLegendView()
                            .padding(.horizontal)
                    }

                    // MARK: Controls
                    GroupBox {
                        VStack(spacing: 12) {
                            // Font family picker
                            LabeledContent("Font") {
                                Picker("Font", selection: $vm.selectedFontFamily) {
                                    ForEach(AvailableFonts.families, id: \.self) { name in
                                        Text(name).tag(name)
                                    }
                                }
                                .labelsHidden()
                                .pickerStyle(.menu)
                            }

                            Divider()

                            StyledSlider(label: "Size", value: $vm.fontSize,
                                         range: 10...48, format: "%.0fpt")
                            StyledSlider(label: "Kern", value: $vm.kern,
                                         range: -2...8, format: "%.1f")
                            StyledSlider(label: "Line Height", value: $vm.lineHeightMultiple,
                                         range: 0.8...3.0, format: "%.2f×")
                            StyledSlider(label: "Para Spacing", value: $vm.paragraphSpacing,
                                         range: 0...30, format: "%.0fpt")

                            Divider()

                            // Alignment
                            LabeledContent("Alignment") {
                                Picker("Alignment", selection: $vm.selectedAlignment) {
                                    ForEach(FontStyle.AlignmentOption.allCases) { option in
                                        Image(systemName: option.systemImageName).tag(option)
                                    }
                                }
                                .pickerStyle(.segmented)
                            }

                            Divider()

                            Toggle("Show Metric Guidelines", isOn: $vm.showMetricsOverlay)
                        }
                    } label: {
                        Label("Typography Controls", systemImage: "slider.horizontal.3")
                    }
                    .padding(.horizontal)

                    // MARK: Edit text button
                    Button {
                        showTextEditor = true
                    } label: {
                        Label("Edit Sample Text", systemImage: "pencil")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .padding(.horizontal)
                    .padding(.bottom)
                }
            }
            .navigationTitle("Text Studio")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showTextEditor) {
                TextEditorSheet(text: $vm.sampleText)
            }
        }
    }
}

// MARK: - Metrics Legend

private struct MetricsLegendView: View {
    private let items: [(String, Color)] = [
        ("Ascent",     .blue),
        ("Cap Height", .green),
        ("x-Height",   .orange),
        ("Baseline",   .red),
        ("Descent",    .purple)
    ]

    var body: some View {
        HStack(spacing: 12) {
            ForEach(items, id: \.0) { label, color in
                HStack(spacing: 4) {
                    Rectangle()
                        .fill(color.opacity(0.6))
                        .frame(width: 16, height: 2)
                    Text(label)
                        .font(.system(size: 9, weight: .medium, design: .monospaced))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 4)
    }
}

// MARK: - Reusable Slider Row

struct StyledSlider: View {
    let label: String
    @Binding var value: CGFloat
    let range: ClosedRange<CGFloat>
    let format: String

    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .frame(width: 90, alignment: .leading)
            Slider(value: $value, in: range)
            Text(String(format: format, value))
                .font(.caption.monospacedDigit())
                .frame(width: 52, alignment: .trailing)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Text Editor Sheet

private struct TextEditorSheet: View {
    @Binding var text: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            TextEditor(text: $text)
                .font(.body)
                .padding()
                .navigationTitle("Edit Text")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { dismiss() }
                    }
                }
        }
    }
}

#Preview {
    TextStudioView()
}
