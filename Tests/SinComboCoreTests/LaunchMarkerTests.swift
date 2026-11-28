import XCTest
@testable import SinComboCore

final class LaunchMarkerTests: XCTestCase {
    private func temporaryDirectory() throws -> URL {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("sincombo-marker-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    func testWritesVersionPidAndTime() throws {
        let dir = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: dir) }
        let url = LaunchMarker.url(in: dir)
        let now = Date(timeIntervalSince1970: 1_800_000_000)

        XCTAssertTrue(LaunchMarker.write(version: "0.1.6", pid: 4242, to: url, now: now))
        XCTAssertEqual(url.lastPathComponent, "launch-ok")
        XCTAssertEqual(try String(contentsOf: url, encoding: .utf8), "0.1.6 4242 1800000000\n")
    }

    func testCreatesDirectoryAndOverwrites() throws {
        let dir = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: dir) }
        let url = LaunchMarker.url(in: dir.appendingPathComponent("SinCombo", isDirectory: true))

        XCTAssertTrue(LaunchMarker.write(version: "0.1.5", pid: 1, to: url))
        XCTAssertTrue(LaunchMarker.write(version: "0.1.6", pid: 2, to: url))
        let text = try String(contentsOf: url, encoding: .utf8)
        XCTAssertTrue(text.hasPrefix("0.1.6 2 "), "ожидалась новая метка, получили «\(text)»")
    }

    func testUnwritablePathReturnsFalse() throws {
        let dir = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: dir) }
        let blocker = dir.appendingPathComponent("blocker")
        try Data("не каталог".utf8).write(to: blocker)

        XCTAssertFalse(LaunchMarker.write(version: "1", pid: 1, to: blocker.appendingPathComponent("nested/launch-ok")))
    }
}
