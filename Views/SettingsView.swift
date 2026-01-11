import SwiftUI
import PhotosUI

struct SettingsView: View {
    @EnvironmentObject var viewModel: ContentViewModel
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @StateObject var notificationManager = NotificationManager.shared
    
    @State private var reminderTime = Date()
    @State private var notificationsEnabled = false
    @State private var userName = "Zen User"
    @State private var selectedItem: PhotosPickerItem?
    @State private var profileImage: Image?
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Profile")) {
                    HStack {
                        PhotosPicker(selection: $selectedItem, matching: .images) {
                            if let profileImage {
                                profileImage
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 60, height: 60)
                                    .clipShape(Circle())
                            } else {
                                Image(systemName: "person.circle.fill")
                                    .resizable()
                                    .frame(width: 60, height: 60)
                                    .foregroundColor(.zenTeal)
                            }
                        }
                        .onChange(of: selectedItem) { newItem in
                            Task {
                                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                    if let uiImage = UIImage(data: data) {
                                        profileImage = Image(uiImage: uiImage)
                                    }
                                }
                            }
                        }
                        
                        TextField("Display Name", text: $userName)
                            .font(.headline)
                    }
                    .padding(.vertical, 8)
                }
                
                Section(header: Text("Subscription")) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(subscriptionManager.isPro ? "ZenMind Pro" : "Free Version")
                                .font(.headline)
                            Text(subscriptionManager.isPro ? "Full access unlocked" : "Limited access")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        if !subscriptionManager.isPro {
                            Button("Upgrade") {
                                Task {
                                    await subscriptionManager.purchasePro()
                                }
                            }
                            .foregroundColor(.zenTeal)
                        }
                    }
                }
                
                Section(header: Text("Notifications")) {
                    Toggle("Daily Reminders", isOn: $notificationsEnabled)
                        .onChange(of: notificationsEnabled) { enabled in
                            if enabled {
                                notificationManager.requestAuthorization()
                            }
                        }
                    
                    if notificationsEnabled {
                        DatePicker("Reminder Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                            .onChange(of: reminderTime) { newTime in
                                notificationManager.scheduleDailyReminder(at: newTime)
                            }
                    }
                }
                
                Section(header: Text("Data")) {
                    Button(action: exportCSV) {
                        Label("Export Mood Data (CSV)", systemImage: "square.and.arrow.up")
                    }
                    .foregroundColor(.zenTeal)
                }
                
                Section {
                    Button("Restore Purchases") {
                        Task {
                            await subscriptionManager.restorePurchases()
                        }
                    }
                    .foregroundColor(.gray)
                }
            }
            .navigationTitle("Settings")
        }
    }
    
    func exportCSV() {
        let header = "Date,Mood,Score,Note\n"
        let rows = viewModel.moodEntries.map { entry in
            "\(entry.date),\(entry.mood.name),\(entry.mood.score),\"\(entry.note)\""
        }.joined(separator: "\n")
        
        let csvString = header + rows
        
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("ZenMind_Mood_Data.csv")
        try? csvString.write(to: url, atomically: true, encoding: .utf8)
        
        let activityVC = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }
}
