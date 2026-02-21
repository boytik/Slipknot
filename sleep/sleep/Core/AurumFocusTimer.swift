import Foundation
import UserNotifications
import Combine
// MARK: - Focus Timer State

enum FocusTimerPhase: Equatable {
    case idle
    case running(remainingSeconds: Int, totalSeconds: Int, isPaused: Bool)
    case breakTime(remainingSeconds: Int, totalSeconds: Int, isPaused: Bool)
    case completed(minutesCompleted: Int)
}

// MARK: - Focus Timer Engine

final class AurumFocusTimer: ObservableObject {
    
    static let durationOptions: [Int] = [5, 10, 15, 25, 30, 45, 60]
    static let pomodoroFocusMinutes = 25
    static let pomodoroBreakMinutes = 5
    
    @Published var phase: FocusTimerPhase = .idle
    @Published var selectedDurationMinutes: Int = 25
    @Published var isPomodoroMode: Bool = false
    
    private var timer: Timer?
    private var totalSeconds: Int = 0
    private var remainingSeconds: Int = 0
    private var isBreakPhase: Bool = false
    private var completedFocusMinutes: Int = 0
    
    private let notificationCenter = UNUserNotificationCenter.current()
    
    // MARK: - Public API
    
    func start() {
        cancelScheduledNotification()
        
        if isPomodoroMode {
            startFocusPhase()
        } else {
            startSession(durationMinutes: selectedDurationMinutes)
        }
    }
    
    func pause() {
        timer?.invalidate()
        timer = nil
        
        switch phase {
        case .running(let rem, let tot, _):
            phase = .running(remainingSeconds: rem, totalSeconds: tot, isPaused: true)
        case .breakTime(let rem, let tot, _):
            phase = .breakTime(remainingSeconds: rem, totalSeconds: tot, isPaused: true)
        default:
            break
        }
    }
    
    func resume() {
        switch phase {
        case .running(let rem, let tot, true):
            scheduleCompletionNotification(in: rem)
            startTick(remaining: rem, total: tot)
            phase = .running(remainingSeconds: rem, totalSeconds: tot, isPaused: false)
        case .breakTime(let rem, let tot, true):
            startTick(remaining: rem, total: tot)
            phase = .breakTime(remainingSeconds: rem, totalSeconds: tot, isPaused: false)
        default:
            break
        }
    }
    
    func stop() {
        timer?.invalidate()
        timer = nil
        cancelScheduledNotification()
        phase = .idle
    }
    
    func completeSession() {
        timer?.invalidate()
        timer = nil
        cancelScheduledNotification()
        phase = .completed(minutesCompleted: completedFocusMinutes)
    }
    
    // MARK: - Private
    
    private func startSession(durationMinutes: Int) {
        totalSeconds = durationMinutes * 60
        remainingSeconds = totalSeconds
        completedFocusMinutes = durationMinutes
        isBreakPhase = false
        
        scheduleCompletionNotification(in: totalSeconds)
        startTick(remaining: remainingSeconds, total: totalSeconds)
        phase = .running(remainingSeconds: remainingSeconds, totalSeconds: totalSeconds, isPaused: false)
    }
    
    private func startFocusPhase() {
        totalSeconds = Self.pomodoroFocusMinutes * 60
        remainingSeconds = totalSeconds
        completedFocusMinutes = Self.pomodoroFocusMinutes
        isBreakPhase = false
        
        scheduleCompletionNotification(in: totalSeconds)
        startTick(remaining: remainingSeconds, total: totalSeconds)
        phase = .running(remainingSeconds: remainingSeconds, totalSeconds: totalSeconds, isPaused: false)
    }
    
    private func startBreakPhase() {
        totalSeconds = Self.pomodoroBreakMinutes * 60
        remainingSeconds = totalSeconds
        isBreakPhase = true
        
        startTick(remaining: remainingSeconds, total: totalSeconds)
        phase = .breakTime(remainingSeconds: remainingSeconds, totalSeconds: totalSeconds, isPaused: false)
    }
    
    private func startTick(remaining: Int, total: Int) {
        var rem = remaining
        var tot = total
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            rem -= 1
            
            if rem <= 0 {
                self.timer?.invalidate()
                self.timer = nil
                self.cancelScheduledNotification()
                
                if self.isPomodoroMode && !self.isBreakPhase {
                    self.startBreakPhase()
                } else {
                    DispatchQueue.main.async {
                        self.phase = .completed(minutesCompleted: self.completedFocusMinutes)
                    }
                }
            } else {
                DispatchQueue.main.async {
                    if self.isBreakPhase {
                        self.phase = .breakTime(remainingSeconds: rem, totalSeconds: tot, isPaused: false)
                    } else {
                        self.phase = .running(remainingSeconds: rem, totalSeconds: tot, isPaused: false)
                    }
                }
            }
        }
        RunLoop.current.add(timer!, forMode: .common)
    }
    
    // MARK: - Notifications
    
    private func scheduleCompletionNotification(in seconds: Int) {
        let content = UNMutableNotificationContent()
        content.title = "Focus Complete! 🧘"
        content.body = "Great job! You've earned your XP."
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(seconds), repeats: false)
        let request = UNNotificationRequest(identifier: "aurum-focus-complete", content: content, trigger: trigger)
        
        notificationCenter.add(request)
    }
    
    private func cancelScheduledNotification() {
        notificationCenter.removePendingNotificationRequests(withIdentifiers: ["aurum-focus-complete"])
    }
}
