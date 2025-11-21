//
//  SubscriptionManager.swift
//  ExpensiveNotes
//
//  Created by Sandy McFadden on 2025-11-21.
//

import Foundation
import Combine
import RevenueCat
import UIKit

@MainActor
class SubscriptionManager: ObservableObject {
    static let shared = SubscriptionManager()

    @Published var isSubscribed = false
    @Published var offerings: Offerings?

    private let freeNoteLimit = 2 // User can create 2 notes before paywall
    private var refreshTimer: Timer?

    init() {
        // Configure RevenueCat for test mode with StoreKit Configuration
        Purchases.logLevel = .error  // Only show errors in production

        // IMPORTANT: For testing with StoreKit Configuration file
        // Make sure you've enabled the Configuration.storekit file in your scheme:
        // Product → Scheme → Edit Scheme → Run → Options → StoreKit Configuration
        Purchases.configure(withAPIKey: Config.revenueCatAPIKey)

        // Listen for app becoming active to refresh subscription status
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appDidBecomeActive),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )

        // Check initial subscription status
        Task {
            await checkSubscriptionStatus()
            await loadOfferings()
        }

        // Set up periodic refresh (every 5 minutes when app is active)
        // This catches subscription expirations, refunds, etc.
        setupPeriodicRefresh()
    }

    @objc private func appDidBecomeActive() {
        Task {
            await checkSubscriptionStatus()
        }
    }

    private func setupPeriodicRefresh() {
        // Refresh subscription status every 5 minutes
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            Task { @MainActor in
                await self.checkSubscriptionStatus()
            }
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        refreshTimer?.invalidate()
    }

    func checkSubscriptionStatus() async {
        do {
            let customerInfo = try await Purchases.shared.customerInfo()

            // Check for ANY active entitlement (more flexible for test mode)
            let hasAnyEntitlement = customerInfo.entitlements.active.count > 0
            let hasActiveSubscription = !customerInfo.activeSubscriptions.isEmpty
            let hasNonConsumablePurchase = !customerInfo.nonSubscriptionTransactions.isEmpty

            isSubscribed = hasAnyEntitlement || hasActiveSubscription || hasNonConsumablePurchase
        } catch {
            print("Error checking subscription status: \(error)")
            isSubscribed = false
        }
    }

    func loadOfferings() async {
        do {
            offerings = try await Purchases.shared.offerings()
        } catch {
            print("Error loading offerings: \(error)")
        }
    }

    func purchase(package: Package) async throws {
        let result = try await Purchases.shared.purchase(package: package)

        // Check for ANY active entitlement or purchase
        let hasAnyEntitlement = result.customerInfo.entitlements.active.count > 0
        let hasActiveSubscription = !result.customerInfo.activeSubscriptions.isEmpty
        let hasNonConsumablePurchase = !result.customerInfo.nonSubscriptionTransactions.isEmpty

        isSubscribed = hasAnyEntitlement || hasActiveSubscription || hasNonConsumablePurchase
    }

    func restorePurchases() async {
        do {
            let customerInfo = try await Purchases.shared.restorePurchases()

            // Check for ANY active entitlement or purchase
            let hasAnyEntitlement = customerInfo.entitlements.active.count > 0
            let hasActiveSubscription = !customerInfo.activeSubscriptions.isEmpty
            let hasNonConsumablePurchase = !customerInfo.nonSubscriptionTransactions.isEmpty

            isSubscribed = hasAnyEntitlement || hasActiveSubscription || hasNonConsumablePurchase
        } catch {
            print("Error restoring purchases: \(error)")
        }
    }

    func canAddNote(currentNoteCount: Int) -> Bool {
        // If subscribed, can add unlimited notes
        if isSubscribed {
            return true
        }

        // If not subscribed, can only add if under the limit
        return currentNoteCount < freeNoteLimit
    }

    func shouldShowPaywall(currentNoteCount: Int) -> Bool {
        return !isSubscribed && currentNoteCount >= freeNoteLimit
    }
}

