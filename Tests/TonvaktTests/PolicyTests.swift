import XCTest
@testable import Tonvakt

final class PolicyTests: XCTestCase {
    let music = "com.apple.Music"

    func testExistingSessionSurvivesActivation() {
        var policy = LaunchPolicy(active: true, alreadyRunning: [1])
        XCTAssertEqual(policy.launch(bundle: music, pid: 1), .leaveAlone)
        XCTAssertEqual(policy.launch(bundle: music, pid: 2), .requestQuit)
    }

    func testOnlyNewMusicConsumesAllowance() {
        var policy = LaunchPolicy(active: true)
        policy.mode = .allowOnce
        XCTAssertEqual(policy.launch(bundle: "com.example.app", pid: 3), .leaveAlone)
        XCTAssertEqual(policy.mode, .allowOnce)
        XCTAssertEqual(policy.launch(bundle: music, pid: 4), .leaveAlone)
        XCTAssertEqual(policy.launch(bundle: music, pid: 4), .leaveAlone)
        XCTAssertEqual(policy.launch(bundle: music, pid: 5), .requestQuit)
    }

    func testPauseAndRelaunch() {
        var policy = LaunchPolicy(active: false)
        XCTAssertEqual(policy.launch(bundle: music, pid: 6), .leaveAlone)
        policy.mode = .active
        XCTAssertEqual(policy.launch(bundle: music, pid: 6), .leaveAlone)
        policy.ended(6)
        XCTAssertEqual(policy.launch(bundle: music, pid: 6), .requestQuit)
        XCTAssertEqual(policy.launch(bundle: music, pid: 6), .leaveAlone)
    }
}
