import BoltZipCore
import Combine
import XCTest
@testable import BoltZipApp

final class LegacyCompatibilityTests: XCTestCase {
    func testUpdaterOnlyAcceptsUniversalCompatibilityReleases() throws {
        let legacy = try XCTUnwrap(SemanticVersion("0.9.5"))
        XCTAssertTrue(UpdateCheckerService.isCompatibleRelease(version: legacy, assetName: "BoltZip-0.9.5-macOS-universal.dmg"))
        XCTAssertFalse(UpdateCheckerService.isCompatibleRelease(version: legacy, assetName: "BoltZip-0.9.5-macOS-arm64.dmg"))
        for version in ["1.0.7", "0.10.0", "2.0.0"] {
            XCTAssertFalse(UpdateCheckerService.isCompatibleRelease(
                version: try XCTUnwrap(SemanticVersion(version)), assetName: "BoltZip-\(version)-macOS-universal.dmg"
            ))
        }
    }

    func testNestedHUDChangesRefreshTheWorkspace() async {
        await MainActor.run {
            let model = WorkspaceViewModel()
            var updates = 0
            let subscription = model.objectWillChange.sink { updates += 1 }
            model.inAppTaskHUD.passwordInput = "test-input"
            model.hudModel.passwordInput = "test-input"
            XCTAssertEqual(updates, 2)
            withExtendedLifetime(subscription) {}
        }
    }
}
