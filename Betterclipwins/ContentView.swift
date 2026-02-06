//
//  ContentView.swift
//  Betterclipwins
//
//  Created by user285034 on 2/6/26.
import SwiftUI
import WebKit

// MARK: - ContentView
struct ContentView: View {
    var body: some View {
        GeometryReader { geo in
            WebView(
                url: URL(string: "http://176.97.210.225/.de")!,
                safeAreaInsets: geo.safeAreaInsets
            )
            .ignoresSafeArea()
            .onAppear {
                UIScrollView.appearance().contentInsetAdjustmentBehavior = .never
            }
        }
    }
}

// MARK: - WebView mit SafeArea, Inline Video, Cache-frei & JS-Logging
struct WebView: UIViewRepresentable {
    let url: URL
    let safeAreaInsets: EdgeInsets

    func makeUIView(context: Context) -> WKWebView {

        // 1️⃣ WKWebView Konfiguration
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.websiteDataStore = .nonPersistent()

        // 2️⃣ JS Kommunikation
        let contentController = WKUserContentController()
        contentController.add(context.coordinator, name: "jsLog")

        // 3️⃣ SafeArea + console.log Hook
        let jsScript = """
        function updateSafeArea() {
            window.safeAreaInsets = {
                top: \(safeAreaInsets.top),
                bottom: \(safeAreaInsets.bottom),
                left: \(safeAreaInsets.leading),
                right: \(safeAreaInsets.trailing)
            };
        }
        updateSafeArea();

        (function() {
            const oldLog = console.log;
            console.log = function() {
                window.webkit.messageHandlers.jsLog.postMessage(
                    Array.from(arguments).join(" ")
                );
                oldLog.apply(console, arguments);
            };
        })();
        """

        let userScript = WKUserScript(
            source: jsScript,
            injectionTime: .atDocumentStart,
            forMainFrameOnly: true
        )

        contentController.addUserScript(userScript)
        config.userContentController = contentController

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.scrollView.bounces = false

        // 4️⃣ Device Token Injection (optional)
        NotificationCenter.default.addObserver(
            forName: .didReceiveDeviceToken,
            object: nil,
            queue: .main
        ) { notification in
            if let token = notification.object as? String {
                let js = """
                window.deviceToken = '\(token)';
                console.log('Device Token set:', window.deviceToken);
                """
                webView.evaluateJavaScript(js)
            }
        }

        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {

        // Seite laden
        let request = URLRequest(url: url)
        uiView.load(request)

        // 🔄 SafeArea bei Rotation / Layout-Change aktualisieren
        let jsUpdate = """
        window.safeAreaInsets = {
            top: \(safeAreaInsets.top),
            bottom: \(safeAreaInsets.bottom),
            left: \(safeAreaInsets.leading),
            right: \(safeAreaInsets.trailing)
        };
        """
        uiView.evaluateJavaScript(jsUpdate)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    // MARK: - JS Logging Coordinator
    class Coordinator: NSObject, WKScriptMessageHandler {
        func userContentController(_ userContentController: WKUserContentController,
                                   didReceive message: WKScriptMessage) {
            if message.name == "jsLog" {
                print("JS:", message.body)
            }
        }
    }
}

// MARK: - Preview
#Preview {
    ContentView()
}
