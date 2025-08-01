import SwiftUI

struct UnifiedCalendarView: View {
    @ObservedObject var viewModel: CalendarViewModel
    let namespace: Namespace.ID
    let currentStage: CalendarStage
    let onDateTapped: (Date) -> Void
    
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
    
    var body: some View {
        VStack(spacing: 16) {
            if currentStage == .week {
                // 周视图 - 水平布局
                weekLayout
            } else {
                // 月视图 - 网格布局
                monthLayout
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color(.systemBackground))
        .animation(.easeInOut(duration: 0.3), value: currentStage)
    }
    
    // 周视图布局
    private var weekLayout: some View {
        HStack(spacing: 0) {
            ForEach(viewModel.daysInCurrentWeek(), id: \.self) { date in
                UnifiedCalendarCell(
                    date: date,
                    isSelected: Calendar.current.isDate(date, inSameDayAs: viewModel.selectedDate),
                    isToday: Calendar.current.isDate(date, inSameDayAs: Date()),
                    isCurrentMonth: true,
                    tasks: viewModel.tasksForDate(date),
                    viewModel: viewModel,
                    namespace: namespace,
                    displayMode: .week
                )
                .onTapGesture {
                    handleDateTap(date)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
    
    // 月视图布局
    private var monthLayout: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(viewModel.daysInCurrentMonth(), id: \.self) { date in
                UnifiedCalendarCell(
                    date: date,
                    isSelected: Calendar.current.isDate(date, inSameDayAs: viewModel.selectedDate),
                    isToday: Calendar.current.isDate(date, inSameDayAs: Date()),
                    isCurrentMonth: Calendar.current.isDate(date, equalTo: viewModel.currentMonth, toGranularity: .month),
                    tasks: viewModel.tasksForDate(date),
                    viewModel: viewModel,
                    namespace: namespace,
                    displayMode: currentStage == .month ? .month : .monthWithTasks
                )
                .onTapGesture {
                    handleDateTap(date)
                }
            }
        }
    }
    
    // 处理日期点击
    private func handleDateTap(_ date: Date) {
        withAnimation(.easeInOut(duration: 0.2)) {
            viewModel.selectedDate = date
            onDateTapped(date)
        }
        
        // 触觉反馈
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
    }
}

// 显示模式枚举
enum CalendarCellDisplayMode {
    case week
    case month 
    case monthWithTasks
}

// 统一的日历单元格
struct UnifiedCalendarCell: View {
    let date: Date
    let isSelected: Bool
    let isToday: Bool
    let isCurrentMonth: Bool
    let tasks: [Task]
    @ObservedObject var viewModel: CalendarViewModel
    let namespace: Namespace.ID
    let displayMode: CalendarCellDisplayMode
    
    private let calendar = Calendar.current
    
    // 生成唯一的日期标识符
    private func dateIdentifier(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return "date_\(formatter.string(from: date))"
    }
    
    var body: some View {
        VStack(spacing: cellSpacing) {
            // 日期数字区域
            if displayMode == .monthWithTasks {
                monthWithTasksDateArea
            } else {
                standardDateArea
            }
            
            // 任务内容区域
            if displayMode == .monthWithTasks {
                taskContentArea
            } else {
                taskIndicatorArea
            }
            
            if displayMode == .monthWithTasks {
                Spacer(minLength: 0)
            }
        }
        .opacity(isCurrentMonth ? 1.0 : 0.3)
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .frame(height: cellHeight)
        .frame(maxWidth: .infinity)
        .background(cellBackgroundColor)
        .clipShape(cellShape)
        .overlay(
            cellShape
                .stroke(cellBorderColor, lineWidth: cellBorderWidth)
        )
        .animation(.easeInOut(duration: 0.2), value: isSelected)
        .animation(.easeInOut(duration: 0.3), value: displayMode)
    }
    
    // 标准日期区域（周视图和月视图）
    private var standardDateArea: some View {
        Text("\(calendar.component(.day, from: date))")
            .font(dateFont)
            .fontWeight(isSelected || isToday ? .bold : .semibold)
            .foregroundColor(dateTextColor)
            .frame(width: dateCircleSize, height: dateCircleSize)
            .background(dateBackgroundColor)
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke(dateBorderColor, lineWidth: dateBorderWidth)
            )
            .matchedGeometryEffect(
                id: isSelected ? "selectedDate" : (isToday ? "todayDate" : dateIdentifier(for: date)),
                in: namespace,
                properties: [.position, .size],
                isSource: isSelected || isToday
            )
    }
    
    // 月视图+任务的日期区域
    private var monthWithTasksDateArea: some View {
        HStack {
            Text("\(calendar.component(.day, from: date))")
                .font(dateFont)
                .fontWeight(isSelected || isToday ? .bold : .semibold)
                .foregroundColor(dateTextColor)
                .frame(width: dateCircleSize, height: dateCircleSize)
                .background(dateBackgroundColor)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(dateBorderColor, lineWidth: dateBorderWidth)
                )
                .matchedGeometryEffect(
                    id: isSelected ? "selectedDate" : (isToday ? "todayDate" : dateIdentifier(for: date)),
                    in: namespace,
                    properties: [.position, .size],
                    isSource: isSelected || isToday
                )
            
            Spacer()
        }
    }
    
    // 任务指示器区域（周视图和月视图）
    private var taskIndicatorArea: some View {
        Circle()
            .fill(hasTask ? taskIndicatorColor : Color.clear)
            .frame(width: taskIndicatorSize, height: taskIndicatorSize)
    }
    
    // 任务内容区域（月视图+任务）
    private var taskContentArea: some View {
        VStack(spacing: 1) {
            ForEach(Array(tasks.prefix(3).enumerated()), id: \.offset) { index, task in
                TaskMiniRow(task: task, viewModel: viewModel)
            }
            
            if tasks.count > 3 {
                Text("\(tasks.count - 3) more...")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .lineLimit(1)
            }
        }
    }
    
    // MARK: - 计算属性
    
    private var hasTask: Bool {
        !tasks.isEmpty
    }
    
    private var cellSpacing: CGFloat {
        switch displayMode {
        case .week: return 8
        case .month: return 4
        case .monthWithTasks: return 4
        }
    }
    
    private var cellHeight: CGFloat? {
        switch displayMode {
        case .week: return nil
        case .month: return nil
        case .monthWithTasks: return 80
        }
    }
    
    private var dateFont: Font {
        switch displayMode {
        case .week: return .title2
        case .month: return .system(size: 16)
        case .monthWithTasks: return .system(size: 14)
        }
    }
    
    private var dateCircleSize: CGFloat {
        switch displayMode {
        case .week: return 40
        case .month: return 36
        case .monthWithTasks: return 28
        }
    }
    
    private var taskIndicatorSize: CGFloat {
        switch displayMode {
        case .week: return 6
        case .month: return 4
        case .monthWithTasks: return 0 // 不显示指示器
        }
    }
    
    private var cellShape: some Shape {
        switch displayMode {
        case .monthWithTasks:
            return AnyShape(RoundedRectangle(cornerRadius: 8))
        default:
            return AnyShape(Rectangle())
        }
    }
    
    private var cellBackgroundColor: Color {
        switch displayMode {
        case .monthWithTasks:
            if isSelected {
                return .blue
            } else if isToday {
                return .blue.opacity(0.1)
            } else {
                return Color(.systemGray6).opacity(0.8)
            }
        default:
            return .clear
        }
    }
    
    private var cellBorderColor: Color {
        switch displayMode {
        case .monthWithTasks:
            if isSelected {
                return .blue
            } else if isToday {
                return .blue.opacity(0.3)
            } else {
                return .clear
            }
        default:
            return .clear
        }
    }
    
    private var cellBorderWidth: CGFloat {
        switch displayMode {
        case .monthWithTasks:
            return (isSelected || isToday) ? 1 : 0
        default:
            return 0
        }
    }
    
    // MARK: - 日期样式
    
    private var dateTextColor: Color {
        if !isCurrentMonth {
            return .gray.opacity(0.4)
        } else if isSelected {
            return .white
        } else if isToday {
            return .blue
        } else {
            return .primary
        }
    }
    
    private var dateBackgroundColor: Color {
        if isSelected {
            return .blue
        } else if isToday {
            return .blue.opacity(0.1)
        } else {
            return .clear
        }
    }
    
    private var dateBorderColor: Color {
        if isSelected {
            return .blue
        } else if isToday {
            return .blue
        } else {
            return .clear
        }
    }
    
    private var dateBorderWidth: CGFloat {
        if isSelected || isToday {
            return displayMode == .week ? 2 : 1
        } else {
            return 0
        }
    }
    
    private var taskIndicatorColor: Color {
        if isSelected {
            return .white
        } else {
            return .blue
        }
    }
}

// 用于支持不同形状的包装器
struct AnyShape: Shape {
    private let _path: (CGRect) -> Path
    
    init<S: Shape>(_ shape: S) {
        _path = { rect in
            shape.path(in: rect)
        }
    }
    
    func path(in rect: CGRect) -> Path {
        _path(rect)
    }
}

// 预览
struct UnifiedCalendarView_Previews: PreviewProvider {
    @Namespace static var previewNamespace
    
    static var previews: some View {
        Group {
            UnifiedCalendarView(
                viewModel: CalendarViewModel(),
                namespace: previewNamespace,
                currentStage: .week
            ) { _ in }
            .previewDisplayName("周视图")
            
            UnifiedCalendarView(
                viewModel: CalendarViewModel(),
                namespace: previewNamespace,
                currentStage: .month
            ) { _ in }
            .previewDisplayName("月视图")
            
            UnifiedCalendarView(
                viewModel: CalendarViewModel(),
                namespace: previewNamespace,
                currentStage: .monthTasks
            ) { _ in }
            .previewDisplayName("月视图+任务")
        }
    }
}