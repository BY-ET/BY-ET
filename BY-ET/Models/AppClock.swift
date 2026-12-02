import Foundation

// TestFlight 베타 테스트용 시간 가속기
// isTimeWarpEnabled = true 이면 1 실제일 = 3 앱일
// 배포 완료 후 false 로 되돌리고 재배포
enum AppClock {
    static let isTimeWarpEnabled = false
    private static let speedFactor: Double = 3.0
    private static let startKey = "appClockStartDate"

    static var now: Date {
        guard isTimeWarpEnabled else { return .now }
        let real = Date()
        if let stored = UserDefaults.standard.object(forKey: startKey) as? Date {
            let elapsed = real.timeIntervalSince(stored)
            return stored.addingTimeInterval(elapsed * speedFactor)
        } else {
            UserDefaults.standard.set(real, forKey: startKey)
            return real
        }
    }
}
