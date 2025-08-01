import SwiftUI

struct MonthWithTasksView: View {
    @ObservedObject var viewModel: CalendarViewModel
    let namespace: Namespace.ID
    let onDateTapped: (Date) -> Void
    
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
    
    var body: some View {
        VStack(spacing: 16) {
            // 日历网格（带任务）
            monthWithTasksGrid
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color(.systemBackground))
    }
    
    // 月历网格（带任务）
    private var monthWithTasksGrid: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(viewModel.daysInCurrentMonth(), id: \.self) { date in
                MonthDayWithTasksCell(
                    date: date,
                    isSelected: Calendar.current.isDate(date, inSameDayAs: viewModel.selectedDate),
                    isToday: Calendar.current.isDate(date, inSameDayAs: Date()),
                    isCurrentMonth: Calendar.current.isDate(date, equalTo: viewModel.currentMonth, toGranularity: .month),
                    tasks: viewModel.tasksForDate(date),
                    viewModel: viewModel,
                    namespace: namespace
                )
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        viewModel.selectedDate = date
                        onDateTapped(date)
                    }
                    
                    // 触觉反馈
                    let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                    impactFeedback.impactOccurred()
                }
            }
        }
    }
}

// 月视图日期单元格（带任务显示）
struct MonthDayWithTasksCell: View {
    let date: Date
    let isSelected: Bool
    let isToday: Bool
    let isCurrentMonth: Bool
    let tasks: [Task]
    @ObservedObject var viewModel: CalendarViewModel
    let namespace: Namespace.ID
    
    private let calendar = Calendar.current
    
    // 生成唯一的日期标识符
    private func dateIdentifier(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return "date_\(formatter.string(from: date))"
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // 日期数字区域 - 固定位置避免动画问题
            VStack(spacing: 4) {
                Text("\(calendar.component(.day, from: date))")
                    .font(.system(size: 14, weight: isSelected || isToday ? .bold : .semibold))
                    .foregroundColor(dateTextColor)
                    .frame(width: 28, height: 28)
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
                
                // 固定间距，保持与其他视图的相对位置一致
                Spacer()
                    .frame(height: 8)
            }
            .frame(height: 40) // 固定日期区域高度，与其他视图保持一致
            
            // 任务列表（最多3个）
            VStack(spacing: 1) {
                ForEach(Array(tasks.prefix(3).enumerated()), id: \.offset) { index, task in
                    TaskMiniRow(task: task, viewModel: viewModel)
                }
                
                // 如果任务超过3个，显示"更多"
                if tasks.count > 3 {
                    Text("\(tasks.count - 3) more...")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .lineLimit(1)
                }
            }
            
            Spacer(minLength: 0)
        }
        .frame(minHeight: 80)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 4)
        .padding(.top, 4)
        .padding(.bottom, 0)
        .background(backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(borderColor, lineWidth: borderWidth)
        )
        .opacity(isCurrentMonth ? 1.0 : 0.4)
        .scaleEffect(isSelected ? 1.02 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
    
    // 日期数字文本颜色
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
    
    // 日期数字背景颜色
    private var dateBackgroundColor: Color {
        if isSelected {
            return .blue
        } else if isToday {
            return .blue.opacity(0.1)
        } else {
            return .clear
        }
    }
    
    // 日期数字边框颜色
    private var dateBorderColor: Color {
        if isSelected {
            return .blue
        } else if isToday {
            return .blue
        } else {
            return .clear
        }
    }
    
    // 日期数字边框宽度
    private var dateBorderWidth: CGFloat {
        if isSelected || isToday {
            return 1
        } else {
            return 0
        }
    }
    
    private var textColor: Color {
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
    
    private var backgroundColor: Color {
        if isSelected {
            return .blue
        } else if isToday {
            return .blue.opacity(0.1)
        } else {
            return Color(.systemGray6).opacity(0.8)
        }
    }
    
    private var borderColor: Color {
        if isSelected {
            return .blue
        } else if isToday {
            return .blue.opacity(0.3)
        } else {
            return .clear
        }
    }
    
    private var borderWidth: CGFloat {
        if isSelected || isToday {
            return 1
        } else {
            return 0
        }
    }
}

// 迷你任务行
struct TaskMiniRow: View {
    let task: Task
    @ObservedObject var viewModel: CalendarViewModel
    
    var body: some View {
        HStack(spacing: 4) {
            // 完成状态按钮
            Button(action: {
                withAnimation(.easeInOut(duration: 0.2)) {
                    viewModel.toggleTaskCompletion(task)
                }
                
                // 触觉反馈
                let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                impactFeedback.impactOccurred()
            }) {
                Image(systemName: task.status == .completed ? "checkmark.circle.fill" : "circle")
                    .font(.caption2)
                    .foregroundColor(task.status == .completed ? .green : .gray)
            }
            
            // 任务标题
            Text(task.title)
                .font(.caption2)
                .fontWeight(.medium)
                .foregroundColor(textColor)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .strikethrough(task.status == .completed)
        }
        .padding(.horizontal, 2)
        .padding(.vertical, 1)
        .background(taskBackgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: 3))
    }
    
    private var textColor: Color {
        if task.status == .completed {
            return .secondary
        }
        
        switch task.priority {
        case .high: return .white
        case .medium: return .white
        case .low: return .black
        }
    }
    
    private var taskBackgroundColor: Color {
        if task.status == .completed {
            return .green.opacity(0.7)
        }
        
        switch task.priority {
        case .high: return .red.opacity(0.8)
        case .medium: return .orange.opacity(0.8)
        case .low: return .gray.opacity(0.3)
        }
    }
}

// 预览
struct MonthWithTasksView_Previews: PreviewProvider {
    @Namespace static var previewNamespace
    
    static var previews: some View {
        MonthWithTasksView(viewModel: CalendarViewModel(), namespace: previewNamespace) { _ in }
            .previewLayout(.sizeThatFits)
    }
}