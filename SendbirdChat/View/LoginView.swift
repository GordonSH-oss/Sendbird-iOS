import SwiftUI

// MARK: - LoginView

/// 登录界面
/// 
/// **职责:**
/// - 收集用户输入(用户 ID 和频道名称)
/// - 验证输入
/// - 通过回调传递登录信息
/// 
/// **SwiftUI 基础:**
/// - 使用 @State 管理输入状态
/// - 使用 $ 创建双向绑定
/// - 使用闭包回调传递数据
struct LoginView: View {
    
    // MARK: - Properties
    
    /// 用户 ID 输入
    /// 
    /// **知识点:**
    /// - @State: SwiftUI 的状态属性
    /// - private: 只在当前视图内使用
    /// - 值改变时,View 会自动重新渲染
    @State private var userId: String = ""
    
    /// 频道名称输入
    @State private var channelName: String = ""
    
    /// 登录成功的回调
    /// 
    /// **知识点:**
    /// - 闭包类型: (String, String) -> Void
    /// - 接收用户 ID 和频道名称
    /// - 通知父视图登录成功
    var onLoginSuccess: (String, String) -> Void
    
    // MARK: - Computed Properties
    
    /// 输入是否有效
    /// 
    /// **计算属性:**
    /// - 动态计算,不存储
    /// - 用于控制按钮状态
    private var isInputValid: Bool {
        !userId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !channelName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    // MARK: - Body
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // 顶部图标和标题
                headerView
                
                // 输入表单
                formView
                
                // 登录按钮
                loginButton
                
                // 说明文字
                instructionText
                
                Spacer()
            }
            .padding()
            .navigationTitle("Sendbird Chat")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    // MARK: - Subviews
    
    /// 头部视图
    private var headerView: some View {
        VStack(spacing: 12) {
            // 图标
            Image(systemName: "message.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.blue)
            
            // 标题
            Text("欢迎使用聊天应用")
                .font(.title2)
                .fontWeight(.bold)
            
            // 副标题
            Text("请输入您的信息开始聊天")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.top, 40)
    }
    
    /// 表单视图
    private var formView: some View {
        VStack(spacing: 16) {
            // 用户 ID 输入框
            VStack(alignment: .leading, spacing: 8) {
                Text("用户 ID")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                TextField("例如: tom", text: $userId)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .textInputAutocapitalization(.never)  // 禁用自动大写
                    .autocorrectionDisabled()              // 禁用自动更正
            }
            
            // 频道名称输入框
            VStack(alignment: .leading, spacing: 8) {
                Text("频道名称")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                TextField("例如: 公共聊天室", text: $channelName)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }
        }
        .padding(.horizontal)
    }
    
    /// 登录按钮
    private var loginButton: some View {
        Button(action: handleLogin) {
            HStack {
                Image(systemName: "arrow.right.circle.fill")
                Text("进入聊天室")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(isInputValid ? Color.blue : Color.gray)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .disabled(!isInputValid)
        .padding(.horizontal)
    }
    
    /// 说明文字
    private var instructionText: some View {
        VStack(spacing: 8) {
            Text("💡 提示")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
            
            Text("• 使用相同的频道名称可以与其他用户聊天")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text("• 用户 ID 必须唯一")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color.blue.opacity(0.05))
        .cornerRadius(8)
        .padding(.horizontal)
    }
    
    // MARK: - Actions
    
    /// 处理登录
    private func handleLogin() {
        // 去除首尾空格
        let trimmedUserId = userId.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedChannelName = channelName.trimmingCharacters(in: .whitespacesAndNewlines)
        
        print("🔐 登录: 用户=\(trimmedUserId), 频道=\(trimmedChannelName)")
        
        // 调用回调
        onLoginSuccess(trimmedUserId, trimmedChannelName)
    }
}

// MARK: - Preview

#if DEBUG
struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView { userId, channelName in
            print("登录: \(userId), \(channelName)")
        }
    }
}
#endif

// MARK: - 学习笔记

/*
 📚 核心概念总结:
 
 1. **@State 属性包装器**
    - 用于视图的本地状态
    - 值改变时自动重新渲染视图
    - 必须是 private
    - 值类型(如 String, Int, Bool)
 
 2. **双向绑定 ($)**
    - $ 前缀创建 Binding<T>
    - 允许子视图修改父视图的状态
    - 常用于 TextField, Toggle 等输入控件
 
 3. **计算属性**
    - 使用 var 声明
    - 动态计算,不占用存储
    - 依赖的属性改变时自动重新计算
 
 4. **闭包回调**
    - 用于视图间通信
    - 子视图通过闭包通知父视图
    - 类型: (参数) -> 返回值
 
 5. **视图组合**
    - 将复杂视图拆分为小组件
    - 提高可读性和可维护性
    - 使用 private var 创建子视图
 
 6. **SwiftUI 修饰符**
    - .padding(): 内边距
    - .background(): 背景色
    - .cornerRadius(): 圆角
    - .frame(): 设置大小
    - .disabled(): 禁用交互
 
 7. **布局容器**
    - VStack: 垂直布局
    - HStack: 水平布局
    - Spacer(): 弹性空间
    - .padding(): 添加边距
 
 8. **TextField**
    - text: 绑定到 @State 变量
    - textFieldStyle: 设置样式
    - textInputAutocapitalization: 控制大写
    - autocorrectionDisabled: 禁用自动更正
 
 9. **Button**
    - action: 点击时执行的闭包
    - disabled: 根据条件禁用
    - 可以包含任何视图作为内容
 
 💡 最佳实践:
 
 - ✅ 使用 @State 管理视图本地状态
 - ✅ 使用 $ 创建双向绑定
 - ✅ 将复杂视图拆分为多个子视图
 - ✅ 使用计算属性处理派生状态
 - ✅ 使用闭包回调通知父视图
 - ✅ 提供清晰的用户提示
 - ✅ 验证输入,禁用无效操作
 
 🎨 UI 设计:
 
 - 清晰的视觉层次
 - 适当的间距和边距
 - 一致的配色方案
 - 响应式禁用状态
 - 友好的用户提示
 */
