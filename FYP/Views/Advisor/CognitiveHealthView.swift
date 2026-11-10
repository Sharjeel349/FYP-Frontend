//
//  CognitiveHealthView.swift
//  FYP
//
//  Student Cognitive Health & EEG Telemetry Screen
//  100% Real Database Telemetry - Pixel-perfect Stitch Design
//

import SwiftUI

struct CognitiveHealthView: View {
    let analytics: CognitiveAnalytics?
    
    @State private var animateChart = false
    @State private var showSentAlert = false
    
    // Stitch Theme Colors
    private let pageBackground = Color(red: 0.96, green: 0.98, blue: 1.0)
    private let cardBackground = Color.white
    private let primaryGradient = LinearGradient(
        gradient: Gradient(colors: [
            Color(red: 0.14, green: 0.36, blue: 0.58), // #245C94
            Color(red: 0.04, green: 0.11, blue: 0.18)  // #0B1C2D
        ]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // Mind State Colors
    private let calmColor = Color(red: 0.06, green: 0.73, blue: 0.51)           // #10B981 (Emerald Green)
    private let focusedColor = Color(red: 0.04, green: 0.71, blue: 0.85)        // #06B6D4 (Cyan / Bright Teal)
    private let neutralColor = Color(red: 0.39, green: 0.45, blue: 0.55)        // #64748B (Slate Neutral)
    private let mildStressColor = Color(red: 0.96, green: 0.75, blue: 0.10)     // #F59E0B (Amber Yellow)
    private let moderateStressColor = Color(red: 0.98, green: 0.55, blue: 0.15) // #FB923C (Orange)
    private let severeStressColor = Color(red: 0.94, green: 0.27, blue: 0.27)   // #EF4444 (Crimson Red)
    private let stressedColor = Color(red: 0.94, green: 0.27, blue: 0.27)
    
    var body: some View {
        ZStack {
            pageBackground.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    
                    // 1. Live EEG Stream Status Banner (DB Data)
                    liveStreamBanner
                    
                    // 2. Mental State Distribution (Donut Chart) Card (DB Data)
                    mentalStateDistributionCard
                    
                    // 3. AI Insight Box (DB Insights)
                    aiAdvisorObservationCard
                    
                    // 4. Recent Advisee Telemetry List (DB Records)
                    recentTelemetrySection
                    
                    // 5. Interactive Quick Triage Trigger Button
                    triageActionButton
                    
                    Spacer(minLength: 24)
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
            }
        }
        .navigationTitle("Student Cognitive Health")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                HStack(spacing: 6) {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(focusedColor)
                            .frame(width: 8, height: 8)
                        Text("LIVE TELEMETRY")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(Color(red: 0.0, green: 0.3, blue: 0.2))
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(red: 0.43, green: 0.98, blue: 0.74).opacity(0.3))
                    .cornerRadius(12)
                }
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.0)) {
                animateChart = true
            }
        }
    }
    
    // MARK: - 1. Live EEG Stream Banner
    private var liveStreamBanner: some View {
        let totalCount = analytics?.totalEvaluations ?? 0
        
        return ZStack {
            primaryGradient
                .cornerRadius(18)
                .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 4)
            
            // Micro Glow Shape
            HStack {
                Spacer()
                Circle()
                    .fill(Color(red: 0.31, green: 0.87, blue: 0.64).opacity(0.15))
                    .frame(width: 140, height: 140)
                    .blur(radius: 20)
                    .offset(x: 20, y: 20)
            }
            .clipped()
            .cornerRadius(18)
            
            HStack(spacing: 12) {
                // Heartbeat ECG Icon with Pulse
                ZStack(alignment: .topTrailing) {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.15))
                        .frame(width: 44, height: 44)
                        .overlay(
                            Image(systemName: "waveform.path.ecg")
                                .font(.system(size: 22, weight: .semibold))
                                .foregroundColor(Color(red: 0.43, green: 0.98, blue: 0.74))
                        )
                    
                    Circle()
                        .fill(Color(red: 0.43, green: 0.98, blue: 0.74))
                        .frame(width: 9, height: 9)
                        .offset(x: 2, y: -2)
                }
                
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text("Live EEG Stream")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("DB SYNC")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(Color(red: 0.43, green: 0.98, blue: 0.74))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color(red: 0.43, green: 0.98, blue: 0.74).opacity(0.2))
                            .cornerRadius(6)
                    }
                    
                    Text("Active • \(totalCount) Sessions Evaluated in Database")
                        .font(.system(size: 12))
                        .foregroundColor(Color(red: 0.82, green: 0.89, blue: 1.0))
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("STATUS")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(Color(red: 0.71, green: 0.83, blue: 1.0))
                    
                    Text(totalCount > 0 ? "LIVE" : "IDLE")
                        .font(.system(size: 15, weight: .heavy))
                        .foregroundColor(Color(red: 0.43, green: 0.98, blue: 0.74))
                }
            }
            .padding(16)
        }
    }
    
    // MARK: - 2. Mental State Distribution (Donut Chart)
    private var mentalStateDistributionCard: some View {
        let percentages = analytics?.mindStatePercentages ?? [:]
        let calmVal = percentages["Calm"] ?? 0.0
        let focusedVal = percentages["Focused"] ?? 0.0
        let neutralVal = percentages["Neutral"] ?? 0.0
        let mildStressVal = percentages["Mild Stress"] ?? 0.0
        let modStressVal = percentages["Moderate Stress"] ?? 0.0
        let severeStressVal = percentages["Severe Stress"] ?? (percentages["Stressed"] ?? 0.0)
        
        let dominant = analytics?.dominantState ?? "Neutral"
        let dominantVal = percentages[dominant] ?? max(calmVal, max(focusedVal, max(neutralVal, max(mildStressVal, max(modStressVal, severeStressVal)))))
        
        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Mental State Distribution")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(red: 0.09, green: 0.11, blue: 0.13))
                    Text("Aggregated real-time cohort telemetry from DB")
                        .font(.system(size: 13))
                        .foregroundColor(Color(red: 0.31, green: 0.38, blue: 0.45))
                }
                Spacer()
                Button(action: {}) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 15))
                        .foregroundColor(.gray)
                        .frame(width: 32, height: 32)
                        .background(Color(red: 0.94, green: 0.95, blue: 0.97))
                        .clipShape(Circle())
                }
            }
            
            // Donut Visualization
            ZStack {
                // Background Track
                Circle()
                    .stroke(Color(red: 0.93, green: 0.96, blue: 0.98), lineWidth: 22)
                    .frame(width: 175, height: 175)
                
                // Segments
                let clmFrac = calmVal / 100.0
                let focFrac = focusedVal / 100.0
                let neuFrac = neutralVal / 100.0
                let mldFrac = mildStressVal / 100.0
                let modFrac = modStressVal / 100.0
                let sevFrac = severeStressVal / 100.0
                
                let p0 = 0.0
                let p1 = p0 + clmFrac
                let p2 = p1 + focFrac
                let p3 = p2 + neuFrac
                let p4 = p3 + mldFrac
                let p5 = p4 + modFrac
                
                // 1. Calm (Emerald Green)
                if clmFrac > 0 {
                    Circle()
                        .trim(from: CGFloat(p0), to: animateChart ? CGFloat(p1) : CGFloat(p0))
                        .stroke(calmColor, style: StrokeStyle(lineWidth: 22, lineCap: .round))
                        .frame(width: 175, height: 175)
                        .rotationEffect(.degrees(-90))
                }
                
                // 2. Focused (Cyan)
                if focFrac > 0 {
                    Circle()
                        .trim(from: CGFloat(p1), to: animateChart ? CGFloat(p2) : CGFloat(p1))
                        .stroke(focusedColor, style: StrokeStyle(lineWidth: 22, lineCap: .round))
                        .frame(width: 175, height: 175)
                        .rotationEffect(.degrees(-90))
                }
                
                // 3. Neutral (Slate)
                if neuFrac > 0 {
                    Circle()
                        .trim(from: CGFloat(p2), to: animateChart ? CGFloat(p3) : CGFloat(p2))
                        .stroke(neutralColor, style: StrokeStyle(lineWidth: 22, lineCap: .round))
                        .frame(width: 175, height: 175)
                        .rotationEffect(.degrees(-90))
                }
                
                // 4. Mild Stress (Amber Yellow)
                if mldFrac > 0 {
                    Circle()
                        .trim(from: CGFloat(p3), to: animateChart ? CGFloat(p4) : CGFloat(p3))
                        .stroke(mildStressColor, style: StrokeStyle(lineWidth: 22, lineCap: .round))
                        .frame(width: 175, height: 175)
                        .rotationEffect(.degrees(-90))
                }
                
                // 5. Moderate Stress (Orange)
                if modFrac > 0 {
                    Circle()
                        .trim(from: CGFloat(p4), to: animateChart ? CGFloat(p5) : CGFloat(p4))
                        .stroke(moderateStressColor, style: StrokeStyle(lineWidth: 22, lineCap: .round))
                        .frame(width: 175, height: 175)
                        .rotationEffect(.degrees(-90))
                }
                
                // 6. Severe Stress (Red)
                if sevFrac > 0 {
                    Circle()
                        .trim(from: CGFloat(p5), to: animateChart ? CGFloat(min(1.0, p5 + sevFrac)) : CGFloat(p5))
                        .stroke(severeStressColor, style: StrokeStyle(lineWidth: 22, lineCap: .round))
                        .frame(width: 175, height: 175)
                        .rotationEffect(.degrees(-90))
                }
                
                // Core Label
                VStack(spacing: 2) {
                    Text(String(format: "%.1f%%", dominantVal))
                        .font(.system(size: 28, weight: .heavy))
                        .foregroundColor(Color(red: 0.09, green: 0.11, blue: 0.13))
                    
                    HStack(spacing: 4) {
                        Circle()
                            .fill(dominantDotColor(dominant: dominant))
                            .frame(width: 6, height: 6)
                        Text("Dominant: \(dominant)")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(Color(red: 0.31, green: 0.38, blue: 0.45))
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            
            // 3x2 Interactive Legend Grid with Real DB Percentages
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                legendTile(title: "Calm", percent: calmVal, color: calmColor)
                legendTile(title: "Focused", percent: focusedVal, color: focusedColor)
                legendTile(title: "Neutral", percent: neutralVal, color: neutralColor)
                legendTile(title: "Mild Stress", percent: mildStressVal, color: mildStressColor)
                legendTile(title: "Mod Stress", percent: modStressVal, color: moderateStressColor)
                legendTile(title: "Severe Stress", percent: severeStressVal, color: severeStressColor)
            }
            .padding(.top, 4)
        }
        .padding(18)
        .background(cardBackground)
        .cornerRadius(18)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
    }
    
    private func dominantDotColor(dominant: String) -> Color {
        let norm = dominant.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        switch norm {
        case "calm": return calmColor
        case "focused": return focusedColor
        case "mild stress": return mildStressColor
        case "moderate stress": return moderateStressColor
        case "severe stress", "stressed": return severeStressColor
        default: return neutralColor
        }
    }
    
    private func legendTile(title: String, percent: Double, color: Color) -> some View {
        HStack {
            HStack(spacing: 6) {
                Circle().fill(color).frame(width: 8, height: 8)
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(red: 0.1, green: 0.12, blue: 0.15))
            }
            Spacer()
            Text(String(format: "%.1f%%", percent))
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(Color(red: 0.1, green: 0.12, blue: 0.15))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color(red: 0.94, green: 0.96, blue: 0.98))
        .cornerRadius(12)
    }
    
    // MARK: - 3. AI Advisor Observation Card
    private var aiAdvisorObservationCard: some View {
        let insightsList = analytics?.insights ?? []
        let observationText = insightsList.isEmpty ? "Cognitive telemetry is actively recording student chat and learning engagement states." : insightsList.joined(separator: " ")
        
        return HStack(spacing: 0) {
            // 4px Accent Bar
            Rectangle()
                .fill(Color(red: 0.0, green: 0.27, blue: 0.47))
                .frame(width: 4)
            
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    HStack(spacing: 4) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 12, weight: .bold))
                        Text("AI ADVISOR TELEMETRY INSIGHT")
                            .font(.system(size: 11, weight: .bold))
                    }
                    .foregroundColor(Color(red: 0.0, green: 0.27, blue: 0.47))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color(red: 0.82, green: 0.89, blue: 1.0))
                    .cornerRadius(12)
                    
                    Spacer()
                    
                    Text("Live DB Feed")
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                }
                
                Text(observationText)
                    .font(.system(size: 14))
                    .foregroundColor(Color(red: 0.15, green: 0.18, blue: 0.22))
                    .lineSpacing(3)
                
                // Action Pill
                HStack(spacing: 8) {
                    Image(systemName: "lightbulb.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Color(red: 0.0, green: 0.27, blue: 0.47))
                    
                    Text("Action: Monitor advisee chat sentiment and offer 1-on-1 counseling.")
                        .font(.system(size: 12))
                        .foregroundColor(Color(red: 0.25, green: 0.3, blue: 0.35))
                        .lineLimit(1)
                    
                    Spacer()
                    
                    Button(action: {
                        showSentAlert = true
                    }) {
                        Text("Send")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(Color(red: 0.0, green: 0.27, blue: 0.47))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.white)
                            .cornerRadius(8)
                            .shadow(color: Color.black.opacity(0.06), radius: 2, x: 0, y: 1)
                    }
                }
                .padding(10)
                .background(Color(red: 0.93, green: 0.95, blue: 0.97))
                .cornerRadius(10)
            }
            .padding(14)
        }
        .background(cardBackground)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
        .alert("Advisory Action Dispatched", isPresented: $showSentAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Proactive counseling guidance and check-in prompt has been queued for advisees.")
        }
    }
    
    // MARK: - 4. Recent Advisee Telemetry List (100% Real DB Records)
    private var recentTelemetrySection: some View {
        let records = analytics?.recentEegRecords ?? []
        
        return VStack(spacing: 10) {
            HStack {
                Text("Recent Advisee Telemetry")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color(red: 0.09, green: 0.11, blue: 0.13))
                Spacer()
                Text("\(records.count) Records")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(red: 0.0, green: 0.27, blue: 0.47))
            }
            
            if records.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "waveform.circle")
                        .font(.system(size: 32))
                        .foregroundColor(.gray.opacity(0.6))
                    Text("No cognitive telemetry records received yet.")
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                    Text("Telemetry is recorded in real time as advisees interact with the academic chat.")
                        .font(.system(size: 11))
                        .foregroundColor(.gray.opacity(0.8))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(24)
                .background(cardBackground)
                .cornerRadius(16)
            } else {
                ForEach(records) { item in
                    telemetryRow(item: item)
                }
            }
        }
    }
    
    private func telemetryRow(item: CognitiveTelemetryItem) -> some View {
        HStack(spacing: 12) {
            // Student Initials Avatar
            Text(initials(name: item.studentName))
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(avatarTextColor(state: item.state))
                .frame(width: 44, height: 44)
                .background(avatarBgColor(state: item.state))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(item.studentName)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(Color(red: 0.09, green: 0.11, blue: 0.13))
                    
                    Text(item.studentSid)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.gray)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color(red: 0.93, green: 0.94, blue: 0.96))
                        .cornerRadius(6)
                }
                
                Text(item.course)
                    .font(.system(size: 13))
                    .foregroundColor(Color(red: 0.35, green: 0.4, blue: 0.48))
                
                Text(item.timeAgo)
                    .font(.system(size: 11))
                    .foregroundColor(.gray.opacity(0.8))
            }
            
            Spacer()
            
            // Status Badge
            HStack(spacing: 4) {
                Circle()
                    .fill(badgeDotColor(state: item.state))
                    .frame(width: 6, height: 6)
                
                Text("\(item.state) (\(item.intensity)%)")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(badgeTextColor(state: item.state))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(badgeBgColor(state: item.state))
            .cornerRadius(14)
        }
        .padding(14)
        .background(cardBackground)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.04), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - 5. Interactive Quick Triage Action Button
    private var triageActionButton: some View {
        let percentages = analytics?.mindStatePercentages ?? [:]
        let stressedPct = percentages["Stressed"] ?? 0.0
        let total = Double(analytics?.totalEvaluations ?? 0)
        let stressedCount = Int(round(stressedPct * total / 100.0))
        
        return Button(action: {}) {
            HStack(spacing: 8) {
                Image(systemName: stressedCount > 0 ? "bell.badge.fill" : "checkmark.seal.fill")
                    .font(.system(size: 16))
                Text(stressedCount > 0 ? "Review Stressed Telemetry Sessions (\(stressedCount))" : "Cognitive Telemetry Baseline Normal")
                    .font(.system(size: 15, weight: .bold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(primaryGradient)
            .cornerRadius(14)
            .shadow(color: Color.black.opacity(0.15), radius: 6, x: 0, y: 3)
        }
        .padding(.top, 4)
    }
    
    // MARK: - Helper Formatting
    private func initials(name: String) -> String {
        let parts = name.split(separator: " ").filter { !$0.isEmpty }
        if parts.count >= 2 {
            return "\(parts[0].prefix(1))\(parts[1].prefix(1))"
        }
        return String(name.prefix(2)).uppercased()
    }
    
    private func avatarBgColor(state: String) -> Color {
        switch state.lowercased().trimmingCharacters(in: .whitespacesAndNewlines) {
        case "calm": return calmColor.opacity(0.15)
        case "focused": return focusedColor.opacity(0.18)
        case "mild stress": return mildStressColor.opacity(0.20)
        case "moderate stress": return moderateStressColor.opacity(0.18)
        case "severe stress", "stressed": return severeStressColor.opacity(0.18)
        default: return neutralColor.opacity(0.15)
        }
    }
    
    private func avatarTextColor(state: String) -> Color {
        switch state.lowercased().trimmingCharacters(in: .whitespacesAndNewlines) {
        case "calm": return Color(red: 0.02, green: 0.50, blue: 0.35)
        case "focused": return Color(red: 0.02, green: 0.52, blue: 0.65)
        case "mild stress": return Color(red: 0.70, green: 0.45, blue: 0.00)
        case "moderate stress": return Color(red: 0.85, green: 0.38, blue: 0.05)
        case "severe stress", "stressed": return Color(red: 0.80, green: 0.15, blue: 0.15)
        default: return Color(red: 0.25, green: 0.30, blue: 0.38)
        }
    }
    
    private func badgeBgColor(state: String) -> Color {
        switch state.lowercased().trimmingCharacters(in: .whitespacesAndNewlines) {
        case "calm": return Color(red: 0.92, green: 0.99, blue: 0.96)
        case "focused": return Color(red: 0.90, green: 0.98, blue: 1.00)
        case "mild stress": return Color(red: 1.00, green: 0.98, blue: 0.88)
        case "moderate stress": return Color(red: 1.00, green: 0.95, blue: 0.89)
        case "severe stress", "stressed": return Color(red: 1.00, green: 0.93, blue: 0.93)
        default: return Color(red: 0.94, green: 0.96, blue: 0.98)
        }
    }
    
    private func badgeTextColor(state: String) -> Color {
        switch state.lowercased().trimmingCharacters(in: .whitespacesAndNewlines) {
        case "calm": return Color(red: 0.02, green: 0.59, blue: 0.41)
        case "focused": return Color(red: 0.02, green: 0.55, blue: 0.70)
        case "mild stress": return Color(red: 0.80, green: 0.50, blue: 0.00)
        case "moderate stress": return Color(red: 0.88, green: 0.38, blue: 0.05)
        case "severe stress", "stressed": return Color(red: 0.86, green: 0.15, blue: 0.15)
        default: return Color(red: 0.39, green: 0.45, blue: 0.55)
        }
    }
    
    private func badgeDotColor(state: String) -> Color {
        switch state.lowercased().trimmingCharacters(in: .whitespacesAndNewlines) {
        case "calm": return calmColor
        case "focused": return focusedColor
        case "mild stress": return mildStressColor
        case "moderate stress": return moderateStressColor
        case "severe stress", "stressed": return severeStressColor
        default: return neutralColor
        }
    }
}
