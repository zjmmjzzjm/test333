import SwiftUI

struct MonthWithTasksView: View {
    @ObservedObject var viewModel: CalendarViewModel
    let onDateTapped: (Date) -> Void
    
    private let weekdays = ["一", "二", "三", "四", "五", "六", "日"]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
    
    var body: some View {
        VStack(spacing: 16) {
            // 月份导航头部
            monthHeader
            
            // 星期标头
            weekdayLabels
            
            // 日历网格（带任务）
            monthWithTasksGrid
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color(.systemBackground))
    }
    
    // 月份导航头部
    private var monthHeader: some View {
        HStack {
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    viewModel.previousMonth()
                }
            }) {
                Image(systemName: "chevron.left")
                    .font(.title2)
                    .foregroundColor(.blue)
                    .frame(width: 44, height: 44)
                    .background(Color.blue.opacity(0.1))
                    .clipShape(Circle())
            }
            
            Spacer()
            
            Text(viewModel.monthTitle(for: viewModel.currentMonth))
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Spacer()
            
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    viewModel.nextMonth()
                }
            }) {
                Image(systemName: "chevron.right")
                    .font(.title2)
                    .foregroundColor(.blue)
                    .frame(width: 44, height: 44)
                    .background(Color.blue.opacity(0.1))
                    .clipShape(Circle())
            }
        }
    }
    
    // 星期标头
    private var weekdayLabels: some View {
        HStack(spacing: 4) {
            ForEach(weekdays, id: \.self) { weekday in
                Text(weekday)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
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
                    viewModel: viewModel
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
    
    private let calendar = Calendar.current
    
    var body: some View {
        VStack(spacing: 4) {
            // 日期数字
            HStack {
                Text("\(calendar.component(.day, from: date))")
                    .font(.system(size: 14, weight: isSelected || isToday ? .bold : .semibold))
                    .foregroundColor(textColor)
                
                Spacer()
                
                // 今天标记
                if isToday && !isSelected {
                    Circle()
                        .fill(Color.blue)
                        .frame(width: 4, height: 4)
                }
            }
            
            // 任务列表（最多3个）
            VStack(spacing: 2) {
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
        .frame(height: 80)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 4)
        .padding(.vertical, 4)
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
    static var previews: some View {
        MonthWithTasksView(viewModel: CalendarViewModel()) { _ in }
            .previewLayout(.sizeThatFits)
    }
}