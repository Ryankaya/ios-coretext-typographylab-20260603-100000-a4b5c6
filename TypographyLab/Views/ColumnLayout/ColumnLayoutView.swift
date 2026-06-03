import SwiftUI

struct ColumnLayoutView: View {
    @StateObject private var vm = ColumnLayoutViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {

                    // MARK: Column count selector
                    Picker("Columns", selection: $vm.columnCount) {
                        Text("1 Column").tag(1)
                        Text("2 Columns").tag(2)
                        Text("3 Columns").tag(3)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    // MARK: Column canvas
                    ColumnCanvas(
                        attributedString: vm.buildAttributedString(),
                        columnCount: vm.columnCount,
                        gutter: vm.gutter
                    )
                    .frame(height: 500)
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
                            StyledSlider(label: "Font Size",    value: $vm.fontSize,            range: 10...24, format: "%.0fpt")
                            StyledSlider(label: "Line Height",  value: $vm.lineHeightMultiple,  range: 1.0...2.5, format: "%.2f×")
                            StyledSlider(label: "Gutter",       value: $vm.gutter,              range: 8...40, format: "%.0fpt")
                        }
                    } label: {
                        Label("Layout Controls", systemImage: "rectangle.split.2x1")
                    }
                    .padding(.horizontal)

                    // Info card
                    GroupBox {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("How it works")
                                .font(.subheadline.weight(.semibold))
                            Text("CoreText's CTFramesetterCreateFrame accepts a CGMutablePath containing multiple rectangles. Text flows automatically across all columns — no manual splitting required.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                }
            }
            .navigationTitle("Column Layout")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    ColumnLayoutView()
}
