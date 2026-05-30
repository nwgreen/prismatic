import SwiftUI

struct GalleryView: View {
    let tint = UIColor(red: 0.4, green: 0.85, blue: 0.95, alpha: 1)
    @State private var page = 0
    private let shapes = CrystalShape.gallery

    var body: some View {
        ZStack(alignment: .bottom) {

            TabView(selection: $page) {
                ForEach(shapes.indices, id: \.self) { i in
                    CrystalView(shape: shapes[i], tint: tint)
                        .tag(i)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea()

            // Controls overlay — label, dots, prev/next
            VStack(spacing: 8) {
                Text(shapes[page].label)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.75))
                    .animation(.none, value: page)

                HStack(spacing: 20) {
                    Button {
                        withAnimation(.spring(duration: 0.3)) { page = max(0, page - 1) }
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(page > 0 ? .white : .white.opacity(0.2))
                    }
                    .disabled(page == 0)

                    HStack(spacing: 4) {
                        ForEach(shapes.indices, id: \.self) { i in
                            let active = i == page
                            Circle()
                                .fill(active ? Color.white : Color.white.opacity(0.3))
                                .frame(width: active ? 6 : 4, height: active ? 6 : 4)
                                .animation(.spring(duration: 0.25), value: page)
                        }
                    }

                    Button {
                        withAnimation(.spring(duration: 0.3)) { page = min(shapes.count - 1, page + 1) }
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(page < shapes.count - 1 ? .white : .white.opacity(0.2))
                    }
                    .disabled(page == shapes.count - 1)
                }
            }
            .padding(.bottom, 56)
        }
        .background(Color.black)
    }
}

#Preview { GalleryView() }
