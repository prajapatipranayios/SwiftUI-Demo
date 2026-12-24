//
//  ContentView.swift
//  CometChatUIKitDemo
//
//  Created by Auxano on 24/12/26.
//

import SwiftUI
import CometChatSwiftUI
import CometChatSDK

struct ContentView: View {
    @State private var uid = AppConstants.uid
    @State private var isConnecting = false
    @State private var errorText: String?
    @State private var showChats = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                Image(systemName: "bubble.left.and.bubble.right.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(.tint)

                Text("CometChat")
                    .font(.largeTitle.bold())

                Text("Enter your Tussly user ID, then open chat to see conversations.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                TextField("User ID", text: $uid)
                    .keyboardType(.numberPad)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding(12)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal, 32)

                if let errorText {
                    Text(errorText)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                Button {
                    Task { await openChat() }
                } label: {
                    HStack {
                        if isConnecting {
                            ProgressView()
                                .tint(.white)
                        }
                        Text(isConnecting ? "Connecting..." : "Open Chat")
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .disabled(isConnecting || uid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .padding(.horizontal, 32)

                Spacer()
            }
            .navigationDestination(isPresented: $showChats) {
                ChatsView()
            }
        }
    }

    private func openChat() async {
        errorText = nil
        isConnecting = true
        defer { isConnecting = false }

        do {
            try await CometChatSession.initialize(
                appID: AppConstants.appID,
                region: AppConstants.region.lowercased()
            )
            let loginUID = uid.trimmingCharacters(in: .whitespacesAndNewlines)
            if CometChatSession.loggedInUser?.uid != loginUID {
                if CometChatSession.loggedInUser != nil {
                    try await CometChatSession.logout()
                }
                _ = try await CometChatSession.login(uid: loginUID, authKey: AppConstants.authKey)
            }
            showChats = true
        } catch {
            errorText = error.localizedDescription
        }
    }
}

#Preview {
    ContentView()
}
