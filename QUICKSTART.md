# 🚀 5分钟快速开始

欢迎!这个指南将帮助你在 5 分钟内运行这个 iOS 聊天应用。

---

## ✅ 前置要求

- 💻 macOS 系统
- 🔧 Xcode 15.0 或更高版本
- 📱 iOS 模拟器或真机(iOS 13.0+)

---

## 📝 步骤 1: 获取 Sendbird Application ID (2分钟)

### 1.1 访问 Sendbird Dashboard

打开浏览器,访问: [https://dashboard.sendbird.com/](https://dashboard.sendbird.com/)

### 1.2 注册账号

- 如果没有账号,点击 **Sign up** 注册
- 如果已有账号,直接登录

### 1.3 创建应用

1. 点击右下角的 **Create +** 按钮
2. 输入应用名称(例如: `iOS学习项目`)
3. 选择 **Product Type**: Chat
4. 选择 **Region**: 选择离你最近的地区
5. 点击 **Confirm**

### 1.4 复制 Application ID

1. 在应用列表中点击刚创建的应用
2. 你会看到 **Application ID** (格式类似: `9DA1B1F4-0BE6-4DA8-82C5-2E81DAC956C4`)
3. 复制这个 ID

> 💡 **提示**: 保持这个页面开着,稍后可能需要用到。

---

## 🔧 步骤 2: 配置项目 (1分钟)

### 2.1 打开项目

1. 在 Xcode 中打开 `Send-iOS` 文件夹
2. 双击 `SendbirdChat.xcodeproj` 文件

### 2.2 配置 APP_ID

1. 在 Xcode 左侧文件导航器中,找到并打开 `SendbirdChatApp.swift`
2. 找到第 12 行左右的代码:

```swift
private let APP_ID = "YOUR_SENDBIRD_APP_ID"  // ⚠️ 替换为你的 APP ID
```

3. 将 `YOUR_SENDBIRD_APP_ID` 替换为你刚才复制的 Application ID

**修改后应该类似:**

```swift
private let APP_ID = "9DA1B1F4-0BE6-4DA8-82C5-2E81DAC956C4"
```

4. 按 `Cmd + S` 保存文件

---

## ▶️ 步骤 3: 运行应用 (1分钟)

### 3.1 安装依赖

1. 在 Xcode 菜单栏选择 **File** → **Add Packages...**
2. 在搜索框中输入: `https://github.com/sendbird/sendbird-chat-sdk-ios`
3. 点击 **Add Package**
4. 等待依赖安装完成(可能需要几秒钟)

### 3.2 选择目标设备

1. 在 Xcode 顶部工具栏,点击设备选择器
2. 选择一个模拟器(推荐: **iPhone 15 Pro**)
   - 如果没有模拟器,选择 **Add Additional Simulators...** 下载一个

### 3.3 运行

1. 点击 Xcode 左上角的 **▶️ 播放按钮**
2. 或者按快捷键 `Cmd + R`
3. 等待编译和启动(首次运行可能需要 1-2 分钟)

---

## 🎉 步骤 4: 发送第一条消息! (1分钟)

### 4.1 登录

应用启动后,你会看到登录界面:

1. **用户 ID**: 输入 `tom` (或任何你喜欢的用户名)
2. **频道名称**: 输入 `测试聊天室` (或任何频道名)
3. 点击 **进入聊天室** 按钮

### 4.2 发送消息

1. 在底部输入框输入: `Hello Sendbird! 🎉`
2. 点击 **发送** 按钮
3. 你会看到消息出现在聊天界面!

### 4.3 测试多用户聊天(可选)

**在同一台电脑:**
1. 在 Xcode 中,再次点击 **▶️** 按钮
2. 选择不同的模拟器(如 iPhone 15)
3. 使用不同的用户 ID(如 `jerry`)登录
4. 输入相同的频道名称 `测试聊天室`
5. 两个用户现在可以实时聊天了!

**在不同设备:**
- 在另一台 Mac 或真机上运行这个项目
- 使用不同的用户 ID
- 输入相同的频道名称

---

## ✅ 成功了!

如果你看到了消息,恭喜! 🎉 你已经成功运行了第一个 iOS 聊天应用!

---

## 🤔 遇到问题?

### 问题 1: 编译失败

**错误信息**: `Cannot find 'SendbirdChat' in scope`

**解决方法**:
1. 确保已经添加了 Sendbird SDK 依赖
2. 在 Xcode 菜单: **File** → **Packages** → **Resolve Package Versions**
3. 重新编译

### 问题 2: 应用闪退

**可能原因**: APP_ID 配置错误

**解决方法**:
1. 检查 `SendbirdChatApp.swift` 中的 `APP_ID` 是否正确
2. 确保没有多余的空格或引号
3. 重新运行应用

### 问题 3: 无法发送消息

**可能原因**: 网络连接问题

**解决方法**:
1. 检查模拟器/设备是否联网
2. 查看 Xcode Console 的错误信息(底部面板)
3. 确保 Sendbird Dashboard 中的应用状态正常

### 问题 4: 找不到 Xcode

**解决方法**:
1. 访问 [Mac App Store](https://apps.apple.com/us/app/xcode/id497799835)
2. 搜索 "Xcode" 并下载安装
3. 安装完成后重新开始

### 查看详细日志

1. 打开 Xcode 底部的 **Console** 面板
2. 运行应用并查看输出
3. 寻找包含 `Sendbird` 或 `Error` 的日志

---

## 📚 下一步

恭喜你完成了快速开始! 现在你可以:

### 🎓 系统学习

按顺序阅读以下文档:

1. **`IOS_LEARNING_GUIDE.md`** 
   - 学习 Swift 和 SwiftUI 基础
   - 理解 MVVM 架构
   - 掌握 iOS 核心概念

2. **`PROJECT_GUIDE.md`**
   - 了解项目结构
   - 学习每个文件的作用
   - 按主题查找代码

3. **`README.md`**
   - 查看完整的项目说明
   - 尝试扩展练习
   - 参考常见问题

### 🔍 探索代码

建议按以下顺序阅读源代码:

1. `SendbirdChatApp.swift` - 应用入口和初始化
2. `Models.swift` - 数据模型
3. `LoginView.swift` - 简单的 UI 界面
4. `ChatRepository.swift` - 数据层
5. `ChatViewModel.swift` - 业务逻辑
6. `ChatView.swift` - 完整的聊天界面

### 🛠️ 开始修改

尝试简单的修改来熟悉代码:

1. **修改界面颜色**
   - 打开 `ChatView.swift`
   - 找到 `.background(Color.blue)` 
   - 改为 `.background(Color.green)`

2. **修改消息气泡样式**
   - 找到 `.cornerRadius(12)`
   - 改为 `.cornerRadius(20)`

3. **添加用户名显示**
   - 在 `MessageBubble` 中添加一个 `Text(message.senderName)`

### 📝 记录学习

使用 `LEARNING_NOTES.md` 模板记录你的学习过程:
- 遇到的问题
- 学到的知识
- 代码修改记录

---

## 🎯 快速参考

### 重要文件位置

```
Send-iOS/
├── SendbirdChat/
│   ├── SendbirdChatApp.swift     ← ⚠️ 配置 APP_ID
│   ├── View/
│   │   ├── LoginView.swift       ← 登录界面
│   │   └── ChatView.swift        ← 聊天界面
│   ├── ViewModel/
│   │   └── ChatViewModel.swift   ← 业务逻辑
│   ├── Repository/
│   │   └── ChatRepository.swift  ← 数据操作
│   └── Model/
│       └── Models.swift          ← 数据模型
```

### Xcode 快捷键

- `Cmd + R`: 运行应用
- `Cmd + B`: 编译项目
- `Cmd + .`: 停止运行
- `Cmd + Shift + K`: 清理编译缓存
- `Cmd + /`: 注释/取消注释
- `Cmd + F`: 在当前文件中查找
- `Cmd + Shift + F`: 在整个项目中查找

### Sendbird Dashboard 快捷链接

- 主页: https://dashboard.sendbird.com/
- 查看用户: Dashboard → Users
- 查看频道: Dashboard → Channels
- 查看消息: Dashboard → Channels → 点击频道

---

## 💬 需要帮助?

如果遇到问题:

1. 查看本项目的 **常见问题** 部分
2. 查看 Xcode Console 的错误信息
3. 访问 [Sendbird 文档](https://sendbird.com/docs/chat/sdk/v4/ios/getting-started/send-first-message)
4. 检查 [Sendbird 社区](https://community.sendbird.com/)

---

## 🎉 开始你的 iOS 开发之旅!

现在你已经成功运行了应用,可以开始系统学习了!

**下一步: 打开 `IOS_LEARNING_GUIDE.md` 开始学习 iOS 核心概念!**

祝学习愉快! 🚀
