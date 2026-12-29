//
//  UpdateTimeTests.swift
//  BingWallpaperTests
//
//  Created by Laurenz Lazarus on 31.10.22.
//

import XCTest
@testable import BingWallpaper

final class UpdateTimeTests: XCTestCase {
    
    override func setUpWithError() throws { }
    
    override func tearDownWithError() throws { }
    
    func testUpdateAfter3h() {
        let before3h = Date(timeIntervalSinceNow: -3 * 3600)
        let settings = Settings()
        settings.lastUpdate = before3h
        
        XCTAssertTrue(UpdateScheduleManager.isUpdateNecessary())
    }
    
    func testUpdateAfer2h() {
        let before2h = Date(timeIntervalSinceNow: -2 * 3600)
        let settings = Settings()
        settings.lastUpdate = before2h
        
        XCTAssertFalse(UpdateScheduleManager.isUpdateNecessary())
    }

    func testCleanupOnlyDeletesOwnExpiredImages() {
        let expired = { FileHandler.isExpiredWallpaper(fileName: $0, oldestDateStringToKeep: "20260101") }
        XCTAssertTrue(expired("20251231.jpg"))
        XCTAssertTrue(expired("20260101.jpg"))
        XCTAssertFalse(expired("20260102.jpg"))
        for foreign in ["100_0001.jpg", "2019 trip", "1.pdf", "20250101.png", "20250101-edited.jpg", "120250101.jpg"] {
            XCTAssertFalse(expired(foreign), foreign)
        }
    }

    func testBingDateStringUsesCalendarYear() {
        // 2024-12-30 is already in week-year 2025.
        let date = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2024, month: 12, day: 30, hour: 12))!
        XCTAssertEqual(Settings.bingDateString(from: date), "20241230")
    }

    func testReleaseVersionParsing() {
        let version = { AppUpdateManager.version(fromReleaseUrl: URL(string: "https://github.com/a/b/releases" + $0)) }
        XCTAssertEqual(version("/tag/v1"), "1")
        XCTAssertEqual(version("/tag/v1.2.3"), "1.2.3")
        XCTAssertNil(version(""))
        XCTAssertEqual("1".versionCompare("1.0.0"), .orderedSame)
        XCTAssertEqual("1".versionCompare("1.0.1"), .orderedAscending)
    }

    func testOddCopyrightLinksDoNotCrash() {
        let fallback = "https://www.bing.com"
        XCTAssertEqual(ImageDescriptor.copyrightUrl(from: "").absoluteString, fallback)
        XCTAssertEqual(ImageDescriptor.copyrightUrl(from: "javascript:void(0)").absoluteString, fallback)
        XCTAssertEqual(ImageDescriptor.copyrightUrl(from: "https://www.bing.com/x").absoluteString, "https://www.bing.com/x")
    }
}
