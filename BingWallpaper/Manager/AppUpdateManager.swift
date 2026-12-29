//
//  AppUpdateManager.swift
//  BingWallpaper
//
//  Created by Laurenz Lazarus on 11.12.22.
//

import Foundation
import AppKit
import OSLog

private let logger = Logger(
    subsystem: Logging.subsystem,
    category: Logging.Category.AppUpdate.rawValue
)

class AppUpdateManager {
    
    static let githubLatestReleaseUrl = URL(string: "https://github.com/andronasef/BingWallpaper-for-Mac/releases/latest")!
    
    static func currentAppVersion() -> String {
        return Bundle.main.infoDictionary!["CFBundleShortVersionString"] as! String
    }
    
    /// GitHub redirects /releases/latest to /releases/tag/<tag>, or to /releases if there is no release yet.
    static func version(fromReleaseUrl url: URL?) -> String? {
        guard let tag = url?.lastPathComponent,
              tag.range(of: "^v?[0-9]+(\\.[0-9]+)*$", options: .regularExpression) != nil else { return nil }
        return tag.replacingOccurrences(of: "v", with: "")
    }
    
    static func checkForUpdate(notifyUser: Bool = false) async {
        let response = await DownloadManager.downloadHtmlHeaders(from: githubLatestReleaseUrl)
        let currentAppVersion = currentAppVersion()
        
        guard let latestAppVersion = version(fromReleaseUrl: response?.url) else {
            logger.error("Failed to fetch latest app version from github")
            if notifyUser {
                await showDialog(message: "Couldn't check for updates", info: "Please check your internet connection and try again.")
            }
            return
        }
        
        guard currentAppVersion.versionCompare(latestAppVersion) == .orderedAscending else {
            logger.info("No app update required, \(currentAppVersion, privacy: .public) is already the newest version")
            if notifyUser {
                await showDialog(message: "BingWallpaper already up to date", info: "There is no new version of BingWallpaper available")
            }
            return
        }
        
        if await showShouldUpdateNowDialog(currentAppVersion: currentAppVersion, latestAppVersion: latestAppVersion) {
            NSWorkspace.shared.open(githubLatestReleaseUrl)
        }
    }
    
    @MainActor
    private static func showShouldUpdateNowDialog(currentAppVersion: String, latestAppVersion: String) -> Bool {
        let alert = NSAlert()
        alert.messageText = "New version of BingWallpaper available"
        alert.informativeText = "Do you want to open the download page?\nCurrent version: \(currentAppVersion)\nNew version: \(latestAppVersion)"
        alert.addButton(withTitle: "Update")
        alert.addButton(withTitle: "Later")
        return alert.runModal() == .alertFirstButtonReturn
    }
    
    @MainActor
    private static func showDialog(message: String, info: String) {
        let alert = NSAlert()
        alert.messageText = message
        alert.informativeText = info
        alert.runModal()
    }
}
