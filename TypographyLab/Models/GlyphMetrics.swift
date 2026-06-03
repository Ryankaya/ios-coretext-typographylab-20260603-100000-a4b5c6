import CoreText
import UIKit

// MARK: - Glyph Metrics Model

struct GlyphMetrics {
    let character: String
    let glyph: CGGlyph
    let fontName: String
    let fontSize: CGFloat
    let boundingRect: CGRect
    let advanceWidth: CGFloat
    let ascent: CGFloat
    let descent: CGFloat
    let capHeight: CGFloat
    let xHeight: CGFloat
    let leading: CGFloat
    let glyphPath: CGPath?
    let glyphName: String

    // Derived geometry helpers (all relative to a normalised canvas)
    var totalHeight: CGFloat { ascent + abs(descent) }

    static func make(character: String, fontName: String, fontSize: CGFloat) -> GlyphMetrics? {
        guard let ctFont = CTFontCreateWithName(fontName as CFString, fontSize, nil) as CTFont? else {
            return nil
        }
        var unichars = Array(character.utf16.prefix(1)).map { UniChar($0) }
        var glyphs = [CGGlyph(0)]
        let gotGlyph = CTFontGetGlyphsForCharacters(ctFont, &unichars, &glyphs, 1)
        guard gotGlyph, glyphs[0] != 0 else { return nil }

        let glyph = glyphs[0]
        var rect = CGRect.zero
        CTFontGetBoundingRectsForGlyphs(ctFont, .default, &glyphs, &rect, 1)
        var advance = CGSize.zero
        CTFontGetAdvancesForGlyphs(ctFont, .default, &glyphs, &advance, 1)

        let glyphPath = CTFontCreatePathForGlyph(ctFont, glyph, nil)
        // CTFontCopyGlyphNameForGlyph is macOS-only; use Unicode code point as the glyph name
        let scalar = character.unicodeScalars.first?.value ?? 0
        let rawName = "U+\(String(format: "%04X", scalar))"

        return GlyphMetrics(
            character: character,
            glyph: glyph,
            fontName: fontName,
            fontSize: fontSize,
            boundingRect: rect,
            advanceWidth: advance.width,
            ascent: CTFontGetAscent(ctFont),
            descent: CTFontGetDescent(ctFont),
            capHeight: CTFontGetCapHeight(ctFont),
            xHeight: CTFontGetXHeight(ctFont),
            leading: CTFontGetLeading(ctFont),
            glyphPath: glyphPath,
            glyphName: rawName
        )
    }
}

// MARK: - Path Preset

enum PathPreset: String, CaseIterable, Identifiable {
    case circle = "Circle"
    case wave   = "Wave"
    case arch   = "Arch"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .circle: return "circle"
        case .wave:   return "waveform"
        case .arch:   return "archivebox"
        }
    }

    func makePath(in bounds: CGRect) -> UIBezierPath {
        let path = UIBezierPath()
        switch self {
        case .circle:
            let radius = min(bounds.width, bounds.height) * 0.38
            let cx = bounds.midX
            let cy = bounds.midY
            path.addArc(withCenter: CGPoint(x: cx, y: cy),
                        radius: radius,
                        startAngle: -.pi / 2,
                        endAngle: .pi * 1.5,
                        clockwise: true)
        case .wave:
            let margin: CGFloat = 32
            let startX = bounds.minX + margin
            let endX   = bounds.maxX - margin
            let midY   = bounds.midY
            let segW   = (endX - startX) / 3
            path.move(to: CGPoint(x: startX, y: midY))
            for i in 0..<3 {
                let x0 = startX + CGFloat(i) * segW
                let flip: CGFloat = (i % 2 == 0) ? -1 : 1
                path.addCurve(
                    to: CGPoint(x: x0 + segW, y: midY),
                    controlPoint1: CGPoint(x: x0 + segW / 3,     y: midY + flip * 70),
                    controlPoint2: CGPoint(x: x0 + segW * 2 / 3, y: midY + flip * 70)
                )
            }
        case .arch:
            let margin: CGFloat = 48
            let startPt = CGPoint(x: bounds.minX + margin, y: bounds.maxY - 80)
            let endPt   = CGPoint(x: bounds.maxX - margin, y: bounds.maxY - 80)
            let cp      = CGPoint(x: bounds.midX, y: bounds.minY + 40)
            path.move(to: startPt)
            path.addQuadCurve(to: endPt, controlPoint: cp)
        }
        return path
    }
}
