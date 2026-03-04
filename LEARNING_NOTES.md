# 📝 学习笔记模板

使用这个模板记录你的学习过程。

---

## 📅 日期: ____年__月__日

---

## 🎯 今天的学习目标

- [ ] 
- [ ] 
- [ ] 

---

## 📚 学习内容

### 学习的文件/概念


### 主要内容


### 关键代码片段

```swift
// 粘贴你觉得重要的代码
```

---

## 💡 新知识点

### 1. 


### 2. 


### 3. 


---

## ❓ 遇到的问题

### 问题 1: 


**解决方法:**


### 问题 2: 


**解决方法:**


---

## 🔍 不理解的地方

1. 
2. 
3. 

---

## ✅ 今天的成果

- [ ] 
- [ ] 
- [ ] 

---

## 📝 代码修改记录

### 修改 1:

**文件:** 
**修改内容:** 
**结果:** 

### 修改 2:

**文件:** 
**修改内容:** 
**结果:** 

---

## 💭 思考和感悟




---

## 📅 明天的计划

- [ ] 
- [ ] 
- [ ] 

---

## 🔗 参考资料

- 
- 
- 

---

## 示例笔记

---

## 📅 日期: 2026年3月4日

---

## 🎯 今天的学习目标

- [x] 运行项目,发送第一条消息
- [x] 理解项目结构
- [ ] 阅读 Models.swift

---

## 📚 学习内容

### 学习的文件/概念
- QUICKSTART.md
- SendbirdChatApp.swift
- 项目基本运行流程

### 主要内容
1. 配置了 Sendbird APP_ID
2. 成功运行了应用
3. 发送了第一条消息
4. 了解了项目的文件结构

### 关键代码片段

```swift
// 应用入口
@main
struct SendbirdChatApp: App {
    init() {
        initializeSendbird()
    }
}
```

---

## 💡 新知识点

### 1. @main 属性
`@main` 标记应用的入口点,SwiftUI 应用从这里开始

### 2. Sendbird SDK 初始化
需要在应用启动时初始化 SDK,使用 Application ID

### 3. Swift 中的 init()
init() 是初始化器,在对象创建时自动调用

---

## ❓ 遇到的问题

### 问题 1: 编译时找不到 SendbirdChatSDK

**解决方法:**
在 Xcode 中添加 Package: `https://github.com/sendbird/sendbird-chat-sdk-ios`

### 问题 2: 消息发送后没有显示

**解决方法:**
检查 Console 发现是网络问题,重启了模拟器就好了

---

## 🔍 不理解的地方

1. `@main` 和 `@MainActor` 有什么区别?
2. InitParams 的各个参数是什么意思?
3. 为什么要在 init() 中初始化 SDK?

---

## ✅ 今天的成果

- [x] 成功运行项目
- [x] 发送了第一条消息
- [x] 在两个模拟器上测试了聊天功能

---

## 📝 代码修改记录

### 修改 1:
**文件:** SendbirdChatApp.swift
**修改内容:** 将 APP_ID 改为自己的 ID
**结果:** 成功连接 Sendbird

---

## 💭 思考和感悟

- SwiftUI 的代码比想象中简洁
- 异步编程看起来很有趣,期待深入学习
- Sendbird SDK 使用起来比较简单

---

## 📅 明天的计划

- [ ] 阅读 IOS_LEARNING_GUIDE.md 的 Swift 基础
- [ ] 理解 Models.swift 和 LoginView.swift
- [ ] 尝试修改 UI 颜色

---

## 🔗 参考资料

- [Sendbird iOS 文档](https://sendbird.com/docs/chat/sdk/v4/ios/getting-started/send-first-message)
- [Swift 官方文档](https://docs.swift.org/swift-book/)

---
