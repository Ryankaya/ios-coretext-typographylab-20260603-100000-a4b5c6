import UIKit
import CoreText
import SwiftUI

// MARK: - CoreText Rendering UIView

final class CoreTextCanvasView: UIView {
    var attributedString: NSAttributedString?
    var showMetrics: Bool = true
    var metricsInfo: (ascent: CGFloat, descent: CGFloat, cap: CGFloat, xH: CGFloat) = (0, 0, 0, 0)

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext(),
              let attrStr = attributedString else { return }

        let padding: CGFloat = 16
        let drawRect = rect.insetBy(dx: padding, dy: padding)

        // CoreText uses a bottom-left coordinate origin; flip UIKit's top-left system
        ctx.textMatrix = .identity
        ctx.translateBy(x: 0, y: rect.height)
        ctx.scaleBy(x: 1, y: -1)

        let path = CGMutablePath()
        path.addRect(drawRect)

        let framesetter = CTFramesetterCreateWithAttributedString(attrStr as CFAttributedString)
        let frame = CTFramesetterCreateFrame(framesetter, CFRange(location: 0, length: 0), path, nil)

        // Draw metrics overlay BEFORE text (in flipped coordinate space)
        if showMetrics && metricsInfo.ascent > 0 {
            drawMetricsOverlay(ctx: ctx, frame: frame, drawRect: drawRect)
        }

        CTFrameDraw(frame, ctx)
    }

    private func drawMetricsOverlay(ctx: CGContext, frame: CTFrame, drawRect: CGRect) {
        guard let lines = CTFrameGetLines(frame) as? [CTLine], !lines.isEmpty else { return }

        var origins = [CGPoint](repeating: .zero, count: lines.count)
        CTFrameGetLineOrigins(frame, CFRange(location: 0, length: 0), &origins)

        ctx.saveGState()
        // Draw a guide for the first 3 lines to keep the canvas readable
        let lineCount = min(lines.count, 3)
        for i in 0..<lineCount {
            let origin = origins[i]
            // Translate origin from frame's coordinate space
            let baselineY = drawRect.minY + origin.y

            // Ascent line
            ctx.setStrokeColor(UIColor.systemBlue.withAlphaComponent(0.35).cgColor)
            ctx.setLineWidth(0.8)
            ctx.move(to: CGPoint(x: drawRect.minX, y: baselineY + metricsInfo.ascent))
            ctx.addLine(to: CGPoint(x: drawRect.maxX, y: baselineY + metricsInfo.ascent))
            ctx.strokePath()

            // Cap height
            ctx.setStrokeColor(UIColor.systemGreen.withAlphaComponent(0.45).cgColor)
            ctx.move(to: CGPoint(x: drawRect.minX, y: baselineY + metricsInfo.cap))
            ctx.addLine(to: CGPoint(x: drawRect.maxX, y: baselineY + metricsInfo.cap))
            ctx.strokePath()

            // x-height
            ctx.setStrokeColor(UIColor.systemOrange.withAlphaComponent(0.45).cgColor)
            ctx.move(to: CGPoint(x: drawRect.minX, y: baselineY + metricsInfo.xH))
            ctx.addLine(to: CGPoint(x: drawRect.maxX, y: baselineY + metricsInfo.xH))
            ctx.strokePath()

            // Baseline
            ctx.setStrokeColor(UIColor.systemRed.withAlphaComponent(0.5).cgColor)
            ctx.setLineWidth(1.2)
            ctx.move(to: CGPoint(x: drawRect.minX, y: baselineY))
            ctx.addLine(to: CGPoint(x: drawRect.maxX, y: baselineY))
            ctx.strokePath()

            // Descent line
            ctx.setStrokeColor(UIColor.systemPurple.withAlphaComponent(0.35).cgColor)
            ctx.setLineWidth(0.8)
            ctx.move(to: CGPoint(x: drawRect.minX, y: baselineY - metricsInfo.descent))
            ctx.addLine(to: CGPoint(x: drawRect.maxX, y: baselineY - metricsInfo.descent))
            ctx.strokePath()
        }
        ctx.restoreGState()
    }

    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: 340)
    }
}

// MARK: - SwiftUI Representable

struct CoreTextCanvas: UIViewRepresentable {
    let attributedString: NSAttributedString
    let showMetrics: Bool
    let metricsInfo: (ascent: CGFloat, descent: CGFloat, cap: CGFloat, xH: CGFloat)

    func makeUIView(context: Context) -> CoreTextCanvasView {
        let view = CoreTextCanvasView()
        view.backgroundColor = UIColor.secondarySystemBackground
        view.layer.cornerRadius = 12
        view.clipsToBounds = true
        return view
    }

    func updateUIView(_ uiView: CoreTextCanvasView, context: Context) {
        uiView.attributedString = attributedString
        uiView.showMetrics = showMetrics
        uiView.metricsInfo = metricsInfo
        uiView.setNeedsDisplay()
    }
}
