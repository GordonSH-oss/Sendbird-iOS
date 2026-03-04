import SwiftUI
import SendbirdChatSDK

// MARK: - App Configuration

/// Sendbird Application ID
/// 
/// ⚠️ 重要: 请替换为你自己的 Sendbird Application ID
/// 
/// **如何获取:**
/// 1. 访问 https://dashboard.sendbird.com/
/// 2. 登录或注册账号
/// 3. 创建新应用或选择现有应用
/// 4. 复制 Application ID
private let APP_ID = "YOUR_SENDBIRD_APP_ID"  // ⚠️ 替换为你的 APP ID

// MARK: - SendbirdChatApp

/// 应用入口
/// 
/// **知识点:**
/// - @main: 标记应用的入口点
/// - App 协议: SwiftUI 应用的根结构
/// - init(): 在应用启动时执行初始化
/// 
/// **职责:**
/// - 初始化 Sendbird SDK
/// - 创建应用的根视图
@main
struct SendbirdChatApp: App {
    
    // MARK: - Initialization
    
    init() {
        print("🚀 应用启动")
        // 初始化 Sendbird SDK
        initializeSendbird()
    }
    
    // MARK: - Scene
    
    var body: some Scene {
        WindowGroup {
            // 根视图
            ContentView()
        }
    }
    
    // MARK: - Sendbird Initialization
    
    /// 初始化 Sendbird SDK
    /// 
    /// **说明:**
    /// - 必须在使用 SDK 之前调用
    /// - 只需要调用一次
    /// - 在应用启动时执行
    private func initializeSendbird() {
        print("📱 初始化 Sendbird SDK...")
        
        // 创建初始化参数
        let params = InitParams(
            applicationId: APP_ID,
            isLocalCachingEnabled: false,  // 是否启用本地缓存
            logLevel: .info                // 日志级别
        )
        
        // 初始化 SDK
        SendbirdChat.initialize(
            params: params,
            migrationHandler: {
                // 数据库迁移开始
                print("📦 数据库迁移开始...")
            },
            completionHandler: { error in
                if let error = error {
                    print("❌ 初始化失败: \(error.localizedDescription)")
                } else {
                    print("✅ Sendbird SDK 初始化成功!")
                    print("   Application ID: \(APP_ID)")
                }
            }
        )
    }
}

// MARK: - ContentView

/// 根视图
/// 
/// **职责:**
/// - 管理应用的导航状态
/// - 在登录页和聊天页之间切换
/// - 传递登录信息
struct ContentView: View {
    
    // MARK: - Properties
    
    /// 是否已登录
    @State private var isLoggedIn = false
    
    /// 用户 ID
    @State private var userId = ""
    
    /// 频道名称
    @State private var channelName = ""
    
    // MARK: - Body
    
    var body: some View {
        Group {
            if isLoggedIn {
                // 已登录 - 显示聊天界面
                ChatView(
                    userId: userId,
                    channelName: channelName,
                    onLogout: handleLogout
                )
            } else {
                // 未登录 - 显示登录界面
                LoginView(onLoginSuccess: handleLogin)
            }
        }
    }
    
    // MARK: - Actions
    
    /// 处理登录成功
    private func handleLogin(userId: String, channelName: String) {
        print("✅ 登录成功: 用户=\(userId), 频道=\(channelName)")
        
        self.userId = userId
        self.channelName = channelName
        self.isLoggedIn = true
    }
    
    /// 处理退出登录
    private func handleLogout() {
        print("👋 退出登录")
        
        // 断开 Sendbird 连接
        SendbirdChat.disconnect()
        
        // 重置状态
        self.isLoggedIn = false
        self.userId = ""
        self.channelName = ""
    }
}

// MARK: - Preview

#if DEBUG
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
#endif

// MARK: - 学习笔记

/*
 📚 核心概念总结:
 
 1. **@main 属性**
    - 标记应用的入口点
    - 只能有一个 @main
    - 编译器生成启动代码
 
 2. **App 协议**
    - SwiftUI 应用的根结构
    - 必须实现 body 属性
    - body 返回 Scene
 
 3. **Scene**
    - 应用的窗口或场景
    - WindowGroup: 标准的窗口
    - iOS 通常只有一个 WindowGroup
 
 4. **init() 初始化器**
    - 在对象创建时调用
    - 用于全局初始化
    - SDK 初始化的最佳位置
 
 5. **InitParams**
    - Sendbird SDK 初始化参数
    - applicationId: 应用 ID(必需)
    - isLocalCachingEnabled: 是否启用缓存
    - logLevel: 日志级别(.info, .warning, .error)
 
 6. **状态管理**
    - 使用 @State 管理登录状态
    - 根据状态切换视图
    - 传递数据给子视图
 
 7. **条件视图**
    - 使用 if-else 切换视图
    - Group 包裹多个条件分支
    - 状态改变时自动切换
 
 8. **回调函数**
    - 子视图通过回调通知父视图
    - 处理登录和退出逻辑
    - 更新父视图状态
 
 💡 最佳实践:
 
 - ✅ 在 App init() 中初始化 SDK
 - ✅ 使用 @State 管理应用状态
 - ✅ 根据状态显示不同视图
 - ✅ 清晰的日志输出
 - ✅ 优雅的错误处理
 - ✅ 退出时断开连接
 
 🔄 应用流程:
 
 1. 应用启动
 2. 执行 @main init()
 3. 初始化 Sendbird SDK
 4. 显示 LoginView
 5. 用户输入信息并登录
 6. 切换到 ChatView
 7. 连接 Sendbird,加入频道
 8. 开始聊天
 9. 点击退出
 10. 断开连接,返回 LoginView
 
 📁 文件关系:
 
 SendbirdChatApp.swift (本文件)
 ├─ ContentView
 │  ├─ LoginView
 │  └─ ChatView
 │     └─ ChatViewModel
 │        └─ ChatRepository
 │           └─ Sendbird SDK
 
 ⚠️ 重要提醒:
 
 1. 必须替换 APP_ID 为你自己的 ID
 2. 在真机运行前检查网络权限
 3. 首次运行可能需要等待 SDK 初始化
 4. 查看 Console 日志了解运行状态
 */
