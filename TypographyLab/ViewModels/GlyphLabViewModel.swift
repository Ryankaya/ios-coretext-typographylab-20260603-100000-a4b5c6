import Foundation
import UIKit
import CoreText

// MARK: - Glyph Lab ViewModel

@MainActor
final class GlyphLabViewModel: ObservableObject {
    @Published var inputCharacter: String = "A"
    @Published var fontFamily: String = "Georgia"
    @Published var fontSize: CGFloat = 180
    @Published var showAscent: Bool = true
    @Published var showDescent: Bool = true
    @Published var showCapHeight: Bool = true
    @Published var showXHeight: Bool = true
    @Published var showBoundingBox: Bool = true
    @Published var showAdvanceWidth: Bool = true

    @Published private(set) var metrics: GlyphMetrics?

    func refresh() {
        let char = String(inputCharacter.prefix(1))
        guard !char.isEmpty else { return }
        metrics = GlyphMetrics.make(
            character: char,
            fontName: fontFamily,
            fontSize: fontSize
        )
    }
}
