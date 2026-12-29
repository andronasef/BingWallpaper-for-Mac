import AppKit
import Foundation
import OSLog

private let logger = Logger(
    subsystem: Logging.subsystem,
    category: Logging.Category.FileHandler.rawValue
)

class FileHandler {
    static func usersPictureDirectory() -> String {
        guard let picturesDirectory = NSSearchPathForDirectoriesInDomains(.picturesDirectory, .userDomainMask, true).first else {
            logger.error("Couldn't find picture directory of user")
            return FileManager.default.homeDirectoryForCurrentUser.path
        }
        
        return picturesDirectory
    }
    
    static func defaultBingWallpaperDirectory() -> String {
        return usersPictureDirectory() + "/bing-wallpapers/"
    }
    
    static func defaultBingWallpaperDirectory() -> URL {
        return URL(fileURLWithPath: defaultBingWallpaperDirectory(), isDirectory: true)
    }
    
    static func createWallpaperFolderIfNeeded() {
        let bingDir: String = Settings().imageDownloadPath.path
        
        if FileManager.default.fileExists(atPath: bingDir) { return }
        
        do {
            try FileManager.default.createDirectory(atPath: bingDir, withIntermediateDirectories: true)
        } catch {
            logger.error("Failed to create bing-wallpapers folder with error: \(error.localizedDescription, privacy: .public)")
        }
    }
    
    static func saveImageDataToDisk(imageData: Data, toUrl: URL) throws {
        createWallpaperFolderIfNeeded()
        try imageData.write(to: toUrl, options: .atomic)
    }
    
    static func getSavedImages() -> [URL] {
        do {
            return try FileManager.default.contentsOfDirectory(at: Settings().imageDownloadPath, includingPropertiesForKeys: nil, options: FileManager.DirectoryEnumerationOptions.skipsHiddenFiles)
        } catch {
            logger.error("Failed to list saved images: \(error.localizedDescription, privacy: .public)")
            return []
        }
    }
    
    static func removeImageFromDisk(imagePath: URL) {
        do {
            return try FileManager.default.removeItem(at: imagePath)
        } catch {
            logger.error("Failed to remove image at \(imagePath.path, privacy: .public): \(error.localizedDescription, privacy: .public)")
            return
        }
    }
    
    static func deleteOldImages(oldestDateStringToKeep: String) {
        getSavedImages()
            .filter { isExpiredWallpaper(fileName: $0.lastPathComponent, oldestDateStringToKeep: oldestDateStringToKeep) }
            .forEach { removeImageFromDisk(imagePath: $0) }
    }
    
    /// The download folder can be any folder the user picked, so only files named like ours (yyyyMMdd.jpg) may be deleted.
    static func isExpiredWallpaper(fileName: String, oldestDateStringToKeep: String) -> Bool {
        guard fileName.range(of: "^[0-9]{8}\\.jpg$", options: .regularExpression) != nil else { return false }
        return fileName.prefix(8) <= oldestDateStringToKeep
    }
}
