import SwiftUI

@Animatable
struct MorphingModifier: ViewModifier {
    var blurRadius: CGFloat
    var progress: CGFloat

    func body(content: Content) -> some View {
        content
            .compositingGroup()
            .blur(radius: blurRadius * blurProgress)
            .visualEffect { content, proxy in
                content.layerEffect(ShaderLibrary.alphaThreshold(), maxSampleOffset: proxy.size)
            }
    }

    private var blurProgress: CGFloat {
        progress > 0.5 ? abs(1 - progress) : progress
    }
}

extension View {
    func morphingTransion(blurRadius: CGFloat, progress: CGFloat) -> some View {
        self.modifier(MorphingModifier(blurRadius: blurRadius, progress: progress))
    }
}

struct ContentView: View {
    let symbols = [
        "star.fill",
        "triangle.fill",
        "heart.fill",
        "sparkles",
        "apple.logo",
        "flame.fill",
        "gearshape.fill",
        "swift",
        "cloud.fill",
        "car.fill"
    ]

    @State var toggle = false
    @State var current = "star.fill"
    @State var next: String?
    @State var selection: String?
    var body: some View {
        VStack(spacing: 150) {
            Spacer()

            ZStack {
                if toggle {
                    Image(systemName: next ?? current)
                        .font(.system(size: 150))
                        .foregroundStyle(.blue)
                } else {
                    Image(systemName: current)
                        .font(.system(size: 150))
                        .foregroundStyle(.blue)
                }
            }
            .frame(width: 60, height: 60)
            .morphingTransion(blurRadius: 50, progress: toggle ? 1 : 0)

            LazyHGrid(rows: Array(repeating: GridItem(spacing: 20), count: 2), spacing: 30) {
                ForEach(symbols, id: \.self) { symbol in
                    Image(systemName: symbol)
                        .font(.title)
                        .foregroundStyle(selection == symbol ? Color.blue : Color.black)
                        .onTapGesture {
                            selection = symbol
                            withAnimation(.interpolatingSpring(duration: 0.7)) {
                                if toggle {
                                    current = symbol
                                } else {
                                    next = symbol
                                }
                                toggle.toggle()
                            }
                        }
                }
            }

            Spacer()
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
