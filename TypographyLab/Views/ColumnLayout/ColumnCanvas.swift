import UIKit
import CoreText
import SwiftUI

// MARK: - Multi-Column Layout UIView
// Uses a single CTFramesetter with a CGMutablePath that contains
// multiple column rectangles — CoreText flows text across them automatically.

final class ColumnCanvasView: UIView {
    var attributedString: NSAttributedString?
    var columnCount: Int = 2
    var gutter: CGFloat = 16

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext(),
              let attrStr = attributedString else { return }

        let padding: CGFloat = 16
        let drawRect = rect.insetBy(dx: padding, dy: padding)

        // Build multi-column path
        let path = CGMutablePath()
        let totalGutter = gutter * CGFloat(columnCount - 1)
        let colWidth = (drawRect.width - totalGutter) / CGFloat(columnCount)

        for col in 0..<columnCount {
            let x = drawRect.minX + CGFloat(col) * (colWidth + gutter)
            let colRect = CGRect(x: x, y: drawRect.minY, width: colWidth, height: drawRect.height)
            path.addRect(colRect)
        }

        // Draw column dividers
        ctx.saveGState()
        ctx.setStrokeColor(UIColor.separator.cgColor)
        ctx.setLineWidth(0.5)
        for col in 1..<columnCount {
            let divX = drawRect.minX + CGFloat(col) * (colWidth + gutter) - gutter / 2
            ctx.move(to: CGPoint(x: divX, y: drawRect.minY + 8))
            ctx.addLine(to: CGPoint(x: divX, y: drawRect.maxY - 8))
        }
        ctx.strokePath()
        ctx.restoreGState()

        // Flip coordinate system for CoreText
        ctx.textMatrix = .identity
        ctx.translateBy(x: 0, y: rect.height)
        ctx.scaleBy(x: 1, y: -1)

        let framesetter = CTFramesetterCreateWithAttributedString(attrStr as CFAttributedString)
        let frame = CTFramesetterCreateFrame(framesetter, CFRange(location: 0, length: 0), path, nil)
        CTFrameDraw(frame, ctx)
    }

    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: 480)
    }
}

// MARK: - SwiftUI Representable

struct ColumnCanvas: UIViewRepresentable {
    let attributedString: NSAttributedString
    let columnCount: Int
    let gutter: CGFloat

    func makeUIView(context: Context) -> ColumnCanvasView {
        let view = ColumnCanvasView()
        view.backgroundColor = UIColor.systemBackground
        view.layer.cornerRadius = 12
        view.layer.borderColor = UIColor.separator.cgColor
        view.layer.borderWidth = 0.5
        view.clipsToBounds = true
        return view
    }

    func updateUIView(_ uiView: ColumnCanvasView, context: Context) {
        uiView.attributedString = attributedString
        uiView.columnCount = columnCount
        uiView.gutter = gutter
        uiView.setNeedsDisplay()
    }
}
