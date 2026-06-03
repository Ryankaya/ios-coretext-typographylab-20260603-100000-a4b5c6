import SwiftUI

struct GlyphLabView: View {
    @StateObject private var vm = GlyphLabViewModel()
    @FocusState private var inputFocused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {

                    // MARK: Character input
                    HStack(spacing: 12) {
                        TextField("A", text: $vm.inputCharacter)
                            .font(.system(size: 48, weight: .bold, design: .serif))
                            .multilineTextAlignment(.center)
                            .frame(width: 72, height: 72)
                            .background(Color(.tertiarySystemFill))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .focused($inputFocused)
                            .onChange(of: vm.inputCharacter) { new in
                                // Keep only first character
                                if new.count > 1 {
                                    vm.inputCharacter = String(new.prefix(1))
                                }
                                vm.refresh()
                            }

                        VStack(alignment: .leading, spacing: 4) {
                            if let m = vm.metrics {
                                MetricBadge(label: "Advance",  value: String(format: "%.2f", m.advanceWidth))
                                MetricBadge(label: "Ascent",   value: String(format: "%.2f", m.ascent))
                                MetricBadge(label: "Descent",  value: String(format: "%.2f", m.descent))
                                MetricBadge(label: "Glyph",    value: m.glyphName)
                            } else {
                                Text("Enter a character to inspect")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Spacer()
                    }
                    .padding(.horizontal)

                    // MARK: Glyph canvas
                    GlyphCanvas(
                        metrics: vm.metrics,
                        showAscent: vm.showAscent,
                        showDescent: vm.showDescent,
                        showCapHeight: vm.showCapHeight,
                        showXHeight: vm.showXHeight,
                        showBoundingBox: vm.showBoundingBox,
                        showAdvanceWidth: vm.showAdvanceWidth
                    )
                    .frame(height: 380)
                    .padding(.horizontal)

                    // MARK: Font + size
                    GroupBox {
                        VStack(spacing: 12) {
                            LabeledContent("Font") {
                                Picker("Font", selection: $vm.fontFamily) {
                                    ForEach(AvailableFonts.families, id: \.self) { name in
                                        Text(name).tag(name)
                                    }
                                }
                                .labelsHidden()
                                .pickerStyle(.menu)
                                .onChange(of: vm.fontFamily) { _ in vm.refresh() }
                            }
                            Divider()
                            StyledSlider(label: "Render Size", value: $vm.fontSize, range: 60...280, format: "%.0fpt")
                        }
                    } label: {
                        Label("Font", systemImage: "textformat.size")
                    }
                    .padding(.horizontal)

                    // MARK: Overlay toggles
                    GroupBox {
                        VStack(spacing: 8) {
                            ToggleRow(label: "Ascent line",     color: .systemBlue,   isOn: $vm.showAscent)
                            ToggleRow(label: "Descent line",    color: .systemPurple, isOn: $vm.showDescent)
                            ToggleRow(label: "Cap Height",      color: .systemGreen,  isOn: $vm.showCapHeight)
                            ToggleRow(label: "x-Height",        color: .systemOrange, isOn: $vm.showXHeight)
                            ToggleRow(label: "Bounding Box",    color: .systemGray,   isOn: $vm.showBoundingBox)
                            ToggleRow(label: "Advance Width",   color: .systemTeal,   isOn: $vm.showAdvanceWidth)
                        }
                    } label: {
                        Label("Overlay Guides", systemImage: "eye")
                    }
                    .padding(.horizontal)

                    // MARK: Quick characters
                    GroupBox {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(["A","g","Q","f","y","&","@","€","Ω","fi","ff"], id: \.self) { ch in
                                    Button(ch) {
                                        vm.inputCharacter = ch
                                        vm.refresh()
                                    }
                                    .font(.system(size: 18, design: .serif))
                                    .frame(width: 38, height: 38)
                                    .background(Color(.tertiarySystemFill))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                            }
                            .padding(.vertical, 2)
                        }
                    } label: {
                        Label("Quick Pick", systemImage: "character.cursor.ibeam")
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                }
            }
            .navigationTitle("Glyph Lab")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { vm.refresh() }
        }
    }
}

// MARK: - Supporting Views

private struct MetricBadge: View {
    let label: String
    let value: String

    var body: some View {
        HStack(spacing: 4) {
            Text(label + ":")
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundStyle(.primary)
        }
    }
}

private struct ToggleRow: View {
    let label: String
    let color: UIColor
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color(color).opacity(0.7))
                    .frame(width: 20, height: 3)
                Text(label)
                    .font(.subheadline)
            }
        }
    }
}

#Preview {
    GlyphLabView()
}
