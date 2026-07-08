import SwiftUI

struct TodayView: View {
    @State private var viewModel: TodayViewModel

    @MainActor
    init(viewModel: TodayViewModel = TodayViewModel()) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ZStack {
            switch viewModel.state {
            case .loading:
                TodayLoadingView()
            case .success(let apod):
                TodayContentView(apod: apod)
            case .error(let message):
                TodayErrorView(message: message) {
                    Task {
                        await viewModel.fetchToday()
                    }
                }
            }
        }
        .background(Color.black)
    }
}

private struct TodayContentView: View {
    let apod: APOD

    var body: some View {
        ZStack(alignment: .bottom) {
            if apod.isVideo {
                TodayVideoView(apod: apod)
            } else {
                TodayImageView(apod: apod)
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text(apod.title)
                        .font(.largeTitle.bold())
                    Text(apod.date)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(apod.explanation)
                        .font(.body)
                        .lineSpacing(4)
                    if let copyright = apod.copyright {
                        Text(copyright)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(24)
                .padding(.top, 120)
                .background(
                    LinearGradient(
                        colors: [.clear, .black.opacity(0.72), .black],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
            .frame(maxHeight: 360)
        }
        .ignoresSafeArea()
    }
}

private struct TodayImageView: View {
    let apod: APOD

    var body: some View {
        AsyncImage(url: apod.displayURL) { phase in
            switch phase {
            case .empty:
                TodayLoadingView()
            case .success(let image):
                image
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
            case .failure:
                Color.black.overlay {
                    Image(systemName: "photo")
                        .font(.system(size: 48))
                        .foregroundStyle(.white.opacity(0.7))
                }
            @unknown default:
                Color.black
            }
        }
    }
}

private struct TodayVideoView: View {
    let apod: APOD

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "play.rectangle.fill")
                .font(.system(size: 72))
                .foregroundStyle(.white)

            Text("Video")
                .font(.title.bold())
                .foregroundStyle(.white)

            if let url = apod.standardURL {
                Link(destination: url) {
                    Label("Open Video", systemImage: "arrow.up.right.square")
                        .font(.headline)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(
                colors: [.black, .indigo.opacity(0.8), .black],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }
}

private struct TodayLoadingView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.black, .gray.opacity(0.45), .black],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            ProgressView()
                .tint(.white)
                .scaleEffect(1.4)
        }
        .ignoresSafeArea()
    }
}

private struct TodayErrorView: View {
    let message: String
    let retryAction: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 42))
            Text(message)
                .font(.body)
                .multilineTextAlignment(.center)
            Button(action: retryAction) {
                Label("Retry", systemImage: "arrow.clockwise")
            }
            .buttonStyle(.borderedProminent)
        }
        .foregroundStyle(.white)
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
    }
}

#Preview("Image") {
    TodayView(
        viewModel: TodayViewModel(
            repository: MockAPODRepository(response: .success(.previewImage))
        )
    )
}

#Preview("Video") {
    TodayView(
        viewModel: TodayViewModel(
            repository: MockAPODRepository(response: .success(.previewVideo))
        )
    )
}
