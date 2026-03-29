import UIKit
import GoogleMobileAds

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        // Initialize Google Mobile Ads SDK
        MobileAds.shared.start { initStatus in
            print("[AdMob] Init status: \(initStatus.adapterStatusesByClassName)")
        }
        return true
    }
}
