import SwiftUI

/// 一个组件构建器：给定节点和上下文，产出任意 SwiftUI 视图。
typealias ComponentBuilder = (ComponentNode, RenderContext) -> AnyView

/// 组件注册表 = 框架的“扩展点”。
/// 想加新组件，就 `registry.register("新类型") { node, context in ... }`。
final class ComponentRegistry {
    private var builders: [String: ComponentBuilder] = [:]

    func register(_ type: String, builder: @escaping ComponentBuilder) {
        builders[type] = builder
    }

    func builder(for type: String) -> ComponentBuilder? {
        builders[type]
    }

    /// 内置组件集。通过 register 自由扩展。
    static let `default`: ComponentRegistry = {
        let registry = ComponentRegistry()
        registry.register("vstack") { node, context in AnyView(VStackComponent(node: node, context: context)) }
        registry.register("hstack") { node, context in AnyView(HStackComponent(node: node, context: context)) }
        registry.register("text") { node, context in AnyView(TextComponent(node: node, context: context)) }
        registry.register("button") { node, context in AnyView(ButtonComponent(node: node, context: context)) }
        registry.register("image") { node, context in AnyView(ImageComponent(node: node, context: context)) }
        registry.register("list") { node, context in AnyView(ListComponent(node: node, context: context)) }
        registry.register("spacer") { node, _ in AnyView(SpacerComponent(node: node)) }
        registry.register("glass") { node, context in AnyView(GlassComponent(node: node, context: context)) }
        registry.register("video") { node, context in AnyView(VideoComponent(node: node, context: context)) }
        registry.register("audio") { node, context in AnyView(AudioComponent(node: node, context: context)) }
        return registry
    }()
}
