import Foundation

struct LaunchPolicy {
    enum Mode: String { case paused, active, allowOnce }
    enum Response { case leaveAlone, requestQuit }

    var mode: Mode
    private(set) var known = Set<Int32>()

    init(active: Bool, alreadyRunning: [Int32] = []) {
        mode = active ? .active : .paused
        known.formUnion(alreadyRunning)
    }

    mutating func launch(bundle: String?, pid: Int32) -> Response {
        guard bundle == "com.apple.Music", pid > 0, known.insert(pid).inserted else {
            return .leaveAlone
        }
        switch mode {
        case .paused: return .leaveAlone
        case .allowOnce:
            mode = .active
            return .leaveAlone
        case .active: return .requestQuit
        }
    }

    mutating func ended(_ pid: Int32) { known.remove(pid) }
}
