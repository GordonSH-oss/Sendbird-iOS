# 📱 iOS 聊天应用 - 完整教学项目

这是一个完整的 iOS 聊天应用,使用 Sendbird SDK 构建,旨在帮助初学者学习 iOS 开发。

## 🎯 学习目标

通过这个项目,你将学习:

1. ✅ **Swift 编程基础**
2. ✅ **SwiftUI** - 现代 iOS UI 框架
3. ✅ **MVVM 架构** - Model-View-ViewModel 设计模式
4. ✅ **async/await** - Swift 异步编程
5. ✅ **状态管理** - @Published 和 @StateObject
6. ✅ **第三方 SDK 集成** - Sendbird Chat SDK
7. ✅ **iOS 生命周期** - View 和 ViewModel

---

## 📂 项目结构

```
SendbirdChat/
├── SendbirdChatApp.swift          # 应用入口,初始化 Sendbird
├── Model/
│   └── Models.swift               # 数据模型 (SimpleMessage, UiState)
├── Repository/
│   └── ChatRepository.swift       # 数据层,封装 Sendbird SDK
├── ViewModel/
│   └── ChatViewModel.swift        # 业务逻辑和状态管理
└── View/
    ├── LoginView.swift            # 登录界面
    └── ChatView.swift             # 聊天界面
```

### 架构图

```
┌─────────────────────────────────────────────────┐
│              SendbirdChatApp                    │
│            (应用入口和导航)                       │
└───────────────────┬─────────────────────────────┘
                    │
        ┌───────────┴───────────┐
        │                       │
┌───────▼────────┐      ┌──────▼─────────┐
│   LoginView    │      │    ChatView    │
│   (UI Layer)   │      │   (UI Layer)   │
└────────────────┘      └────────┬───────┘
                                 │
                        ┌────────▼────────┐
                        │  ChatViewModel  │
                        │ (Logic Layer)   │
                        └────────┬────────┘
                                 │
                        ┌────────▼────────┐
                        │ ChatRepository  │
                        │  (Data Layer)   │
                        └────────┬────────┘
                                 │
                        ┌────────▼────────┐
                        │  Sendbird SDK   │
                        │   (外部服务)     │
                        └─────────────────┘
```

---

## 🚀 快速开始

### 1. 获取 Sendbird Application ID

1. 访问 [Sendbird Dashboard](https://dashboard.sendbird.com/)
2. 注册账号并创建一个新应用
3. 复制 **Application ID**

### 2. 配置项目

打开 `SendbirdChatApp.swift`,替换 `APP_ID`:

```swift
private let APP_ID = "YOUR_SENDBIRD_APP_ID"  // 替换为你的 APP ID
```

### 3. 运行项目

1. 在 Xcode 中打开 `SendbirdChat.xcodeproj`
2. 连接 iOS 设备或启动模拟器
3. 点击运行按钮 ▶️

### 4. 测试聊天功能

1. 启动应用后,输入用户 ID(例如: `user1`)
2. 输入频道名称(例如: `公共聊天室`)
3. 点击"进入聊天室"
4. 开始发送消息!

**多设备测试:**
- 在另一台设备/模拟器上使用不同的用户 ID(如 `user2`)
- 进入相同的频道名称
- 两个用户可以实时聊天

---

## 📚 核心概念详解

### 1. App 结构

`SendbirdChatApp.swift` - 应用的入口点

```swift
@main
struct SendbirdChatApp: App {
    init() {
        // 初始化 Sendbird SDK
        initializeSendbird()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
```

**作用:**
- SwiftUI 应用的入口
- 适合做全局初始化(SDK、配置等)
- 生命周期贯穿整个应用

### 2. MVVM 架构

#### Model (数据层)
- `Models.swift`: 定义数据结构
- `ChatRepository.swift`: 封装数据操作

#### ViewModel (逻辑层)
- `ChatViewModel.swift`: 
  - 管理 UI 状态
  - 处理业务逻辑
  - 连接 Repository 和 UI

#### View (UI 层)
- `LoginView.swift`: 登录界面
- `ChatView.swift`: 聊天界面
- 使用 SwiftUI 构建

### 3. 状态管理

```swift
// ViewModel 中
@Published var messages: [SimpleMessage] = []
@Published var uiState: UiState = .idle

// UI 中
@StateObject private var viewModel = ChatViewModel()
```

**工作原理:**
1. `@Published` 属性变化时自动通知观察者
2. `@StateObject` 创建和管理 ViewModel 实例
3. `@ObservedObject` 观察 ViewModel 的变化
4. 状态改变时,UI 自动更新

### 4. async/await

```swift
func connectAndJoinChannel() async {
    do {
        let user = try await repository.connect(userId: userId)
        let channel = try await repository.getOrCreateChannel(name: channelName)
        try await repository.enterChannel(channel)
    } catch {
        // 错误处理
    }
}
```

**优势:**
- 代码简洁,看起来像同步代码
- 不阻塞主线程
- 自动处理错误传播

### 5. SwiftUI

**声明式 UI:**

```swift
struct MessageBubble: View {
    let message: SimpleMessage
    
    var body: some View {
        HStack {
            if message.isMyMessage {
                Spacer()
            }
            
            Text(message.text)
                .padding()
                .background(message.isMyMessage ? Color.blue : Color.gray)
                .cornerRadius(12)
            
            if !message.isMyMessage {
                Spacer()
            }
        }
    }
}
```

**特点:**
- 描述 UI 应该是什么样,而不是如何构建
- 状态改变时自动更新
- 代码更简洁,减少 bug

---

## 🔑 关键代码解析

### 连接流程

```swift
// 1. 初始化 SDK (SendbirdChatApp)
SendbirdChat.initialize(params: initParams)

// 2. 连接用户 (ChatRepository)
let user = try await SendbirdChat.connect(userId: userId)

// 3. 创建/获取频道
let params = OpenChannelCreateParams()
let channel = try await OpenChannel.createChannel(params: params)

// 4. 进入频道
try await channel.enter()

// 5. 发送消息
let params = UserMessageCreateParams(message: text)
try await channel.sendUserMessage(params: params)

// 6. 监听消息
SendbirdChat.addChannelDelegate(self, identifier: "chat")
```

### 消息监听

```swift
class ChatRepository: NSObject, OpenChannelDelegate {
    var onMessageReceived: ((SimpleMessage) -> Void)?
    
    func channel(_ channel: BaseChannel, didReceive message: BaseMessage) {
        if let userMessage = message as? UserMessage {
            let simpleMessage = SimpleMessage(
                id: userMessage.messageId,
                text: userMessage.message,
                senderId: userMessage.sender?.userId ?? "",
                senderName: userMessage.sender?.nickname ?? "",
                timestamp: Date(timeIntervalSince1970: TimeInterval(userMessage.createdAt) / 1000),
                isMyMessage: userMessage.sender?.userId == SendbirdChat.getCurrentUser()?.userId
            )
            onMessageReceived?(simpleMessage)
        }
    }
}
```

---

## 🎨 UI 组件解析

### LoginView

- 两个输入框:用户 ID 和频道名称
- 登录按钮
- 使用 `@State` 保存输入状态
- 通过回调通知父组件

### ChatView

**组成部分:**
1. **NavigationBar**: 显示频道名称和用户信息
2. **ScrollView**: 消息列表
3. **MessageBubble**: 单个消息气泡
4. **MessageInputBar**: 消息输入框和发送按钮

**关键功能:**
- `.task`: 视图加载时自动连接频道
- 自动滚动到最新消息
- 区分自己和他人的消息(颜色和位置)

---

## 🛠️ 扩展练习

完成基础功能后,尝试以下挑战:

### 初级
- [ ] 添加用户头像显示
- [ ] 显示在线用户列表
- [ ] 添加发送时间的日期分组
- [ ] 支持深色模式

### 中级
- [ ] 实现图片消息发送
- [ ] 添加消息已读状态
- [ ] 实现输入中状态显示
- [ ] 添加消息搜索功能

### 高级
- [ ] 支持群组频道(GroupChannel)
- [ ] 实现推送通知
- [ ] 添加离线消息缓存
- [ ] 实现消息编辑和删除

---

## 🐛 常见问题

### Q1: 应用闪退怎么办?

**检查步骤:**
1. 确认已替换 `APP_ID`
2. 查看 Console 日志(Xcode 底部)
3. 检查是否添加了网络权限

### Q2: 消息发送失败?

**可能原因:**
- 网络连接问题
- 用户未连接到 Sendbird
- 未进入频道

**调试方法:**
```swift
// 查看日志
print("消息: \(message)")
print("错误: \(error.localizedDescription)")
```

### Q3: UI 不更新?

**检查:**
- 是否使用了 `@Published` 或 `@State`
- 是否使用 `@StateObject` 或 `@ObservedObject`
- 状态是否真的改变了
- 是否在主线程更新 UI

### Q4: 如何查看日志?

1. 打开 Xcode 的 Console(底部面板)
2. 筛选关键词: `Sendbird`, `ChatViewModel`, `ChatRepository`
3. 查看 Debug、Warning、Error 级别的日志

---

## 📖 学习资源

### Apple 官方
- [Swift 编程语言](https://docs.swift.org/swift-book/)
- [SwiftUI 教程](https://developer.apple.com/tutorials/swiftui)
- [iOS 开发者文档](https://developer.apple.com/documentation/)

### Sendbird
- [Sendbird iOS SDK 文档](https://sendbird.com/docs/chat/sdk/v4/ios/getting-started/send-first-message)
- [API 参考](https://sendbird.com/docs/chat/sdk/v4/ios/ref/)

### 视频教程
- [100 Days of SwiftUI](https://www.hackingwithswift.com/100/swiftui)
- [Swift 官方教程](https://developer.apple.com/swift/resources/)

---

## 📝 代码注释说明

本项目的代码包含详细的中文注释,包括:

- ✅ **知识点标注**: 每个重要概念都有解释
- ✅ **参数说明**: 函数参数的作用和用法
- ✅ **工作原理**: 复杂逻辑的执行流程
- ✅ **最佳实践**: iOS 开发的推荐做法

建议按以下顺序阅读代码:

1. `START_HERE.md` - 快速开始
2. `IOS_LEARNING_GUIDE.md` - 理论基础
3. `SendbirdChatApp.swift` - 应用初始化
4. `Models.swift` - 数据模型
5. `ChatRepository.swift` - 数据操作
6. `ChatViewModel.swift` - 业务逻辑
7. `LoginView.swift` - UI 入门
8. `ChatView.swift` - 复杂 UI

---

## 🤝 贡献

欢迎提出问题和改进建议!

---

## 📄 许可

本项目仅供学习使用。

---

## 🎓 下一步学习

完成这个项目后,可以学习:

1. **UIKit** - 传统 iOS UI 框架
2. **Core Data** - 本地数据持久化
3. **Combine** - 响应式编程框架
4. **SwiftUI Navigation** - 高级导航
5. **Testing** - 单元测试和 UI 测试

祝学习愉快! 🚀
