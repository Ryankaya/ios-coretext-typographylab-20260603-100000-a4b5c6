import UIKit

// MARK: - Font Style Model

struct FontStyle: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var fontFamily: String
    var fontSize: CGFloat
    var kern: CGFloat
    var lineHeightMultiple: CGFloat
    var paragraphSpacing: CGFloat
    var textAlignment: AlignmentOption
    var colorHex: String

    enum AlignmentOption: String, Codable, CaseIterable, Identifiable {
        case left = "Left"
        case center = "Center"
        case right = "Right"
        case justified = "Justified"

        var id: String { rawValue }

        var nsTextAlignment: NSTextAlignment {
            switch self {
            case .left: return .left
            case .center: return .center
            case .right: return .right
            case .justified: return .justified
            }
        }

        var systemImageName: String {
            switch self {
            case .left: return "text.alignleft"
            case .center: return "text.aligncenter"
            case .right: return "text.alignright"
            case .justified: return "text.justify"
            }
        }
    }

    var uiColor: UIColor {
        UIColor(hex: colorHex) ?? .label
    }

    // MARK: Presets

    static let presets: [FontStyle] = [
        FontStyle(
            name: "Editorial",
            fontFamily: "Georgia",
            fontSize: 18,
            kern: 0.2,
            lineHeightMultiple: 1.5,
            paragraphSpacing: 10,
            textAlignment: .justified,
            colorHex: "#1A1A2E"
        ),
        FontStyle(
            name: "Display",
            fontFamily: "Futura-Medium",
            fontSize: 26,
            kern: 2.0,
            lineHeightMultiple: 1.2,
            paragraphSpacing: 8,
            textAlignment: .center,
            colorHex: "#2D3561"
        ),
        FontStyle(
            name: "Sans",
            fontFamily: "HelveticaNeue-Light",
            fontSize: 16,
            kern: 0.5,
            lineHeightMultiple: 1.4,
            paragraphSpacing: 6,
            textAlignment: .left,
            colorHex: "#0D0D0D"
        ),
        FontStyle(
            name: "Mono",
            fontFamily: "Menlo-Regular",
            fontSize: 15,
            kern: 0.3,
            lineHeightMultiple: 1.6,
            paragraphSpacing: 4,
            textAlignment: .left,
            colorHex: "#2E4057"
        )
    ]
}

// MARK: - Available Font Families

struct AvailableFonts {
    static let families: [String] = [
        "Georgia",
        "Palatino-Roman",
        "TimesNewRomanPSMT",
        "Futura-Medium",
        "HelveticaNeue",
        "HelveticaNeue-Light",
        "HelveticaNeue-Thin",
        "AvenirNext-Regular",
        "AvenirNext-Medium",
        "GillSans",
        "GillSans-Light",
        "Menlo-Regular",
        "Courier-Bold",
        "AmericanTypewriter",
        "Baskerville",
        "Didot",
        "Optima-Regular",
        "TrebuchetMS"
    ]
}

// MARK: - UIColor Hex Extension

extension UIColor {
    convenience init?(hex: String) {
        var hexString = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexString = hexString.hasPrefix("#") ? String(hexString.dropFirst()) : hexString
        guard hexString.count == 6, let hexValue = UInt64(hexString, radix: 16) else { return nil }
        let r = CGFloat((hexValue & 0xFF0000) >> 16) / 255
        let g = CGFloat((hexValue & 0x00FF00) >> 8) / 255
        let b = CGFloat(hexValue & 0x0000FF) / 255
        self.init(red: r, green: g, blue: b, alpha: 1.0)
    }
}
