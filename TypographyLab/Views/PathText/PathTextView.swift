import SwiftUI

struct PathTextView: View {
    @StateObject private var vm = PathTextViewModel()

    private let colorOptions: [(String, UIColor)] = [
        ("Indigo",  .systemIndigo),
        ("Teal",    .systemTeal),
        ("Orange",  .systemOrange),
        ("Pink",    .systemPink),
        ("Label",   .label)
    ]
    @State private var selectedColorIndex = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {

                    // MARK: Path selector
                    Picker("Path", selection: $vm.selectedPreset) {
                        ForEach(PathPreset.allCases) { preset in
                            Label(preset.rawValue, systemImage: preset.systemImage)
                                .tag(preset)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    // MARK: Canvas
                    PathTextCanvas(
                        attributedString: NSAttributedString(
                            string: vm.pathText,
                            attributes: vm.buildAttributes()
                        ),
                        preset: vm.selectedPreset,
                        showGuidePath: vm.showGuidePath
                    )
                    .frame(height: 340)
                    .padding(.horizontal)

                    // MARK: Controls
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
                            }

                            Divider()

                            StyledSlider(label: "Size",  value: $vm.fontSize, range: 10...42, format: "%.0fpt")
                            StyledSlider(label: "Kern",  value: $vm.kern,     range: 0...6,   format: "%.1f")

                            Divider()

                            // Color picker
                            LabeledContent("Color") {
                                HStack(spacing: 8) {
                                    ForEach(Array(colorOptions.enumerated()), id: \.offset) { idx, option in
                                        Circle()
                                            .fill(Color(option.1))
                                            .frame(width: 24, height: 24)
                                            .overlay(
                                                Circle()
                                                    .stroke(Color.primary, lineWidth: selectedColorIndex == idx ? 2 : 0)
                                            )
                                            .onTapGesture {
                                                selectedColorIndex = idx
                                                vm.textColor = option.1
                                            }
                                    }
                                }
                            }

                            Divider()

                            Toggle("Show Guide Path", isOn: $vm.showGuidePath)
                        }
                    } label: {
                        Label("Path Controls", systemImage: "slider.horizontal.3")
                    }
                    .padding(.horizontal)

                    // MARK: Text field
                    GroupBox {
                        TextField("Text along path…", text: $vm.pathText, axis: .vertical)
                            .lineLimit(3)
                            .font(.callout)
                    } label: {
                        Label("Path Text", systemImage: "text.cursor")
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                }
            }
            .navigationTitle("Path Text")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    PathTextView()
}
