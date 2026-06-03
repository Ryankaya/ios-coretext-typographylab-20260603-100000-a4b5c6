import Foundation
import UIKit

// MARK: - Column Layout ViewModel

@MainActor
final class ColumnLayoutViewModel: ObservableObject {
    @Published var columnCount: Int = 2
    @Published var fontFamily: String = "Georgia"
    @Published var fontSize: CGFloat = 14
    @Published var lineHeightMultiple: CGFloat = 1.45
    @Published var gutter: CGFloat = 16

    let articleText: String = """
    Typography began with the invention of movable type in the mid-15th century, when Johannes Gutenberg transformed communication forever. Before Gutenberg, books were hand-copied by scribes; after him, the written word could spread at unprecedented speed.

    The craft of type design evolved slowly through the Renaissance, when humanist calligraphers inspired the first Roman typefaces. Nicolas Jenson cut a typeface in Venice in 1470 that influenced designers for centuries. Claude Garamond later refined these forms, producing letters of extraordinary elegance and economy.

    During the Industrial Revolution, type design exploded with variety. Bold slab serifs and playful display faces competed for attention on posters and broadsheets. The Victorian era was typographically exuberant — and often chaotic.

    The 20th century brought modernist discipline. The Bauhaus championed geometric simplicity; the International Typographic Style pioneered the grid. Fonts like Helvetica and Univers became symbols of rational, universal communication.

    Today, variable fonts allow a single file to contain thousands of type variations along multiple axes: weight, width, optical size, and more. OpenType features enable ligatures, contextual alternates, and small caps. Type has never been more expressive — or more technically sophisticated.

    Great typography is invisible. It guides the eye without drawing attention to itself, creating a seamless reading experience that feels both natural and inevitable. That invisibility is the highest achievement of the typographer's art.
    """

    func buildAttributedString() -> NSAttributedString {
        let paraStyle = NSMutableParagraphStyle()
        paraStyle.lineHeightMultiple = lineHeightMultiple
        paraStyle.paragraphSpacing = 8
        paraStyle.alignment = .justified
        paraStyle.hyphenationFactor = 0.9

        let headlineFont = UIFont(name: "\(fontFamily)-Bold", size: fontSize + 4)
            ?? UIFont.boldSystemFont(ofSize: fontSize + 4)
        let bodyFont = UIFont(name: fontFamily, size: fontSize)
            ?? UIFont.systemFont(ofSize: fontSize)

        let result = NSMutableAttributedString()

        // Headline
        let headStyle = NSMutableParagraphStyle()
        headStyle.paragraphSpacing = 12
        headStyle.alignment = .left
        result.append(NSAttributedString(
            string: "A Brief History of Typography\n",
            attributes: [.font: headlineFont, .foregroundColor: UIColor.label,
                         .paragraphStyle: headStyle, .kern: 0.5 as NSNumber]
        ))

        // Body
        result.append(NSAttributedString(
            string: articleText,
            attributes: [.font: bodyFont, .foregroundColor: UIColor.label,
                         .paragraphStyle: paraStyle, .kern: 0.1 as NSNumber]
        ))
        return result
    }
}
