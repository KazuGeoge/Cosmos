import CoreGraphics
import Foundation
import ImageIO
import SwiftUI

enum ImageColorExtractor {
    static func dominantColor(from url: URL?) async -> Color? {
        guard let url else {
            return nil
        }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            return dominantColor(from: data)
        } catch {
            return nil
        }
    }

    private static func dominantColor(from data: Data) -> Color? {
        guard
            let imageSource = CGImageSourceCreateWithData(data as CFData, nil),
            let cgImage = CGImageSourceCreateImageAtIndex(imageSource, ImageColorLayout.sourceIndex, nil)
        else {
            return nil
        }

        var pixels = [UInt8](
            repeating: ImageColorLayout.emptyChannel,
            count: ImageColorLayout.channelCount
        )

        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue

        guard
            let context = CGContext(
                data: &pixels,
                width: ImageColorLayout.sampleSize,
                height: ImageColorLayout.sampleSize,
                bitsPerComponent: ImageColorLayout.bitsPerComponent,
                bytesPerRow: ImageColorLayout.bytesPerRow,
                space: colorSpace,
                bitmapInfo: bitmapInfo
            )
        else {
            return nil
        }

        context.interpolationQuality = .medium
        context.draw(cgImage, in: ImageColorLayout.sampleRect)

        return Color(
            red: Double(pixels[ImageColorLayout.redIndex]) / ImageColorLayout.maxChannelValue,
            green: Double(pixels[ImageColorLayout.greenIndex]) / ImageColorLayout.maxChannelValue,
            blue: Double(pixels[ImageColorLayout.blueIndex]) / ImageColorLayout.maxChannelValue
        )
    }
}

private enum ImageColorLayout {
    private static let origin = 0
    static let sourceIndex = 0
    static let sampleSize = 1
    static let channelCount = 4
    static let emptyChannel: UInt8 = 0
    static let bitsPerComponent = 8
    static let bytesPerRow = 4
    static let redIndex = 0
    static let greenIndex = 1
    static let blueIndex = 2
    static let maxChannelValue = 255.0
    static let sampleRect = CGRect(
        x: CGFloat(origin),
        y: CGFloat(origin),
        width: CGFloat(sampleSize),
        height: CGFloat(sampleSize)
    )
}
