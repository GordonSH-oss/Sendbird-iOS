import Foundation
import SwiftUI
import Combine

// MARK: - ChatViewModel

/// 聊天视图模型
/// 
/// **职责:**
/// - 管理聊天界面的 UI 状态
/// - 处理业务逻辑
/// - 连接 View 和 Repository
/// - 处理用户交互事件
/// 
/// **设计模式: MVVM - ViewModel 层**
/// - View 观察 ViewModel 的状态变化
/// - ViewModel 调用 Repository 获取数据
/// - ViewModel 不包含任何 UI 代码
@MainActor
class ChatViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    /// 消息列表
    /// 
    /// **知识点:**
    /// - @Published: 属性变化时自动通知观察者
    /// - View 可以观察这个属性,自动更新 UI
    @Published var messages: [SimpleMessage] = []
    
    /// UI 状态
    /// 
    /// **用途:**
    /// - 控制加载指示器的显示
    /// - 显示错误信息
    /// - 控制界面交互
    @Published var uiState: UiState = .idle
    
    /// 当前用户 ID
    @Published var currentUserId: String = ""
    
    /// 当前频道名称
    @Published var currentChannelName: String = ""
    
    /// 消息输入框文本
    @Published var messageText: String = ""
    
    // MARK: - Private Properties
    
    /// 数据仓库
    /// 
    /// **依赖注入:**
    /// - 通过构造函数传入,便于测试
    /// - 默认使用真实的 ChatRepository
    private let repository: ChatRepository
    
    // MARK: - Initialization
    
    /// 初始化 ViewModel
    /// 
    /// **参数:**
    /// - repository: 数据仓库(可注入,便于测试)
    init(repository: ChatRepository = ChatRepository()) {
        self.repository = repository
        print("🧠 ChatViewModel 初始化")
        
        // 设置消息接收回调
        setupMessageListener()
    }
    
    deinit {
        print("🧠 ChatViewModel 销毁")
        // 清理资源
        Task {
            await repository.disconnect()
        }
    }
    
    // MARK: - Public Methods
    
    /// 连接并加入频道
    /// 
    /// **说明:**
    /// 这是进入聊天室的主要流程:
    /// 1. 连接用户到 Sendbird
    /// 2. 获取或创建频道
    /// 3. 进入频道
    /// 4. 加载历史消息
    /// 
    /// **参数:**
    /// - userId: 用户 ID
    /// - channelName: 频道名称
    func connectAndJoinChannel(userId: String, channelName: String) async {
        print("🚀 开始连接流程...")
        print("   用户: \(userId)")
        print("   频道: \(channelName)")
        
        // 1. 更新状态为加载中
        uiState = .loading
        
        do {
            // 2. 连接用户
            let user = try await repository.connect(userId: userId)
            currentUserId = user.userId
            print("✅ 用户连接成功")
            
            // 3. 获取或创建频道
            let channel = try await repository.getOrCreateChannel(name: channelName)
            currentChannelName = channel.name ?? channelName
            print("✅ 频道就绪")
            
            // 4. 进入频道
            try await repository.enterChannel(channel)
            print("✅ 成功进入频道")
            
            // 5. 加载历史消息
            let history = try await repository.loadPreviousMessages(limit: 50)
            messages = history
            print("✅ 加载了 \(history.count) 条历史消息")
            
            // 6. 更新状态为成功
            uiState = .success
            print("🎉 连接流程完成!")
            
        } catch {
            // 错误处理
            print("❌ 连接失败: \(error.localizedDescription)")
            uiState = .error(error.localizedDescription)
        }
    }
    
    /// 发送消息
    /// 
    /// **流程:**
    /// 1. 验证输入
    /// 2. 调用 Repository 发送
    /// 3. 清空输入框
    /// 4. 添加消息到列表(实际会通过监听器接收)
    func sendMessage() async {
        // 1. 验证输入
        let text = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else {
            print("⚠️ 消息为空,不发送")
            return
        }
        
        print("📤 准备发送消息: \(text)")
        
        // 2. 清空输入框(提前清空,提升用户体验)
        messageText = ""
        
        do {
            // 3. 发送消息
            let sentMessage = try await repository.sendMessage(text: text)
            print("✅ 消息发送成功: \(sentMessage.messageId)")
            
            // 注意: 不需要手动添加到消息列表
            // 因为会通过 onMessageReceived 回调自动添加
            
        } catch {
            // 发送失败,恢复输入框内容
            print("❌ 发送失败: \(error.localizedDescription)")
            messageText = text
            
            // 显示错误提示
            uiState = .error("发送失败: \(error.localizedDescription)")
            
            // 3秒后恢复状态
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            if case .error = uiState {
                uiState = .success
            }
        }
    }
    
    /// 重新加载消息
    /// 
    /// **用途:**
    /// - 下拉刷新
    /// - 手动重新加载
    func reloadMessages() async {
        print("🔄 重新加载消息")
        
        do {
            let history = try await repository.loadPreviousMessages(limit: 50)
            messages = history
            print("✅ 重新加载了 \(history.count) 条消息")
        } catch {
            print("❌ 重新加载失败: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Private Methods
    
    /// 设置消息监听器
    /// 
    /// **说明:**
    /// - 当 Repository 收到新消息时,会调用这个回调
    /// - 回调在主线程执行,可以直接更新 UI
    private func setupMessageListener() {
        repository.onMessageReceived = { [weak self] message in
            guard let self = self else { return }
            
            // 确保在主线程执行
            Task { @MainActor in
                self.handleNewMessage(message)
            }
        }
    }
    
    /// 处理新消息
    /// 
    /// **说明:**
    /// - 添加到消息列表
    /// - 去重(避免重复添加)
    /// - 排序(按时间戳)
    private func handleNewMessage(_ message: SimpleMessage) {
        print("📨 处理新消息: \(message.text)")
        
        // 检查是否已存在(去重)
        if !messages.contains(where: { $0.id == message.id }) {
            // 添加到列表
            messages.append(message)
            
            // 按时间戳排序(从旧到新)
            messages.sort { $0.timestamp < $1.timestamp }
            
            print("✅ 消息已添加到列表,当前共 \(messages.count) 条消息")
        } else {
            print("⚠️ 消息已存在,跳过添加")
        }
    }
}

// MARK: - Preview Support

#if DEBUG
extension ChatViewModel {
    /// 创建用于 Preview 的 Mock ViewModel
    /// 
    /// **用途:**
    /// - 在 SwiftUI Preview 中使用
    /// - 显示示例数据
    static func mock() -> ChatViewModel {
        let viewModel = ChatViewModel()
        viewModel.messages = SimpleMessage.mockMessages
        viewModel.currentUserId = "user2"
        viewModel.currentChannelName = "测试聊天室"
        viewModel.uiState = .success
        return viewModel
    }
}
#endif

// MARK: - 学习笔记

/*
 📚 核心概念总结:
 
 1. **MVVM 架构 - ViewModel**
    - View 和 Model 之间的桥梁
    - 管理 UI 状态(@Published)
    - 处理业务逻辑
    - 不包含任何 UI 代码
 
 2. **@MainActor**
    - 确保类的所有方法在主线程执行
    - UI 更新必须在主线程
    - 简化线程管理
 
 3. **ObservableObject 协议**
    - 允许 SwiftUI 观察对象变化
    - 配合 @Published 自动通知 View
    - View 使用 @StateObject 或 @ObservedObject 观察
 
 4. **@Published 属性包装器**
    - 属性值改变时自动通知观察者
    - 触发 View 重新渲染
    - 必须用在 ObservableObject 中
 
 5. **异步编程 (async/await)**
    - 使用 async 标记异步方法
    - 使用 await 等待异步操作完成
    - 不阻塞主线程,保持 UI 响应
 
 6. **Task**
    - 创建并发任务
    - Task.sleep 暂停执行
    - 自动管理生命周期
 
 7. **[weak self]**
    - 避免循环引用
    - 在闭包中使用
    - 防止内存泄漏
 
 8. **错误处理**
    - 使用 do-catch 捕获错误
    - 提供用户友好的错误信息
    - 优雅地恢复状态
 
 💡 最佳实践:
 
 - ✅ ViewModel 只负责逻辑,不包含 UI
 - ✅ 所有 UI 状态都用 @Published
 - ✅ 使用 @MainActor 确保在主线程
 - ✅ 使用 [weak self] 避免循环引用
 - ✅ 提供详细的日志输出
 - ✅ 优雅的错误处理和用户提示
 - ✅ 在 deinit 中清理资源
 
 🔄 数据流:
 
 View → ViewModel → Repository → SDK
  ↑         ↓
  ←─────────┘
  
 1. View 调用 ViewModel 的方法
 2. ViewModel 调用 Repository 获取数据
 3. Repository 调用 SDK API
 4. 数据通过回调返回
 5. ViewModel 更新 @Published 属性
 6. View 自动重新渲染
 */
