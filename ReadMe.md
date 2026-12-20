# InsertAffiliateSwift SDK for iOS

![Version](https://img.shields.io/badge/version-1.0.0-brightgreen) ![Swift](https://img.shields.io/badge/Swift-5.0%2B-orange) ![iOS](https://img.shields.io/badge/iOS-13.0%2B-blue)

The official iOS SDK for [Insert Affiliate](https://insertaffiliate.com) - track affiliate-driven in-app purchases and reward your partners automatically.

**What does this SDK do?** It connects your iOS app to Insert Affiliate's platform, enabling you to track which affiliates drive subscriptions and automatically pay them commissions when users make in-app purchases.

## 📋 Table of Contents

- [Quick Start (5 Minutes)](#-quick-start-5-minutes)
- [Essential Setup](#%EF%B8%8F-essential-setup)
  - [1. Initialize the SDK](#1-initialize-the-sdk)
  - [2. Configure In-App Purchase Verification](#2-configure-in-app-purchase-verification)
  - [3. Set Up Deep Linking](#3-set-up-deep-linking)
- [Verify Your Integration](#-verify-your-integration)
- [Advanced Features](#-advanced-features)
- [Troubleshooting](#-troubleshooting)
- [Support](#-support)

---

## 🚀 Quick Start (5 Minutes)

Get up and running with minimal code to validate the SDK works before tackling IAP and deep linking setup.

### Prerequisites

- **iOS 13.0+** and **Swift 5.0+**
- **Xcode 12.0+**
- **Company Code** from your [Insert Affiliate dashboard](https://app.insertaffiliate.com/settings)

### Installation

**Step 1:** Open your Xcode project

**Step 2:** Go to `File > Add Packages`

**Step 3:** Enter the repository URL:
```
https://github.com/Insert-Affiliate/InsertAffiliateSwiftSDK.git
```

**Step 4:** Select the branch `main` and confirm

**Alternative: Swift Package Manager**

Add to your `Package.swift`:
```swift
.package(url: "https://github.com/Insert-Affiliate/InsertAffiliateSwiftSDK.git", branch: "main")
```

### Your First Integration

Add this minimal code to your `AppDelegate.swift` to test the SDK:

```swift
import InsertAffiliateSwift

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        // Initialize SDK with verbose logging (recommended during setup)
        InsertAffiliateSwift.initialize(
            companyCode: "YOUR_COMPANY_CODE",  // Get from https://app.insertaffiliate.com/settings
            verboseLogging: true                // Enable verbose logging for setup
        )
        return true
    }
}
```

**For SwiftUI apps:**

```swift
import SwiftUI
import InsertAffiliateSwift

@main
struct MyApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        InsertAffiliateSwift.initialize(companyCode: "YOUR_COMPANY_CODE", verboseLogging: true)
        return true
    }
}
```

**Expected Console Output:**

When the SDK initializes successfully, you'll see logs confirming initialization:

```
[InsertAffiliateSwift] SDK initialized with company code: YOUR_COMPANY_CODE
[InsertAffiliateSwift] Verbose logging enabled
```

✅ **If you see these logs, the SDK is working!** Now proceed to Essential Setup below.

⚠️ **Disable verbose logging in production** by setting `verboseLogging: false` or omitting it.

---

## ⚙️ Essential Setup

Complete these three required steps to start tracking affiliate-driven purchases.

### 1. Initialize the SDK

The SDK must be initialized in your `AppDelegate` before using any features. You've already done the basic initialization above, but here are additional options:

#### Basic Initialization (Recommended for Getting Started)

```swift
// Minimal setup with verbose logging enabled (recommended during development)
InsertAffiliateSwift.initialize(companyCode: "YOUR_COMPANY_CODE", verboseLogging: true)
```

<details>
<summary><strong>Advanced Initialization Options</strong> (click to expand)</summary>

```swift
// With Insert Links enabled (for Insert Affiliate's built-in deep linking)
InsertAffiliateSwift.initialize(
    companyCode: "YOUR_COMPANY_CODE",
    verboseLogging: true,                      // Enable verbose logging
    insertLinksEnabled: true,                  // Enable Insert Links
    insertLinksClipboardEnabled: true,         // Enable clipboard access (triggers permission prompt)
    affiliateAttributionActiveTime: 604800,    // Optional: 7 days attribution timeout (default: no timeout)
    preventAffiliateTransfer: true,            // Optional: Protect original affiliate from being overwritten
    insertLinksClipboardOnly: false            // Optional: Match by clipboard only, with no device details sent
)
```

**Parameters:**
- `verboseLogging`: Shows detailed logs for debugging (disable in production)
- `insertLinksEnabled`: Set to `true` if using Insert Links, `false` if using Branch/AppsFlyer
- `insertLinksClipboardEnabled`: Enables clipboard-based attribution for Insert Links. When enabled:
  - **How it works**: When a user clicks an Insert Link, the affiliate identifier is automatically copied to their clipboard
  - **What the SDK does**: On app launch, the SDK checks the clipboard for Insert Affiliate identifiers and applies them
  - **Why it's useful**: This massively increases attribution success rate and accuracy by providing a reliable fallback when direct deep linking fails (e.g., user manually opens app later, deep link doesn't work, app wasn't installed yet, etc.)
  - **User experience**: iOS will show a one-time permission prompt: "[Your App] would like to paste from [App Name]"
  - **Recommendation**: Strongly recommended for maximum attribution accuracy, though users will see the clipboard permission prompt
- `affiliateAttributionActiveTime`: How long affiliate attribution lasts in seconds (0 = never expires)
- `preventAffiliateTransfer`: When `true`, protects the original affiliate from being overwritten by subsequent affiliate links. [Learn more](https://docs.insertaffiliate.com/prevent-affiliate-transfer)
- `insertLinksClipboardOnly`: When `true`, installs from Insert Links on iOS are matched only by the ID copied to the clipboard (default: `false`)
  - The SDK doesn't collect or send device details. It sends the clipboard ID, or nothing if there isn't one
  - It turns on clipboard access by itself, so iOS shows the same paste prompt
  - If the ID isn't on the clipboard, for example because the user declines the paste, the install can't be matched from the link
  - To stop your links collecting visitor details too, turn on **Match installs by the clipboard ID only** in your [dashboard settings](https://app.insertaffiliate.com/settings) once this version of your app is live

</details>

---

### 2. Configure In-App Purchase Verification

**Insert Affiliate requires a receipt verification method to validate purchases.** Choose **ONE** of the following:

| Method | Best For | Setup Time | Complexity |
|--------|----------|------------|------------|
| [**RevenueCat**](#option-1-revenuecat-recommended) | Most developers, managed infrastructure | ~10 min | ⭐ Simple |
| [**Adapty**](#option-2-adapty) | Paywall A/B testing, analytics | ~10 min | ⭐ Simple |
| [**Iaptic**](#option-3-iaptic) | Custom requirements, direct control | ~15 min | ⭐⭐ Medium |
| [**App Store Direct**](#option-4-app-store-direct) | No 3rd party fees (subscriptions only) | ~20 min | ⭐⭐ Medium |
| [**Apphud**](#option-5-apphud) | Alternative managed infrastructure | ~10 min | ⭐ Simple |

<details open>
<summary><h4>Option 1: RevenueCat (Recommended)</h4></summary>

**Step 1: Code Setup**

Complete the [RevenueCat SDK installation](https://www.revenuecat.com/docs/getting-started/installation/ios) first, then modify your `AppDelegate.swift`:

```swift
import SwiftUI
import RevenueCat
import InsertAffiliateSwift

final class AppDelegate: UIResponder, UIApplicationDelegate {
  func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
    Purchases.configure(withAPIKey: "YOUR_REVENUE_CAT_API_KEY")

    // Set up callback to sync affiliate attributes to RevenueCat whenever they change
    // Note: Use preventAffiliateTransfer in initialize() to block affiliate changes in the SDK
    InsertAffiliateSwift.setInsertAffiliateIdentifierChangeCallback { identifier, offerCode in
      guard let identifier = identifier else { return }

      // Ensure subscriber exists before setting attributes
      Purchases.shared.getCustomerInfo { customerInfo, error in
        guard let customerInfo = customerInfo else { return }

        // OPTIONAL: Prevent attribution for existing subscribers
        // Uncomment to ensure affiliates only earn from users they actually brought:
        // if !customerInfo.entitlements.active.isEmpty { return } // User already subscribed, don't attribute

        // Set attributes for tracking and targeting
        var attributes: [String: String] = [
          "insert_affiliate": identifier,
          "insert_timedout": ""  // Clear timeout flag
        ]
        if let offerCode = offerCode {
          attributes["affiliateOfferCode"] = offerCode  // For RevenueCat targeting
        }

        Purchases.shared.attribution.setAttributes(attributes)

        // Sync to enable targeting based on affiliateOfferCode
        Purchases.shared.syncAttributesAndOfferingsIfNeeded { offerings, error in
          print("Offerings synced, current: \(offerings?.current?.identifier ?? "none")")
        }
      }
    }

    // Initialize Insert Affiliate SDK
    InsertAffiliateSwift.initialize(companyCode: "YOUR_COMPANY_CODE", verboseLogging: true)

    // Sync existing affiliate on app launch
    if let existingAffiliate = InsertAffiliateSwift.returnInsertAffiliateIdentifier() {
      Purchases.shared.attribution.setAttributes(["insert_affiliate": existingAffiliate])
    }

    return true
  }
}
```

Replace `YOUR_REVENUE_CAT_API_KEY` with your **RevenueCat API Key** from [here](https://www.revenuecat.com/docs/welcome/authentication).

**RevenueCat Targeting (Optional)**

To show different offerings based on affiliate offer codes:

1. In RevenueCat Dashboard, go to **Project Settings → Targeting**
2. Create a rule: "When `affiliateOfferCode` equals `yourOfferCode`, show offering `your_special_offering`"
3. The SDK automatically sets `affiliateOfferCode` when an affiliate has one configured

**Step 2: Webhook Setup**

1. In RevenueCat, [create a new webhook](https://www.revenuecat.com/docs/integrations/webhooks)
2. Configure webhook settings:
   - **Webhook URL**: `https://api.insertaffiliate.com/v1/api/revenuecat-webhook`
   - **Event Type**: "All events"
3. In your [Insert Affiliate dashboard](https://app.insertaffiliate.com/settings):
   - Set **In-App Purchase Verification** to `RevenueCat`
   - Copy the `RevenueCat Webhook Authentication Header` value
4. Back in RevenueCat webhook config:
   - Paste the authentication header value into the **Authorization header** field

✅ **RevenueCat setup complete!** Now skip to [Step 3: Set Up Deep Linking](#3-set-up-deep-linking)

</details>

<details>
<summary><h4>Option 2: Adapty</h4></summary>

**Step 1: Code Setup**

Complete the [Adapty SDK installation](https://docs.adapty.io/docs/ios-installation) first, then modify your `AppDelegate.swift`:

```swift
import SwiftUI
import Adapty
import InsertAffiliateSwift

final class AppDelegate: UIResponder, UIApplicationDelegate {
  func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
    // Initialize Insert Affiliate
    InsertAffiliateSwift.initialize(companyCode: "YOUR_COMPANY_CODE", verboseLogging: true)

    Task {
      do {
        // Adapty.activate is async and throws, so it needs try await
        try await Adapty.activate("YOUR_ADAPTY_PUBLIC_SDK_KEY")

        // Set the Insert Affiliate identifier as an Adapty custom attribute.
        // This has to come after activate: updating the profile before Adapty
        // has finished activating fails.
        if let applicationUsername = InsertAffiliateSwift.returnInsertAffiliateIdentifier() {
          var builder = AdaptyProfileParameters.Builder()
          builder = try builder.with(customAttribute: applicationUsername, forKey: "insert_affiliate")
          try await Adapty.updateProfile(params: builder.build())
        }
      } catch {
        print("Failed to set up Adapty: \(error.localizedDescription)")
      }
    }

    return true
  }
}
```

Replace:
- `YOUR_ADAPTY_PUBLIC_SDK_KEY` with your **Adapty Public SDK Key** from [Adapty Dashboard](https://app.adapty.io/)
- `YOUR_COMPANY_CODE` with your company code from [Insert Affiliate Settings](https://app.insertaffiliate.com/settings)

**Step 2: Handle Deep Link Attribution Updates**

When using deep linking (Branch, AppsFlyer, or Insert Links), update Adapty when an affiliate identifier is set:

```swift
// Example with Branch.io
Branch.getInstance().initSession(launchOptions: launchOptions) { (params, error) in
    if let referringLink = params?["~referring_link"] as? String {
        InsertAffiliateSwift.setInsertAffiliateIdentifier(referringLink: referringLink) { result in
            guard let shortCode = result else { return }

            // Update Adapty with the new affiliate identifier
            Task {
                do {
                    var builder = AdaptyProfileParameters.Builder()
                    builder = try builder.with(customAttribute: shortCode, forKey: "insert_affiliate")
                    try await Adapty.updateProfile(params: builder.build())
                    print("[Adapty] Set insert_affiliate attribute: \(shortCode)")
                } catch {
                    print("Failed to set Adapty attribution: \(error.localizedDescription)")
                }
            }
        }
    }
}
```

**Step 3: Webhook Setup**

1. In your [Insert Affiliate dashboard](https://app.insertaffiliate.com/settings):
   - Set **In-App Purchase Verification** to `Adapty`
   - Copy the `Adapty Webhook URL` (for both production and sandbox)
   - Copy the `Adapty Webhook Authorization Header` value
2. In the [Adapty Dashboard](https://app.adapty.io/integrations):
   - Navigate to **Integrations** → **Webhooks**
   - Set **Production URL** and **Sandbox URL** to the webhook URL from Insert Affiliate
   - Paste the authorization header value into **Authorization header value**
   - Enable: **Exclude historical events**, **Send attribution**, **Send trial price**, **Send user attributes**

📖 **[View complete Adapty integration guide with examples →](docs/iap-adapty.md)**

✅ **Adapty setup complete!** Now skip to [Step 3: Set Up Deep Linking](#3-set-up-deep-linking)

</details>

<details>
<summary><h4>Option 3: Iaptic</h4></summary>

**Step 1: Code Setup**

Complete the [Iaptic account setup](https://www.iaptic.com/documentation/setup/ios) and [SDK installation](https://github.com/iridescent-dev/iap-swift-lib). Then modify your `AppDelegate.swift`:

```swift
import SwiftUI
import InAppPurchaseLib
import InsertAffiliateSwift

class AppDelegate: UIResponder, UIApplicationDelegate {
  func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {

    InsertAffiliateSwift.initialize(companyCode: "YOUR_COMPANY_CODE")

    // Define products
    let iapProductsArray = [
      IAPProduct(
        productIdentifier: "YOUR_APPLE_IAP_SUBSCRIPTION_ID",
        productType: .autoRenewableSubscription
      )
    ]

    // Reinitialise In-App Purchases
    InAppPurchase.stop()
    if let applicationUsername = InsertAffiliateSwift.returnInsertAffiliateIdentifier() {
      InAppPurchase.initialize(
        iapProducts: iapProductsArray,
        validatorUrlString: "https://validator.iaptic.com/v3/validate?appName=YOUR_IAPTIC_APP_NAME&apiKey=YOUR_IAPTIC_PUBLIC_KEY",
        applicationUsername: applicationUsername
      )
    } else {
      InAppPurchase.initialize(
        iapProducts: iapProductsArray,
        validatorUrlString: "https://validator.iaptic.com/v3/validate?appName=YOUR_IAPTIC_APP_NAME&apiKey=YOUR_IAPTIC_PUBLIC_KEY"
      )
    }
    return true
  }
}
```

Replace:
- `YOUR_IAPTIC_APP_NAME` with your [Iaptic App Name](https://www.iaptic.com/account)
- `YOUR_IAPTIC_PUBLIC_KEY` with your [Iaptic Public Key](https://www.iaptic.com/settings)

**Step 2: Webhook Setup**

1. Open the [Insert Affiliate settings](https://app.insertaffiliate.com/settings):
   - Set the In-App Purchase Verification method to `Iaptic`
   - Copy the `Iaptic Webhook URL` and `Iaptic Webhook Sandbox URL`
2. Go to [Iaptic Settings](https://www.iaptic.com/settings):
   - Paste the Webhook URLs into the corresponding fields
   - Click **Save Settings**
3. Complete the [Iaptic App Store Server Notifications setup](https://www.iaptic.com/documentation/setup/ios-subscription-status-url)

✅ **Iaptic setup complete!** Now proceed to [Step 3: Set Up Deep Linking](#3-set-up-deep-linking)

</details>

<details>
<summary><h4>Option 4: App Store Direct</h4></summary>

**Step 1: Apple App Store Notification Setup**

Visit [our docs](https://docs.insertaffiliate.com/direct-store-purchase-integration#1-apple-app-store-server-notifications) and complete the required App Store Server to Server Notifications setup.

**Step 2: Implementing Purchases**

```swift
// Within the function where you are making the purchase...
func purchase(productIdentifier: String) async {
    do {
      // Replace your product.purchase() with the lines below
      let token = await InsertAffiliateSwift.returnUserAccountTokenAndStoreExpectedTransaction()
      // Optional override: Use your own UUID for the purchase token
      // let token = await InsertAffiliateSwift.returnUserAccountTokenAndStoreExpectedTransaction(
      //     overrideUUIDString: "YOUR_OWN_UUID"
      // )
      let result = try await product.purchase(options: token.map { [.appAccountToken($0)] } ?? [])
    }
}
```

✅ **App Store Direct setup complete!** Now proceed to [Step 3: Set Up Deep Linking](#3-set-up-deep-linking)

</details>

<details>
<summary><h4>Option 5: Apphud</h4></summary>

**Step 1: Code Setup**

Complete the [Apphud Quickstart and Setup](https://docs.apphud.com/docs/quickstart). Then modify your `AppDelegate.swift`:

```swift
import SwiftUI
import ApphudSDK
import InsertAffiliateSwift

final class AppDelegate: UIResponder, UIApplicationDelegate {
  func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
    Apphud.start(apiKey: "YOUR_APPHUD_KEY")

    if let applicationUsername = InsertAffiliateSwift.returnInsertAffiliateIdentifier() {
      Apphud.setUserProperty(key: .init("insert_affiliate"), value: applicationUsername, setOnce: false)
    }

    return true
  }
}
```

Replace `YOUR_APPHUD_KEY` with your **Apphud API Key**.

**Step 2: Webhook Setup**

1. Open the [Insert Affiliate settings](https://app.insertaffiliate.com/settings):
   - Set the In-App Purchase Verification method to `Apphud`
   - Copy the `Apphud Webhook URL`
2. Go to the [Apphud Dashboard](https://app.apphud.com/):
   - Navigate to **Settings** → **iOS App Settings**
   - Paste the webhook URL into the `Proxy App Store server notifications to this URL` field
   - Click **Save**

✅ **Apphud setup complete!** Now proceed to [Step 3: Set Up Deep Linking](#3-set-up-deep-linking)

</details>

---

### 3. Set Up Deep Linking

**Deep linking lets affiliates share unique links that track users to your app.** Choose **ONE** deep linking provider:

| Provider | Best For | Complexity | Setup Guide |
|----------|----------|------------|-------------|
| [**Insert Links**](#option-1-insert-links-simplest) | Simple setup, no 3rd party | ⭐ Simple | [View](#option-1-insert-links-simplest) |
| [**Branch.io**](#option-2-branchio) | Robust attribution, deferred deep linking | ⭐⭐ Medium | [View](#option-2-branchio) |
| [**AppsFlyer**](#option-3-appsflyer) | Enterprise analytics, comprehensive attribution | ⭐⭐ Medium | [View](#option-3-appsflyer) |

<details open>
<summary><h4>Option 1: Insert Links (Simplest)</h4></summary>

Insert Links is Insert Affiliate's built-in deep linking solution—no third-party SDK required.

**Prerequisites:**
- Complete the [Insert Links setup](https://docs.insertaffiliate.com/insert-links) in the Insert Affiliate dashboard

**Code Implementation:**

```swift
import UIKit
import InsertAffiliateSwift

class AppDelegate: UIResponder, UIApplicationDelegate {
  func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {

    // Initialize SDK with Insert Links enabled
    InsertAffiliateSwift.initialize(
      companyCode: "YOUR_COMPANY_CODE",
      verboseLogging: true,              // Enable for debugging
      insertLinksEnabled: true,          // Enable Insert Links
      insertLinksClipboardEnabled: false // Set to true if attribution accuracy is most important (triggers clipboard permission prompt)
    )

    // Set up callback for affiliate identifier changes (receives identifier and optional offer code)
    InsertAffiliateSwift.setInsertAffiliateIdentifierChangeCallback { identifier, offerCode in
      if let identifier = identifier {
        print("Affiliate identifier: \(identifier)")
        if let offerCode = offerCode {
          print("Offer code: \(offerCode)")
        }

        // If using RevenueCat, update attributes here
        // Purchases.shared.attribution.setAttributes(["insert_affiliate": identifier])
        // Purchases.shared.syncAttributesAndOfferingsIfNeeded { offerings, error in }

        // If using Adapty, update attributes here
        // Task {
        //     var builder = AdaptyProfileParameters.Builder()
        //     builder = try builder.with(customAttribute: identifier, forKey: "insert_affiliate")
        //     try await Adapty.updateProfile(params: builder.build())
        // }

        // If using Apphud, update property here
        // Apphud.setUserProperty(key: .init("insert_affiliate"), value: identifier, setOnce: false)
      }
    }

    // Handle deep link from app launch
    if let url = launchOptions?[.url] as? URL {
      InsertAffiliateSwift.handleInsertLinks(url)
    }
    return true
  }

  func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
    InsertAffiliateSwift.handleInsertLinks(url)
    return true
  }

  func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
    if let url = userActivity.webpageURL {
      InsertAffiliateSwift.handleInsertLinks(url)
    }
    return true
  }
}
```

**SwiftUI - On Open URL:**

```swift
import InsertAffiliateSwift
import SwiftUI

@main
struct MyApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
           ContentView()
               .onOpenURL(perform: { url in
                    // Handle InsertAffiliate deep links
                    if InsertAffiliateSwift.handleInsertLinks(url) {
                        if let affiliateIdentifier = InsertAffiliateSwift.returnInsertAffiliateIdentifier() {
                            // If using RevenueCat:
                            // Purchases.shared.attribution.setAttributes(["insert_affiliate": affiliateIdentifier])
                            // Purchases.shared.syncAttributesAndOfferingsIfNeeded { offerings, error in }

                            // If using Adapty:
                            // Task {
                            //     var builder = AdaptyProfileParameters.Builder()
                            //     builder = try builder.with(customAttribute: affiliateIdentifier, forKey: "insert_affiliate")
                            //     try await Adapty.updateProfile(params: builder.build())
                            // }

                            // If using Apphud:
                            // Apphud.setUserProperty(key: .init("insert_affiliate"), value: affiliateIdentifier, setOnce: false)
                        }
                    }
               })
        }
    }
}
```

**Testing Deep Links:**

```bash
# Test with your iOS URL scheme from Insert Affiliate dashboard
xcrun simctl openurl booted "YOUR_IOS_URL_SCHEME://TEST_SHORT_CODE"
```

✅ **Insert Links setup complete!** Skip to [Verify Your Integration](#-verify-your-integration)

#### Universal Links

Universal Links provide a better user experience than custom URL schemes. When a user taps an Insert Link and already has your app installed, iOS opens the app directly — without loading the browser and without showing a "Safari cannot open the page" error. If the app is not installed, the link opens normally in Safari with no error.

**Prerequisites:**
- Complete the [Universal Links setup steps](https://docs.insertaffiliate.com/insert-links#23-universal-links-optional-recommended) in the Insert Affiliate documentation — this includes entering your **Apple Team ID** and **iOS Bundle Identifier** in the dashboard settings

**Step 1: Add Associated Domains in Xcode**

Go to your app target → **Signing & Capabilities** → **+ Capability** → **Associated Domains**.

Add the following:

```
applinks:insertaffiliate.link
```

If you have a [custom domain](https://docs.insertaffiliate.com/custom-domains) set up (e.g. `links.yourcompany.com`), also add:

```
applinks:links.yourcompany.com
```

**Step 2: Handle Universal Links in your app**

The `handleInsertLinks` method accepts both custom URL scheme URLs and Universal Link URLs.

**UIKit (AppDelegate)**

Make sure your `AppDelegate` includes the `continue userActivity` method:

```swift
func application(_ application: UIApplication,
                 continue userActivity: NSUserActivity,
                 restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
    if let url = userActivity.webpageURL {
        InsertAffiliateSwift.handleInsertLinks(url)
    }
    return true
}
```

**SwiftUI**

In SwiftUI apps, Universal Links are delivered via the **scene lifecycle**, not the AppDelegate. `.onOpenURL` only handles custom URL schemes — you must also add `.onContinueUserActivity` for Universal Links:

```swift
@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onOpenURL { url in
                    // Handles custom URL scheme (ia-companycode://)
                    InsertAffiliateSwift.handleInsertLinks(url)
                }
                .onContinueUserActivity(NSUserActivityTypeBrowsingWeb) { userActivity in
                    // Handles Universal Links (https://insertaffiliate.link/...)
                    if let url = userActivity.webpageURL {
                        InsertAffiliateSwift.handleInsertLinks(url)
                    }
                }
        }
    }
}
```

> **Note:** If you only add `.onOpenURL`, Universal Links will open the app but `handleInsertLinks` will never be called and attribution will not be tracked.

**Using Short Code Only with "Include links that show the short code"?**

The same setup lets those links open your app. If you have entered your Apple Team ID and iOS Bundle Identifier in the dashboard, `https://insertaffiliate.link/YOUR_COMPANY_CODE/SHORT_CODE` opens your app when it is installed and shows the short code page when it is not. To apply the code when the app opens:

- Add the `applinks:insertaffiliate.link` Associated Domain (Step 1) and forward the URL to `handleInsertLinks` (Step 2).
- Initialize the SDK with `insertLinksEnabled: true`. `handleInsertLinks` ignores every URL while it is `false`.
- Make sure your own link router ignores `/{companyId}/{shortCode}` URLs, since `handleInsertLinks` has already handled them.

If your company's app details are entered in the dashboard but your app does not forward the URL, the app will open from the link and the code will not be applied.

**Testing Universal Links:**

```bash
# Test with your Insert Link URL
xcrun simctl openurl booted "https://insertaffiliate.link/YOUR_COMPANY_CODE/TEST_SHORT_CODE"

# Or with your custom domain
xcrun simctl openurl booted "https://links.yourcompany.com/YOUR_COMPANY_CODE/TEST_SHORT_CODE"
```

</details>

<details>
<summary><h4>Option 2: Branch.io</h4></summary>

Branch.io provides robust attribution and deferred deep linking capabilities.

**Key Integration Steps:**
1. Install and configure [Branch SDK for iOS](https://help.branch.io/developers-hub/docs/ios-basic-integration)
2. Extract `~referring_link` from Branch callback
3. Pass to Insert Affiliate SDK using `setInsertAffiliateIdentifier()`

📖 **[View complete Branch.io integration guide →](docs/deep-linking-branch.md)**

Includes full examples for:
- RevenueCat integration
- Adapty integration
- Apphud integration
- Iaptic integration
- App Store Direct integration

✅ **After completing Branch setup**, skip to [Verify Your Integration](#-verify-your-integration)

</details>

<details>
<summary><h4>Option 3: AppsFlyer</h4></summary>

AppsFlyer provides enterprise-grade analytics and comprehensive attribution.

**Key Integration Steps:**
1. Install and configure [AppsFlyer SDK for iOS](https://dev.appsflyer.com/hc/docs/ios-sdk-reference-getting-started)
2. Create AppsFlyer OneLink in dashboard
3. Extract deep link from `onAppOpenAttribution()` callback
4. Pass to Insert Affiliate SDK using `setInsertAffiliateIdentifier()`

📖 **[View complete AppsFlyer integration guide →](docs/deep-linking-appsflyer.md)**

Includes full examples for:
- RevenueCat integration
- Adapty integration
- Iaptic integration
- App Store Direct integration
- Deferred deep linking setup

✅ **After completing AppsFlyer setup**, proceed to [Verify Your Integration](#-verify-your-integration)

</details>

---

## ✅ Verify Your Integration

Before going live, verify everything works correctly:

### Integration Checklist

- [ ] **SDK Initializes**: Check console for `SDK initialized with company code` log
- [ ] **Affiliate Identifier Stored**: Click a test affiliate link and verify identifier is stored
- [ ] **Purchase Tracked**: Make a test purchase and verify transaction is sent to Insert Affiliate

### Testing Commands

**Test Deep Link (via Simulator):**

```bash
# Replace with your actual deep link URL
xcrun simctl openurl booted "https://your-app.onelink.me/abc123"
```

**Check Stored Affiliate Identifier:**

```swift
if let affiliateId = InsertAffiliateSwift.returnInsertAffiliateIdentifier() {
    print("Current affiliate ID: \(affiliateId)")
}
```

**Expected Output:** `Current affiliate ID: AFFILIATE1-a1b2c3`

### Common Setup Issues

| Issue | Solution |
|-------|----------|
| "Company code is not set" | Ensure `initialize()` is called in `AppDelegate` before any other SDK methods |
| "No affiliate identifier found" | User must click an affiliate link before making a purchase |
| Deep link opens browser instead of app | Verify associated domains in Xcode project and deep linking provider dashboard |
| Purchase not tracked | Check webhook configuration in IAP verification platform |

---

## 🔧 Advanced Features

<details>
<summary><h3>Event Tracking</h3></summary>

Track custom events beyond purchases (e.g., signups, referrals) to incentivize affiliates for specific actions.

```swift
// Track custom event (affiliate identifier must be set first)
InsertAffiliateSwift.trackEvent(eventName: "user_signup")
```

**Use Cases:**
- Pay affiliates for signups instead of purchases
- Track trial starts, content unlocks, or other conversions

</details>

<details>
<summary><h3>Short Codes</h3></summary>

Short codes are unique, 3-25 character alphanumeric identifiers that affiliates can share (e.g., "SAVE20" in a TikTok video description).

**Validate and Store Short Code:**

```swift
Task {
    let isValid = await InsertAffiliateSwift.setShortCode(shortCode: "SAVE20")
    if isValid {
        print("Short code is valid!")
        // Show success message to user
    } else {
        print("Invalid short code")
        // Show error message
    }
}
```

**Get Affiliate Details Without Setting:**

```swift
if let details = await InsertAffiliateSwift.getAffiliateDetails(affiliateCode: "SAVE20") {
    print("Affiliate Name: \(details.affiliateName)")
    print("Short Code: \(details.affiliateShortCode)")
    print("Deep Link: \(details.deeplinkUrl)")
}
```

Learn more: [Short Codes Documentation](https://docs.insertaffiliate.com/short-codes)

</details>

<details>
<summary><h3>Dynamic Offer Codes / Discounts</h3></summary>

Automatically apply discounts or trials when users come from specific affiliates.

**How It Works:**
1. Configure an offer code modifier in your [Insert Affiliate dashboard](https://app.insertaffiliate.com/affiliates) (e.g., `_oneWeekFree`)
2. SDK automatically fetches and stores the modifier when affiliate identifier is set
3. Use the modifier to construct dynamic product IDs

**Quick Example:**

```swift
var dynamicProductIdentifier: String {
    let baseProductId = "oneMonthSubscription"

    if let offerCode = InsertAffiliateSwift.OfferCode {
        let cleanOfferCode = offerCode.trimmingCharacters(in: CharacterSet(charactersIn: "\"'"))
        return "\(baseProductId)\(cleanOfferCode)"
    }

    return baseProductId
}
```

📖 **[View complete Dynamic Offer Codes guide →](docs/dynamic-offer-codes.md)**

Includes full examples for:
- App Store Connect setup
- RevenueCat integration with dynamic product selection
- Native StoreKit 2 integration
- Testing and troubleshooting

</details>

<details>
<summary><h3>Attribution Timeout Control</h3></summary>

Control how long affiliate attribution remains active after a user clicks a link (e.g., 7-day attribution window).

**Set Timeout During Initialization:**

```swift
// 7-day attribution window (604800 seconds)
InsertAffiliateSwift.initialize(
    companyCode: "YOUR_COMPANY_CODE",
    affiliateAttributionActiveTime: 604800
)
```

**Check Attribution Validity:**

```swift
let isValid = await InsertAffiliateSwift.isAffiliateAttributionValid()
if isValid {
    // Attribution is still active
} else {
    // Attribution expired
}
```

**Common Timeout Values:**
- 1 day: `86400`
- 7 days: `604800` (recommended)
- 30 days: `2592000`
- No timeout: omit parameter (default)

**Get Attribution Date:**

```swift
if let storedDate = InsertAffiliateSwift.getAffiliateStoredDate() {
    print("Affiliate stored on: \(storedDate)")
}
```

**Get Expiry Timestamp:**

```swift
if let expiryTimestamp = InsertAffiliateSwift.getAffiliateExpiryTimestamp() {
    print("Attribution expires at: \(expiryTimestamp) ms since epoch")
    // Convert to Date if needed
    let expiryDate = Date(timeIntervalSince1970: Double(expiryTimestamp) / 1000)
    print("Expiry date: \(expiryDate)")
}
```

</details>

<details>
<summary><h3>In-App Referrals (Refer a Friend)</h3></summary>

Turn your own users into affiliates from inside your app, show them a ready-made "Refer a friend" screen, and read their referral stats so you can reward them.

In-app referrers are normal affiliates: they take a seat, get the usual welcome email and can sign in to the affiliate dashboard. Switch the program on (and choose what counts as a referral: install, event or purchase) in your [Insert Affiliate dashboard](https://app.insertaffiliate.com) first.

**Drop-in screen (iOS 15+):**

```swift
// UIKit
InsertAffiliateSwift.showReferAFriend(
    from: self,
    options: ReferAFriendOptions(
        email: currentUser.email,   // prefill with your signed-in user
        name: currentUser.name,
        appUserId: Purchases.shared.appUserID   // RevenueCat / Adapty user id, for automatic rewards
    )
)

// SwiftUI
.sheet(isPresented: $showReferrals) {
    ReferAFriendView(options: ReferAFriendOptions(
        email: currentUser.email, name: currentUser.name, appUserId: Purchases.shared.appUserID))
}
```

The screen handles everything: the "Get my link" step, the 6-digit email code for users who are already affiliates (with a "Use a different email" way back), then their code and link with Copy and Share buttons, their referral count and earnings (cash, free-premium days or both, as set in the dashboard), and an "Open my dashboard" link. The short code can be hidden in the dashboard; the screen then shows only the link, and Copy copies the link. The code always shows when there is no web link to share, since it is then the only thing the referrer can pass on. When the referrer has earned rewards it also shows "Free premium until {date}" and a "Your rewards" list of App Store offer codes, each with a Redeem button. Google Play promo codes the referrer earned on an Android phone aren't shown on iPhone.

`ReferAFriendOptions` fields (all optional):

| Option | Description |
|---|---|
| `email`, `name` | Prefill the form, usually with your signed-in user |
| `appUserId`, `playPurchaseToken` | The referrer's accounts (see `ReferrerAccountOptions` below). Sent when the user joins, and saved when the screen opens for an existing referrer, so waiting rewards are given without a separate `setReferrerAccount` call |
| `shareMessage` | Share sheet text. May use `{link}` and `{code}` placeholders |
| `primaryColor` | `#RRGGBB`. Overrides the colour set in the dashboard (default `#6A0DAD`) |
| `headline`, `rewardText` | Override the copy set in the dashboard (default headline "Refer a friend") |
| `fontName` | A custom font name. Uses the system font when not set |
| `strings` | Your wording for the screen's labels (see below) |
| `cornerRadius` | Corner radius of buttons and fields (default `12`) |
| `onClose` | Called when the screen is closed |

Headline, reward text and colour set in the dashboard apply without an app release.

**Translating the screen:**

Pass a `ReferralStrings` with only the labels you want to change. Anything you leave out, leave `nil` or set to a blank string keeps the English default, so the screen is unchanged for apps that pass nothing.

```swift
InsertAffiliateSwift.showReferAFriend(options: ReferAFriendOptions(
    headline: "Invita a un amigo",
    strings: ReferralStrings(
        emailLabel: "Correo electronico",
        joinButton: "Obtener mi enlace",
        codeSentNotice: "Ya tienes una cuenta. Enviamos un codigo de 6 digitos a {email}.",
        shareButton: "Compartir",
        premiumUntil: "Premium gratis hasta {date}"
    )
))
```

Keep the placeholders: `{email}` in `codeSentNotice`, `{date}` in `premiumUntil` and `{count}` in `dayUnit` and `daysUnit`. `ReferralStrings.defaultText(\.joinButton)` gives the English default for any label.

| Key | Default |
|---|---|
| `emailLabel` | Email |
| `nameLabel` | Name |
| `joinButton` | Get my link |
| `codeLabel` | 6-digit code |
| `codeSentNotice` | You already have an account. We emailed a 6-digit code to {email}. |
| `verifyButton` | Verify |
| `resendButton` | Send a new code |
| `codeResentNotice` | We sent a new code. Check your email. |
| `differentEmailButton` | Use a different email |
| `codeLabelTitle` | Your code |
| `copyButton` | Copy |
| `copiedNotice` | Copied |
| `copyLinkLabel` | Copy link (read out by VoiceOver when Copy copies the link) |
| `shareButton` | Share |
| `referralsLabel` | Referrals |
| `earnedLabel` | Earned |
| `daysEarnedLabel` | Days earned |
| `dayUnit` | {count} day (used for 1 day) |
| `daysUnit` | {count} days (used for any other number) |
| `premiumUntil` | Free premium until {date} |
| `rewardsHeading` | Your rewards |
| `redeemButton` | Redeem |
| `dashboardLink` | Open my dashboard |
| `closeButton` | Close |
| `loading` | Loading... (read out by VoiceOver while the screen loads) |
| `tryAgainButton` | Try again |
| `errorProgramDisabled` | Referrals are not available in this app right now. |
| `errorAffiliateLimitReached` | The referral program is full right now. Please try again later. |
| `errorInvalidCode` | That code is wrong or has expired. Check your email or send a new code. |
| `errorTooManyCodes` | Too many attempts. Please wait a while and try again. |
| `errorRateLimited` | Too many attempts. Please wait a while and try again. |
| `errorInvalidEmail` | Please enter a valid email address. |
| `errorNetwork` | Could not connect. Check your internet connection and try again. |
| `errorServer` | Something went wrong. Please try again. |

`headline` and `rewardText` are not in `strings`: they come from the dashboard and are overridden with the options above. The share sheet text is `shareMessage`.

**Headless methods (build your own UI):**

```swift
// Make the signed-in user a referrer. Pass their RevenueCat app user id (or Adapty
// customer user id) so rewards can be given automatically.
let result = await InsertAffiliateSwift.createAffiliateForUser(
    email: user.email,
    name: user.name,
    options: ReferrerAccountOptions(appUserId: Purchases.shared.appUserID)
)
switch result.status {
case .created, .connected:
    print("Referral code: \(result.affiliate?.affiliateShortCode ?? "")")
case .verificationRequired:
    // Already an affiliate but this device isn't connected: we emailed them a 6-digit code
    let verified = await InsertAffiliateSwift.verifyAffiliateCode(
        email: user.email, code: enteredCode, options: ReferrerAccountOptions(appUserId: Purchases.shared.appUserID))
case .error:
    print("Error: \(result.errorCode ?? "") \(result.errorMessage ?? "")")
}

// Their stats (nil when this device is not connected)
if let me = await InsertAffiliateSwift.getMyAffiliateDetails() {
    print("\(me.referralCount) referrals, earned \(me.totalEarned) \(me.currency)")
    print("Rewards: \(me.rewardsGranted), premium until: \(String(describing: me.premiumUntil))")
    for reward in me.rewardCodes where reward.isAppStore {
        print("Offer code \(reward.code): \(reward.redeemUrl)")
    }
}

// The user subscribed or signed in after joining: save their account so any
// rewards that were waiting are given
await InsertAffiliateSwift.setReferrerAccount(appUserId: Purchases.shared.appUserID)

InsertAffiliateSwift.isUserAnAffiliate()   // true when this device is connected (no network call)
InsertAffiliateSwift.signOutAffiliate()    // call on app logout
await InsertAffiliateSwift.getReferralProgramConfig()   // program on/off, headline, reward text, colour
await InsertAffiliateSwift.shareReferralLink(message: "Join me on MyApp! {link}")   // system share sheet
```

| Method | Returns |
|---|---|
| `createAffiliateForUser(email:name:options:)` | `ReferralEnrolmentResult` with `status` (`.created`, `.verificationRequired`, `.error`), `affiliate`, `errorCode`, `errorMessage` |
| `verifyAffiliateCode(email:code:name:options:)` | `ReferralEnrolmentResult` with `status` (`.connected`, `.created`, `.error`) |
| `setReferrerAccount(appUserId:playPurchaseToken:)` | `Bool`: true when saved. Use it when the user subscribes or signs in after joining |
| `getMyAffiliateDetails()` | `MyAffiliateDetails?`: code, link, `referralCount` (the count for your chosen trigger), `installCount`, `eventCount`, `purchaseCount`, `totalEarned`, `totalPaid`, `totalUnpaid`, `currency`, `dashboardUrl`, `rewardsGranted`, `premiumUntil` (`Date?`), `rewardDaysEarned` (free-premium days granted automatically), `earnedDisplay` (`cash` and `days`: which earnings to show), `rewardCodes` (`[ReferralRewardCode]` with `code`, `redeemUrl`, `store` (`app_store` or `google_play`), `isAppStore`, `grantedAt`, newest first) |
| `isUserAnAffiliate()` | `Bool` |
| `signOutAffiliate()` | Clears this device's connection. The affiliate account is untouched |
| `getReferralProgramConfig()` | `ReferralProgramConfig?` |
| `shareReferralLink(message:from:)` | `Bool`: false when this device is not connected |

`ReferrerAccountOptions` fields (both optional): `appUserId` is the user's RevenueCat app user id or Adapty customer user id; `playPurchaseToken` is the user's own Google Play purchase token (Android apps only). The SDK also sends this device's id automatically, so a referrer can't count as their own referral.

Error codes include `PROGRAM_DISABLED`, `AFFILIATE_LIMIT_REACHED`, `INVALID_EMAIL`, `INVALID_CODE`, `TOO_MANY_CODES`, `RATE_LIMITED`, `NETWORK_ERROR` and `NOT_INITIALIZED`.

**Build your own screen:**

The methods above are everything the drop-in screen uses, so you can ignore it and build your own with your own wording and design. Call them in this order:

1. `getReferralProgramConfig()` when the screen opens. `enabled == false` means the program is off, so don't show the screen. It also carries the dashboard's `headline`, `rewardText`, `primaryColor` and `showCode` (false means don't show the short code, unless there is no web link to share, in which case show it anyway) if you want them.
2. `getMyAffiliateDetails()` at the same time. Details mean this device is connected, so show the joined state. `nil` means either no connection or a failed request; `isUserAnAffiliate()` tells you which, since it is true only while a connection is stored.
3. **Not enrolled**: collect an email (and optionally a name) and call `createAffiliateForUser(email:name:options:)`. `.created` or `.connected` goes straight to the joined state; `.verificationRequired` moves to the code step; `.error` gives you `errorCode` and `errorMessage`.
4. **Code needed**: collect the 6-digit code and call `verifyAffiliateCode(email:code:name:options:)`. Whitespace, dashes and digits from any script are handled for you. Calling `createAffiliateForUser` again sends a new code. Going back to the email step is just showing your form again.
5. **Enrolled**: show `affiliateShortCode` and `deeplinkUrl` from `getMyAffiliateDetails()`, plus `referralCount`, then `totalEarned` and `currency` if `earnedDisplay.cash`, and `rewardDaysEarned` if `earnedDisplay.days`. `shareReferralLink(message:from:)` opens the system share sheet, or build your own text from the code and link.
6. **Rewards**: `rewardsGranted` and `premiumUntil` show free premium time. `rewardCodes` holds store codes; show only the ones where `isAppStore` is true, because Google Play codes can't be redeemed on iPhone. Each has `code` and `redeemUrl`.
7. **Errors**: map `errorCode` to your own wording. `ReferralStrings.defaultText(\.errorInvalidCode)` gives ours if you want to start from it.
8. `setReferrerAccount(appUserId:playPurchaseToken:)` when the user subscribes or signs in later, and `signOutAffiliate()` when they log out of your app.

One thing the drop-in screen can do that these methods can't: it separates "the request could not be sent" from "the server answered with an error" when loading the stats, and shows a different message for each. `getMyAffiliateDetails()` returns `nil` for both.

The connection is stored in the Keychain, so it usually survives deleting and reinstalling the app, and moves to a new iPhone restored from an encrypted backup. When the device has no connection (a new phone set up without a backup, or after `signOutAffiliate()`), calling `createAffiliateForUser` again emails the user a code to reconnect; their affiliate account and earnings are untouched.

The SDK removes the connection itself only when the server says it is no longer valid: the device was disconnected from the affiliate dashboard, or the referral account was deleted. Network and server errors keep it, so a referrer is never signed out by an outage.

**Rewarding referrers:**

If you set up automatic referrer rewards in the dashboard (RevenueCat, Adapty or App Store offer codes), pass the user's `appUserId` as above and Insert Affiliate gives the rewards for you; `rewardsGranted`, `premiumUntil` and `rewardCodes` show what they have received. Otherwise, `referralCount` only goes up, so you can compare it with what you have already rewarded and grant the difference. Values read on the device are for display only, because a modified device can fake them. Grant anything valuable (credits, premium time) from your server, using the `referral.created` webhook or the Public API.

**App Store rules:** the screen uses the system share sheet only, never asks for Contacts access, and nothing in your app should be locked behind sharing. For free premium time, use App Store offer codes or RevenueCat promotional entitlements.

</details>

### Prevent Affiliate Transfer

Protect the original affiliate's attribution from being overwritten when users click different affiliate links.

**Enable During Initialization:**

```swift
InsertAffiliateSwift.initialize(
    companyCode: "YOUR_COMPANY_CODE",
    preventAffiliateTransfer: true
)
```

**How It Works:**
1. User clicks Affiliate A's link → Attribution stored
2. `preventAffiliateTransfer: true` is set
3. User clicks Affiliate B's link → SDK detects existing attribution
4. Transfer blocked → Affiliate B's link is silently ignored
5. User purchases → Affiliate A receives commission

**Use Cases:**
- Prevent "affiliate stealing" scenarios
- Ensure the first affiliate to acquire a user always receives credit
- Protect long-term affiliate relationships

Learn more: [Prevent Affiliate Transfer Documentation](https://docs.insertaffiliate.com/prevent-affiliate-transfer)

---

## 🔍 Troubleshooting

### Initialization Issues

**Error:** "Company code is not set"
- **Cause:** SDK not initialized or `initialize()` called after other SDK methods
- **Solution:** Call `InsertAffiliateSwift.initialize()` in `AppDelegate.application(_:didFinishLaunchingWithOptions:)` before any other SDK methods

### Deep Linking Issues

**Problem:** Deep link opens browser instead of app
- **Cause:** Missing or incorrect associated domains, or URL scheme not configured
- **Solution:**
  - Verify associated domains in Xcode project match your deep linking provider's domain
  - Add URL scheme to Info.plist
  - For universal links, ensure apple-app-site-association file is properly configured

**Problem:** "No affiliate identifier found"
- **Cause:** User hasn't clicked an affiliate link yet
- **Solution:** Ensure users come from affiliate links before purchases. Test with simulator:
  ```bash
  xcrun simctl openurl booted "YOUR_DEEP_LINK_URL"
  ```

### Purchase Tracking Issues

**Problem:** Purchases not appearing in Insert Affiliate dashboard
- **Cause:** Webhook not configured or affiliate identifier not passed to IAP platform
- **Solution:**
  - Verify webhook URL and authorization headers are correct
  - For RevenueCat: Confirm `insert_affiliate` attribute is set before purchase
  - For Iaptic/App Store Direct: Check that affiliate identifier exists when purchase is made
  - Enable verbose logging and check console for errors

### Verbose Logging

Enable detailed logs during development to diagnose issues:

```swift
InsertAffiliateSwift.initialize(companyCode: "YOUR_COMPANY_CODE", verboseLogging: true)
```

**Important:** Disable verbose logging in production builds.

### Getting Help

- 📖 [Documentation](https://docs.insertaffiliate.com)
- 💬 [Dashboard Support](https://app.insertaffiliate.com/help)
- 🐛 [Report Issues](https://github.com/Insert-Affiliate/InsertAffiliateSwiftSDK/issues)

---

## 📚 Support

- **Documentation**: [docs.insertaffiliate.com](https://docs.insertaffiliate.com)
- **Dashboard Support**: [app.insertaffiliate.com/help](https://app.insertaffiliate.com/help)
- **Issues**: [GitHub Issues](https://github.com/Insert-Affiliate/InsertAffiliateSwiftSDK/issues)
- **Company Code**: [Get yours from Settings](https://app.insertaffiliate.com/settings)

---

**Need help getting started?** Check out our [quickstart guide](https://docs.insertaffiliate.com) or [contact support](https://app.insertaffiliate.com/help).
