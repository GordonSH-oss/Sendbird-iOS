# 🔧 Xcode 项目创建指南

这个文档详细说明如何在 Xcode 中创建项目并导入代码。

---

## 📋 前置要求

- ✅ macOS 系统
- ✅ Xcode 15.0 或更高版本
- ✅ 已安装 Xcode Command Line Tools

---

## 🚀 方法 1: 创建全新的 Xcode 项目(推荐)

### 步骤 1: 创建新项目

1. **打开 Xcode**
   - 如果看到欢迎界面,选择 "Create a new Xcode project"
   - 或者菜单: File → New → Project...

2. **选择项目模板**
   - 在顶部选择 **iOS** 平台
   - 选择 **App** 模板
   - 点击 **Next**

3. **配置项目信息**
   - **Product Name**: `SendbirdChat`
   - **Team**: 选择你的开发者账号(或选择 None)
   - **Organization Identifier**: `com.yourname` (可以是任意值)
   - **Bundle Identifier**: 自动生成,如 `com.yourname.SendbirdChat`
   - **Interface**: 选择 **SwiftUI** ⚠️ 重要!
   - **Language**: 选择 **Swift** ⚠️ 重要!
   - **Storage**: None
   - **Include Tests**: 可以取消勾选
   - 点击 **Next**

4. **选择保存位置**
   - 导航到 `/Users/admin/Workspace@RongCloud/For-learning/Send-iOS/`
   - 点击 **Create**

### 步骤 2: 清理默认文件

Xcode 会自动创建一些文件,我们需要删除它们:

1. 在左侧导航器中,找到并删除:
   - `ContentView.swift` (右键 → Delete → Move to Trash)
   - `SendbirdChatApp.swift` (右键 → Delete → Move to Trash)

### 步骤 3: 添加项目文件

#### 方法 A: 拖拽添加(最简单)

1. 打开 Finder,导航到:
   ```
   /Users/admin/Workspace@RongCloud/For-learning/Send-iOS/SendbirdChat/
   ```

2. 选中以下文件和文件夹:
   - `SendbirdChatApp.swift`
   - `Model` 文件夹
   - `Repository` 文件夹
   - `ViewModel` 文件夹
   - `View` 文件夹

3. 拖拽到 Xcode 左侧导航器的 `SendbirdChat` 项目组下

4. 在弹出的对话框中:
   - ✅ 勾选 **Copy items if needed**
   - ✅ 选择 **Create groups**
   - ✅ 勾选 **SendbirdChat** target
   - 点击 **Finish**

#### 方法 B: 手动创建(逐步学习)

1. **创建文件夹结构**
   - 右键 `SendbirdChat` → New Group → 命名为 `Model`
   - 同样创建 `Repository`, `ViewModel`, `View` 文件夹

2. **创建 Swift 文件**
   - 右键 `Model` → New File → Swift File
   - 命名为 `Models.swift`
   - 打开本项目的 `SendbirdChat/Model/Models.swift`
   - 复制所有代码并粘贴到 Xcode 中

3. **重复上述步骤**,创建其他文件:
   - `Repository/ChatRepository.swift`
   - `ViewModel/ChatViewModel.swift`
   - `View/LoginView.swift`
   - `View/ChatView.swift`
   - `SendbirdChatApp.swift` (在根目录)

### 步骤 4: 添加 Sendbird SDK 依赖

1. **打开 Package 管理**
   - 在 Xcode 菜单: **File** → **Add Packages...**

2. **搜索 Sendbird SDK**
   - 在搜索框中输入: `https://github.com/sendbird/sendbird-chat-sdk-ios`
   - 或直接粘贴 GitHub URL

3. **选择版本**
   - Dependency Rule: 选择 **Up to Next Major Version**
   - 版本: 保持默认(最新版 4.x.x)
   - 点击 **Add Package**

4. **添加到 Target**
   - 确保 **SendbirdChatSDK** 被勾选
   - Target: SendbirdChat
   - 点击 **Add Package**

5. **等待下载**
   - Xcode 会自动下载和配置 SDK
   - 可能需要几分钟,请耐心等待

### 步骤 5: 配置 App ID

1. **打开 SendbirdChatApp.swift**
   - 在 Xcode 左侧导航器中找到并点击

2. **找到 APP_ID 配置**
   - 大约在第 12 行:
   ```swift
   private let APP_ID = "YOUR_SENDBIRD_APP_ID"
   ```

3. **替换为你的 ID**
   - 从 [Sendbird Dashboard](https://dashboard.sendbird.com/) 获取你的 Application ID
   - 替换 `YOUR_SENDBIRD_APP_ID` 为实际的 ID
   - 例如: `private let APP_ID = "9DA1B1F4-0BE6-4DA8-82C5-2E81DAC956C4"`

4. **保存文件**
   - 按 `Cmd + S` 保存

### 步骤 6: 运行项目

1. **选择目标设备**
   - 在 Xcode 顶部工具栏,点击设备选择器
   - 选择一个模拟器(推荐: **iPhone 15 Pro**)
   - 如果没有可用的模拟器:
     - 点击设备选择器
     - 选择 **Add Additional Simulators...**
     - 下载一个 iOS 17+ 的模拟器

2. **编译项目**
   - 点击 Xcode 左上角的 **▶️ 播放按钮**
   - 或按快捷键 `Cmd + R`

3. **等待编译**
   - 首次编译可能需要 1-2 分钟
   - 观察 Xcode 顶部的进度条

4. **查看结果**
   - 编译成功后,模拟器会自动启动
   - 应用会自动打开

5. **测试应用**
   - 输入用户 ID: `tom`
   - 输入频道名: `测试聊天室`
   - 点击"进入聊天室"
   - 发送第一条消息! 🎉

---

## 🐛 常见问题和解决方法

### 问题 1: "Cannot find 'SendbirdChatSDK' in scope"

**原因:** SDK 依赖未正确添加

**解决方法:**
1. 在 Xcode 菜单: **File** → **Packages** → **Resolve Package Versions**
2. 等待解析完成
3. 如果仍然失败,删除并重新添加 Package:
   - Project Settings → Package Dependencies → 选中 SendbirdChatSDK
   - 点击 `-` 删除
   - 重新按照步骤 4 添加

### 问题 2: 编译错误 "No such module 'SendbirdChatSDK'"

**解决方法:**
1. 清理编译缓存: `Cmd + Shift + K`
2. 重新编译: `Cmd + B`
3. 如果还是失败:
   - 退出 Xcode
   - 删除 `DerivedData`:
     ```bash
     rm -rf ~/Library/Developer/Xcode/DerivedData
     ```
   - 重新打开 Xcode 项目

### 问题 3: 应用启动后立即崩溃

**检查清单:**
1. ✅ APP_ID 是否正确配置
2. ✅ 是否替换了占位符
3. ✅ 查看 Xcode Console 的错误信息

**查看 Console:**
- Xcode 底部面板
- 点击右下角的显示/隐藏按钮
- 查看红色错误信息

### 问题 4: 无法连接 Sendbird

**检查:**
1. ✅ 网络连接是否正常
2. ✅ APP_ID 是否正确
3. ✅ Sendbird Dashboard 中应用状态是否正常

**查看日志:**
- 在 Console 中搜索 "Sendbird"
- 查看初始化和连接日志

### 问题 5: 模拟器无法启动

**解决方法:**
1. 选择不同的模拟器
2. 或创建新的模拟器:
   - Xcode → Window → Devices and Simulators
   - 点击 `+` 添加新模拟器

---

## 🔍 验证项目结构

编译前,确保 Xcode 左侧导航器显示如下结构:

```
SendbirdChat/
├── SendbirdChatApp.swift
├── Model/
│   └── Models.swift
├── Repository/
│   └── ChatRepository.swift
├── ViewModel/
│   └── ChatViewModel.swift
├── View/
│   ├── LoginView.swift
│   └── ChatView.swift
└── Assets.xcassets (Xcode自动生成)
```

---

## 📝 额外配置(可选)

### 配置网络权限(真机运行需要)

如果要在真机上测试:

1. 打开 `Info.plist`
2. 右键空白处 → Add Row
3. 添加:
   ```
   Key: App Transport Security Settings
   Type: Dictionary
   ```
4. 展开,添加子项:
   ```
   Key: Allow Arbitrary Loads
   Type: Boolean
   Value: YES
   ```

### 配置日志级别

在 `SendbirdChatApp.swift` 中:

```swift
let params = InitParams(
    applicationId: APP_ID,
    isLocalCachingEnabled: false,
    logLevel: .info  // 可选: .none, .info, .warning, .error
)
```

---

## 🎯 下一步

项目创建成功后:

1. **运行项目** - 发送第一条消息
2. **阅读代码** - 理解实现原理
3. **查看文档** - 学习 iOS 核心概念
4. **尝试修改** - 添加新功能

---

## 📚 相关资源

- [QUICKSTART.md](QUICKSTART.md) - 5分钟快速开始
- [IOS_LEARNING_GUIDE.md](IOS_LEARNING_GUIDE.md) - iOS 核心概念
- [PROJECT_GUIDE.md](PROJECT_GUIDE.md) - 项目导航
- [Xcode 官方文档](https://developer.apple.com/xcode/)

---

**如果遇到其他问题,请查看 Console 日志,通常会有详细的错误信息!**

祝你成功! 🚀
