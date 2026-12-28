import Postbox
import TelegramCore
import XCTest
@testable import TelegramMediaImages

final class MediaPredicatesTests: XCTestCase {
    private func file(_ attributes: [TelegramMediaFileAttribute], mimeType: String = "application/octet-stream") -> TelegramMediaFile {
        return TelegramMediaFile(fileId: MediaId(namespace: 0, id: 1), partialReference: nil, resource: LocalFileMediaResource(fileId: 1), previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: mimeType, size: 10, attributes: attributes, alternativeRepresentations: [])
    }

    func testPicturesSentAsFilesOpenInTheGallery() {
        for type in ["image/bmp", "image/x-bmp", "image/x-ms-bmp", "image/x-windows-bmp", "image/heif", "image/avif", " Image/AVIF ; quality=80",
                     "image/jpeg", "image/jpg", "image/pjpeg", "image/x-jpeg", "image/png", "image/x-png", "image/apng", "image/tiff", "image/x-tiff", "image/heic"] {
            XCTAssertTrue(file([], mimeType: type).isGraphicFile, type)
        }
        for type in ["image/vnd.wap.wbmp", "image/gif", "image/webp", "image/svg+xml", "image/webp; name=photo.png", "video/mp4", "application/pdf"] {
            XCTAssertFalse(file([], mimeType: type).isGraphicFile, type)
        }
        XCTAssertTrue(file([], mimeType: "image/webp").probablySticker)
        XCTAssertTrue(file([], mimeType: "video/mp4").isVideoFile)
    }

    func testMusicFileIsFoundAfterOtherAttributes() {
        XCTAssertTrue(file([.FileName(fileName: "a.mp3"), .Audio(isVoice: false, duration: 5, title: nil, performer: nil, waveform: nil)]).isMusicFile)
        XCTAssertFalse(file([.FileName(fileName: "a.ogg"), .Audio(isVoice: true, duration: 5, title: nil, performer: nil, waveform: nil)]).isMusicFile)
        XCTAssertFalse(file([.FileName(fileName: "a.bin")]).isMusicFile)
    }

    func testSilentVideoIsFoundAfterOtherAttributes() {
        XCTAssertTrue(file([.FileName(fileName: "a.mp4"), .Video(duration: 5, size: PixelDimensions(width: 100, height: 100), flags: [.isSilent], preloadSize: nil, coverTime: nil, videoCodec: nil)]).hasNoSound)
        XCTAssertFalse(file([.FileName(fileName: "a.mp4"), .Video(duration: 5, size: PixelDimensions(width: 100, height: 100), flags: [], preloadSize: nil, coverTime: nil, videoCodec: nil)]).hasNoSound)
    }
}
