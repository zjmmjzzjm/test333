import SwiftUI

struct WeekView: View {
    @ObservedObject var viewModel: CalendarViewModel
    let onDateTapped: (Date) -> Void
    
    private let weekdays = ["一", "二", "三", "四", "五", "六", "日"]
    
    var body: some View {
        VStack(spacing: 16) {
            // 周导航头部
            weekHeader
            
            // 星期标头
            weekdayLabels
            
            // 周日期行
            weekDatesRow
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color(.systemBackground))
    }
    
    // 周导航头部
    private var weekHeader: some View {
        HStack {
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    viewModel.previousWeek()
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
            
            VStack(spacing: 4) {
                Text(viewModel.weekRangeString(for: viewModel.currentWeek))
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text("第 \(weekOfYear) 周")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    viewModel.nextWeek()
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
        HStack(spacing: 0) {
            ForEach(weekdays, id: \.self) { weekday in
                Text(weekday)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }
    
    // 周日期行
    private var weekDatesRow: some View {
        HStack(spacing: 0) {
            ForEach(viewModel.daysInCurrentWeek(), id: \.self) { date in
                WeekDayCell(
                    date: date,
                    isSelected: Calendar.current.isDate(date, inSameDayAs: viewModel.selectedDate),
                    isToday: Calendar.current.isDate(date, inSameDayAs: Date()),
                    hasTask: viewModel.hasTasksForDate(date)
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
    
    // 计算周数
    private var weekOfYear: Int {
        let calendar = Calendar.current
        return calendar.component(.weekOfYear, from: viewModel.currentWeek)
    }
}

// 周视图日期单元格
struct WeekDayCell: View {
    let date: Date
    let isSelected: Bool
    let isToday: Bool
    let hasTask: Bool
    
    private let calendar = Calendar.current
    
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
    static var previews: some View {
        WeekView(viewModel: CalendarViewModel()) { _ in }
            .previewLayout(.sizeThatFits)
    }
}