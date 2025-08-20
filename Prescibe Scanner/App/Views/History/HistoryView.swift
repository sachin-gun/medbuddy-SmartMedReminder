import SwiftUI

struct HistoryView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Prescription.completedDate, ascending: false)],
        predicate: NSPredicate(format: "isCompleted == YES"),
        animation: .default)
    private var completedPrescriptions: FetchedResults<Prescription>
    
    var body: some View {
        NavigationStack {
            List {
                if completedPrescriptions.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 48))
                            .foregroundColor(.secondary)
                        Text("No completed prescriptions yet.")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Your completed prescriptions will appear here")
                            .font(.subheadline)
                            .foregroundColor(.secondary.opacity(0.8))
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(completedPrescriptions, id: \.id) { prescription in
                        HistoryItemView(prescription: prescription)
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 2)
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("History")
            .background(Color(.systemGroupedBackground))
        }
    }
}

struct HistoryItemView: View {
    let prescription: Prescription
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            // Status Icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.green.opacity(0.2), .green.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 50, height: 50)
                    .overlay(
                        Circle()
                            .stroke(Color.green.opacity(0.3), lineWidth: 1)
                    )
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(.green)
            }
            
            // Content
            VStack(alignment: .leading, spacing: 6) {
                Text(prescription.name ?? "No Name")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(1)
                
                if let dosage = prescription.dosage, !dosage.isEmpty {
                    Text(dosage)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                if let date = prescription.completedDate {
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary.opacity(0.7))
                        
                        Text(date, style: .date)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.secondary.opacity(0.8))
                        
                        Text("•")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary.opacity(0.6))
                        
                        Image(systemName: "clock")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary.opacity(0.7))
                        
                        Text(date, style: .time)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.secondary.opacity(0.8))
                    }
                }
            }
            
            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(
                    color: Color.black.opacity(0.08),
                    radius: 8,
                    x: 0,
                    y: 2
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color(.systemGray5), lineWidth: 0.5)
        )
    }
}

// MARK: - History View Previews
#Preview("History View - Empty") {
    HistoryView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

#Preview("History View - With Data") {
    HistoryView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
        .onAppear {
            // Add some sample completed prescriptions
            let context = PersistenceController.preview.container.viewContext
            let prescription = Prescription(context: context)
            prescription.id = UUID()
            prescription.name = "Aspirin"
            prescription.dosage = "100mg daily"
            prescription.isCompleted = true
            prescription.completedDate = Date()
            
            let prescription2 = Prescription(context: context)
            prescription2.id = UUID()
            prescription2.name = "Vitamin D"
            prescription2.dosage = "1000 IU daily"
            prescription2.isCompleted = true
            prescription2.completedDate = Date().addingTimeInterval(-86400) // Yesterday
            
            try? context.save()
        }
} // History tracking for prescriptions
// Search and filter functionality
