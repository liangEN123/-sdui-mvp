import SwiftUI
import UIKit

/// 演示宿主：粘贴地址 → 拉取配置 → 原生渲染 → 处理导航/外链事件。
/// 框架本身不关心网络和导航怎么实现，全部由宿主注入，这正是解耦点。
struct RootView: View {
    @State private var address = "bundle://DemoHome"
    @State private var path = NavigationPath()
    @State private var loading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack(path: $path) {
            inputScreen
                .navigationDestination(for: PageConfig.self) { config in
                    PageView(config: config, onEvent: handle)
                }
        }
    }

    private var inputScreen: some View {
        VStack(spacing: 16) {
            VStack(spacing: 8) {
                Text("SDUI MVP")
                    .font(.largeTitle.bold())
                Text("粘贴服务器配置地址，框架自动渲染成原生界面")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }

            TextField("https://…/demo.json 或 bundle://DemoHome", text: $address)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)

            Button {
                load(address)
            } label: {
                Text(loading ? "加载中…" : "加载并渲染")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .disabled(loading)

            Button("加载内置示例") {
                load("bundle://DemoHome")
            }

            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
            }
        }
        .padding()
        .navigationTitle("SDUI")
    }

    // MARK: - 加载与事件处理

    private func load(_ rawAddress: String) {
        let addr = rawAddress.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !addr.isEmpty else { return }
        loading = true
        errorMessage = nil

        loadConfig(from: addr) { result in
            loading = false
            switch result {
            case .success(let config):
                path.append(config)
            case .failure(let error):
                errorMessage = error.localizedDescription
            }
        }
    }

    private func handle(_ event: EventNode) {
        switch event.action {
        case "navigate":
            if let target = event.target {
                loadConfig(from: target) { result in
                    switch result {
                    case .success(let config):
                        path.append(config)
                    case .failure(let error):
                        errorMessage = error.localizedDescription
                    }
                }
            }
        case "openURL":
            if let target = event.target, let url = URL(string: target) {
                UIApplication.shared.open(url)
            }
        default:
            break
        }
    }

    private func loadConfig(
        from address: String,
        completion: @escaping (Result<PageConfig, Error>) -> Void
    ) {
        if address.hasPrefix("bundle://") {
            let name = String(address.dropFirst("bundle://".count))
            guard let url = Bundle.main.url(forResource: name, withExtension: "json") else {
                completion(.failure(SDUILoadError.fileNotFound(name)))
                return
            }
            do {
                let data = try Data(contentsOf: url)
                let config = try JSONDecoder().decode(PageConfig.self, from: data)
                DispatchQueue.main.async { completion(.success(config)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        } else {
            guard let url = URL(string: address) else {
                completion(.failure(SDUILoadError.invalidURL))
                return
            }
            URLSession.shared.dataTask(with: url) { data, _, error in
                DispatchQueue.main.async {
                    if let error {
                        completion(.failure(error))
                    } else if let data,
                              let config = try? JSONDecoder().decode(PageConfig.self, from: data) {
                        completion(.success(config))
                    } else {
                        completion(.failure(SDUILoadError.parseFailed))
                    }
                }
            }.resume()
        }
    }
}

// MARK: - 页面视图

struct PageView: View {
    let config: PageConfig
    let onEvent: (EventNode) -> Void

    var body: some View {
        SDUIEngineView(config: config, onEvent: onEvent)
    }
}

struct SDUIEngineView: View {
    let config: PageConfig
    let context: RenderContext

    init(config: PageConfig, onEvent: @escaping (EventNode) -> Void) {
        self.config = config
        self.context = RenderContext(onEvent: onEvent)
    }

    var body: some View {
        ScrollView {
            SDUIEngine.render(children: config.screen.children, context: context)
                .padding()
        }
        .navigationTitle(config.screen.title ?? "")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(.systemGroupedBackground))
    }
}

// MARK: - 错误

enum SDUILoadError: LocalizedError {
    case invalidURL
    case fileNotFound(String)
    case parseFailed

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "地址无效"
        case .fileNotFound(let name): return "未找到内置文件：\(name).json"
        case .parseFailed: return "配置解析失败，请检查 JSON 是否符合协议"
        }
    }
}
