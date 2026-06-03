import UIKit
import CoreText
import SwiftUI

// MARK: - Path Text UIView
// Renders NSAttributedString glyphs one-by-one along a bezier path.

final class PathTextCanvasView: UIView {
    var attributedString: NSAttributedString?
    var bezierPath: UIBezierPath?
    var showGuidePath: Bool = true

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext(),
              let attrStr = attributedString,
              let path = bezierPath else { return }

        // Draw guide path in UIKit coordinates (no flip)
        if showGuidePath {
            ctx.saveGState()
            ctx.setStrokeColor(UIColor.systemBlue.withAlphaComponent(0.22).cgColor)
            ctx.setLineWidth(1.5)
            ctx.setLineDash(phase: 0, lengths: [6, 4])
            ctx.addPath(path.cgPath)
            ctx.strokePath()
            ctx.restoreGState()
        }

        // Flip context for CoreText (bottom-left origin)
        ctx.saveGState()
        ctx.textMatrix = .identity
        ctx.translateBy(x: 0, y: rect.height)
        ctx.scaleBy(x: 1, y: -1)

        let sampler = PathSampler(path: path)
        guard sampler.totalLength > 0 else {
            ctx.restoreGState()
            return
        }

        let line = CTLineCreateWithAttributedString(attrStr as CFAttributedString)
        let glyphRuns = CTLineGetGlyphRuns(line) as? [CTRun] ?? []
        let fallbackFont = CTFontCreateWithName("Georgia" as CFString, 18, nil)

        var distanceAlongPath: CGFloat = 0

        for run in glyphRuns {
            // Extract CTFont from run attributes (CoreText returns CTFont here, not UIFont)
            let runAttrs = CTRunGetAttributes(run) as NSDictionary
            let ctFont: CTFont
            if let fontRef = runAttrs[kCTFontAttributeName as String] {
                ctFont = fontRef as! CTFont
            } else {
                ctFont = fallbackFont
            }

            let glyphCount = CTRunGetGlyphCount(run)
            var glyphs   = [CGGlyph](repeating: 0, count: glyphCount)
            var advances = [CGSize](repeating: .zero, count: glyphCount)

            CTRunGetGlyphs(run, CFRange(location: 0, length: glyphCount), &glyphs)
            CTFontGetAdvancesForGlyphs(ctFont, .default, glyphs, &advances, glyphCount)

            for i in 0..<glyphCount {
                let advanceW = advances[i].width
                // Centre each glyph on the path
                let centreOffset = distanceAlongPath + advanceW / 2
                guard centreOffset <= sampler.totalLength else { break }

                let (point, angle) = sampler.sample(atLength: centreOffset)
                // Convert UIKit y to flipped CoreText space
                let flippedY = rect.height - point.y

                ctx.saveGState()
                ctx.translateBy(x: point.x, y: flippedY)
                ctx.rotate(by: angle)

                let glyphPos = CGPoint(x: -advanceW / 2, y: 0)
                CTFontDrawGlyphs(ctFont, [glyphs[i]], [glyphPos], 1, ctx)

                ctx.restoreGState()
                distanceAlongPath += advanceW
            }
        }

        ctx.restoreGState()
    }

    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: 340)
    }
}

// MARK: - SwiftUI Representable

struct PathTextCanvas: UIViewRepresentable {
    let attributedString: NSAttributedString
    let preset: PathPreset
    let showGuidePath: Bool

    func makeUIView(context: Context) -> PathTextCanvasView {
        let view = PathTextCanvasView()
        view.backgroundColor = UIColor.secondarySystemBackground
        view.layer.cornerRadius = 12
        view.clipsToBounds = true
        return view
    }

    func updateUIView(_ uiView: PathTextCanvasView, context: Context) {
        uiView.attributedString = attributedString
        uiView.showGuidePath = showGuidePath
        let canvasBounds = uiView.bounds.isEmpty
            ? CGRect(x: 0, y: 0, width: 340, height: 340)
            : uiView.bounds
        uiView.bezierPath = preset.makePath(in: canvasBounds)
        uiView.setNeedsDisplay()
    }
}
