import SwiftUI

struct MonthView: View {
    @ObservedObject var viewModel: CalendarViewModel
    let namespace: Namespace.ID
    let onDateTapped: (Date) -> Void
    
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
    
    var body: some View {
        VStack(spacing: 16) {
            // 月份导航头部
            monthHeader
            
            // 日历网格
            monthGrid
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
    
    // 月历网格
    private var monthGrid: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(viewModel.daysInCurrentMonth(), id: \.self) { date in
                MonthDayCell(
                    date: date,
                    isSelected: Calendar.current.isDate(date, inSameDayAs: viewModel.selectedDate),
                    isToday: Calendar.current.isDate(date, inSameDayAs: Date()),
                    isCurrentMonth: Calendar.current.isDate(date, equalTo: viewModel.currentMonth, toGranularity: .month),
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
            }
        }
    }
}

// 月视图日期单元格（纯日历，不显示任务内容）
struct MonthDayCell: View {
    let date: Date
    let isSelected: Bool
    let isToday: Bool
    let isCurrentMonth: Bool
    let hasTask: Bool
    let namespace: Namespace.ID
    
    private let calendar = Calendar.current
    
    var body: some View {
        VStack(spacing: 4) {
            // 日期数字
            Text("\(calendar.component(.day, from: date))")
                .font(.system(size: 16, weight: isSelected || isToday ? .bold : .regular))
                .foregroundColor(textColor)
                .frame(width: 36, height: 36)
                .background(backgroundColor)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(borderColor, lineWidth: borderWidth)
                )
                .matchedGeometryEffect(
                    id: isSelected ? "selectedDate" : (isToday ? "todayDate" : "date_\(calendar.component(.day, from: date))"),
                    in: namespace,
                    properties: .position,
                    isSource: isSelected || isToday
                )
            
            // 任务指示器（小圆点）
            Circle()
                .fill(hasTask ? indicatorColor : Color.clear)
                .frame(width: hasTask ? 4 : 0, height: hasTask ? 4 : 0)
        }
        .opacity(isCurrentMonth ? 1.0 : 0.3)
        .scaleEffect(isSelected ? 1.05 : 1.0)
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
            return .clear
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
    
    private var indicatorColor: Color {
        if isSelected {
            return .white
        } else {
            return .blue
        }
    }
}

// 预览
struct MonthView_Previews: PreviewProvider {
    @Namespace static var previewNamespace
    
    static var previews: some View {
        MonthView(viewModel: CalendarViewModel(), namespace: previewNamespace) { _ in }
            .previewLayout(.sizeThatFits)
    }
}