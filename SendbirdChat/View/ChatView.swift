import SwiftUI

// MARK: - ChatView

/// 聊天界面
/// 
/// **职责:**
/// - 显示消息列表
/// - 提供消息输入
/// - 展示加载状态和错误
/// - 自动滚动到最新消息
/// 
/// **SwiftUI 高级概念:**
/// - @StateObject 管理 ViewModel
/// - ScrollViewReader 控制滚动
/// - .task 生命周期
/// - 条件渲染
struct ChatView: View {
    
    // MARK: - Properties
    
    /// ViewModel 实例
    /// 
    /// **知识点:**
    /// - @StateObject: 创建并拥有 ObservableObject
    /// - 视图的生命周期内保持实例不变
    /// - 自动观察 @Published 属性的变化
    @StateObject private var viewModel = ChatViewModel()
    
    /// 用户 ID
    let userId: String
    
    /// 频道名称
    let channelName: String
    
    /// 退出回调
    /// 
    /// **用途:**
    /// - 点击返回按钮时调用
    /// - 清理资源并返回登录页
    var onLogout: () -> Void
    
    // MARK: - Body
    
    var body: some View {
        NavigationView {
            ZStack {
                // 主要内容
                mainContent
                
                // 加载指示器
                if viewModel.uiState.isLoading {
                    loadingOverlay
                }
            }
            .navigationTitle(viewModel.currentChannelName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    logoutButton
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    userInfoButton
                }
            }
            .task {
                // 视图加载时自动连接
                await viewModel.connectAndJoinChannel(
                    userId: userId,
                    channelName: channelName
                )
            }
        }
    }
    
    // MARK: - Subviews
    
    /// 主要内容
    @ViewBuilder
    private var mainContent: some View {
        switch viewModel.uiState {
        case .idle, .loading:
            // 空状态或加载中
            EmptyView()
            
        case .success:
            // 聊天界面
            chatContent
            
        case .error(let message):
            // 错误提示
            errorView(message: message)
        }
    }
    
    /// 聊天内容
    private var chatContent: some View {
        VStack(spacing: 0) {
            // 消息列表
            messageList
            
            // 分隔线
            Divider()
            
            // 消息输入栏
            messageInputBar
        }
    }
    
    /// 消息列表
    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 12) {
                    // 如果没有消息,显示提示
                    if viewModel.messages.isEmpty {
                        emptyMessagesView
                    } else {
                        // 显示所有消息
                        ForEach(viewModel.messages) { message in
                            MessageBubble(
                                message: message,
                                currentUserId: viewModel.currentUserId
                            )
                            .id(message.id)  // 用于滚动定位
                        }
                    }
                }
                .padding()
            }
            .onChange(of: viewModel.messages.count) { _ in
                // 消息数量变化时,滚动到最新消息
                scrollToBottom(proxy: proxy)
            }
        }
    }
    
    /// 空消息视图
    private var emptyMessagesView: some View {
        VStack(spacing: 12) {
            Image(systemName: "message")
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.5))
            
            Text("还没有消息")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text("发送第一条消息开始聊天吧!")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 100)
    }
    
    /// 消息输入栏
    private var messageInputBar: some View {
        HStack(spacing: 12) {
            // 输入框
            TextField("输入消息...", text: $viewModel.messageText)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .onSubmit {
                    // 按回车发送
                    Task {
                        await viewModel.sendMessage()
                    }
                }
            
            // 发送按钮
            Button(action: {
                Task {
                    await viewModel.sendMessage()
                }
            }) {
                Image(systemName: "paperplane.fill")
                    .font(.title3)
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(
                        viewModel.messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                            ? Color.gray
                            : Color.blue
                    )
                    .cornerRadius(20)
            }
            .disabled(viewModel.messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding()
        .background(Color(uiColor: .systemBackground))
    }
    
    /// 错误视图
    private func errorView(message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 60))
                .foregroundColor(.red)
            
            Text("出错了")
                .font(.headline)
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button("重试") {
                Task {
                    await viewModel.connectAndJoinChannel(
                        userId: userId,
                        channelName: channelName
                    )
                }
            }
            .buttonStyle(.borderedProminent)
        }
    }
    
    /// 加载覆盖层
    private var loadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                ProgressView()
                    .scaleEffect(1.5)
                    .tint(.white)
                
                Text("正在连接...")
                    .foregroundColor(.white)
                    .font(.headline)
            }
            .padding(32)
            .background(Color.black.opacity(0.7))
            .cornerRadius(16)
        }
    }
    
    /// 退出按钮
    private var logoutButton: some View {
        Button(action: onLogout) {
            HStack(spacing: 4) {
                Image(systemName: "chevron.left")
                Text("退出")
            }
        }
    }
    
    /// 用户信息按钮
    private var userInfoButton: some View {
        HStack(spacing: 8) {
            Image(systemName: "person.circle.fill")
                .foregroundColor(.blue)
            Text(viewModel.currentUserId)
                .font(.caption)
        }
    }
    
    // MARK: - Helper Methods
    
    /// 滚动到底部
    private func scrollToBottom(proxy: ScrollViewProxy) {
        // 获取最后一条消息
        guard let lastMessage = viewModel.messages.last else { return }
        
        // 延迟一点,等待视图更新
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation {
                proxy.scrollTo(lastMessage.id, anchor: .bottom)
            }
        }
    }
}

// MARK: - MessageBubble

/// 消息气泡组件
/// 
/// **职责:**
/// - 显示单条消息
/// - 区分自己和他人的消息
/// - 显示发送者和时间
struct MessageBubble: View {
    let message: SimpleMessage
    let currentUserId: String
    
    var body: some View {
        HStack {
            // 如果是自己的消息,左边留空
            if message.isMyMessage {
                Spacer(minLength: 60)
            }
            
            // 消息内容
            VStack(alignment: message.isMyMessage ? .trailing : .leading, spacing: 4) {
                // 发送者名称(不是自己的消息才显示)
                if !message.isMyMessage {
                    Text(message.senderName)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                // 消息文本
                Text(message.text)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(message.isMyMessage ? Color.blue : Color.gray.opacity(0.2))
                    .foregroundColor(message.isMyMessage ? .white : .primary)
                    .cornerRadius(18)
                
                // 时间戳
                Text(message.formattedTime)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            // 如果不是自己的消息,右边留空
            if !message.isMyMessage {
                Spacer(minLength: 60)
            }
        }
    }
}

// MARK: - Preview

#if DEBUG
struct ChatView_Previews: PreviewProvider {
    static var previews: some View {
        ChatView(
            userId: "user1",
            channelName: "测试聊天室"
        ) {
            print("退出")
        }
    }
}

struct MessageBubble_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 12) {
            MessageBubble(
                message: .mockMessage(text: "你好!", isMyMessage: false),
                currentUserId: "user2"
            )
            
            MessageBubble(
                message: .mockMessage(text: "嗨,很高兴认识你", isMyMessage: true),
                currentUserId: "user2"
            )
        }
        .padding()
    }
}
#endif

// MARK: - 学习笔记

/*
 📚 核心概念总结:
 
 1. **@StateObject vs @ObservedObject**
    - @StateObject: 创建并拥有对象,视图生命周期内保持
    - @ObservedObject: 观察外部传入的对象
    - 都用于观察 ObservableObject
 
 2. **ScrollViewReader**
    - 控制 ScrollView 的滚动位置
    - proxy.scrollTo(id, anchor:) 滚动到指定元素
    - 配合 .id() 修饰符使用
 
 3. **.task 修饰符**
    - 视图出现时启动异步任务
    - 视图消失时自动取消任务
    - 替代 .onAppear + Task
 
 4. **@ViewBuilder**
    - 允许在计算属性中返回多种视图类型
    - 支持 if/else, switch 等控制流
    - SwiftUI 的强大功能
 
 5. **LazyVStack**
    - 懒加载垂直栈
    - 只渲染可见的视图
    - 提高大列表性能
 
 6. **.onChange 修饰符**
    - 监听值的变化
    - 值改变时执行闭包
    - 用于响应状态变化
 
 7. **DispatchQueue**
    - 控制代码执行的时机
    - .main.asyncAfter 延迟执行
    - 用于等待视图更新完成
 
 8. **withAnimation**
    - 为状态改变添加动画
    - 包裹状态修改代码
    - 自动应用到相关视图
 
 9. **Toolbar**
    - 导航栏工具栏
    - ToolbarItem 添加按钮
    - placement 控制位置
 
 10. **条件渲染**
     - switch 根据状态显示不同视图
     - if 条件显示
     - 提供不同的用户体验
 
 💡 最佳实践:
 
 - ✅ 使用 @StateObject 创建 ViewModel
 - ✅ 将复杂视图拆分为小组件
 - ✅ 使用 .task 处理异步加载
 - ✅ 使用 ScrollViewReader 控制滚动
 - ✅ 使用 LazyVStack 优化性能
 - ✅ 提供空状态和错误状态视图
 - ✅ 自动滚动到最新消息
 - ✅ 区分自己和他人的消息
 - ✅ 添加加载指示器
 - ✅ 提供重试功能
 
 🎨 UI 设计:
 
 - 消息气泡区分左右
 - 自己的消息靠右,蓝色
 - 他人的消息靠左,灰色
 - 显示发送者和时间
 - 流畅的滚动动画
 - 清晰的加载和错误状态
 
 🔄 数据流:
 
 1. View 通过 @StateObject 观察 ViewModel
 2. ViewModel 的 @Published 属性改变
 3. View 自动重新渲染
 4. 用户交互触发 ViewModel 方法
 5. ViewModel 更新状态
 6. 循环往复
 */
