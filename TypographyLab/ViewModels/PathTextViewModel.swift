import Foundation
import UIKit

// MARK: - Path Text ViewModel

@MainActor
final class PathTextViewModel: ObservableObject {
    @Published var pathText: String = "CoreText — The art of typography flows along every curve and contour"
    @Published var selectedPreset: PathPreset = .circle
    @Published var fontFamily: String = "Futura-Medium"
    @Published var fontSize: CGFloat = 20
    @Published var kern: CGFloat = 1.5
    @Published var showGuidePath: Bool = true
    @Published var textColor: UIColor = .systemIndigo

    func buildAttributes() -> [NSAttributedString.Key: Any] {
        let font = UIFont(name: fontFamily, size: fontSize)
            ?? UIFont.systemFont(ofSize: fontSize, weight: .medium)
        return [
            .font: font,
            .kern: kern as NSNumber,
            .foregroundColor: textColor
        ]
    }
}
