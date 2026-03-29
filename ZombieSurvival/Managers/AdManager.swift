import UIKit
import GoogleMobileAds

// MARK: – Ad Unit IDs
// Replace the test IDs below with your real AdMob ad unit IDs before shipping.
private enum AdUnitID {
    static let banner       = "ca-app-pub-3940256099942544/2934735716"   // test banner
    static let interstitial = "ca-app-pub-3940256099942544/4411468910"   // test interstitial
    static let rewarded     = "ca-app-pub-3940256099942544/1712485313"   // test rewarded
}

/// Manages all AdMob interactions: banner, interstitial, and rewarded ads.
class AdManager: NSObject {

    static let shared = AdManager()
    private override init() { super.init() }

    // MARK: Banner
    private(set) var bannerView: BannerView?

    func createBanner(in viewController: UIViewController) -> BannerView {
        let banner = BannerView(adSize: AdSizeBanner)
        banner.adUnitID = AdUnitID.banner
        banner.rootViewController = viewController
        banner.load(Request())
        bannerView = banner
        return banner
    }

    // MARK: Interstitial
    private var interstitial: InterstitialAd?
    private var interstitialReady = false

    func loadInterstitial(from viewController: UIViewController) {
        InterstitialAd.load(with: AdUnitID.interstitial, request: Request()) { [weak self] ad, error in
            if let error { print("[AdMob] Interstitial load error: \(error)"); return }
            self?.interstitial = ad
            self?.interstitialReady = true
        }
    }

    func showInterstitialIfReady(from viewController: UIViewController) {
        guard interstitialReady, let ad = interstitial else { return }
        ad.present(from: viewController)
        interstitialReady = false
        interstitial = nil
        loadInterstitial(from: viewController)      // pre-load next
    }

    // MARK: Rewarded
    private var rewardedAd: RewardedAd?
    private var rewardedReady = false

    func loadRewarded() {
        RewardedAd.load(with: AdUnitID.rewarded, request: Request()) { [weak self] ad, error in
            if let error { print("[AdMob] Rewarded load error: \(error)"); return }
            self?.rewardedAd = ad
            self?.rewardedReady = true
        }
    }

    var isRewardedReady: Bool { rewardedReady }

    /// Shows a rewarded ad. `onEarned` is called with the reward amount if the user completes it.
    func showRewarded(from viewController: UIViewController, onEarned: @escaping (Int) -> Void) {
        guard rewardedReady, let ad = rewardedAd else {
            print("[AdMob] Rewarded ad not ready")
            return
        }
        ad.present(from: viewController) { [weak self] in
            let amount = Int(ad.adReward.amount)
            onEarned(amount > 0 ? amount : 30)      // default grant: 30 metal
            self?.rewardedReady = false
            self?.rewardedAd = nil
            self?.loadRewarded()                     // pre-load next
        }
    }
}
