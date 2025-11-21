//
//  PaywallView.swift
//  ExpensiveNotes
//
//  Created by Sandy McFadden on 2025-11-21.
//

import SwiftUI
import RevenueCat

struct PaywallView: View {
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @Environment(\.dismiss) var dismiss

    @State private var isPurchasing = false
    @State private var showError = false
    @State private var errorMessage = ""

    private let goldColor = Color(red: 1.0, green: 0.843, blue: 0.0) // #FFD700

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                // Icon
                Image("expensive_note_logo")
                    .resizable()
                    .renderingMode(.original)
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: 160, maxHeight: 160)
                    .padding()

                // Title
                Text("Unlock Unlimited Notes")
                    .font(.largeTitle)
                    .bold()
                    .multilineTextAlignment(.center)

                // Description
                Text("You've reached your limit of 2 free notes.\nUpgrade to create unlimited notes!")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)

                Spacer()

                // Packages
                if let offering = subscriptionManager.offerings?.current, !offering.availablePackages.isEmpty {
                    VStack(spacing: 12) {
                        ForEach(offering.availablePackages, id: \.identifier) { package in
                            PackageButton(package: package) {
                                await purchasePackage(package)
                            }
                        }
                    }
                    .padding()
                } else {
                    // Show manual purchase option if offerings don't load
                    VStack(spacing: 16) {
                        if subscriptionManager.offerings == nil {
                            ProgressView()
                                .padding()
                            Text("Loading subscription options...")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        } else {
                            Text("Unable to load subscription options")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)

                            Text("This may happen in test mode. In production, subscription packages would appear here.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                    }
                    .padding()
                }

                // Restore button
                Button(action: {
                    Task {
                        await restorePurchases()
                    }
                }) {
                    Text("Restore Purchases")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding(.bottom)
            }
            .padding()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
            .disabled(isPurchasing)
            .overlay {
                if isPurchasing {
                    ProgressView()
                        .scaleEffect(1.5)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.black.opacity(0.2))
                }
            }
        }
    }

    private func purchasePackage(_ package: Package) async {
        isPurchasing = true

        do {
            try await subscriptionManager.purchase(package: package)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }

        isPurchasing = false
    }

    private func restorePurchases() async {
        isPurchasing = true
        await subscriptionManager.restorePurchases()

        if subscriptionManager.isSubscribed {
            dismiss()
        } else {
            errorMessage = "No purchases found to restore"
            showError = true
        }

        isPurchasing = false
    }
}

struct PackageButton: View {
    let package: Package
    let action: () async -> Void

    private let goldColor = Color(red: 1.0, green: 0.843, blue: 0.0) // #FFD700

    var body: some View {
        Button(action: {
            Task {
                await action()
            }
        }) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(package.storeProduct.localizedTitle)
                        .font(.headline)
                        .foregroundStyle(.white)

                    let description = package.storeProduct.localizedDescription
                    if !description.isEmpty {
                        Text(description)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.9))
                    }
                }

                Spacer()

                Text(package.localizedPriceString)
                    .font(.title3)
                    .bold()
                    .foregroundStyle(.white)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(goldColor)
            .cornerRadius(12)
        }
    }
}

#Preview {
    PaywallView()
        .environmentObject(SubscriptionManager.shared)
}
