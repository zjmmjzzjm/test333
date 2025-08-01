import Foundation

// 任务优先级
enum TaskPriority: Int, CaseIterable {
    case low = 0
    case medium = 1
    case high = 2
    
    var title: String {
        switch self {
        case .low: return "低"
        case .medium: return "中"
        case .high: return "高"
        }
    }
    
    var color: String {
        switch self {
        case .low: return "gray"
        case .medium: return "orange"
        case .high: return "red"
        }
    }
}

// 任务状态
enum TaskStatus: Int, CaseIterable {
    case pending = 0
    case completed = 1
    
    var title: String {
        switch self {
        case .pending: return "待办"
        case .completed: return "已完成"
        }
    }
}

// 任务数据模型
struct Task: Identifiable, Hashable {
    let id = UUID()
    var title: String
    var description: String
    var date: Date
    var startTime: Date?
    var endTime: Date?
    var priority: TaskPriority
    var status: TaskStatus
    var isAllDay: Bool
    
    init(title: String, 
         description: String = "", 
         date: Date, 
         startTime: Date? = nil, 
         endTime: Date? = nil, 
         priority: TaskPriority = .medium, 
         status: TaskStatus = .pending, 
         isAllDay: Bool = false) {
        self.title = title
        self.description = description
        self.date = date
        self.startTime = startTime
        self.endTime = endTime
        self.priority = priority
        self.status = status
        self.isAllDay = isAllDay
    }
}

// 任务扩展方法
extension Task {
    // 检查任务是否在指定日期
    func isOnDate(_ checkDate: Date) -> Bool {
        Calendar.current.isDate(date, inSameDayAs: checkDate)
    }
    
    // 获取格式化的时间字符串
    var timeString: String {
        guard !isAllDay, let start = startTime else {
            return "全天"
        }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        
        if let end = endTime {
            return "\(formatter.string(from: start))-\(formatter.string(from: end))"
        } else {
            return formatter.string(from: start)
        }
    }
}