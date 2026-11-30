# 在 Mac 上生成自签名 IPA

IPA 必须在 **macOS + Xcode** 上构建和签名，Linux / Windows 无法完成。
推荐先走方式一（图形界面），跑通了再考虑方式二（命令行）。

## 前置条件

- 一台 Mac，已安装 Xcode（15 或更高）
- 一个 Apple ID（免费即可；付费开发者账号体验更好）
- 你的 iPhone（真机安装用）

## 方式一：Xcode 图形界面（推荐）

1. 新建 iOS App 工程：File → New → Project → App（Interface 选 SwiftUI，Deployment Target 选 iOS 17）
2. 把 `SDUI/`、`DemoApp/` 下所有 `.swift` 文件拖进工程（勾选 target）
3. 把 `Resources/` 下两个 `.json` 文件拖进工程，勾选 “Copy items if needed” 和 target
4. 选中工程 → Signing & Capabilities → 勾选 Automatically manage signing
5. Team 选你的 Personal Team（免费 Apple ID 登录后自动生成）
6. Bundle Identifier 改成唯一值，例如 `com.你的名字.sdui`
7. 顶部设备选择 **Any iOS Device (arm64)**
8. 菜单 Product → Archive
9. 归档完成后，Organizer 里选中该 Archive → Distribute App → Custom → Development → 按提示签名
10. Export，得到 `.ipa` 文件

## 方式二：命令行（可选）

前提：已经按方式一建好 `.xcodeproj` 并把源码加进去。

1. 查你的 Team ID：

   ```bash
   xcodebuild -showBuildSettings | grep DEVELOPMENT_TEAM
   ```

   或：Xcode → Preferences → Accounts → 点账号 → View Details 里查看。

2. 把 `ExportOptions.plist` 里的 `YOUR_TEAM_ID` 替换成你的 Team ID

3. 运行：

   ```bash
   bash build.sh
   ```

4. 生成的 IPA 在 `build/IPA/` 下

## 签名说明

- **免费 Apple ID**：证书 7 天过期，最多 3 个 App，需要每周重签
- **付费开发者账号（$99/年）**：1 年有效，最多 100 台设备
- 两种方式都要把目标设备 UDID 加进账号才能安装
- 安装：Xcode 直接 Run，或用 Apple Configurator / Finder 把 IPA 拖进设备

## 常见问题

- **报 “Signing requires a development team”**：没有选 Team，回到第 5 步
- **报 “No profiles found”**：先 Xcode → Preferences → Accounts 重新下载 profile
- **免费账号过期**：重新连 Mac 用 Xcode Run 一次即可续签
