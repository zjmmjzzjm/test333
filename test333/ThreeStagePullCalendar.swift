import SwiftUI

// 三段式日历状态
enum CalendarStage: CaseIterable {
    case week      // 第一段：周视图
    case month     // 第二段：月视图（纯日历）
    case monthTasks // 第三段：月视图+任务
    
    var description: String {
        switch self {
        case .week: return "周视图"
        case .month: return "月视图"
        case .monthTasks: return "月视图+任务"
        }
    }
    
    var height: CGFloat {
        switch self {
        case .week: return 200
        case .month: return 350
        case .monthTasks: return 600
        }
    }
}

struct ThreeStagePullCalendar: View {
    @StateObject private var viewModel = CalendarViewModel()
    @State private var currentStage: CalendarStage = .week
    @State private var dragOffset: CGFloat = 0
    @State private var isDragging = false
    @Namespace private var dateCircleNamespace
    
    // 拖拽阈值
    private let dragThreshold: CGFloat = 80
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // 顶部信息栏
                topInfoBar
                
                // 拖拽把手
                dragHandle
                
                // 固定的星期标题
                weekdayHeader
                
                // 主要日历内容 - 只包含日期数字部分
                mainCalendarContent
                    .frame(height: currentHeight)
                    .offset(y: dragOffset)
                    .gesture(
                        DragGesture()
                            .onChanged(handleDragChanged)
                            .onEnded(handleDragEnded)
                    )
                    .clipped()
                
                Spacer()
            }
            .animation(.interactiveSpring(response: 0.4, dampingFraction: 0.8), value: currentStage)
            .animation(.interactiveSpring(response: 0.6, dampingFraction: 0.9), value: dragOffset)
        }
        .background(Color(.systemGroupedBackground))
    }
    
    // 顶部信息栏
    private var topInfoBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("日历")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text(todayString)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // 状态指示器
            stageIndicator
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color(.systemBackground))
        .shadow(color: .black.opacity(0.05), radius: 1, x: 0, y: 1)
    }
    
    // 状态指示器
    private var stageIndicator: some View {
        HStack(spacing: 8) {
            ForEach(CalendarStage.allCases, id: \.self) { stage in
                Circle()
                    .fill(currentStage == stage ? Color.blue : Color.gray.opacity(0.3))
                    .frame(width: 8, height: 8)
                    .scaleEffect(currentStage == stage ? 1.2 : 1.0)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color(.systemGray6))
        .clipShape(Capsule())
    }
    
    // 拖拽把手
    private var dragHandle: some View {
        VStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 2.5)
                .fill(Color.secondary.opacity(0.5))
                .frame(width: 36, height: 5)
            
            Text(currentStage.description)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 8)
    }
    
    // 固定的星期标题行
    private var weekdayHeader: some View {
        HStack(spacing: 0) {
            ForEach(["周日", "周一", "周二", "周三", "周四", "周五", "周六"], id: \.self) { weekday in
                Text(weekday)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 1, x: 0, y: 1)
    }
    
    // 主要日历内容
    private var mainCalendarContent: some View {
        ZStack {
            // 根据当前状态显示对应视图
            switch currentStage {
            case .week:
                WeekView(viewModel: viewModel, namespace: dateCircleNamespace) { date in
                    handleDateSelection(date)
                }
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .move(edge: .top)),
                    removal: .opacity.combined(with: .scale(scale: 0.8))
                ))
                
            case .month:
                MonthView(viewModel: viewModel, namespace: dateCircleNamespace) { date in
                    handleDateSelection(date)
                }
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .scale(scale: 1.1)),
                    removal: .opacity.combined(with: .move(edge: .bottom))
                ))
                
            case .monthTasks:
                MonthWithTasksView(viewModel: viewModel, namespace: dateCircleNamespace) { date in
                    handleDateSelection(date)
                }
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .move(edge: .bottom)),
                    removal: .opacity.combined(with: .scale(scale: 0.9))
                ))
            }
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 0, style: .continuous))
    }
    
    // 当前视图高度
    private var currentHeight: CGFloat {
        return currentStage.height + max(0, dragOffset * 0.3)
    }
    
    // 今天日期字符串
    private var todayString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月dd日 EEEE"
        return formatter.string(from: Date())
    }
    
    // 处理日期选择
    private func handleDateSelection(_ date: Date) {
        viewModel.selectedDate = date
        
        // 如果在周视图且选择了有任务的日期，可以自动展开到月视图
        if currentStage == .week && viewModel.hasTasksForDate(date) {
            withAnimation(.easeInOut(duration: 0.4)) {
                currentStage = .month
            }
        }
    }
    
    // 处理拖拽变化
    private func handleDragChanged(_ value: DragGesture.Value) {
        isDragging = true
        let translation = value.translation.height
        
        // 限制拖拽范围
        if translation > 0 {
            // 向下拖拽
            dragOffset = min(translation, dragThreshold * 2)
        } else {
            // 向上拖拽
            dragOffset = max(translation, -dragThreshold * 2)
        }
    }
    
    // 处理拖拽结束
    private func handleDragEnded(_ value: DragGesture.Value) {
        isDragging = false
        let translation = value.translation.height
        let velocity = value.predictedEndLocation.y - value.location.y
        
        withAnimation(.interactiveSpring(response: 0.4, dampingFraction: 0.8)) {
            dragOffset = 0
            
            // 根据拖拽方向和距离决定状态切换
            let shouldExpand = translation > dragThreshold || velocity > 500
            let shouldCollapse = translation < -dragThreshold || velocity < -500
            
            switch currentStage {
            case .week:
                if shouldExpand {
                    currentStage = .month
                    provideFeedback(.light)
                }
                
            case .month:
                if shouldExpand {
                    currentStage = .monthTasks
                    provideFeedback(.medium)
                } else if shouldCollapse {
                    currentStage = .week
                    provideFeedback(.light)
                }
                
            case .monthTasks:
                if shouldCollapse {
                    // 大幅向上拖拽可以直接回到周视图
                    if translation < -dragThreshold * 1.5 || velocity < -800 {
                        currentStage = .week
                    } else {
                        currentStage = .month
                    }
                    provideFeedback(.light)
                }
            }
        }
    }
    
    // 提供触觉反馈
    private func provideFeedback(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let impactFeedback = UIImpactFeedbackGenerator(style: style)
        impactFeedback.impactOccurred()
    }
}

// 预览
struct ThreeStagePullCalendar_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // 浅色模式
            ThreeStagePullCalendar()
                .previewDisplayName("浅色模式")
            
            // 深色模式
            ThreeStagePullCalendar()
                .preferredColorScheme(.dark)
                .previewDisplayName("深色模式")
        }
    }
}