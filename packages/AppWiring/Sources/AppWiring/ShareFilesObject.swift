import ChatModeTypes
import FeatureNavigation
import FeatureScreensUI
import Foundation
import InputDataUI
import InputView
import Localization
import LoomUI
import PlatformServices
import Postbox
import PreviewSenderUI
import SwiftSignalKit
import TelegramContext
import TelegramCore
import TelegramUtils

public final class ShareFilesObject: ShareChatPicker {
    public let urls: [URL]

    public init(_ context: any AccountContextProtocol, urls: [URL]) {
        self.urls = urls
        super.init(context, limit: 1)
    }

    public override var multipleSelection: Bool { false }
    public override var mutableSelection: Bool { false }
    public override var hasInteraction: Bool { false }
    public override var selectTopics: Bool { false }
    public override var messagesCount: Int { urls.count }

    public override func possibilityPerformTo(_ peer: Peer) -> Bool { !peerIsChannelForum(peer) && super.possibilityPerformTo(peer) }

    public override func perform(to peerIds: [PeerId], threadId: Int64?, comment: ChatTextInputState? = nil, sendPaidMessageStars: [PeerId: StarsAmount] = [:]) -> Signal<Never, String> {
        guard let peerId = peerIds.first else { return .complete() }
        return deferred { [context, urls] in
            guard let owner = AppActions.perform(.featureExternalContext, context, peerId) ?? nil, owner !== context,
                  let top = LoomModals.controllers(in: owner.window).last(where: { $0.modal?.isClosing == false }) else {
                context.openChat(.peer(peerId), action: .files(list: urls.map(\.path), behavior: .automatic))
                return .complete()
            }
            guard threadId == nil, owner.account.id == context.account.id,
                  let composer: AttachmentComposer = (top as? LoomScreenModal)?.screen.host() else { return .fail(L.alert.shareWindowBusy) }
            return composer.addSharedFiles(urls, to: peerId, in: owner) |> mapToSignalPromotingError { accepted in
                guard accepted else { return .fail(L.alert.shareWindowBusy) }
                owner.window.makeKeyAndOrderFront(nil)
                return .complete()
            }
        } |> runOn(.mainQueue())
    }

    @discardableResult
    public static func present(_ urls: [URL], in context: any AccountContextProtocol, window: PlatformWindow? = nil) -> Bool {
        guard !urls.isEmpty else { return false }
        return LoomScreens.present("share.modal", context: context, native: ["share": ShareFilesObject(context, urls: urls)], window: window ?? context.window) != nil
    }
}
