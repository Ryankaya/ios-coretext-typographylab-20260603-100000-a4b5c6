import UIKit
import CoreText
import SwiftUI

// MARK: - Glyph Anatomy UIView
// Draws the glyph outline (CTFontCreatePathForGlyph) with typographic metric guidelines.

final class GlyphCanvasView: UIView {
    var metrics: GlyphMetrics?
    var showAscent: Bool = true
    var showDescent: Bool = true
    var showCapHeight: Bool = true
    var showXHeight: Bool = true
    var showBoundingBox: Bool = true
    var showAdvanceWidth: Bool = true

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext(),
              let m = metrics else {
            // placeholder
            let msg = "Enter a character above"
            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 16, weight: .regular),
                .foregroundColor: UIColor.tertiaryLabel
            ]
            let str = NSAttributedString(string: msg, attributes: attrs)
            let size = str.size()
            str.draw(at: CGPoint(x: rect.midX - size.width / 2, y: rect.midY - size.height / 2))
            return
        }

        let padding: CGFloat = 32
        let drawH = rect.height - padding * 2

        // Scale factor: fit glyph's total height (ascent + descent) into the draw area
        let totalH = m.ascent + m.descent
        let scale = totalH > 0 ? drawH / totalH : 1.0

        // Baseline Y in UIKit coords (origin top-left)
        let baselineY = padding + m.ascent * scale

        // Horizontal centering: place glyph horizontally centred
        let scaledAdvance = m.advanceWidth * scale
        let startX = (rect.width - scaledAdvance) / 2

        // MARK: Draw metric guidelines (UIKit coords, no flip needed)
        ctx.saveGState()
        ctx.setLineWidth(1.0)

        func hLine(y: CGFloat, color: UIColor, dash: [CGFloat] = []) {
            ctx.setStrokeColor(color.cgColor)
            if !dash.isEmpty { ctx.setLineDash(phase: 0, lengths: dash) }
            else { ctx.setLineDash(phase: 0, lengths: []) }
            ctx.move(to: CGPoint(x: padding, y: y))
            ctx.addLine(to: CGPoint(x: rect.width - padding, y: y))
            ctx.strokePath()
        }

        if showAscent    { hLine(y: padding, color: .systemBlue.withAlphaComponent(0.5), dash: [6, 3]) }
        if showCapHeight { hLine(y: baselineY - m.capHeight * scale, color: .systemGreen.withAlphaComponent(0.6), dash: [4, 3]) }
        if showXHeight   { hLine(y: baselineY - m.xHeight * scale,   color: .systemOrange.withAlphaComponent(0.6), dash: [4, 3]) }

        // Baseline — solid red
        ctx.setLineDash(phase: 0, lengths: [])
        ctx.setStrokeColor(UIColor.systemRed.withAlphaComponent(0.7).cgColor)
        ctx.setLineWidth(1.5)
        ctx.move(to: CGPoint(x: padding, y: baselineY))
        ctx.addLine(to: CGPoint(x: rect.width - padding, y: baselineY))
        ctx.strokePath()

        if showDescent {
            ctx.setLineWidth(1.0)
            hLine(y: baselineY + m.descent * scale, color: .systemPurple.withAlphaComponent(0.5), dash: [6, 3])
        }

        // Bounding box
        if showBoundingBox {
            let bbRect = CGRect(
                x: startX + m.boundingRect.minX * scale,
                y: baselineY - (m.boundingRect.maxY) * scale,
                width: m.boundingRect.width * scale,
                height: m.boundingRect.height * scale
            )
            ctx.setStrokeColor(UIColor.systemGray.withAlphaComponent(0.4).cgColor)
            ctx.setLineWidth(0.75)
            ctx.setLineDash(phase: 0, lengths: [3, 3])
            ctx.stroke(bbRect)
        }

        // Advance width arrow
        if showAdvanceWidth {
            ctx.setLineDash(phase: 0, lengths: [])
            ctx.setStrokeColor(UIColor.systemTeal.withAlphaComponent(0.7).cgColor)
            ctx.setLineWidth(1.5)
            let arrowY = baselineY + m.descent * scale + 20
            ctx.move(to: CGPoint(x: startX, y: arrowY))
            ctx.addLine(to: CGPoint(x: startX + scaledAdvance, y: arrowY))
            ctx.strokePath()
            // Arrow heads
            for (x, flip) in [(startX, CGFloat(-1)), (startX + scaledAdvance, CGFloat(1))] {
                ctx.move(to: CGPoint(x: x, y: arrowY))
                ctx.addLine(to: CGPoint(x: x + flip * 8, y: arrowY - 5))
                ctx.move(to: CGPoint(x: x, y: arrowY))
                ctx.addLine(to: CGPoint(x: x + flip * 8, y: arrowY + 5))
                ctx.strokePath()
            }
        }
        ctx.restoreGState()

        // MARK: Draw glyph path (CoreText, flip needed)
        guard let glyphPath = m.glyphPath else { return }

        ctx.saveGState()
        // Apply transform: scale + translate so baseline aligns to baselineY
        var transform = CGAffineTransform(scaleX: scale, y: -scale)
            .translatedBy(x: startX / scale, y: -baselineY / scale)
        // The path is in font units (origin = baseline). After our flip (y: -scale),
        // y=0 in font units maps to baselineY in screen coords:
        // screen_y = -scale * font_y + baselineY ✓

        let transformedPath = glyphPath.copy(using: &transform)!

        // Fill with a nice semi-transparent color
        ctx.setFillColor(UIColor.label.withAlphaComponent(0.88).cgColor)
        ctx.addPath(transformedPath)
        ctx.fillPath()
        ctx.restoreGState()

        // MARK: Legend labels (UIKit coords)
        drawLegend(in: rect, baselineY: baselineY, m: m, scale: scale)
    }

    private func drawLegend(in rect: CGRect, baselineY: CGFloat, m: GlyphMetrics, scale: CGFloat) {
        let labelAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.monospacedSystemFont(ofSize: 9, weight: .regular),
            .foregroundColor: UIColor.secondaryLabel
        ]
        func label(_ text: String, y: CGFloat, color: UIColor) {
            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.monospacedSystemFont(ofSize: 9, weight: .semibold),
                .foregroundColor: color.withAlphaComponent(0.75)
            ]
            let str = NSAttributedString(string: text, attributes: attrs)
            str.draw(at: CGPoint(x: 6, y: y - 10))
        }

        if showAscent    { label("ascent",     y: 32,                              color: .systemBlue) }
        if showCapHeight { label("cap height", y: baselineY - m.capHeight * scale, color: .systemGreen) }
        if showXHeight   { label("x-height",   y: baselineY - m.xHeight * scale,   color: .systemOrange) }
        label("baseline",  y: baselineY,                            color: .systemRed)
        if showDescent   { label("descent",    y: baselineY + m.descent * scale,   color: .systemPurple) }

        // Glyph name + advance
        let info = "glyph: \(m.glyphName)  adv: \(String(format: "%.1f", m.advanceWidth))pt"
        let infoStr = NSAttributedString(string: info, attributes: labelAttrs)
        infoStr.draw(at: CGPoint(x: 8, y: rect.height - 20))
    }

    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: 380)
    }
}

// MARK: - SwiftUI Representable

struct GlyphCanvas: UIViewRepresentable {
    let metrics: GlyphMetrics?
    let showAscent: Bool
    let showDescent: Bool
    let showCapHeight: Bool
    let showXHeight: Bool
    let showBoundingBox: Bool
    let showAdvanceWidth: Bool

    func makeUIView(context: Context) -> GlyphCanvasView {
        let view = GlyphCanvasView()
        view.backgroundColor = UIColor.secondarySystemBackground
        view.layer.cornerRadius = 12
        view.clipsToBounds = true
        return view
    }

    func updateUIView(_ uiView: GlyphCanvasView, context: Context) {
        uiView.metrics        = metrics
        uiView.showAscent     = showAscent
        uiView.showDescent    = showDescent
        uiView.showCapHeight  = showCapHeight
        uiView.showXHeight    = showXHeight
        uiView.showBoundingBox   = showBoundingBox
        uiView.showAdvanceWidth  = showAdvanceWidth
        uiView.setNeedsDisplay()
    }
}
