import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            TextStudioView()
                .tabItem {
                    Label("Studio", systemImage: "textformat")
                }

            PathTextView()
                .tabItem {
                    Label("Path Text", systemImage: "scribble.variable")
                }

            ColumnLayoutView()
                .tabItem {
                    Label("Columns", systemImage: "rectangle.split.2x1")
                }

            GlyphLabView()
                .tabItem {
                    Label("Glyph Lab", systemImage: "magnifyingglass.circle")
                }
        }
    }
}

#Preview {
    ContentView()
}
