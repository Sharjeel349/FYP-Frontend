//
//  PsychiatristStudentDetailView.swift
//  FYP
//
//  Clinical detail screen for a stressed student:
//   - Interactive EEG Session Graphs (Stress Ratio + Brainwave Bands + 30s Epoch Timeline)
//   - Flagged Stressed Student Messages
//   - In-Person Meeting Invitation trigger
//

import SwiftUI
import Charts

struct PsychiatristStudentDetailView: View {
    let student: StressedStudentItem
    
    @State private var selectedTab: DetailTab = .eegGraph
    @State private var eegSessions: [StudentEEGSession] = []
    @State private var selectedSessionId: Int? = nil
    @State private var stressedMessages: [StressedMessageItem] = []
    @State private var chartMode: ChartMode = .stressRatio
    @State private var clampArtifacts: Bool = true
    
    @State private var isLoading: Bool = true
    @State private var errorMessage: String? = nil
    @State private var showMeetingSheet: Bool = false
    
    enum DetailTab: String, CaseIterable {
        case eegGraph = "EEG Session Graph"
        case stressedMessages = "Stressed Messages"
    }
    
    enum ChartMode: String, CaseIterable {
        case stressRatio = "Stress Ratio"
        case brainwaves = "Alpha / Beta / Theta"
    }
    
    private let pageBackground = Color(red: 0.95, green: 0.97, blue: 0.98)
    private let clinicalGradient = LinearGradient(
        gradient: Gradient(colors: [
            Color(red: 0.07, green: 0.42, blue: 0.45),
            Color(red: 0.04, green: 0.19, blue: 0.25)
        ]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    private var selectedSession: StudentEEGSession? {
        if let id = selectedSessionId, let match = eegSessions.first(where: { $0.sessionId == id }) {
            return match
        }
        return eegSessions.first
    }
    
    var body: some View {
        ZStack {
            pageBackground.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    studentHeaderCard
                    
                    // Tab Selector
                    Picker("Section", selection: $selectedTab) {
                        ForEach(DetailTab.allCases, id: \.self) { tab in
                            Text(tab.rawValue).tag(tab)
                        }
                    }
                    .pickerStyle(.segmented)
                    
                    if isLoading {
                        VStack(spacing: 12) {
                            ProgressView()
                            Text("Loading student EEG sessions & flagged messages...")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 50)
                    } else if let err = errorMessage {
                        VStack(spacing: 10) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.largeTitle)
                                .foregroundColor(.orange)
                            Text(err)
                                .font(.footnote)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                            Button("Retry") { loadStudentClinicalData() }
                                .buttonStyle(.borderedProminent)
                        }
                        .padding(24)
                    } else {
                        switch selectedTab {
                        case .eegGraph:
                            eegGraphSection
                        case .stressedMessages:
                            stressedMessagesSection
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.top, 10)
                .padding(.bottom, 32)
            }
        }
        .navigationTitle(student.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: { loadStudentClinicalData() }) {
                    Image(systemName: "arrow.clockwise")
                        .foregroundColor(Color(red: 0.07, green: 0.42, blue: 0.45))
                }
            }
        }
        .sheet(isPresented: $showMeetingSheet) {
            PsychiatristMeetingSheet(
                studentId: student.studentId,
                studentName: student.name
            )
        }
        .onAppear {
            loadStudentClinicalData()
        }
    }
    
    // MARK: - Student Header & Meeting Action
    private var studentHeaderCard: some View {
        let badgeColor = StressColorHelper.color(for: student.peakStressLevel)
        
        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                Circle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 48, height: 48)
                    .overlay(
                        Text(String(student.name.prefix(1)).uppercased())
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(student.name)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    Text("\(student.studentId) • Sem \(student.semester) (\(student.sectionCode))")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.85))
                    if let cgpa = student.cgpa {
                        Text(String(format: "CGPA: %.2f • Last Stress: %@", cgpa, student.latestStressTimeAgo))
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.75))
                    }
                }
                
                Spacer()
                
                Text(student.peakStressLevel)
                    .font(.caption2)
                    .fontWeight(.bold)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(badgeColor)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
            
            HStack(spacing: 10) {
                miniStatPill(icon: "waveform.path.ecg", label: "EEG Stress", value: "\(student.eegStressCount)")
                miniStatPill(icon: "bubble.left.and.exclamationmark.bubble.right.fill", label: "Flagged Msgs", value: "\(student.chatStressCount)")
                miniStatPill(icon: "chart.xyaxis.line", label: "EEG Sessions", value: "\(student.eegSessionsCount)")
            }
            
            Button(action: { showMeetingSheet = true }) {
                HStack(spacing: 8) {
                    Image(systemName: "calendar.badge.plus")
                        .font(.subheadline)
                    Text("Notify Student for In-Person Meeting")
                        .font(.subheadline)
                        .fontWeight(.bold)
                }
                .foregroundColor(Color(red: 0.04, green: 0.19, blue: 0.25))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.white)
                .cornerRadius(12)
            }
        }
        .padding(16)
        .background(clinicalGradient)
        .cornerRadius(18)
        .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 4)
    }
    
    private func miniStatPill(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.white.opacity(0.85))
            VStack(alignment: .leading, spacing: 1) {
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                Text(label)
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.75))
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.14))
        .cornerRadius(10)
    }
    
    // MARK: - Tab 1: EEG Session Graph
    private var eegGraphSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            if eegSessions.isEmpty {
                emptyStateCard(
                    icon: "waveform.path.ecg",
                    title: "No EEG Sessions Recorded",
                    subtitle: "EEG headband time-series data for this student will appear here once recorded."
                )
            } else {
                // Session Picker
                VStack(alignment: .leading, spacing: 8) {
                    Text("Select EEG Session")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(eegSessions) { sess in
                                let isSelected = (selectedSession?.sessionId == sess.sessionId)
                                let domColor = StressColorHelper.color(for: sess.dominantState)
                                
                                Button(action: { selectedSessionId = sess.sessionId }) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack(spacing: 6) {
                                            Text("Session #\(sess.sessionId)")
                                                .font(.caption)
                                                .fontWeight(.bold)
                                            Circle()
                                                .fill(domColor)
                                                .frame(width: 8, height: 8)
                                        }
                                        Text(StressColorHelper.shortDate(from: sess.startTime))
                                            .font(.caption2)
                                            .opacity(0.8)
                                        Text("\(sess.stressPoints) stress pts • \(sess.dominantState)")
                                            .font(.system(size: 10, weight: .semibold))
                                            .foregroundColor(isSelected ? .white.opacity(0.9) : domColor)
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 9)
                                    .background(isSelected ? Color(red: 0.07, green: 0.42, blue: 0.45) : Color.white)
                                    .foregroundColor(isSelected ? .white : .primary)
                                    .cornerRadius(12)
                                    .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                                }
                            }
                        }
                    }
                }
                
                if let session = selectedSession {
                    // Chart Mode Toggle + Artifact Cap Toggle
                    VStack(alignment: .leading, spacing: 12) {
                        Picker("Graph Mode", selection: $chartMode) {
                            ForEach(ChartMode.allCases, id: \.self) { mode in
                                Text(mode.rawValue).tag(mode)
                            }
                        }
                        .pickerStyle(.segmented)
                        
                        if chartMode == .stressRatio {
                            stressRatioChartCard(session: session)
                        } else {
                            brainwaveBandsChartCard(session: session)
                        }
                        
                        // Session KPI Grid
                        sessionMetricsRow(session: session)
                        
                        // 30-Second Epoch Timeline
                        if !session.epochStates.isEmpty {
                            epochTimelineCard(epochs: session.epochStates)
                        }
                    }
                }
            }
        }
    }
    
    private func stressRatioChartCard(session: StudentEEGSession) -> some View {
        let capLimit = 5.0
        let rawMax = session.dataPoints.map { $0.ratio }.max() ?? 3.5
        let yUpper = clampArtifacts ? max(3.6, min(rawMax * 1.1, capLimit)) : max(3.6, rawMax * 1.1)
        
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("EEG Stress Ratio Timeline")
                        .font(.headline)
                        .fontWeight(.bold)
                    Text("Beta / (Alpha + Theta) • \(session.totalPoints) samples")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                Spacer()
                if rawMax > capLimit {
                    Button(action: { clampArtifacts.toggle() }) {
                        Text(clampArtifacts ? "Cap 5.0" : "Full Scale")
                            .font(.caption2)
                            .fontWeight(.semibold)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color(red: 0.07, green: 0.42, blue: 0.45).opacity(0.12))
                            .foregroundColor(Color(red: 0.07, green: 0.42, blue: 0.45))
                            .cornerRadius(6)
                    }
                }
            }
            
            if session.dataPoints.isEmpty {
                Text("No plotted samples available for this session.")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .padding(.vertical, 30)
            } else {
                Chart {
                    // Threshold Reference Lines
                    RuleMark(y: .value("Severe", 3.0))
                        .foregroundStyle(Color.red.opacity(0.55))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        .annotation(position: .top, alignment: .trailing) {
                            Text("Severe (3.0)")
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundColor(.red)
                        }
                    
                    RuleMark(y: .value("Moderate", 2.4))
                        .foregroundStyle(Color.orange.opacity(0.55))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        .annotation(position: .top, alignment: .trailing) {
                            Text("Moderate (2.4)")
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundColor(.orange)
                        }
                    
                    RuleMark(y: .value("Mild", 1.65))
                        .foregroundStyle(Color(red: 0.92, green: 0.68, blue: 0.08).opacity(0.65))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        .annotation(position: .top, alignment: .trailing) {
                            Text("Mild (1.65)")
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundColor(Color(red: 0.85, green: 0.58, blue: 0.0))
                        }
                    
                    ForEach(Array(session.dataPoints.enumerated()), id: \.element.id) { index, pt in
                        let plottedY = clampArtifacts ? min(pt.ratio, capLimit) : pt.ratio
                        
                        AreaMark(
                            x: .value("Sample", index),
                            y: .value("Ratio", plottedY)
                        )
                        .interpolationMethod(.catmullRom)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.90, green: 0.22, blue: 0.25).opacity(0.28),
                                    Color(red: 0.07, green: 0.42, blue: 0.45).opacity(0.04)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        
                        LineMark(
                            x: .value("Sample", index),
                            y: .value("Ratio", plottedY)
                        )
                        .interpolationMethod(.catmullRom)
                        .lineStyle(StrokeStyle(lineWidth: 2))
                        .foregroundStyle(Color(red: 0.07, green: 0.42, blue: 0.45))
                        
                        if pt.ratio >= 1.65 {
                            PointMark(
                                x: .value("Sample", index),
                                y: .value("Ratio", plottedY)
                            )
                            .symbolSize(18)
                            .foregroundStyle(StressColorHelper.color(for: pt.mindState))
                        }
                    }
                }
                .chartYScale(domain: 0...yUpper)
                .chartXAxis(.hidden)
                .frame(height: 230)
                
                // Legend
                HStack(spacing: 12) {
                    legendDot(color: StressColorHelper.color(for: "Calm"), label: "Calm <0.75")
                    legendDot(color: StressColorHelper.color(for: "Mild Stress"), label: "Mild ≥1.65")
                    legendDot(color: StressColorHelper.color(for: "Moderate Stress"), label: "Mod ≥2.40")
                    legendDot(color: StressColorHelper.color(for: "Severe Stress"), label: "Severe ≥3.0")
                }
                .padding(.top, 4)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
    }
    
    private func brainwaveBandsChartCard(session: StudentEEGSession) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Brainwave Power Bands (Alpha / Beta / Theta)")
                .font(.headline)
                .fontWeight(.bold)
            Text("Relative spectral power across session")
                .font(.caption)
                .foregroundColor(.gray)
            
            if session.dataPoints.allSatisfy({ $0.alphaPower == 0 && $0.betaPower == 0 && $0.thetaPower == 0 }) {
                Text("Raw Alpha/Beta/Theta band powers were not stored for this legacy session.")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .padding(.vertical, 30)
            } else {
                Chart {
                    ForEach(Array(session.dataPoints.enumerated()), id: \.element.id) { index, pt in
                        LineMark(
                            x: .value("Sample", index),
                            y: .value("Power", pt.betaPower),
                            series: .value("Band", "Beta")
                        )
                        .foregroundStyle(.red)
                        
                        LineMark(
                            x: .value("Sample", index),
                            y: .value("Power", pt.alphaPower),
                            series: .value("Band", "Alpha")
                        )
                        .foregroundStyle(.green)
                        
                        LineMark(
                            x: .value("Sample", index),
                            y: .value("Power", pt.thetaPower),
                            series: .value("Band", "Theta")
                        )
                        .foregroundStyle(.blue)
                    }
                }
                .chartXAxis(.hidden)
                .frame(height: 220)
                
                HStack(spacing: 16) {
                    legendDot(color: .red, label: "Beta (Stress/Focus)")
                    legendDot(color: .green, label: "Alpha (Calm)")
                    legendDot(color: .blue, label: "Theta (Drowsy)")
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
    }
    
    private func sessionMetricsRow(session: StudentEEGSession) -> some View {
        HStack(spacing: 10) {
            metricTile(title: "Avg Ratio", value: String(format: "%.2f", session.avgRatio), color: Color(red: 0.07, green: 0.42, blue: 0.45))
            metricTile(title: "Peak Ratio", value: String(format: "%.2f", session.peakRatio), color: .red)
            metricTile(title: "Stress Pts", value: "\(session.stressPoints)", color: .orange)
            metricTile(title: "Dominant", value: session.dominantState, color: StressColorHelper.color(for: session.dominantState))
        }
    }
    
    private func metricTile(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(title)
                .font(.system(size: 10))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .padding(.horizontal, 6)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
    }
    
    private func epochTimelineCard(epochs: [EEGEpochState]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("30-Second Epoch Mind States")
                    .font(.subheadline)
                    .fontWeight(.bold)
                Spacer()
                Text("\(epochs.count) epochs")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(epochs.enumerated()), id: \.element.id) { idx, ep in
                        let c = StressColorHelper.color(for: ep.mindState)
                        VStack(spacing: 3) {
                            Text("#\(idx + 1)")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(.gray)
                            Text(ep.mindState)
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .foregroundColor(c)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(c.opacity(0.12))
                        .cornerRadius(8)
                    }
                }
            }
        }
        .padding(14)
        .background(Color.white)
        .cornerRadius(14)
        .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
    }
    
    // MARK: - Tab 2: Stressed Messages
    private var stressedMessagesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Flagged Stressed Student Messages")
                    .font(.subheadline)
                    .fontWeight(.bold)
                Spacer()
                Text("\(stressedMessages.count) flagged")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            if stressedMessages.isEmpty {
                emptyStateCard(
                    icon: "bubble.left.and.exclamationmark.bubble.right",
                    title: "No Flagged Stressed Messages",
                    subtitle: "This student's stress was detected from EEG telemetry rather than chat messages."
                )
            } else {
                ForEach(stressedMessages) { msg in
                    let badgeColor = StressColorHelper.color(for: msg.emotion)
                    
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            HStack(spacing: 5) {
                                Image(systemName: "exclamationmark.circle.fill")
                                    .font(.caption)
                                Text(msg.emotion)
                                    .font(.caption2)
                                    .fontWeight(.bold)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(badgeColor.opacity(0.14))
                            .foregroundColor(badgeColor)
                            .cornerRadius(6)
                            
                            Spacer()
                            
                            Text(msg.timeAgo)
                                .font(.caption2)
                                .foregroundColor(.gray)
                        }
                        
                        Text(msg.messageText)
                            .font(.body)
                            .foregroundColor(.primary)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        HStack {
                            Image(systemName: "text.bubble")
                                .font(.caption2)
                                .foregroundColor(.gray)
                            Text("\(msg.sessionTitle) • Session #\(msg.sessionId)")
                                .font(.caption2)
                                .foregroundColor(.gray)
                            Spacer()
                            Text(StressColorHelper.shortDate(from: msg.timestamp))
                                .font(.caption2)
                                .foregroundColor(.gray)
                        }
                    }
                    .padding(14)
                    .background(Color.white)
                    .cornerRadius(14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(badgeColor.opacity(0.25), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
                }
            }
        }
    }
    
    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 7, height: 7)
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(.gray)
        }
    }
    
    private func emptyStateCard(icon: String, title: String, subtitle: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 36))
                .foregroundColor(.gray.opacity(0.6))
            Text(title)
                .font(.headline)
            Text(subtitle)
                .font(.caption)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(32)
        .background(Color.white)
        .cornerRadius(16)
    }
    
    private func loadStudentClinicalData() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                async let sessionsTask = PsychiatristService.shared.fetchStudentEEGSessions(studentId: student.studentId)
                async let messagesTask = PsychiatristService.shared.fetchStudentStressedMessages(studentId: student.studentId)
                
                let (sessions, messages) = try await (sessionsTask, messagesTask)
                await MainActor.run {
                    self.eegSessions = sessions
                    if self.selectedSessionId == nil {
                        self.selectedSessionId = sessions.first?.sessionId
                    }
                    self.stressedMessages = messages
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.isLoading = false
                    self.errorMessage = "Could not load clinical telemetry: \(error.localizedDescription)"
                }
            }
        }
    }
}
