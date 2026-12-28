import PlatformServices
import Postbox
import TelegramCore

public extension Media {
    var canHaveCaption: Bool {
        guard !supposeToBeSticker else { return false }
        guard let file = self as? TelegramMediaFile else { return self is TelegramMediaImage }
        return !(file.isInstantVideo || file.isAnimatedSticker || file.isStaticSticker || file.isVoice)
    }

    var isGraphicFile: Bool {
        guard let file = self as? TelegramMediaFile else { return false }
        return MediaFileKinds.isShownAsPicture(mimeType: file.mimeType)
    }

    var probablySticker: Bool {
        guard let file = self as? TelegramMediaFile else { return false }
        return file.isAnimatedSticker || file.isStaticSticker || file.isVideoSticker || file.mimeType == "image/webp"
    }

    var isVideoFile: Bool {
        guard let file = self as? TelegramMediaFile else { return false }
        return MediaFileKinds.isShownAsFilm(mimeType: file.mimeType)
    }

    var hasNoSound: Bool {
        if let media = self as? TelegramMediaFile {
            for attr in media.attributes {
                if case let .Video(_, _, flags, _, _, _, _) = attr {
                    return flags.contains(.isSilent)
                }
            }
        }
        return false
    }

    var supposeToBeSticker: Bool {
        (self as? TelegramMediaFile)?.mimeType.hasPrefix("image/webp") == true
    }
}
