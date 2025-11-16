//
//  CloudKitExampleView.swift
//  Startup
//
//  Created by Jeremy Lee on 11/14/25.
//
//  Example SwiftUI view demonstrating CloudKit integration
//  This is a reference implementation - adapt for your specific needs
//

import SwiftUI
import CloudKit

struct CloudKitExampleView: View {
    @StateObject private var viewModel = CloudKitViewModel()
    @State private var showAddCoinsSheet = false
    @State private var coinsToAdd: String = ""

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // iCloud Status
                    statusSection

                    if viewModel.iCloudAvailable {
                        // User Info
                        if let user = viewModel.currentUser {
                            userInfoSection(user: user)
                        }

                        // Challenges Section
                        challengesSection

                        // Transactions Section
                        transactionsSection

                        // Screen Time Section
                        screenTimeSection
                    }

                    // Error Display
                    if let error = viewModel.errorMessage {
                        errorSection(error: error)
                    }
                }
                .padding()
            }
            .navigationTitle("CloudKit Demo")
            .sheet(isPresented: $showAddCoinsSheet) {
                addCoinsSheet
            }
        }
    }

    // MARK: - Status Section
    private var statusSection: some View {
        CardView {
            HStack {
                Image(systemName: viewModel.iCloudAvailable ? "checkmark.icloud.fill" : "xmark.icloud.fill")
                    .font(.system(size: 24))
                    .foregroundColor(viewModel.iCloudAvailable ? .green : .red)

                VStack(alignment: .leading) {
                    Text("iCloud Status")
                        .font(.headline)
                    Text(viewModel.iCloudAvailable ? "Connected" : "Not Available")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                if viewModel.isLoading {
                    ProgressView()
                }
            }
        }
    }

    // MARK: - User Info Section
    private func userInfoSection(user: ZFUser) -> some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                Text("User Profile")
                    .font(.headline)

                HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "person.fill")
                            Text(user.displayName)
                        }

                        HStack {
                            Image(systemName: "dollarsign.circle.fill")
                            Text("\(user.coins) coins")
                        }

                        HStack {
                            Image(systemName: "flame.fill")
                            Text("\(user.streak) day streak")
                        }
                    }

                    Spacer()

                    Button(action: {
                        showAddCoinsSheet = true
                    }) {
                        Text("Add Coins")
                            .font(.caption)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.appMediumGreen)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                }
            }
        }
    }

    // MARK: - Challenges Section
    private var challengesSection: some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Challenges")
                        .font(.headline)

                    Spacer()

                    Button(action: {
                        Task {
                            await viewModel.loadChallenges()
                        }
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                }

                if viewModel.challenges.isEmpty {
                    Text("No challenges yet")
                        .foregroundColor(.secondary)
                        .font(.caption)
                } else {
                    ForEach(viewModel.challenges.prefix(3), id: \.recordID) { challenge in
                        challengeRow(challenge: challenge)
                    }
                }
            }
        }
    }

    private func challengeRow(challenge: ZFChallenge) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(challenge.title)
                    .font(.subheadline)
                    .fontWeight(.medium)

                Text("\(challenge.reward) coins")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            if challenge.completed == .pending {
                Button("Complete") {
                    Task {
                        await viewModel.completeChallenge(recordID: challenge.recordID)
                    }
                }
                .font(.caption)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.green)
                .foregroundColor(.white)
                .cornerRadius(6)
            } else {
                Image(systemName: challenge.completed == .completed ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundColor(challenge.completed == .completed ? .green : .red)
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Transactions Section
    private var transactionsSection: some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Recent Transactions")
                        .font(.headline)

                    Spacer()

                    Button(action: {
                        Task {
                            await viewModel.loadTransactions()
                        }
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                }

                if viewModel.transactions.isEmpty {
                    Text("No transactions yet")
                        .foregroundColor(.secondary)
                        .font(.caption)
                } else {
                    ForEach(viewModel.transactions.prefix(5), id: \.recordID) { transaction in
                        transactionRow(transaction: transaction)
                    }
                }
            }
        }
    }

    private func transactionRow(transaction: ZFTransaction) -> some View {
        HStack {
            Image(systemName: transaction.transactionType == .earn ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
                .foregroundColor(transaction.transactionType == .earn ? .green : .red)

            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.itemName)
                    .font(.subheadline)

                Text(transaction.createdAt, style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Text("\(transaction.transactionType == .earn ? "+" : "-")\(transaction.amount)")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(transaction.transactionType == .earn ? .green : .red)
        }
        .padding(.vertical, 4)
    }

    // MARK: - Screen Time Section
    private var screenTimeSection: some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Screen Time Today")
                        .font(.headline)

                    Spacer()

                    Button(action: {
                        Task {
                            await viewModel.loadScreenTimeData()
                        }
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                }

                if viewModel.screenTimeData.isEmpty {
                    Text("No screen time data")
                        .foregroundColor(.secondary)
                        .font(.caption)
                } else {
                    ForEach(viewModel.screenTimeData, id: \.recordID) { screenTime in
                        screenTimeRow(screenTime: screenTime)
                    }
                }
            }
        }
    }

    private func screenTimeRow(screenTime: ZFScreenTime) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(screenTime.appName)
                    .font(.subheadline)
                    .fontWeight(.medium)

                Spacer()

                Text("\(screenTime.timeUsedMinutes) / \(screenTime.limitMinutes) min")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            ProgressBar(
                progress: screenTime.progress,
                height: 6,
                foregroundColor: screenTime.timeUsedMinutes > screenTime.limitMinutes ? .red : .appMediumGreen
            )
        }
        .padding(.vertical, 4)
    }

    // MARK: - Error Section
    private func errorSection(error: String) -> some View {
        CardView {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.red)

                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)

                Spacer()

                Button("Dismiss") {
                    viewModel.clearError()
                }
                .font(.caption)
            }
        }
    }

    // MARK: - Add Coins Sheet
    private var addCoinsSheet: some View {
        NavigationView {
            Form {
                Section(header: Text("Add Coins")) {
                    TextField("Amount", text: $coinsToAdd)
                        .keyboardType(.numberPad)

                    Button("Add") {
                        if let amount = Int(coinsToAdd) {
                            Task {
                                await viewModel.addCoins(amount, itemName: "Manual Add")
                                showAddCoinsSheet = false
                                coinsToAdd = ""
                            }
                        }
                    }
                    .disabled(coinsToAdd.isEmpty)
                }
            }
            .navigationTitle("Add Coins")
            .navigationBarItems(trailing: Button("Cancel") {
                showAddCoinsSheet = false
                coinsToAdd = ""
            })
        }
    }
}

#Preview {
    CloudKitExampleView()
}
