import UIKit

// MARK: - Arc-Length Parameterized Path Sampler
// Samples a UIBezierPath into many line segments, then provides
// fast arc-length → (point, tangent-angle) lookup via linear interpolation.

struct PathSampler {
    private let points: [CGPoint]
    private let cumLengths: [CGFloat]
    let totalLength: CGFloat

    init(path: UIBezierPath, sampleCount: Int = 800) {
        var pts: [CGPoint] = []
        // Walk the CGPath elements and flatten into line segments
        path.cgPath.applyWithBlock { elementPtr in
            let el = elementPtr.pointee
            switch el.type {
            case .moveToPoint:
                pts.append(el.points[0])
            case .addLineToPoint:
                pts.append(el.points[0])
            case .addQuadCurveToPoint:
                guard let last = pts.last else { return }
                let p0 = last
                let cp = el.points[0]
                let p1 = el.points[1]
                let steps = sampleCount / 10
                for i in 1...steps {
                    let t = CGFloat(i) / CGFloat(steps)
                    let x = (1-t)*(1-t)*p0.x + 2*(1-t)*t*cp.x + t*t*p1.x
                    let y = (1-t)*(1-t)*p0.y + 2*(1-t)*t*cp.y + t*t*p1.y
                    pts.append(CGPoint(x: x, y: y))
                }
            case .addCurveToPoint:
                guard let last = pts.last else { return }
                let p0  = last
                let cp1 = el.points[0]
                let cp2 = el.points[1]
                let p3  = el.points[2]
                let steps = sampleCount / 8
                for i in 1...steps {
                    let t = CGFloat(i) / CGFloat(steps)
                    let mt = 1 - t
                    let x = mt*mt*mt*p0.x + 3*mt*mt*t*cp1.x + 3*mt*t*t*cp2.x + t*t*t*p3.x
                    let y = mt*mt*mt*p0.y + 3*mt*mt*t*cp1.y + 3*mt*t*t*cp2.y + t*t*t*p3.y
                    pts.append(CGPoint(x: x, y: y))
                }
            case .closeSubpath:
                if let first = pts.first { pts.append(first) }
            @unknown default:
                break
            }
        }

        // Build cumulative arc-length table
        var lengths: [CGFloat] = [0]
        var total: CGFloat = 0
        for i in 1..<pts.count {
            let dx = pts[i].x - pts[i-1].x
            let dy = pts[i].y - pts[i-1].y
            total += sqrt(dx*dx + dy*dy)
            lengths.append(total)
        }
        self.points = pts
        self.cumLengths = lengths
        self.totalLength = total
    }

    /// Returns the (position, tangent-angle-in-radians) at the given arc-length offset.
    func sample(atLength length: CGFloat) -> (point: CGPoint, angle: CGFloat) {
        let clamped = max(0, min(length, totalLength))
        guard cumLengths.count >= 2 else {
            return (points.first ?? .zero, 0)
        }
        // Binary search for the segment containing `clamped`
        var lo = 0
        var hi = cumLengths.count - 1
        while lo < hi - 1 {
            let mid = (lo + hi) / 2
            if cumLengths[mid] <= clamped { lo = mid } else { hi = mid }
        }
        let t: CGFloat
        let segLen = cumLengths[hi] - cumLengths[lo]
        if segLen == 0 { t = 0 } else { t = (clamped - cumLengths[lo]) / segLen }

        let p0 = points[lo]
        let p1 = points[hi]
        let x = p0.x + t * (p1.x - p0.x)
        let y = p0.y + t * (p1.y - p0.y)
        let angle = atan2(p1.y - p0.y, p1.x - p0.x)
        return (CGPoint(x: x, y: y), angle)
    }
}
