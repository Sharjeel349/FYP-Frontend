//
//  AdvisorDashboardView.swift
//  FYP
//
//  Created for Academic Advisor Dashboard matching Stitch Design.
//

import SwiftUI

struct AdvisorDashboardView: View {
    let onLogout: () -> Void
    @State private var showTransfer = false
    @State private var transferReceipt: String?
    @State private var showTransferReceipt = false
    @StateObject private var viewModel = TeacherDashboardViewModel()
    @State private var showBroadcastSheet: Bool = false
    
    let backgroundColor = Color(red: 0.94, green: 0.95, blue: 0.97)
    let cardGradient = LinearGradient(
        gradient: Gradient(colors: [
            Color(red: 0.14, green: 0.36, blue: 0.58),
            Color(red: 0.04, green: 0.11, blue: 0.18)
        ]),
        startPoint: .top,
        endPoint: .bottom
    )
    
    var body: some View {
        NavigationStack {
            ZStack {
                backgroundColor.ignoresSafeArea()
                
                if viewModel.isLoading {
                    ProgressView("Loading Advisor Dashboard...")
                } else if let error = viewModel.errorMessage {
                    Text(error).foregroundColor(.red)
                } else {
                    ScrollView (.vertical, showsIndicators: false){
                        VStack(spacing: 20) {
                            // 1. Top Hero Card
                            heroCard
                            
                            // 2. Section Selector Tabs
                            sectionSelector
                            
                            if let flags = viewModel.features {
                                if flags.reassignAdvisor == true {
                                    Button { showTransfer = true } label: {
                                        HStack(spacing: 14) {
                                            Image(systemName: "person.2.badge.gearshape")
                                                .font(.title2).foregroundStyle(.blue)
                                            Text("Reassign Advisor").font(.subheadline.bold())
                                            Spacer()
                                            Image(systemName: "chevron.right").foregroundStyle(.gray)
                                        }
                                        .padding(14)
                                        .background(.background, in: RoundedRectangle(cornerRadius: 12))
                                    }
                                    .buttonStyle(.plain)
                                }
                                if flags.hasQuickActions {
                                    quickActionsGrid(flags)
                                }
                                if flags.courseTracking {
                                    CourseTrackingCard(section: viewModel.selectedSection)
                                }
                                if flags.studentByEmotion {
                                    StudentEmotionCard(students: viewModel.filteredAdvisees)
                                }
                                if flags.adviseeStudents {
                                    adviseesSection
                                }
                            } else if let error = viewModel.featureError {
                                Text(error).font(.footnote).foregroundStyle(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal)
                        .padding(.top, 10)
                        .padding(.bottom, 40)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("Advisor Portal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: onLogout) {
                        HStack(spacing: 4) {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                            Text("Logout")
                        }
                        .font(.caption)
                        .foregroundColor(.red)
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 14) {
                        if viewModel.features?.broadcast == true && !viewModel.isLoading {
                            Button(action: {
                                showBroadcastSheet = true
                            }) {
                                Image(systemName: "megaphone.fill")
                                    .font(.subheadline)
                                    .foregroundColor(Color(red: 0.55, green: 0.25, blue: 0.82))
                            }
                        }
                        
                        Button(action: {
                            viewModel.loadDashboardData()
                        }) {
                            Image(systemName: "arrow.clockwise")
                                .font(.subheadline)
                                .foregroundColor(Color(red: 0.14, green: 0.36, blue: 0.58))
                        }
                    }
                }
            }
            .sheet(isPresented: $showTransfer, onDismiss: {
                if transferReceipt != nil {
                    viewModel.selectedSection = "All"
                    viewModel.loadDashboardData()
                    showTransferReceipt = true
                }
            }) {
                AdvisorTransferView { receipt in transferReceipt = receipt }
            }
            .alert("Advisor reassigned", isPresented: $showTransferReceipt) {
                Button("OK") { transferReceipt = nil }
            } message: {
                Text(transferReceipt ?? "")
            }
            .sheet(isPresented: $showBroadcastSheet) {
                BroadcastNotificationSheet()
            }
        }
    }
    
    // MARK: - Hero Summary Card
    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: "graduationcap.fill")
                    .font(.title2)
                Text(viewModel.teacherProfile?.name ?? "Academic Advisor")
                    .font(.headline)
                    .fontWeight(.bold)
                Spacer()
                Text(viewModel.teacherProfile?.department ?? "Computer Science")
                    .font(.caption)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(8)
            }
            .foregroundColor(.white)
            
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(viewModel.advisees.count)")
                        .font(.system(size: 38, weight: .heavy))
                        .foregroundColor(.white)
                    Text("Total Advisees Assigned")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.85))
                }
                Spacer()
                
                if viewModel.features?.atRiskRadar == true {
                    NavigationLink(destination: AtRiskRadarView(atRiskStudents: viewModel.atRiskStudents)) {
                        HStack(spacing: 6) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.caption)
                            Text("\(viewModel.atRiskStudents.count) At-Risk")
                                .font(.subheadline)
                                .fontWeight(.bold)
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color.red.opacity(0.85))
                        .cornerRadius(20)
                    }
                }
            }
        }
        .padding(20)
        .background(cardGradient)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 4)
    }
    
    // MARK: - Section Selector Tabs
    private var sectionSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(
                    viewModel.sections,
                    id: \.self
                ) { sec in
                    let isSelected = viewModel.selectedSection == sec

                    Button {
                        viewModel.selectedSection = sec
                    } label: {
                        Text(sec)
                            .font(.subheadline)
                            .fontWeight(isSelected ? .bold : .medium)
                            .padding(.vertical, 8)
                            .padding(.horizontal, 16)
                            .background(
                                isSelected
                                ? cardGradient
                                : LinearGradient(
                                    colors: [.white],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .foregroundColor(isSelected ? .white : .black)
                            .cornerRadius(8)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Quick Action Grid
    private func quickActionsGrid(_ flags: AdvisorDashboardFeatures) -> some View {
        VStack(spacing: 12) {
            if flags.atRiskRadar || flags.cognitiveHealth {
                HStack(spacing: 14) {
                    if flags.atRiskRadar {
                        NavigationLink(destination: AtRiskRadarView(atRiskStudents: viewModel.atRiskStudents)) {
                            VStack(alignment: .leading, spacing: 8) {
                                Image(systemName: "exclamationmark.shield.fill")
                                    .foregroundColor(.red)
                                    .font(.title2)
                                Text("At-Risk Radar")
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                    .foregroundColor(.black)
                                Text("\(viewModel.atRiskStudents.count) Need Attention")
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(Color.white)
                            .cornerRadius(12)
                            .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
                        }
                    }

                    if flags.cognitiveHealth {
                        NavigationLink(destination: CognitiveHealthView(analytics: viewModel.cognitiveAnalytics)) {
                            VStack(alignment: .leading, spacing: 8) {
                                Image(systemName: "waveform.path.ecg")
                                    .foregroundColor(Color(red: 0.14, green: 0.36, blue: 0.58))
                                    .font(.title2)
                                Text("Cognitive Health")
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                    .foregroundColor(.black)
                                Text(viewModel.cognitiveAnalytics?.dominantState ?? "EEG Telemetry Active")
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(Color.white)
                            .cornerRadius(12)
                            .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
                        }
                    }
                }
            }

            if flags.courseAnalytics {
                NavigationLink(destination: CourseAnalyticsView(courses: viewModel.courses, subjectStress: viewModel.subjectStress)) {
                    HStack(spacing: 14) {
                        Image(systemName: "chart.bar.xaxis")
                            .foregroundColor(Color(red: 0.14, green: 0.36, blue: 0.58))
                            .font(.title2)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Course Analytics & Grade Distribution")
                                .font(.subheadline)
                                .fontWeight(.bold)
                                .foregroundColor(.black)
                            Text("Bell curve, passing rates & diagnostics")
                                .font(.caption2)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding(14)
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
                }
            }
            
            if flags.semesterStress {
                NavigationLink(destination: SemesterStressView(advisorSection: viewModel.selectedSection)) {
                    Label("Student stress by semester", systemImage: "chart.bar")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(Color.white)
                        .cornerRadius(12)
                }
            }

            if flags.questionTrends {
                NavigationLink(destination: QuestionTrendsView()) {
                    HStack(spacing: 14) {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .foregroundColor(Color(red: 0.14, green: 0.36, blue: 0.58))
                            .font(.title2)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Question Trends")
                                .font(.subheadline.bold())
                                .foregroundColor(.black)
                            Text("Top topics and suggestive questions for all advisees")
                                .font(.caption2)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding(14)
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
                }
            }

            if flags.broadcast {
                Button(action: {
                    showBroadcastSheet = true
                }) {
                    HStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(LinearGradient(colors: [Color.purple, Color.indigo], startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 36, height: 36)
                            Image(systemName: "megaphone.fill")
                                .foregroundColor(.white)
                                .font(.system(size: 14))
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Broadcast Announcement to All Students")
                                .font(.subheadline)
                                .fontWeight(.bold)
                                .foregroundColor(.black)
                            Text("Notify all advisees with an in-app announcement")
                                .font(.caption2)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                        Image(systemName: "paperplane.fill")
                            .font(.subheadline)
                            .foregroundColor(Color.purple)
                    }
                    .padding(14)
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
                }
            }
        }
    }
    
    // MARK: - Advisees List Section
    private var adviseesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Advisee Students")
                    .font(.headline)
                    .fontWeight(.bold)
                Spacer()
                Text("\(viewModel.filteredAdvisees.count) Students")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            ForEach(viewModel.filteredAdvisees) { student in
                NavigationLink(destination: StudentDossierView(studentId: student.studentId)) {
                    adviseeRow(student)
                }
            }
        }
    }
    
    @ViewBuilder
    private func adviseeRow(_ student: AdviseeStudent) -> some View {
        HStack(spacing: 14) {
            Circle()
                .fill(Color(red: 0.14, green: 0.36, blue: 0.58).opacity(0.1))
                .frame(width: 44, height: 44)
                .overlay(
                    Text(student.name.prefix(1))
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(Color(red: 0.14, green: 0.36, blue: 0.58))
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(student.name)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.black)
                Text("\(student.studentId) • Sem \(student.semester)")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            let status = student.academicStatus ?? "Good Standing"
            VStack(alignment: .trailing, spacing: 4) {
                Text(student.cgpa != nil ? String(format: "%.2f CGPA", student.cgpa!) : "N/A")
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(status == "Probation Risk" ? .red : .black)
                
                Text(status)
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(
                        status == "Probation Risk"
                        ? Color.red.opacity(0.12)
                        : (status == "Academic Warning" ? Color.orange.opacity(0.12) : Color.green.opacity(0.12))
                    )
                    .foregroundColor(
                        status == "Probation Risk"
                        ? .red
                        : (status == "Academic Warning" ? .orange : .green)
                    )
                    .cornerRadius(6)
            }
            
            Image(systemName: "chevron.right")
                .font(.caption2)
                .foregroundColor(.gray)
        }
        .padding(14)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.04), radius: 3, x: 0, y: 1)
    }
}
