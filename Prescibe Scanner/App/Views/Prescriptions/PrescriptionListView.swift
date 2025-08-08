import SwiftUI
import AVFoundation
import Vision

struct PrescriptionListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Prescription.schedule, ascending: true)],
        animation: .default)
    private var prescriptions: FetchedResults<Prescription>
    
    @State private var showingAdd = false
    @State private var editingPrescription: Prescription? = nil
    @State private var searchText = ""
    @State private var selectedFilter: PrescriptionFilter = .all
    @State private var showingFilters = false
    
    var filteredPrescriptions: [Prescription] {
        let filtered = prescriptions.filter { prescription in
            let matchesSearch = searchText.isEmpty || 
                (prescription.name?.localizedCaseInsensitiveContains(searchText) == true) ||
                (prescription.dosage?.localizedCaseInsensitiveContains(searchText) == true) ||
                (prescription.notes?.localizedCaseInsensitiveContains(searchText) == true)
            
            let matchesFilter = selectedFilter.matches(prescription)
            
            return matchesSearch && matchesFilter
        }
        
        return filtered.sorted { ($0.schedule ?? .distantPast) < ($1.schedule ?? .distantPast) }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search and Filter Bar
                VStack(spacing: 12) {
                    // Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                            .font(.system(size: 16, weight: .medium))
                        
                        TextField("Search prescriptions...", text: $searchText)
                            .textFieldStyle(PlainTextFieldStyle())
                        
                        if !searchText.isEmpty {
                            Button(action: { searchText = "" }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.secondary)
                                    .font(.system(size: 16))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    // Filter Chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(PrescriptionFilter.allCases, id: \.self) { filter in
                                FilterChip(
                                    title: filter.displayName,
                                    isSelected: selectedFilter == filter,
                                    count: filter.count(for: prescriptions)
                                ) {
                                    selectedFilter = filter
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(.systemBackground))
                
                // Prescriptions List
                if filteredPrescriptions.isEmpty {
                    EmptyStateView(searchText: searchText, selectedFilter: selectedFilter)
                } else {
                    List {
                        ForEach(filteredPrescriptions, id: \.id) { prescription in
                            PrescriptionRowView(prescription: prescription) {
                                editingPrescription = prescription
                            }
                        }
                        .onDelete(perform: deletePrescriptions)
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Prescriptions")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAdd = true }) {
                        Label("Add", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddPrescriptionView()
            }
            .sheet(item: $editingPrescription) { prescription in
                AddPrescriptionView(prescription: prescription)
            }
        }
    }
    
    private func deletePrescriptions(offsets: IndexSet) {
        withAnimation {
            offsets.map { filteredPrescriptions[$0] }.forEach { prescription in
                NotificationManager.shared.cancelNotification(for: prescription)
                viewContext.delete(prescription)
            }
            do {
                try viewContext.save()
            } catch {
                // Handle error
            }
        }
    }
}

// MARK: - Prescription Filter
enum PrescriptionFilter: CaseIterable {
    case all
    case active
    case completed
    case delayed
    case upcoming
    
    var displayName: String {
        switch self {
        case .all: return "All"
        case .active: return "Active"
        case .completed: return "Completed"
        case .delayed: return "Delayed"
        case .upcoming: return "Upcoming"
        }
    }
    
    func matches(_ prescription: Prescription) -> Bool {
        let now = Date()
        switch self {
        case .all:
            return true
        case .active:
            return prescription.isActive && !prescription.isCompleted
        case .completed:
            return prescription.isCompleted
        case .delayed:
            return prescription.isActive && !prescription.isCompleted && (prescription.schedule ?? now) < now
        case .upcoming:
            return prescription.isActive && !prescription.isCompleted && (prescription.schedule ?? now) > now
        }
    }
    
    func count(for prescriptions: FetchedResults<Prescription>) -> Int {
        prescriptions.filter { matches($0) }.count
    }
}

// MARK: - Filter Chip
struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let count: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(isSelected ? .white : .primary)
                
                Text("(\(count))")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(isSelected ? .white.opacity(0.8) : .secondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isSelected ? Color.blue : Color(.systemGray6))
            .cornerRadius(16)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Prescription Row View
struct PrescriptionRowView: View {
    let prescription: Prescription
    let onTap: () -> Void
    
    var statusColor: Color {
        if prescription.isCompleted {
            return .green
        } else if let schedule = prescription.schedule, schedule < Date() {
            return .orange
        } else {
            return .blue
        }
    }
    
    var statusIcon: String {
        if prescription.isCompleted {
            return "checkmark.seal.fill"
        } else if let schedule = prescription.schedule, schedule < Date() {
            return "exclamationmark.triangle.fill"
        } else {
            return "clock.fill"
        }
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Status Icon
                ZStack {
                    Circle()
                        .fill(statusColor.opacity(0.15))
                        .frame(width: 40, height: 40)
                    Image(systemName: statusIcon)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(statusColor)
                }
                
                // Prescription Details
                VStack(alignment: .leading, spacing: 4) {
                    Text(prescription.name ?? "No Name")
                        .font(.headline)
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    Text(prescription.dosage ?? "")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                    
                    if let schedule = prescription.schedule {
                        HStack(spacing: 4) {
                            Image(systemName: "calendar")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(schedule, style: .date)
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(schedule, style: .time)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Spacer()
                
                // Status Indicator
                VStack(alignment: .trailing, spacing: 4) {
                    if prescription.isActive && !prescription.isCompleted {
                        Text("Active")
                            .font(.caption)
                            .foregroundColor(.green)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.green.opacity(0.1))
                            .cornerRadius(8)
                    } else if prescription.isCompleted {
                        Text("Completed")
                            .font(.caption)
                            .foregroundColor(.green)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.green.opacity(0.1))
                            .cornerRadius(8)
                    }
                    
                    if prescription.repeatDays > 0 || prescription.repeatHours > 0 {
                        Text("Repeating")
                            .font(.caption)
                            .foregroundColor(.blue)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
            }
            .padding(.vertical, 8)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Empty State View
struct EmptyStateView: View {
    let searchText: String
    let selectedFilter: PrescriptionFilter
    
    var message: String {
        if !searchText.isEmpty {
            return "No prescriptions found for '\(searchText)'"
        } else {
            switch selectedFilter {
            case .all:
                return "No prescriptions yet"
            case .active:
                return "No active prescriptions"
            case .completed:
                return "No completed prescriptions"
            case .delayed:
                return "No delayed prescriptions"
            case .upcoming:
                return "No upcoming prescriptions"
            }
        }
    }
    
    var icon: String {
        if !searchText.isEmpty {
            return "magnifyingglass"
        } else {
            switch selectedFilter {
            case .all:
                return "pills"
            case .active:
                return "checkmark.circle"
            case .completed:
                return "checkmark.seal"
            case .delayed:
                return "exclamationmark.triangle"
            case .upcoming:
                return "clock"
            }
        }
    }
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            
            Text(message)
                .font(.headline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            if searchText.isEmpty && selectedFilter == .all {
                Text("Tap the + button to add your first prescription")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
}

struct AddPrescriptionView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    var prescription: Prescription?
    
    @State private var name = ""
    @State private var dosage = ""
    @State private var schedule = Date()
    @State private var notes = ""
    @State private var isActive = true
    @State private var repeatDays: Int16 = 0
    @State private var repeatHours: Int16 = 0
    @State private var showingScanName = false
    
    init(prescription: Prescription? = nil) {
        self.prescription = prescription
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Prescription Details")) {
                    HStack {
                        TextField("Name", text: $name)
                        
                        Button(action: { showingScanName = true }) {
                            Image(systemName: "doc.text.viewfinder")
                                .foregroundColor(.blue)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    TextField("Dosage", text: $dosage)
                    DatePicker("Schedule", selection: $schedule, displayedComponents: [.date, .hourAndMinute])
                    TextField("Notes", text: $notes)
                    Toggle("Active", isOn: $isActive)
                }
                Section(header: Text("Repeat Interval")) {
                    Stepper(value: $repeatDays, in: 0...365) {
                        Text("Repeat every \(repeatDays) day(s)")
                    }
                    Stepper(value: $repeatHours, in: 0...23) {
                        Text("Repeat every \(repeatHours) hour(s)")
                    }
                }
                if prescription != nil {
                    Section {
                        Button(action: addToCalendar) {
                            Label("Add to Calendar", systemImage: "calendar.badge.plus")
                        }
                    }
                }
            }
            .navigationTitle(prescription == nil ? "Add Prescription" : "Edit Prescription")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { savePrescription() }
                        .disabled(name.isEmpty || dosage.isEmpty)
                }
            }
            .onAppear {
                if let prescription = prescription {
                    name = prescription.name ?? ""
                    dosage = prescription.dosage ?? ""
                    schedule = prescription.schedule ?? Date()
                    notes = prescription.notes ?? ""
                    isActive = prescription.isActive
                    repeatDays = prescription.repeatDays
                    repeatHours = prescription.repeatHours
                }
            }
            .sheet(isPresented: $showingScanName) {
                ScanNameView(scannedName: $name)
            }
        }
    }
    
    private func savePrescription() {
        let target = prescription ?? Prescription(context: viewContext)
        if prescription == nil {
            target.id = UUID()
        } else {
            NotificationManager.shared.cancelNotification(for: target)
        }
        target.name = name
        target.dosage = dosage
        target.schedule = schedule
        target.notes = notes.isEmpty ? nil : notes
        target.isActive = isActive
        target.repeatDays = repeatDays
        target.repeatHours = repeatHours
        do {
            try viewContext.save()
            NotificationManager.shared.scheduleNotification(for: target)
            dismiss()
        } catch {
            // Handle error
        }
    }
    
    private func addToCalendar() {
        guard let prescription = prescription else { return }
        CalendarManager.shared.addEvent(for: prescription) { success in
            // Optionally show a confirmation
        }
    }
}

// MARK: - Scan Name View
struct ScanNameView: View {
    @Binding var scannedName: String
    @Environment(\.dismiss) private var dismiss
    @StateObject private var scanner = TextScanner()
    @State private var isScanning = false
    @State private var showingPermissionAlert = false
    
    var body: some View {
        ZStack {
            // Camera View
            CameraView(scanner: scanner)
                .ignoresSafeArea()
            
            // Overlay
            VStack {
                // Top Bar
                HStack {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.black.opacity(0.6))
                    .cornerRadius(20)
                    
                    Spacer()
                    
                    if isScanning {
                        HStack(spacing: 8) {
                            ProgressView()
                                .scaleEffect(0.8)
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            Text("Scanning...")
                                .font(.caption)
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.black.opacity(0.6))
                        .cornerRadius(20)
                    }
                }
                .padding()
                
                Spacer()
                
                // Instructions
                VStack(spacing: 12) {
                    Text("Scan Prescription Name")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    
                    Text("Point camera at the prescription name or medication label")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 40)
                
                Spacer()
                
                // Scanning animation (simplified)
                if isScanning {
                    Rectangle()
                        .fill(Color.blue.opacity(0.3))
                        .frame(width: 300, height: 2)
                        .animation(
                            Animation.linear(duration: 2)
                                .repeatForever(autoreverses: true),
                            value: isScanning
                        )
                }
                
                Spacer()
                
                // Scan Button
                Button(action: {
                    isScanning = true
                    scanner.startScanning { text in
                        DispatchQueue.main.async {
                            isScanning = false
                            scannedName = text
                            dismiss()
                        }
                    }
                }) {
                    HStack(spacing: 12) {
                        Image(systemName: "doc.text.viewfinder")
                            .font(.system(size: 18, weight: .semibold))
                        Text("Scan Name")
                            .font(.system(size: 18, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(width: 200, height: 50)
                    .background(Color.blue)
                    .cornerRadius(25)
                    .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .disabled(isScanning)
                .opacity(isScanning ? 0.6 : 1.0)
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            if !scanner.checkPermissions() {
                showingPermissionAlert = true
            }
        }
        .alert("Camera Permission Required", isPresented: $showingPermissionAlert) {
            Button("Settings") {
                if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(settingsUrl)
                }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Camera access is required to scan prescription names. Please enable camera access in Settings.")
        }
    }
}

// MARK: - Camera Scanner View
struct CameraScannerView: View {
    @Binding var scannedText: String
    @Environment(\.dismiss) private var dismiss
    @StateObject private var scanner = TextScanner()
    @State private var isScanning = false
    @State private var showingPermissionAlert = false
    
    var body: some View {
        ZStack {
            // Camera View
            CameraView(scanner: scanner)
                .ignoresSafeArea()
            
            // Overlay
            VStack {
                // Top Bar
                HStack {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.black.opacity(0.6))
                    .cornerRadius(20)
                    
                    Spacer()
                    
                    if isScanning {
                        HStack(spacing: 8) {
                            ProgressView()
                                .scaleEffect(0.8)
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            Text("Scanning...")
                                .font(.caption)
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.black.opacity(0.6))
                        .cornerRadius(20)
                    }
                }
                .padding()
                
                Spacer()
                
                // Scanning animation (simplified)
                if isScanning {
                    Rectangle()
                        .fill(Color.blue.opacity(0.3))
                        .frame(width: 300, height: 2)
                        .animation(
                            Animation.linear(duration: 2)
                                .repeatForever(autoreverses: true),
                            value: isScanning
                        )
                }
                
                // Instructions
                VStack(spacing: 8) {
                    Text("Position prescription text within the frame")
                        .font(.headline)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    
                    Text("Ensure good lighting and clear text")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 40)
                .padding(.top, 20)
                
                Spacer()
                
                // Scan Button
                Button(action: {
                    isScanning = true
                    scanner.startScanning { text in
                        DispatchQueue.main.async {
                            isScanning = false
                            scannedText = text
                            dismiss()
                        }
                    }
                }) {
                    HStack(spacing: 12) {
                        Image(systemName: "doc.text.viewfinder")
                            .font(.system(size: 18, weight: .semibold))
                        Text("Scan Text")
                            .font(.system(size: 18, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(width: 200, height: 50)
                    .background(Color.blue)
                    .cornerRadius(25)
                    .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .disabled(isScanning)
                .opacity(isScanning ? 0.6 : 1.0)
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            if !scanner.checkPermissions() {
                showingPermissionAlert = true
            }
        }
        .alert("Camera Permission Required", isPresented: $showingPermissionAlert) {
            Button("Settings") {
                if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(settingsUrl)
                }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Camera access is required to scan prescriptions. Please enable camera access in Settings.")
        }
    }
}

// MARK: - Camera View
struct CameraView: UIViewRepresentable {
    let scanner: TextScanner
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .black
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        // Setup camera when view appears
        DispatchQueue.main.async {
            self.scanner.setupCamera(on: uiView)
        }
    }
}

// MARK: - Text Scanner
class TextScanner: NSObject, ObservableObject {
    private var captureSession: AVCaptureSession?
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var textRecognitionRequest: VNRecognizeTextRequest?
    private var completionHandler: ((String) -> Void)?
    private var videoDataOutput: AVCaptureVideoDataOutput?
    private var currentFrame: CGImage?
    private weak var currentView: UIView?
    
    override init() {
        super.init()
        setupTextRecognition()
    }
    
    deinit {
        stopCamera()
    }
    
    func checkPermissions() -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            return true
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    print("Camera permission granted: \(granted)")
                }
            }
            return false
        case .denied, .restricted:
            print("Camera access denied or restricted")
            return false
        @unknown default:
            return false
        }
    }
    
    func setupCamera(on view: UIView) {
        print("Setting up camera...")
        
        // Store reference to the view
        currentView = view
        
        // Check camera permission first
        guard AVCaptureDevice.authorizationStatus(for: .video) == .authorized else {
            print("Camera not authorized")
            return
        }
        
        captureSession = AVCaptureSession()
        captureSession?.sessionPreset = .high
        
        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else {
            print("No video capture device available")
            return
        }
        
        let videoInput: AVCaptureDeviceInput
        
        do {
            videoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)
        } catch {
            print("Error creating video input: \(error)")
            return
        }
        
        if (captureSession?.canAddInput(videoInput) == true) {
            captureSession?.addInput(videoInput)
            print("Video input added successfully")
        } else {
            print("Cannot add video input")
            return
        }
        
        // Setup video data output for frame capture
        videoDataOutput = AVCaptureVideoDataOutput()
        videoDataOutput?.setSampleBufferDelegate(self, queue: DispatchQueue.global(qos: .userInitiated))
        
        if let videoDataOutput = videoDataOutput,
           (captureSession?.canAddOutput(videoDataOutput) == true) {
            captureSession?.addOutput(videoDataOutput)
            print("Video data output added successfully")
        } else {
            print("Cannot add video data output")
        }
        
        previewLayer = AVCaptureVideoPreviewLayer(session: captureSession!)
        previewLayer?.frame = view.layer.bounds
        previewLayer?.videoGravity = .resizeAspectFill
        
        view.layer.addSublayer(previewLayer!)
        print("Preview layer added to view")
        
        DispatchQueue.global(qos: .background).async {
            self.captureSession?.startRunning()
            print("Capture session started")
        }
    }
    
    func stopCamera() {
        DispatchQueue.global(qos: .background).async {
            self.captureSession?.stopRunning()
            print("Capture session stopped")
        }
    }
    
    func isCameraRunning() -> Bool {
        return captureSession?.isRunning ?? false
    }
    
    func restartCamera() {
        stopCamera()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // Restart camera after a short delay
            if let view = self.currentView {
                self.setupCamera(on: view)
            }
        }
    }
    
    private func setupTextRecognition() {
        textRecognitionRequest = VNRecognizeTextRequest { [weak self] request, error in
            guard let observations = request.results as? [VNRecognizedTextObservation] else { 
                DispatchQueue.main.async {
                    self?.completionHandler?("No text detected")
                }
                return 
            }
            
            let recognizedStrings = observations.compactMap { observation in
                observation.topCandidates(1).first?.string
            }
            
            DispatchQueue.main.async {
                self?.completionHandler?(recognizedStrings.joined(separator: " "))
            }
        }
        
        textRecognitionRequest?.recognitionLevel = .accurate
        textRecognitionRequest?.usesLanguageCorrection = true
        textRecognitionRequest?.recognitionLanguages = ["en-US"]
    }
    
    func startScanning(completion: @escaping (String) -> Void) {
        completionHandler = completion
        
        guard let currentFrame = currentFrame else {
            completion("No frame available for scanning")
            return
        }
        
        let requestHandler = VNImageRequestHandler(cgImage: currentFrame, options: [:])
        
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try requestHandler.perform([self.textRecognitionRequest!])
            } catch {
                DispatchQueue.main.async {
                    completion("Error scanning text: \(error.localizedDescription)")
                }
            }
        }
    }
}

extension TextScanner: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        
        let ciImage = CIImage(cvImageBuffer: imageBuffer)
        let context = CIContext()
        
        guard let cgImage = context.createCGImage(ciImage, from: ciImage.extent) else { return }
        
        DispatchQueue.main.async {
            self.currentFrame = cgImage
        }
    }
} 

// MARK: - Prescription List Previews
#Preview("Prescription List") {
    PrescriptionListView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

#Preview("Add Prescription View") {
    AddPrescriptionView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

#Preview("Edit Prescription View") {
    AddPrescriptionView(prescription: Prescription.preview)
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

#Preview("Scan Name View") {
    ScanNameView(scannedName: .constant(""))
}

#Preview("Camera Scanner View") {
    CameraScannerView(scannedText: .constant(""))
}

#Preview("Filter Chip - Selected") {
    FilterChip(
        title: "Active",
        isSelected: true,
        count: 5
    ) {}
    .padding()
    .background(Color(.systemGroupedBackground))
}

#Preview("Filter Chip - Unselected") {
    FilterChip(
        title: "All",
        isSelected: false,
        count: 12
    ) {}
    .padding()
    .background(Color(.systemGroupedBackground))
}

#Preview("Prescription Row View") {
    PrescriptionRowView(prescription: Prescription.preview) {}
        .padding()
        .background(Color(.systemGroupedBackground))
}

#Preview("Empty State View") {
    EmptyStateView(searchText: "", selectedFilter: .all)
}

#Preview("Empty State View - Search") {
    EmptyStateView(searchText: "Aspirin", selectedFilter: .all)
}

#Preview("Empty State View - Filter") {
    EmptyStateView(searchText: "", selectedFilter: .delayed)
}
// Prescription scanning functionality
// Integration with camera and OCR
