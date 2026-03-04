import Foundation
import SendbirdChatSDK

// MARK: - ChatRepository

/// 聊天数据仓库
/// 
/// **职责:**
/// - 封装 Sendbird SDK 的调用
/// - 提供统一的数据访问接口
/// - 处理 SDK 回调到 async/await 的转换
/// - 管理频道和消息操作
/// 
/// **设计模式: Repository Pattern**
/// - 将数据访问逻辑与业务逻辑分离
/// - 使 ViewModel 不直接依赖 SDK
/// - 便于测试和替换数据源
class ChatRepository: NSObject {
    
    // MARK: - Properties
    
    /// 当前连接的用户
    private var currentUser: User?
    
    /// 当前加入的频道
    private var currentChannel: OpenChannel?
    
    /// 消息接收回调
    /// 
    /// **知识点:**
    /// - 闭包(closure)类型: (SimpleMessage) -> Void
    /// - 当收到新消息时,会调用这个闭包
    /// - ViewModel 设置这个回调来接收消息
    var onMessageReceived: ((SimpleMessage) -> Void)?
    
    /// Channel Handler 的唯一标识符
    private let handlerId = "ChatRepository"
    
    // MARK: - Initialization
    
    override init() {
        super.init()
        print("📦 ChatRepository 初始化")
    }
    
    deinit {
        // 清理资源
        SendbirdChat.removeChannelDelegate(forIdentifier: handlerId)
        print("📦 ChatRepository 销毁")
    }
    
    // MARK: - User Connection
    
    /// 连接用户到 Sendbird
    /// 
    /// **异步函数:**
    /// - 使用 `async throws` 表示异步且可能抛出错误
    /// - 调用时需要使用 `await` 和 `try`
    /// 
    /// **参数:**
    /// - userId: 用户的唯一标识符
    /// 
    /// **返回值:**
    /// - User: Sendbird 用户对象
    /// 
    /// **错误:**
    /// - 如果连接失败,抛出 SBError
    func connect(userId: String) async throws -> User {
        print("🔌 开始连接用户: \(userId)")
        
        // withCheckedThrowingContinuation: 将回调式 API 转换为 async/await
        return try await withCheckedThrowingContinuation { continuation in
            // 调用 Sendbird SDK 的连接方法
            SendbirdChat.connect(userId: userId) { user, error in
                if let error = error {
                    print("❌ 连接失败: \(error.localizedDescription)")
                    continuation.resume(throwing: error)
                } else if let user = user {
                    print("✅ 连接成功: \(user.userId)")
                    self.currentUser = user
                    continuation.resume(returning: user)
                } else {
                    // 这种情况理论上不应该发生
                    let error = NSError(
                        domain: "ChatRepository",
                        code: -1,
                        userInfo: [NSLocalizedDescriptionKey: "Unknown error"]
                    )
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    // MARK: - Channel Operations
    
    /// 获取或创建开放频道
    /// 
    /// **逻辑:**
    /// 1. 先查询是否存在同名频道
    /// 2. 如果存在,返回第一个匹配的频道
    /// 3. 如果不存在,创建新频道
    /// 
    /// **参数:**
    /// - name: 频道名称
    /// 
    /// **返回值:**
    /// - OpenChannel: 开放频道对象
    func getOrCreateChannel(name: String) async throws -> OpenChannel {
        print("📻 查找或创建频道: \(name)")
        
        // 1. 先查询频道
        let query = OpenChannelListQuery()
        query.channelNameFilter = name  // 按名称过滤
        
        let channels = try await withCheckedThrowingContinuation { continuation in
            query.loadNextPage { channels, error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: channels ?? [])
                }
            }
        }
        
        // 2. 如果找到频道,返回第一个
        if let existingChannel = channels.first {
            print("✅ 找到已存在的频道: \(existingChannel.channelURL)")
            self.currentChannel = existingChannel
            return existingChannel
        }
        
        // 3. 如果没找到,创建新频道
        print("📝 创建新频道: \(name)")
        let params = OpenChannelCreateParams()
        params.name = name
        params.operatorUserIds = [currentUser?.userId ?? ""]
        
        let newChannel = try await withCheckedThrowingContinuation { continuation in
            OpenChannel.createChannel(params: params) { channel, error in
                if let error = error {
                    print("❌ 创建频道失败: \(error.localizedDescription)")
                    continuation.resume(throwing: error)
                } else if let channel = channel {
                    print("✅ 创建频道成功: \(channel.channelURL)")
                    continuation.resume(returning: channel)
                } else {
                    let error = NSError(
                        domain: "ChatRepository",
                        code: -2,
                        userInfo: [NSLocalizedDescriptionKey: "Failed to create channel"]
                    )
                    continuation.resume(throwing: error)
                }
            }
        }
        
        self.currentChannel = newChannel
        return newChannel
    }
    
    /// 进入频道
    /// 
    /// **说明:**
    /// - 必须先进入频道才能发送和接收消息
    /// - 进入后会开始监听频道消息
    /// 
    /// **参数:**
    /// - channel: 要进入的频道
    func enterChannel(_ channel: OpenChannel) async throws {
        print("🚪 进入频道: \(channel.name ?? "未命名")")
        
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            channel.enter { error in
                if let error = error {
                    print("❌ 进入频道失败: \(error.localizedDescription)")
                    continuation.resume(throwing: error)
                } else {
                    print("✅ 成功进入频道")
                    // 设置消息监听
                    self.setupMessageListener()
                    continuation.resume()
                }
            }
        }
    }
    
    // MARK: - Message Operations
    
    /// 发送文本消息
    /// 
    /// **参数:**
    /// - text: 消息文本内容
    /// 
    /// **返回值:**
    /// - UserMessage: 发送成功的消息对象
    func sendMessage(text: String) async throws -> UserMessage {
        guard let channel = currentChannel else {
            throw NSError(
                domain: "ChatRepository",
                code: -3,
                userInfo: [NSLocalizedDescriptionKey: "No channel available"]
            )
        }
        
        print("📤 发送消息: \(text)")
        
        let params = UserMessageCreateParams(message: text)
        
        return try await withCheckedThrowingContinuation { continuation in
            channel.sendUserMessage(params: params) { message, error in
                if let error = error {
                    print("❌ 发送消息失败: \(error.localizedDescription)")
                    continuation.resume(throwing: error)
                } else if let message = message {
                    print("✅ 消息发送成功: \(message.messageId)")
                    continuation.resume(returning: message)
                } else {
                    let error = NSError(
                        domain: "ChatRepository",
                        code: -4,
                        userInfo: [NSLocalizedDescriptionKey: "Failed to send message"]
                    )
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    /// 加载历史消息
    /// 
    /// **参数:**
    /// - limit: 要加载的消息数量(默认 20 条)
    /// 
    /// **返回值:**
    /// - [SimpleMessage]: 消息数组
    func loadPreviousMessages(limit: Int = 20) async throws -> [SimpleMessage] {
        guard let channel = currentChannel else {
            throw NSError(
                domain: "ChatRepository",
                code: -5,
                userInfo: [NSLocalizedDescriptionKey: "No channel available"]
            )
        }
        
        print("📥 加载历史消息,数量: \(limit)")
        
        // 创建消息查询
        let params = MessageListParams()
        params.previousResultSize = UInt(limit)
        params.reverse = false  // 从旧到新排序
        
        let messages = try await withCheckedThrowingContinuation { continuation in
            channel.getMessagesByTimestamp(
                0,  // 从最早的消息开始
                params: params
            ) { messages, error in
                if let error = error {
                    print("❌ 加载消息失败: \(error.localizedDescription)")
                    continuation.resume(throwing: error)
                } else {
                    print("✅ 加载了 \(messages?.count ?? 0) 条消息")
                    continuation.resume(returning: messages ?? [])
                }
            }
        }
        
        // 转换为 SimpleMessage
        return messages.compactMap { message -> SimpleMessage? in
            guard let userMessage = message as? UserMessage else {
                return nil
            }
            return convertToSimpleMessage(userMessage)
        }
    }
    
    // MARK: - Message Listener
    
    /// 设置消息监听器
    /// 
    /// **说明:**
    /// - 使用 Sendbird 的 delegate 模式监听消息
    /// - 收到消息后,转换为 SimpleMessage 并通过回调传递
    private func setupMessageListener() {
        print("👂 设置消息监听器")
        
        // 创建 channel delegate
        let delegate = createChannelDelegate()
        
        // 添加到 Sendbird
        SendbirdChat.addChannelDelegate(delegate, identifier: handlerId)
    }
    
    /// 创建 Channel Delegate
    /// 
    /// **知识点:**
    /// - 使用闭包创建匿名的 delegate 对象
    /// - 实现 OpenChannelDelegate 协议
    private func createChannelDelegate() -> OpenChannelDelegate {
        let delegate = OpenChannelDelegateImpl { [weak self] channel, message in
            guard let self = self else { return }
            
            // 只处理当前频道的消息
            if channel.channelURL == self.currentChannel?.channelURL {
                if let userMessage = message as? UserMessage {
                    let simpleMessage = self.convertToSimpleMessage(userMessage)
                    print("📨 收到新消息: \(simpleMessage.text)")
                    
                    // 通过回调传递消息
                    self.onMessageReceived?(simpleMessage)
                }
            }
        }
        return delegate
    }
    
    // MARK: - Helper Methods
    
    /// 将 UserMessage 转换为 SimpleMessage
    /// 
    /// **说明:**
    /// - 提取需要的字段
    /// - 判断是否是当前用户发送的消息
    private func convertToSimpleMessage(_ message: UserMessage) -> SimpleMessage {
        let isMyMessage = message.sender?.userId == currentUser?.userId
        
        return SimpleMessage(
            id: message.messageId,
            text: message.message,
            senderId: message.sender?.userId ?? "",
            senderName: message.sender?.nickname ?? "Unknown",
            timestamp: Date(timeIntervalSince1970: TimeInterval(message.createdAt) / 1000),
            isMyMessage: isMyMessage
        )
    }
    
    /// 断开连接
    func disconnect() async {
        print("🔌 断开连接")
        
        // 离开频道
        if let channel = currentChannel {
            _ = try? await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                channel.exitChannel { error in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume()
                    }
                }
            }
        }
        
        // 移除监听器
        SendbirdChat.removeChannelDelegate(forIdentifier: handlerId)
        
        // 断开连接
        SendbirdChat.disconnect()
        
        // 清空引用
        currentUser = nil
        currentChannel = nil
    }
}

// MARK: - OpenChannelDelegate Implementation

/// OpenChannelDelegate 的实现类
/// 
/// **说明:**
/// - 使用闭包实现委托方法
/// - 简化代码,避免创建额外的类
private class OpenChannelDelegateImpl: NSObject, OpenChannelDelegate {
    private let messageHandler: (BaseChannel, BaseMessage) -> Void
    
    init(messageHandler: @escaping (BaseChannel, BaseMessage) -> Void) {
        self.messageHandler = messageHandler
        super.init()
    }
    
    func channel(_ channel: BaseChannel, didReceive message: BaseMessage) {
        messageHandler(channel, message)
    }
}

// MARK: - 学习笔记

/*
 📚 核心概念总结:
 
 1. **Repository Pattern (仓库模式)**
    - 封装数据访问逻辑
    - 提供统一的接口
    - 便于测试和维护
 
 2. **async/await 异步编程**
    - 使用 `async` 标记异步函数
    - 使用 `await` 等待异步操作完成
    - 使用 `throws` 表示可能抛出错误
 
 3. **withCheckedThrowingContinuation**
    - 将回调式 API 转换为 async/await
    - continuation.resume(returning:) 返回结果
    - continuation.resume(throwing:) 抛出错误
 
 4. **Delegate Pattern (委托模式)**
    - Sendbird SDK 使用委托模式通知事件
    - 实现协议方法来处理事件
    - 使用闭包简化实现
 
 5. **闭包 (Closure)**
    - 可以捕获外部变量
    - [weak self] 避免循环引用
    - @escaping 表示闭包会被保存
 
 6. **错误处理**
    - 使用 throws 声明可能抛出错误
    - 使用 try 调用可能抛出错误的函数
    - 使用 NSError 创建自定义错误
 
 💡 最佳实践:
 
 - ✅ 使用 Repository 封装 SDK 调用
 - ✅ 使用 async/await 简化异步代码
 - ✅ 使用 [weak self] 避免内存泄漏
 - ✅ 添加详细的日志输出
 - ✅ 在 deinit 中清理资源
 - ✅ 提供清晰的错误信息
 */
