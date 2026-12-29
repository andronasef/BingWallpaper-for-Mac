//
//  Image.swift
//  BingWallpaper
//
//  Created by Laurenz Lazarus on 23.03.24.
//

import AppKit
import ImageIO

class Image {
    enum Error: Swift.Error {
        case missingDescriptor
    }
    
    private let fileName: String
    var downloadPath: URL {
        return Settings().imageDownloadPath.appendingPathComponent(fileName)
    }
    private weak var descriptor: ImageDescriptor?
    
    init(descriptor: ImageDescriptor) {
        self.descriptor = descriptor
        self.fileName = descriptor.startDate + ".jpg"
    }
    
    /// A small preview. Decoding the full 4K image would take over 30 MB of memory.
    func loadThumbnail(maxPixelSize: Int) -> NSImage? {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize
        ]
        let sourceOptions = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let source = CGImageSourceCreateWithURL(downloadPath as CFURL, sourceOptions),
              let thumbnail = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
        return NSImage(cgImage: thumbnail, size: .zero)
    }
    
    func downloadAndSaveToDisk() async throws {
        guard let descriptor else {
            throw Error.missingDescriptor
        }
        let imageData = try await DownloadManager.downloadBinary(from: descriptor.imageUrl)
        guard NSImage(data: imageData) != nil else { throw ImageError.dataNotValid }
        try FileHandler.saveImageDataToDisk(imageData: imageData, toUrl: downloadPath)
    }
    
    func isOnDisk() -> Bool {
        return FileManager.default.fileExists(atPath: downloadPath.path)
    }
}
