# TypographyLab

A professional-grade iOS typography playground built entirely on **CoreText** — Apple's low-level text layout and rendering framework. Every glyph is drawn directly onto a `CGContext` with full control over metrics, positioning, and path geometry.

## Features

### 1. Text Studio
Live CoreText renderer using `CTFramesetterCreateWithAttributedString` + `CTFramesetterCreateFrame`. Real-time sliders control:
- Font family (18 typefaces)
- Font size, kern, line-height multiple, paragraph spacing
- Text alignment (left / center / right / justified)
- **Metric guidelines overlay** — visual ascent, cap-height, x-height, baseline, and descent lines drawn via `CTFrameGetLineOrigins`

### 2. Path Text
Text flows along any bezier path using per-glyph positioning:
- **Three preset paths**: Circle, Wave, Arch
- Glyphs extracted from `CTLineGetGlyphRuns` / `CTRunGetGlyphs`
- Advance widths from `CTFontGetAdvancesForGlyphs`
- Arc-length parameterization via a custom `PathSampler` (`CGPath.applyWithBlock` → cumulative lengths array → binary-search lookup)
- Each glyph rotated to match the path tangent angle

### 3. Column Layout
Magazine-style multi-column layout (1–3 columns):
- Single `CTFramesetterCreateFrame` call with a `CGMutablePath` containing **multiple column rectangles** — CoreText flows text across all columns automatically
- Adjustable gutter, font, and line-height
- Renders a headline in bold with `NSAttributedString` composition + body copy with justified alignment and hyphenation

### 4. Glyph Lab
Anatomical single-glyph inspector:
- Glyph outline from `CTFontCreatePathForGlyph` scaled and rendered onto a `CGContext`
- Overlay guides: ascent, cap-height, x-height, baseline, descent, bounding box (`CTFontGetBoundingRectsForGlyphs`), advance-width arrow
- Metrics via `CTFontGetAscent`, `CTFontGetDescent`, `CTFontGetCapHeight`, `CTFontGetXHeight`, `CTFontGetAdvancesForGlyphs`
- Quick-pick palette of interesting characters (ligatures, special symbols)

## Architecture

**MVVM** with `@MainActor` ViewModels and `ObservableObject`:

```
Models/       — FontStyle, GlyphMetrics, PathPreset (value types, Codable)
Helpers/      — PathSampler (arc-length bezier parameterization)
ViewModels/   — TextStudioViewModel, PathTextViewModel,
                ColumnLayoutViewModel, GlyphLabViewModel (@MainActor)
Views/        — SwiftUI views + UIViewRepresentable bridges to CoreText UIViews
```

Each CoreText canvas is a `UIView` subclass that overrides `draw(_ rect:)` and wraps in `UIViewRepresentable`.

## Apple Documentation References

- [CoreText Framework Overview](https://developer.apple.com/documentation/coretext)
- [CTFramesetter — text layout into geometric shapes](https://developer.apple.com/documentation/coretext/ctframesetter)
- [CTFont — font metrics, glyph access, path creation](https://developer.apple.com/documentation/coretext/ctfont)
- [CTLine / CTRun — per-glyph access for advanced rendering](https://developer.apple.com/documentation/coretext/ctline)
- [CTFontCreatePathForGlyph — glyph outline as CGPath](https://developer.apple.com/documentation/coretext/1509527-ctfontcreateglyphpathforcharacte)

## Requirements

- iOS 16.2+
- Xcode 15+
- Swift 5.9
