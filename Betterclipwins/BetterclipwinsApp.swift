//
//  BetterclipwinsApp.swift
//  Betterclipwins
//
//  Created by user285034 on 2/6/26.
//

import SwiftUI

@main
struct BetterclipwinsApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        // Device Token als Hex-String
        let tokenParts = deviceToken.map { String(format: "%02.2hhx", $0) }
        let tokenString = tokenParts.joined()
        print("Device Token:", tokenString)

        // Hier könntest du z.B. NotificationCenter posten
        NotificationCenter.default.post(name: .didReceiveDeviceToken,
                                        object: tokenString)
    }

    func application(_ application: UIApplication,
                     didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("Failed to register:", error)
    }
}

extension Notification.Name {
    static let didReceiveDeviceToken = Notification.Name("didReceiveDeviceToken")
}
