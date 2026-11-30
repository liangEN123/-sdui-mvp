import Foundation

/// 一页配置。服务器下发的就是这样一个 JSON 文档。
struct PageConfig: Codable, Hashable {
    let version: String
    let screen: ScreenNode
}

/// 一屏的根节点：标题 + 子组件。
struct ScreenNode: Codable, Hashable {
    let title: String?
    let children: [ComponentNode]

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        title = try container.decodeIfPresent(String.self, forKey: .title)
        children = try container.decodeIfPresent([ComponentNode].self, forKey: .children) ?? []
    }

    private enum CodingKeys: String, CodingKey {
        case title, children
    }
}

/// 一个组件节点。所有组件共用这一份结构，靠 `type` 区分。
/// 扩展组件时不需要改这里的字段，新参数都塞进 `props`。
struct ComponentNode: Codable, Hashable, Identifiable {
    let id: String
    let type: String
    let props: [String: JSONValue]
    let children: [ComponentNode]?
    let events: [String: EventNode]?
    let style: String?

    init(
        id: String,
        type: String,
        props: [String: JSONValue] = [:],
        children: [ComponentNode]? = nil,
        events: [String: EventNode]? = nil,
        style: String? = nil
    ) {
        self.id = id
        self.type = type
        self.props = props
        self.children = children
        self.events = events
        self.style = style
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        type = try container.decode(String.self, forKey: .type)
        props = try container.decodeIfPresent([String: JSONValue].self, forKey: .props) ?? [:]
        children = try container.decodeIfPresent([ComponentNode].self, forKey: .children)
        events = try container.decodeIfPresent([String: EventNode].self, forKey: .events)
        style = try container.decodeIfPresent(String.self, forKey: .style)
    }

    private enum CodingKeys: String, CodingKey {
        case id, type, props, children, events, style
    }
}

/// 事件：组件上发生的动作。目前 MVP 支持 navigate 和 openURL。
struct EventNode: Codable, Hashable {
    let action: String
    let target: String?
    let params: [String: JSONValue]?

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        action = try container.decode(String.self, forKey: .action)
        target = try container.decodeIfPresent(String.self, forKey: .target)
        params = try container.decodeIfPresent([String: JSONValue].self, forKey: .params)
    }

    private enum CodingKeys: String, CodingKey {
        case action, target, params
    }
}
