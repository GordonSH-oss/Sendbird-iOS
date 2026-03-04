import Foundation

// MARK: - 消息模型

/// 简化的消息数据模型
/// 
/// 这是一个结构体(struct),用于表示聊天消息的数据
/// 
/// **为什么使用结构体?**
/// - 结构体是值类型,适合作为数据模型
/// - 自动生成初始化器,使用方便
/// - 符合 SwiftUI 的最佳实践
struct SimpleMessage: Identifiable, Equatable {
    /// 消息的唯一标识符
    /// 
    /// **知识点:**
    /// - `Identifiable` 协议要求必须有 `id` 属性
    /// - 在 ForEach 中使用时,SwiftUI 会用 id 来识别每个元素
    /// - Int64 是 Sendbird 消息 ID 的类型
    let id: Int64
    
    /// 消息文本内容
    let text: String
    
    /// 发送者的用户 ID
    let senderId: String
    
    /// 发送者的昵称
    let senderName: String
    
    /// 消息发送的时间戳
    /// 
    /// **知识点:**
    /// - Date 是 Swift 的日期时间类型
    /// - 可以用来显示消息发送时间
    let timestamp: Date
    
    /// 是否是当前用户发送的消息
    /// 
    /// **用途:**
    /// - 区分自己和他人的消息
    /// - 控制消息气泡的颜色和位置
    var isMyMessage: Bool
    
    /// 格式化的时间字符串
    /// 
    /// **知识点:**
    /// - 计算属性(computed property),每次访问时动态计算
    /// - 不占用存储空间
    /// - 使用 DateFormatter 格式化日期
    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"  // 24小时制,显示小时:分钟
        return formatter.string(from: timestamp)
    }
}

// MARK: - UI 状态枚举

/// UI 状态枚举
/// 
/// 用于表示界面的不同状态
/// 
/// **为什么使用枚举?**
/// - 枚举可以明确表示有限的几种状态
/// - 类型安全,避免使用魔法字符串
/// - 支持关联值,可以携带额外信息
enum UiState: Equatable {
    /// 空闲状态 - 初始状态
    case idle
    
    /// 加载中 - 正在执行异步操作
    case loading
    
    /// 成功状态 - 操作成功完成
    case success
    
    /// 错误状态 - 操作失败
    /// 
    /// **知识点:**
    /// - 关联值(associated value): 可以携带错误信息
    /// - String 参数就是错误消息
    case error(String)
    
    /// 判断是否在加载中
    /// 
    /// **用途:**
    /// - 用于显示/隐藏加载指示器
    /// - 用于禁用按钮,防止重复提交
    var isLoading: Bool {
        if case .loading = self {
            return true
        }
        return false
    }
    
    /// 获取错误消息
    /// 
    /// **用途:**
    /// - 提取 error 状态中的错误信息
    /// - 如果不是 error 状态,返回 nil
    var errorMessage: String? {
        if case .error(let message) = self {
            return message
        }
        return nil
    }
}

// MARK: - 示例和测试数据

#if DEBUG
extension SimpleMessage {
    /// 创建测试用的示例消息
    /// 
    /// **用途:**
    /// - 在 SwiftUI Preview 中使用
    /// - 在开发和测试时使用
    static func mockMessage(
        id: Int64 = 1,
        text: String = "Hello, Sendbird!",
        senderId: String = "user1",
        senderName: String = "User 1",
        isMyMessage: Bool = false
    ) -> SimpleMessage {
        SimpleMessage(
            id: id,
            text: text,
            senderId: senderId,
            senderName: senderName,
            timestamp: Date(),
            isMyMessage: isMyMessage
        )
    }
    
    /// 示例消息数组
    static let mockMessages: [SimpleMessage] = [
        .mockMessage(id: 1, text: "你好!", senderId: "user1", senderName: "张三", isMyMessage: false),
        .mockMessage(id: 2, text: "嗨,很高兴认识你", senderId: "user2", senderName: "我", isMyMessage: true),
        .mockMessage(id: 3, text: "这是一个测试消息", senderId: "user1", senderName: "张三", isMyMessage: false),
        .mockMessage(id: 4, text: "SwiftUI 真好用!", senderId: "user2", senderName: "我", isMyMessage: true),
    ]
}
#endif

// MARK: - 学习笔记

/*
 📚 核心概念总结:
 
 1. **结构体 (Struct)**
    - 值类型,拷贝时创建新实例
    - 适合作为数据模型
    - 自动生成 memberwise initializer
 
 2. **Identifiable 协议**
    - 要求类型有唯一的 id 属性
    - 在 ForEach 中使用,提高性能
    - SwiftUI 用 id 追踪元素变化
 
 3. **Equatable 协议**
    - 允许比较两个实例是否相等
    - 结构体可以自动合成 Equatable
    - 用于检测状态变化
 
 4. **枚举 (Enum)**
    - 表示有限的几种状态
    - 支持关联值携带额外信息
    - 类型安全,避免字符串错误
 
 5. **计算属性 (Computed Property)**
    - 动态计算值,不存储
    - 使用 var 声明
    - 每次访问时重新计算
 
 6. **条件编译 (#if DEBUG)**
    - 只在 Debug 模式下编译
    - 用于测试和开发代码
    - 不会包含在发布版本中
 
 💡 最佳实践:
 
 - ✅ 数据模型使用 struct
 - ✅ 状态使用 enum
 - ✅ 遵循 Identifiable 协议以在 ForEach 中使用
 - ✅ 提供测试数据用于 Preview
 - ✅ 使用计算属性处理格式化逻辑
 */
