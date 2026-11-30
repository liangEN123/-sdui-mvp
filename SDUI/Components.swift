import SwiftUI

// MARK: - 布局容器

struct VStackComponent: View {
    let node: ComponentNode
    let context: RenderContext

    var body: some View {
        VStack(alignment: .leading, spacing: CGFloat(node.props["spacing"]?.double ?? 12)) {
            SDUIEngine.render(children: node.children ?? [], context: context)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct HStackComponent: View {
    let node: ComponentNode
    let context: RenderContext

    var body: some View {
        HStack(alignment: .center, spacing: CGFloat(node.props["spacing"]?.double ?? 12)) {
            SDUIEngine.render(children: node.children ?? [], context: context)
        }
    }
}

// MARK: - 基础组件

struct TextComponent: View {
    let node: ComponentNode
    let context: RenderContext

    var body: some View {
        Text(node.props["text"]?.string ?? "")
            .font(.system(size: CGFloat(node.props["fontSize"]?.double ?? 17), weight: weight))
            .foregroundColor(SDUIColor.hex(node.props["color"]?.string))
            .frame(maxWidth: .infinity, alignment: alignment)
    }

    private var weight: Font.Weight {
        switch node.props["fontWeight"]?.string {
        case "bold": return .bold
        case "semibold": return .semibold
        case "medium": return .medium
        default: return .regular
        }
    }

    private var alignment: Alignment {
        switch node.props["align"]?.string {
        case "center": return .center
        case "trailing": return .trailing
        default: return .leading
        }
    }
}

struct ButtonComponent: View {
    let node: ComponentNode
    let context: RenderContext

    var body: some View {
        Button {
            if let tap = node.events?["tap"] {
                context.onEvent(tap)
            }
        } label: {
            Text(node.props["label"]?.string ?? "按钮")
                .font(.headline)
                .foregroundColor(isGlass ? .primary : .white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(background)
        }
    }

    private var isGlass: Bool {
        node.props["style"]?.string == "glass"
    }

    @ViewBuilder
    private var background: some View {
        if isGlass {
            RoundedRectangle(cornerRadius: 14).fill(.ultraThinMaterial)
        } else {
            RoundedRectangle(cornerRadius: 14).fill(Color.accentColor)
        }
    }
}

struct ImageComponent: View {
    let node: ComponentNode
    let context: RenderContext

    var body: some View {
        Group {
            if let urlString = node.props["url"]?.string, let url = URL(string: urlString) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    default:
                        placeholder
                    }
                }
            } else {
                placeholder
            }
        }
        .frame(height: CGFloat(node.props["height"]?.double ?? 200))
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: CGFloat(node.props["cornerRadius"]?.double ?? 16)))
    }

    private var placeholder: some View {
        ZStack {
            Color(.secondarySystemBackground)
            Image(systemName: "photo")
                .font(.largeTitle)
                .foregroundColor(.secondary)
        }
    }
}

struct SpacerComponent: View {
    let node: ComponentNode

    var body: some View {
        Spacer()
            .frame(height: CGFloat(node.props["height"]?.double ?? 16))
    }
}

struct ListComponent: View {
    let node: ComponentNode
    let context: RenderContext

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                row(for: item)
                if index < items.count - 1 {
                    Divider()
                }
            }
        }
        .padding(.horizontal, 16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: CGFloat(node.props["cornerRadius"]?.double ?? 16)))
    }

    private var items: [JSONValue] {
        if let source = node.props["dataSource"]?.object,
           let inline = source["inline"]?.array {
            return inline
        }
        return []
    }

    private func row(for item: JSONValue) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(item["title"]?.string ?? "")
                    .font(.headline)
                if let subtitle = item["subtitle"]?.string {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.footnote)
                .foregroundColor(Color(.tertiaryLabel))
        }
        .padding(.vertical, 12)
    }
}

// MARK: - 玻璃容器

/// 用系统毛玻璃材质模拟液态玻璃质感。
/// 如果跑在 iOS 26+，可在这里替换成官方的 .glassEffect()。
struct GlassComponent: View {
    let node: ComponentNode
    let context: RenderContext

    var body: some View {
        SDUIEngine.render(children: node.children ?? [], context: context)
            .padding(CGFloat(node.props["padding"]?.double ?? 20))
            .background(
                .ultraThinMaterial,
                in: RoundedRectangle(cornerRadius: CGFloat(node.props["cornerRadius"]?.double ?? 24))
            )
    }
}

// MARK: - 兜底

struct UnknownComponent: View {
    let node: ComponentNode

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "exclamationmark.triangle")
            Text("未知组件：\(node.type)")
        }
        .font(.footnote)
        .foregroundColor(.orange)
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.orange.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - 颜色工具

enum SDUIColor {
    static func hex(_ string: String?) -> Color {
        guard let string else { return .primary }
        let hex = string.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        guard hex.count == 6 || hex.count == 8,
              let value = UInt64(hex, radix: 16) else {
            return .primary
        }

        let r: Double
        let g: Double
        let b: Double
        let a: Double
        if hex.count == 8 {
            r = Double((value >> 24) & 0xFF) / 255
            g = Double((value >> 16) & 0xFF) / 255
            b = Double((value >> 8) & 0xFF) / 255
            a = Double(value & 0xFF) / 255
        } else {
            r = Double((value >> 16) & 0xFF) / 255
            g = Double((value >> 8) & 0xFF) / 255
            b = Double(value & 0xFF) / 255
            a = 1
        }
        return Color(.sRGB, red: r, green: g, blue: b, opacity: a)
    }
}
