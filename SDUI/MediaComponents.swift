import SwiftUI
import AVKit
import AVFoundation

/// 视频播放组件：播放远程视频 URL（系统原生 VideoPlayer）。
struct VideoComponent: View {
    let node: ComponentNode
    let context: RenderContext

    var body: some View {
        Group {
            if let urlString = node.props["url"]?.string, let url = URL(string: urlString) {
                VideoPlayer(player: AVPlayer(url: url))
            } else {
                ZStack {
                    Color(.secondarySystemBackground)
                    Text("缺少视频地址")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(height: CGFloat(node.props["height"]?.double ?? 220))
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: CGFloat(node.props["cornerRadius"]?.double ?? 16)))
    }
}

/// 音频播放组件：播放远程音频 URL，带播放/暂停按钮。
struct AudioComponent: View {
    let node: ComponentNode
    let context: RenderContext
    @State private var player: AVPlayer?
    @State private var isPlaying = false

    var body: some View {
        HStack(spacing: 14) {
            Button {
                toggle()
            } label: {
                Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                    .font(.system(size: 42))
                    .foregroundColor(.accentColor)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(node.props["title"]?.string ?? "音频")
                    .font(.headline)
                if let subtitle = node.props["subtitle"]?.string {
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
            Spacer()
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .onAppear {
            if let urlString = node.props["url"]?.string, let url = URL(string: urlString) {
                player = AVPlayer(url: url)
            }
        }
        .onDisappear {
            player?.pause()
        }
    }

    private func toggle() {
        guard let player else { return }
        if isPlaying {
            player.pause()
        } else {
            player.play()
        }
        isPlaying.toggle()
    }
}
