import SwiftUI
import CoreImage.CIFilterBuiltins

struct QRGenerator {
    static let context = CIContext()
    static let filter = CIFilter.qrCodeGenerator()

    static func makeQRCode(from string: String, size: CGSize = CGSize(width: 300, height: 300)) -> UIImage {
        let data = Data(string.utf8)
        filter.setValue(data, forKey: "inputMessage")
        filter.setValue("Q", forKey: "inputCorrectionLevel") // error correction
        if let ciImage = filter.outputImage {
            let transform = CGAffineTransform(scaleX: size.width / ciImage.extent.size.width,
                                              y: size.height / ciImage.extent.size.height)
            let scaled = ciImage.transformed(by: transform)
            if let cgImage = context.createCGImage(scaled, from: scaled.extent) {
                return UIImage(cgImage: cgImage)
            }
        }
        return UIImage()
    }
}
