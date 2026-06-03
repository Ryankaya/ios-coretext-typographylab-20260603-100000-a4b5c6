import Foundation
import UIKit
import Combine
import CoreText

// MARK: - Text Studio ViewModel

@MainActor
final class TextStudioViewModel: ObservableObject {

    // MARK: Editable text
    @Published var sampleText: String = """
    Typography is the art and technique of arranging type to make written language legible, readable, and appealing when displayed. The arrangement of type involves selecting typefaces, point sizes, line lengths, line-spacing, and letter-spacing.

    Great typography elevates design from functional to beautiful — it is the silent voice of every document.
    """

    // MARK: Style parameters
    @Published var selectedFontFamily: String = "Georgia"
    @Published var fontSize: CGFloat = 18
    @Published var kern: CGFloat = 0.2
    @Published var lineHeightMultiple: CGFloat = 1.5
    @Published var paragraphSpacing: CGFloat = 10
    @Published var selectedAlignment: FontStyle.AlignmentOption = .justified
    @Published var showMetricsOverlay: Bool = true

    // MARK: Preset management
    @Published var presets: [FontStyle] = FontStyle.presets
    @Published var selectedPresetIndex: Int = 0

    func applyPreset(_ preset: FontStyle) {
        selectedFontFamily = preset.fontFamily
        fontSize = preset.fontSize
        kern = preset.kern
        lineHeightMultiple = preset.lineHeightMultiple
        paragraphSpacing = preset.paragraphSpacing
        selectedAlignment = preset.textAlignment
    }

    // MARK: Build NSAttributedString for CoreText rendering

    func buildAttributedString() -> NSAttributedString {
        let paraStyle = NSMutableParagraphStyle()
        paraStyle.lineHeightMultiple = lineHeightMultiple
        paraStyle.paragraphSpacing = paragraphSpacing
        paraStyle.alignment = selectedAlignment.nsTextAlignment

        let font = UIFont(name: selectedFontFamily, size: fontSize)
            ?? UIFont.systemFont(ofSize: fontSize)

        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .kern: kern as NSNumber,
            .paragraphStyle: paraStyle,
            .foregroundColor: UIColor.label
        ]
        return NSAttributedString(string: sampleText, attributes: attrs)
    }

    // MARK: Metrics for overlay

    func metricsInfo() -> (ascent: CGFloat, descent: CGFloat, cap: CGFloat, xH: CGFloat) {
        let font = CTFontCreateWithName(selectedFontFamily as CFString, fontSize, nil)
        return (
            ascent:  CTFontGetAscent(font),
            descent: CTFontGetDescent(font),
            cap:     CTFontGetCapHeight(font),
            xH:      CTFontGetXHeight(font)
        )
    }
}
