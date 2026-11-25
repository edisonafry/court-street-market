import SwiftUI

/// What to show in the full-screen photo viewer. Use with `.photoViewer(item:)`.
struct PhotoViewerItem: Identifiable {
    let id = UUID()
    let photos: [ListingPhoto]
    let title: String
    var start: Int = 0
}

extension View {
    /// Presents the full-screen photo viewer when `item` is set.
    func photoViewer(item: Binding<PhotoViewerItem?>) -> some View {
        fullScreenCover(item: item) { PhotoViewer(item: $0) }
    }
}

/// Full-screen listing photos: swipe between photos, pinch or double-tap to zoom, drag to pan while zoomed.
/// Opened by tapping a photo on the product page (buyers) or on a listing (sellers).
struct PhotoViewer: View {
    let item: PhotoViewerItem
    @State private var index: Int
    @Environment(\.dismiss) private var dismiss

    init(item: PhotoViewerItem) {
        self.item = item
        _index = State(initialValue: min(max(item.start, 0), max(item.photos.count - 1, 0)))
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            TabView(selection: $index) {
                ForEach(Array(item.photos.enumerated()), id: \.offset) { i, photo in
                    ZoomablePhoto(photo: photo, label: "\(item.title), photo \(i + 1) of \(item.photos.count)")
                        .tag(i)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: item.photos.count > 1 ? .always : .never))
            .ignoresSafeArea()
        }
        .overlay(alignment: .top) {
            HStack(spacing: 12) {
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(.white.opacity(0.18), in: Circle())
                }
                .accessibilityLabel("Close photos")
                Text(item.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Spacer()
                if item.photos.count > 1 {
                    Text("\(index + 1) of \(item.photos.count)")
                        .font(.caption.weight(.semibold).monospacedDigit())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(.white.opacity(0.18), in: Capsule())
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
        }
        .overlay(alignment: .bottom) {
            Text("Pinch or double-tap to zoom")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))
                .padding(.bottom, item.photos.count > 1 ? 44 : 16)
                .accessibilityHidden(true)
        }
        .statusBarHidden()
    }
}

/// One photo that zooms with a pinch or a double-tap (1x to 5x) and pans while zoomed.
/// Panning is only active when zoomed, so swiping between photos still works at 1x.
struct ZoomablePhoto: View {
    let photo: ListingPhoto
    let label: String

    @State private var scale: CGFloat = 1
    @State private var lastScale: CGFloat = 1
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero

    private static let maxScale: CGFloat = 5

    var body: some View {
        GeometryReader { geo in
            Group {
                if let image = photo.image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                } else {
                    Image(systemName: "photo").font(.largeTitle).foregroundStyle(.white.opacity(0.5))
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .scaleEffect(scale)
            .offset(offset)
            .contentShape(Rectangle())
            .gesture(
                MagnifyGesture()
                    .onChanged { value in
                        scale = min(max(lastScale * value.magnification, 1), Self.maxScale)
                    }
                    .onEnded { _ in
                        lastScale = scale
                        if scale <= 1.01 { reset() } else { clamp(in: geo.size) }
                    }
            )
            .gesture(
                DragGesture()
                    .onChanged { value in
                        offset = CGSize(width: lastOffset.width + value.translation.width,
                                        height: lastOffset.height + value.translation.height)
                    }
                    .onEnded { _ in clamp(in: geo.size) },
                including: scale > 1 ? .all : .subviews
            )
            .onTapGesture(count: 2) {
                withAnimation(.spring(duration: 0.3)) {
                    if scale > 1 { reset() } else { scale = 2.5; lastScale = 2.5 }
                }
            }
            .accessibilityElement()
            .accessibilityLabel(label)
            .accessibilityAddTraits(.isImage)
            .accessibilityZoomAction { action in
                withAnimation {
                    switch action.direction {
                    case .zoomIn: scale = min(scale + 1, Self.maxScale)
                    case .zoomOut: scale = max(scale - 1, 1)
                    @unknown default: break
                    }
                    lastScale = scale
                    if scale == 1 { reset() }
                }
            }
        }
        .onDisappear { reset() }
    }

    private func reset() {
        scale = 1
        lastScale = 1
        offset = .zero
        lastOffset = .zero
    }

    /// Keeps the zoomed photo from being dragged completely off screen.
    private func clamp(in size: CGSize) {
        let maxX = size.width * (scale - 1) / 2
        let maxY = size.height * (scale - 1) / 2
        withAnimation(.spring(duration: 0.25)) {
            offset = CGSize(width: min(max(offset.width, -maxX), maxX),
                            height: min(max(offset.height, -maxY), maxY))
        }
        lastOffset = offset
    }
}
