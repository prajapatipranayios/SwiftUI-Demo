//
//  MessageView.swift
//  CometChatUIKitDemo
//

import SwiftUI
import CometChatSwiftUI
import CometChatSDK

struct MessageView: View {
    let user: CometChatSDK.User?
    let group: CometChatSDK.Group?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        CometChatMessageList(user: user, group: group)
            .modifier(ChatBars(
                header: CometChatMessageHeader(user: user, group: group, onBack: { dismiss() }),
                composer: CometChatMessageComposer(user: user, group: group)))
            .modifier(ClearNavigationBar())
            .toolbar(.hidden, for: .tabBar)
    }
}

/// The navigation bar kept, empty and clear, over the header.
struct ClearNavigationBar: ViewModifier {
    func body(content: Content) -> some View {
        content
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar(.visible, for: .navigationBar)
            .toolbarBackground(.hidden, for: .navigationBar)
            .background(NavigationBarInset().accessibilityHidden(true))
    }
}

/// Takes the bar's height back off the screen's safe area: the header keeps its place under the
/// status bar and the bar lies over it. The bar has no items, so every touch reaches the header.
struct NavigationBarInset: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> NavigationBarInsetController { NavigationBarInsetController() }
    func updateUIViewController(_ controller: NavigationBarInsetController, context: Context) {}
}

final class NavigationBarInsetController: UIViewController {
    override func loadView() {
        let view = UIView(frame: .zero)
        view.isUserInteractionEnabled = false
        view.isHidden = true
        self.view = view
    }

    override func didMove(toParent parent: UIViewController?) {
        super.didMove(toParent: parent)
        apply()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        apply()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        apply()
    }

    private func apply() {
        guard let navigation = navigationController else { return }
        var screen: UIViewController = self
        while let parent = screen.parent, parent !== navigation { screen = parent }
        let barHeight = navigation.isNavigationBarHidden ? 0 : navigation.navigationBar.frame.height
        if screen.additionalSafeAreaInsets.top != -barHeight { screen.additionalSafeAreaInsets.top = -barHeight }
    }
}

/// The header and the composer as bars over the list: the rows scroll under them and rest clear of them.
struct ChatBars<Header: View, Composer: View>: ViewModifier {
    let header: Header
    let composer: Composer

    func body(content: Content) -> some View {
        let list = content.frame(maxWidth: .infinity, maxHeight: .infinity)
        if #available(iOS 26.0, *) {
            list
                .safeAreaBar(edge: .top, spacing: 0) { header }
                .safeAreaBar(edge: .bottom, spacing: 0) { composer }
        } else {
            list
                .safeAreaInset(edge: .top, spacing: 0) { header }
                .safeAreaInset(edge: .bottom, spacing: 0) { composer }
        }
    }
}
