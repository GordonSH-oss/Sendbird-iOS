# 📱 iOS 聊天应用项目文件

本目录包含完整的 iOS 聊天应用源代码。

## 📂 目录结构

```
SendbirdChat/
├── SendbirdChatApp.swift      # 应用入口,初始化 Sendbird SDK
├── Model/
│   └── Models.swift           # 数据模型(SimpleMessage, UiState)
├── Repository/
│   └── ChatRepository.swift   # 数据层,封装 Sendbird SDK
├── ViewModel/
│   └── ChatViewModel.swift    # 业务逻辑和状态管理
└── View/
    ├── LoginView.swift        # 登录界面
    └── ChatView.swift         # 聊天界面
```

## 🚀 如何在 Xcode 中使用

### 方法 1: 创建新的 Xcode 项目(推荐)

1. **打开 Xcode**
   - 选择 "Create a new Xcode project"

2. **选择模板**
   - iOS → App
   - 点击 "Next"

3. **配置项目**
   - Product Name: `SendbirdChat`
   - Interface: `SwiftUI`
   - Language: `Swift`
   - 点击 "Next" 并选择保存位置

4. **替换文件**
   - 删除 Xcode 生成的 `SendbirdChatApp.swift` 和 `ContentView.swift`
   - 将本目录下的所有文件和文件夹拖入 Xcode 项目中
   - 确保选中 "Copy items if needed"

5. **添加 Sendbird SDK**
   - 在 Xcode 菜单: File → Add Packages...
   - 输入: `https://github.com/sendbird/sendbird-chat-sdk-ios`
   - 点击 "Add Package"

6. **配置 APP_ID**
   - 打开 `SendbirdChatApp.swift`
   - 将 `YOUR_SENDBIRD_APP_ID` 替换为你的 Application ID

7. **运行项目**
   - 选择模拟器或真机
   - 点击运行按钮 ▶️

### 方法 2: 手动创建文件

如果你想在现有项目中添加这些文件:

1. 在 Xcode 中,右键项目 → New Group
2. 创建对应的文件夹结构(Model, Repository, ViewModel, View)
3. 在每个文件夹中,右键 → New File → Swift File
4. 将对应的代码复制到文件中
5. 添加 Sendbird SDK 依赖

## ⚙️ Info.plist 配置

如果需要在真机上运行,可能需要添加网络权限:

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

## 📝 重要配置项

### SendbirdChatApp.swift

**必须修改:**
```swift
private let APP_ID = "YOUR_SENDBIRD_APP_ID"  // ⚠️ 替换为你的 APP ID
```

**可选配置:**
```swift
let params = InitParams(
    applicationId: APP_ID,
    isLocalCachingEnabled: false,  // 本地缓存
    logLevel: .info                // 日志级别: .none, .info, .warning, .error
)
```

## 🧪 测试建议

### 单设备测试
1. 输入用户 ID: `user1`
2. 输入频道名: `test-room`
3. 发送消息

### 多设备测试
1. 在模拟器 1: 用户 `user1`, 频道 `test-room`
2. 在模拟器 2: 用户 `user2`, 频道 `test-room`
3. 两个用户可以实时聊天

## 🐛 常见问题

### 编译错误: Cannot find 'SendbirdChatSDK'
**解决:** 确保已添加 Sendbird SDK 依赖

### 运行时崩溃
**检查:**
1. APP_ID 是否正确配置
2. 查看 Console 日志
3. 确保网络连接正常

### 消息发送失败
**检查:**
1. 用户是否成功连接
2. 是否成功进入频道
3. 查看 Console 的错误日志

## 📚 学习资源

- 项目根目录的完整文档
- 代码中的详细注释
- [Sendbird iOS 文档](https://sendbird.com/docs/chat/sdk/v4/ios/getting-started/send-first-message)

## 🎯 下一步

1. 运行项目,发送第一条消息
2. 阅读代码注释,理解实现
3. 尝试修改 UI 和功能
4. 完成 README 中的练习

祝学习愉快! 🚀
