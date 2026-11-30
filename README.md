# SDUI MVP

一个最小可运行的“服务端驱动 UI（Server-Driven UI）”框架。

核心理念正是你设想的：**服务器只下发 JSON 配置，App 用内置原生组件把它渲染成真原生界面**。逻辑和布局可以随时改，不用重新发版；同时不下发任何可执行代码，完全合规。

## 目录结构

```
sdui-mvp/
├── README.md             # 本文件
├── 协议规范.md            # JSON 协议定义（项目的“宪法”）
├── SDUI/                 # 框架核心
│   ├── JSONValue.swift        # 通用 JSON 值类型
│   ├── Models.swift           # 页面/组件/事件的数据模型
│   ├── RenderContext.swift    # 渲染上下文（事件交给宿主）
│   ├── ComponentRegistry.swift# 组件注册表 = 扩展点
│   ├── SDUIEngine.swift       # 配置 → 原生视图的渲染引擎
│   └── Components.swift       # 8 个内置组件
├── DemoApp/              # 演示宿主 App
│   ├── SDUIApp.swift          # 入口
│   └── RootView.swift         # 粘贴地址 → 加载 → 渲染 → 导航
├── Resources/            # 演示配置
│   ├── DemoHome.json
│   └── DemoList.json
└── server/
    └── server.py         # 本地演示服务器
```

## 现在能做什么

- 粘贴服务器地址，加载配置并渲染成原生界面
- 8 种内置组件：`vstack` / `hstack` / `text` / `button` / `image` / `list` / `spacer` / `glass`
- 2 种事件：`navigate`（加载新配置并压栈跳转）、`openURL`（打开系统浏览器）
- 玻璃质感容器（毛玻璃材质）
- 未知组件自动降级显示，不崩溃

## 在 Xcode 里运行

1. 准备一台 Mac，安装 Xcode 15 或更高版本
2. 新建一个 iOS App 工程（模板选 App，界面选 SwiftUI，最低部署版本 iOS 17）
3. 把 `SDUI/` 和 `DemoApp/` 下的所有 `.swift` 文件拖进工程（勾选 target）
4. 把 `Resources/` 下的两个 `.json` 文件拖进工程，务必勾选 “Copy items if needed” 和 target（这样 `bundle://DemoHome` 才能找到它们）
5. 直接运行，点 **加载内置示例**

## 用真实服务器跑通“粘贴地址”

1. 在电脑上启动演示服务器：

   ```bash
   python3 server/server.py
   ```

2. 查一下电脑的局域网 IP（如 `192.168.x.x`）
3. 手机和电脑连同一个 WiFi，在 App 输入框粘贴：

   ```text
   http://<电脑IP>:8000/DemoHome.json
   ```

4. 点“加载并渲染”，然后点页面里的“进入列表页”，验证“配置 → 原生渲染 → 页面跳转”的完整闭环

> 真机访问时不能用 `localhost`，要用电脑的局域网 IP。

## 怎么扩展新组件

扩展点就是 `ComponentRegistry`。三步：

1. 写一个 SwiftUI 视图，从 `node.props` 读参数
2. 在 `ComponentRegistry.default` 里注册一行：

   ```swift
   registry.register("mynewtype") { node, context in
       AnyView(MyNewComponent(node: node, context: context))
   }
   ```

3. 服务器配置里就能用 `"type": "mynewtype"` 了

不需要改数据模型、不需要改渲染引擎。

## MVP 的刻意省略

为了保持最小，以下几件事留给下一步：

- 接口数据自动绑定（现在 list 用 `inline` 内嵌数据，未接远程 API）
- 表单输入、状态机、本地交互规则
- 离线缓存、CDN 增量更新
- iOS 26 的官方液态玻璃 API（现在用毛玻璃材质等价替代）

它们都可以在不破坏现有协议的前提下逐步加入。
