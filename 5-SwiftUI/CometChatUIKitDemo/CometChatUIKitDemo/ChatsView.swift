//
//  ChatsView.swift
//  CometChatUIKitDemo
//

import SwiftUI
import CometChatSwiftUI
import CometChatSDK

struct ChatsView: View {
    @State private var openChat: ChatTarget?

    var body: some View {
        CometChatConversations(
            embedsNavigationStack: false,
            onItemClick: { conversation in
                openChat = ChatTarget(conversation)
            }
        )
        .navigationDestination(item: $openChat) { chat in
            MessageView(user: chat.user, group: chat.group)
        }
    }
}

/// Who a chat is with. A conversation is with a `User` or a `Group`.
struct ChatTarget: Hashable, Identifiable {
    let id: String
    let user: CometChatSDK.User?
    let group: CometChatSDK.Group?

    init?(_ conversation: CometChatSDK.Conversation) {
        user = conversation.conversationWith as? CometChatSDK.User
        group = conversation.conversationWith as? CometChatSDK.Group

        if let uid = user?.uid, !uid.isEmpty {
            id = "user-\(uid)"
        } else if let guid = group?.guid, !guid.isEmpty {
            id = "group-\(guid)"
        } else {
            return nil
        }
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: ChatTarget, rhs: ChatTarget) -> Bool {
        lhs.id == rhs.id
    }
}
