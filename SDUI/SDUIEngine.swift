import SwiftUI

/// 渲染引擎：把组件树递归地翻译成原生 SwiftUI 视图。
/// 这一步就是“服务器配置 → 原生渲染”的关键转换。
enum SDUIEngine {

    static func render(children: [ComponentNode], context: RenderContext) -> some View {
        ForEach(children) { node in
            renderNode(node, context: context)
        }
    }

    @ViewBuilder
    static func renderNode(_ node: ComponentNode, context: RenderContext) -> some View {
        if let builder = context.registry.builder(for: node.type) {
            builder(node, context)
        } else {
            UnknownComponent(node: node)
        }
    }
}
