import Foundation
import SwiftUI
import Combine

class CalendarViewModel: ObservableObject {
    @Published var tasks: [Task] = []
    @Published var selectedDate: Date = Date()
    @Published var currentWeek: Date = Date()
    @Published var currentMonth: Date = Date()
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadSampleData()
        setupDateObservers()
    }
    
    // 监听日期变化
    private func setupDateObservers() {
        $selectedDate
            .sink { [weak self] date in
                self?.updateCurrentPeriods(for: date)
            }
            .store(in: &cancellables)
    }
    
    // 更新当前周和月
    private func updateCurrentPeriods(for date: Date) {
        let calendar = Calendar.current
        
        // 更新当前周
        if let weekInterval = calendar.dateInterval(of: .weekOfYear, for: date) {
            currentWeek = weekInterval.start
        }
        
        // 更新当前月
        if !calendar.isDate(date, equalTo: currentMonth, toGranularity: .month) {
            currentMonth = calendar.startOfMonth(for: date) ?? date
        }
    }
    
    // 获取指定日期的任务
    func tasksForDate(_ date: Date) -> [Task] {
        let startOfDay = Calendar.current.startOfDay(for: date)
        return tasks.filter { Calendar.current.isDate($0.date, inSameDayAs: startOfDay) }
            .sorted { task1, task2 in
                // 按状态排序（未完成在前）
                if task1.status != task2.status {
                    return task1.status == .pending
                }
                // 按优先级排序（高优先级在前）
                if task1.priority != task2.priority {
                    return task1.priority.rawValue > task2.priority.rawValue
                }
                // 按时间排序
                if let time1 = task1.startTime, let time2 = task2.startTime {
                    return time1 < time2
                }
                return task1.title < task2.title
            }
    }
    
    // 检查指定日期是否有任务
    func hasTasksForDate(_ date: Date) -> Bool {
        !tasksForDate(date).isEmpty
    }
    
    // 获取当前周的日期数组
    func daysInCurrentWeek() -> [Date] {
        return daysInWeek(currentWeek)
    }
    
    // 获取指定周的日期数组
    func daysInWeek(_ weekStart: Date) -> [Date] {
        let calendar = Calendar.current
        var dates: [Date] = []
        
        for i in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: i, to: weekStart) {
                dates.append(date)
            }
        }
        return dates
    }
    
    // 获取当前月的日期数组
    func daysInCurrentMonth() -> [Date] {
        return daysInMonth(currentMonth)
    }
    
    // 获取指定月份的日期数组
    func daysInMonth(_ month: Date) -> [Date] {
        let calendar = Calendar.current
        
        guard let monthInterval = calendar.dateInterval(of: .month, for: month) else {
            return []
        }
        
        let startOfMonth = monthInterval.start
        let endOfMonth = monthInterval.end
        
        // 获取月份开始的星期几（0=周日，1=周一...）
        let startWeekday = calendar.component(.weekday, from: startOfMonth)
        
        // 计算需要显示的前一个月的日期数量（让第一周对齐）
        let daysFromPrevMonth = (startWeekday - 2 + 7) % 7  // 调整为周一开始
        
        var dates: [Date] = []
        
        // 添加前一个月的日期
        for i in 0..<daysFromPrevMonth {
            if let date = calendar.date(byAdding: .day, value: -(daysFromPrevMonth - i), to: startOfMonth) {
                dates.append(date)
            }
        }
        
        // 添加当前月的日期
        var currentDate = startOfMonth
        while currentDate < endOfMonth {
            dates.append(currentDate)
            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else {
                break
            }
            currentDate = nextDate
        }
        
        // 添加下一个月的日期以填满6行
        let totalCells = 42  // 6行 × 7列
        let remaining = totalCells - dates.count
        
        for i in 0..<remaining {
            if let date = calendar.date(byAdding: .day, value: i, to: endOfMonth) {
                dates.append(date)
            }
        }
        
        return dates
    }
    
    // 切换到上一周
    func previousWeek() {
        if let prevWeek = Calendar.current.date(byAdding: .weekOfYear, value: -1, to: currentWeek) {
            currentWeek = prevWeek
            syncMonthWithWeek()
        }
    }
    
    // 切换到下一周
    func nextWeek() {
        if let nextWeek = Calendar.current.date(byAdding: .weekOfYear, value: 1, to: currentWeek) {
            currentWeek = nextWeek
            syncMonthWithWeek()
        }
    }
    
    // 同步月份与当前周
    private func syncMonthWithWeek() {
        let calendar = Calendar.current
        // 将月份设置为当前周中间日期所在的月份
        if let midWeek = calendar.date(byAdding: .day, value: 3, to: currentWeek) {
            currentMonth = calendar.startOfMonth(for: midWeek) ?? midWeek
        }
    }
    
    // 公开方法：从周视图切换到月视图时同步
    func syncToMonthView() {
        syncMonthWithWeek()
    }
    
    // 公开方法：从月视图切换到周视图时同步  
    func syncToWeekView() {
        syncWeekWithMonth()
    }
    
    // 切换到上一个月
    func previousMonth() {
        if let prevMonth = Calendar.current.date(byAdding: .month, value: -1, to: currentMonth) {
            currentMonth = prevMonth
            syncWeekWithMonth()
        }
    }
    
    // 切换到下一个月
    func nextMonth() {
        if let nextMonth = Calendar.current.date(byAdding: .month, value: 1, to: currentMonth) {
            currentMonth = nextMonth
            syncWeekWithMonth()
        }
    }
    
    // 同步周与当前月份
    private func syncWeekWithMonth() {
        let calendar = Calendar.current
        // 将周设置为当前月份中包含selectedDate的周，如果selectedDate不在当前月，则使用月份的第一周
        let targetDate = calendar.isDate(selectedDate, equalTo: currentMonth, toGranularity: .month) ? selectedDate : currentMonth
        if let weekInterval = calendar.dateInterval(of: .weekOfYear, for: targetDate) {
            currentWeek = weekInterval.start
        }
    }
    
    // 获取周范围字符串
    func weekRangeString(for week: Date) -> String {
        let calendar = Calendar.current
        guard let weekInterval = calendar.dateInterval(of: .weekOfYear, for: week) else {
            return ""
        }
        
        let startOfWeek = weekInterval.start
        let endOfWeek = calendar.date(byAdding: .day, value: 6, to: startOfWeek) ?? startOfWeek
        
        let formatter = DateFormatter()
        formatter.dateFormat = "MM月dd日"
        
        let startString = formatter.string(from: startOfWeek)
        let endString = formatter.string(from: endOfWeek)
        
        return "\(startString) - \(endString)"
    }
    
    // 获取月份标题
    func monthTitle(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月"
        return formatter.string(from: date)
    }
    
    // 添加任务
    func addTask(_ task: Task) {
        tasks.append(task)
    }
    
    // 切换任务完成状态
    func toggleTaskCompletion(_ task: Task) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index].status = task.status == .completed ? .pending : .completed
        }
    }
    
    // 加载示例数据
    private func loadSampleData() {
        let calendar = Calendar.current
        let today = Date()
        
        // 创建一些示例任务
        let sampleTasks = [
            Task(title: "Drink Coffee", description: "晨间咖啡", date: today, 
                 startTime: calendar.date(bySettingHour: 9, minute: 0, second: 0, of: today), 
                 priority: .medium),
            
            Task(title: "Team Meeting", description: "项目讨论", date: today, 
                 startTime: calendar.date(bySettingHour: 10, minute: 30, second: 0, of: today), 
                 priority: .high),
            
            Task(title: "Workout", description: "健身锻炼", date: today, 
                 priority: .low, status: .completed),
            
            Task(title: "Buy Groceries", description: "购买食材", 
                 date: calendar.date(byAdding: .day, value: 1, to: today) ?? today, 
                 priority: .medium),
            
            Task(title: "Read Book", description: "阅读技术书籍", 
                 date: calendar.date(byAdding: .day, value: 1, to: today) ?? today, 
                 startTime: calendar.date(byAdding: .day, value: 1, to: calendar.date(bySettingHour: 20, minute: 0, second: 0, of: today) ?? today), 
                 priority: .low),
            
            Task(title: "Code Review", description: "代码审查", 
                 date: calendar.date(byAdding: .day, value: 2, to: today) ?? today, 
                 priority: .high),
                 
            Task(title: "Family Dinner", description: "家庭聚餐", 
                 date: calendar.date(byAdding: .day, value: 3, to: today) ?? today, 
                 priority: .medium, isAllDay: true),
        ]
        
        tasks = sampleTasks
    }
}

// Calendar扩展
extension Calendar {
    func startOfMonth(for date: Date) -> Date? {
        let components = dateComponents([.year, .month], from: date)
        return self.date(from: components)
    }
}