//
//  Image.swift
//  BingWallpaper
//
//  Created by Laurenz Lazarus on 23.03.24.
//

import AppKit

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
    
    func loadFromDisk() async throws -> Data {
        return try Data(contentsOf: downloadPath)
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
