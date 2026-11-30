import Foundation

/// 渲染上下文。组件通过它拿到组件注册表，并把事件抛给宿主 App 处理。
/// 把事件处理留在宿主层，框架才能保持“纯渲染”的定位，导航/请求由外部注入。
final class RenderContext {
    let registry: ComponentRegistry
    let onEvent: (EventNode) -> Void

    init(
        registry: ComponentRegistry = .default,
        onEvent: @escaping (EventNode) -> Void = { _ in }
    ) {
        self.registry = registry
        self.onEvent = onEvent
    }
}
