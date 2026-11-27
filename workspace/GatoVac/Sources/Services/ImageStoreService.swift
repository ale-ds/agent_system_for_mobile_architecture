import UIKit

@MainActor
public final class ImageStoreService {
    public static let shared = ImageStoreService()
    private let cache = NSCache<NSString, UIImage>()
    
    private init() {}
    
    private var imagesDirectory: URL {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        let mediaFolder = paths[0].appendingPathComponent("Media", isDirectory: true)
        if !FileManager.default.fileExists(atPath: mediaFolder.path) {
            try? FileManager.default.createDirectory(at: mediaFolder, withIntermediateDirectories: true)
        }
        return mediaFolder
    }
    
    public func saveImage(_ image: UIImage) -> String? {
        let filename = "\(UUID().uuidString).jpg"
        let fileURL = imagesDirectory.appendingPathComponent(filename)
        
        guard let data = image.jpegData(compressionQuality: 0.75) else {
            return nil
        }
        
        do {
            try data.write(to: fileURL)
            cache.setObject(image, forKey: filename as NSString)
            return filename
        } catch {
            return nil
        }
    }
    
    public func loadImage(named filename: String?) -> UIImage? {
        guard let filename = filename, !filename.isEmpty else { return nil }
        
        if let cached = cache.object(forKey: filename as NSString) {
            return cached
        }
        
        let fileURL = imagesDirectory.appendingPathComponent(filename)
        guard let image = UIImage(contentsOfFile: fileURL.path) else {
            return nil
        }
        
        cache.setObject(image, forKey: filename as NSString)
        return image
    }
    
    public func deleteImage(named filename: String?) {
        guard let filename = filename, !filename.isEmpty else { return }
        cache.removeObject(forKey: filename as NSString)
        let fileURL = imagesDirectory.appendingPathComponent(filename)
        try? FileManager.default.removeItem(at: fileURL)
    }
}
