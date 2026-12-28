import AppKit
import Observation
import SwiftUI

enum PomodoroPhase: String, CaseIterable, Identifiable {
    case focus
    case shortBreak
    case longBreak

    var id: String { rawValue }

    var label: String {
        switch self {
        case .focus: "Focus"
        case .shortBreak: "Short"
        case .longBreak: "Long"
        }
    }

    var fullTitle: String {
        switch self {
        case .focus: "Focus Session"
        case .shortBreak: "Short Break"
        case .longBreak: "Long Break"
        }
    }

    var duration: TimeInterval {
        switch self {
        case .focus: 25 * 60
        case .shortBreak: 5 * 60
        case .longBreak: 15 * 60
        }
    }

    var accentColor: Color {
        switch self {
        case .focus: Color(red: 1.0, green: 0.36, blue: 0.28)      // Warm tomato red
        case .shortBreak: Color(red: 0.24, green: 0.80, blue: 0.56) // Calm mint green
        case .longBreak: Color(red: 0.35, green: 0.65, blue: 1.0)   // Clear sky blue
        }
    }
}

@MainActor
@Observable
final class PomodoroTimer {
    private(set) var phase: PomodoroPhase = .focus
    private(set) var isRunning: Bool = false
    private(set) var remainingSeconds: TimeInterval = PomodoroPhase.focus.duration
    private(set) var completedFocusSessions: Int = 0
    private(set) var justCompleted: Bool = false

    private var endDate: Date?
    private var tickTimer: Timer?
    private var completionFlashTask: Task<Void, Never>?

    var totalSeconds: TimeInterval {
        phase.duration
    }

    var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        let clamped = max(0, min(totalSeconds, remainingSeconds))
        return 1.0 - (clamped / totalSeconds)
    }

    var formattedTime: String {
        let total = max(0, Int(ceil(remainingSeconds)))
        let minutes = total / 60
        let seconds = total % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var compactTime: String {
        let total = max(0, Int(ceil(remainingSeconds)))
        let minutes = total / 60
        let seconds = total % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var sessionsUntilLongBreak: Int {
        4 - (completedFocusSessions % 4)
    }

    func toggle() {
        if isRunning {
            pause()
        } else {
            start()
        }
    }

    func start() {
        guard !isRunning else { return }
        if remainingSeconds <= 0 {
            remainingSeconds = phase.duration
        }
        isRunning = true
        justCompleted = false
        endDate = Date().addingTimeInterval(remainingSeconds)
        startTicking()
    }

    func pause() {
        guard isRunning else { return }
        syncRemainingTime()
        isRunning = false
        endDate = nil
        stopTicking()
    }

    func reset() {
        stopTicking()
        isRunning = false
        endDate = nil
        justCompleted = false
        remainingSeconds = phase.duration
    }

    func selectPhase(_ newPhase: PomodoroPhase) {
        stopTicking()
        isRunning = false
        endDate = nil
        justCompleted = false
        phase = newPhase
        remainingSeconds = newPhase.duration
    }

    func skip() {
        let next = nextPhase(after: phase, incrementFocusCount: false)
        selectPhase(next)
    }

    func shutdown() {
        stopTicking()
        completionFlashTask?.cancel()
        completionFlashTask = nil
    }

    private func startTicking() {
        stopTicking()
        let timer = Timer(timeInterval: 0.2, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.handleTick()
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        tickTimer = timer
    }

    private func stopTicking() {
        tickTimer?.invalidate()
        tickTimer = nil
    }

    private func handleTick() {
        guard isRunning else { return }
        syncRemainingTime()
        if remainingSeconds <= 0 {
            handleCompletion()
        }
    }

    private func syncRemainingTime() {
        guard let endDate else { return }
        remainingSeconds = max(0, endDate.timeIntervalSinceNow)
    }

    private func handleCompletion() {
        stopTicking()
        isRunning = false
        endDate = nil
        remainingSeconds = 0

        playCompletionSound()
        triggerCompletionFlash()

        let next = nextPhase(after: phase, incrementFocusCount: true)
        phase = next
        remainingSeconds = next.duration
    }

    private func nextPhase(after current: PomodoroPhase, incrementFocusCount: Bool) -> PomodoroPhase {
        switch current {
        case .focus:
            if incrementFocusCount {
                completedFocusSessions += 1
                if completedFocusSessions % 4 == 0 {
                    return .longBreak
                }
            }
            return .shortBreak
        case .shortBreak, .longBreak:
            return .focus
        }
    }

    private func playCompletionSound() {
        if let sound = NSSound(named: NSSound.Name("Glass")) {
            sound.play()
        } else {
            NSSound.beep()
        }
    }

    private func triggerCompletionFlash() {
        completionFlashTask?.cancel()
        justCompleted = true
        completionFlashTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(2.2))
            if !Task.isCancelled {
                justCompleted = false
            }
        }
    }
}
