import SwiftUI

struct WeekView: View {
    @ObservedObject var viewModel: CalendarViewModel
    let namespace: Namespace.ID
    let onDateTapped: (Date) -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            // 周日期行
            weekDatesRow
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color(.systemBackground))
    }
    
    // 周日期行
    private var weekDatesRow: some View {
        HStack(spacing: 0) {
            ForEach(viewModel.daysInCurrentWeek(), id: \.self) { date in
                WeekDayCell(
                    date: date,
                    isSelected: Calendar.current.isDate(date, inSameDayAs: viewModel.selectedDate),
                    isToday: Calendar.current.isDate(date, inSameDayAs: Date()),
                    hasTask: viewModel.hasTasksForDate(date),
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
                .frame(maxWidth: .infinity)
            }
        }
    }
}

// 周视图日期单元格
struct WeekDayCell: View {
    let date: Date
    let isSelected: Bool
    let isToday: Bool
    let hasTask: Bool
    let namespace: Namespace.ID
    
    private let calendar = Calendar.current
    
    // 生成唯一的日期标识符
    private func dateIdentifier(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return "date_\(formatter.string(from: date))"
    }
    
    var body: some View {
        VStack(spacing: 8) {
            // 日期数字
            Text("\(calendar.component(.day, from: date))")
                .font(.title2)
                .fontWeight(isSelected || isToday ? .bold : .semibold)
                .foregroundColor(textColor)
                .frame(width: 40, height: 40)
                .background(backgroundColor)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(borderColor, lineWidth: borderWidth)
                )
                .matchedGeometryEffect(
                    id: isSelected ? "selectedDate" : (isToday ? "todayDate" : dateIdentifier(for: date)),
                    in: namespace,
                    properties: [.position, .size],
                    isSource: isSelected || isToday
                )
            
            // 任务指示器
            if hasTask {
                Circle()
                    .fill(taskIndicatorColor)
                    .frame(width: 6, height: 6)
            } else {
                Circle()
                    .fill(Color.clear)
                    .frame(width: 6, height: 6)
            }
        }
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
    
    private var textColor: Color {
        if isSelected {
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
            return .clear
        }
    }
    
    private var borderColor: Color {
        if isSelected {
            return .blue
        } else if isToday {
            return .blue
        } else {
            return .clear
        }
    }
    
    private var borderWidth: CGFloat {
        if isSelected || isToday {
            return 2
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

// 预览
struct WeekView_Previews: PreviewProvider {
    @Namespace static var previewNamespace
    
    static var previews: some View {
        WeekView(viewModel: CalendarViewModel(), namespace: previewNamespace) { _ in }
            .previewLayout(.sizeThatFits)
    }
}