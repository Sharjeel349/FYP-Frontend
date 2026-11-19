//
//  PsychiatristDashboardView.swift
//  FYP
//
//  Main portal for the University Psychiatrist role.
//  Displays ONLY students with recorded stress (EEG or Chat), with quick in-person meeting invites
//  and navigation into EEG session graphs and flagged stressed messages.
//

import SwiftUI

struct PsychiatristDashboardView: View {
    @StateObject private var viewModel = PsychiatristDashboardViewModel()
    @State private var meetingTargetStudent: StressedStudentItem? = nil
    @Environment(\.dismiss) private var dismiss
    
    private let pageBackground = Color(red: 0.95, green: 0.97, blue: 0.98)
    private let clinicalGradient = LinearGradient(
        gradient: Gradient(colors: [
            Color(red: 0.07, green: 0.42, blue: 0.45),
            Color(red: 0.04, green: 0.19, blue: 0.25)
        ]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    private let filterOptions = ["All", "Severe Stress", "Moderate Stress", "Mild Stress"]
    
    var body: some View {
        NavigationStack {
            ZStack {
                pageBackground.ignoresSafeArea()
                
                if viewModel.isLoading {
                    VStack(spacing: 12) {
                        ProgressView()
                        Text("Loading Stressed Student Records...")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                } else if let error = viewModel.errorMessage {
                    VStack(spacing: 14) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.orange)
                        Text(error)
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        Button("Retry") { viewModel.loadDashboard() }
                            .buttonStyle(.borderedProminent)
                    }
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 18) {
                            heroCard
                            searchBar
                            severityFilterBar
                            stressedStudentsList
                        }
                        .padding(.horizontal)
                        .padding(.top, 10)
                        .padding(.bottom, 36)
                    }
                    .refreshable {
                        viewModel.loadDashboard()
                    }
                }
            }
            .navigationTitle("Psychiatrist Portal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: {
                        UserDefaults.standard.removeObject(forKey: "user_role")
                        UserDefaults.standard.removeObject(forKey: "user_name")
                        dismiss()
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                            Text("Logout")
                        }
                        .font(.caption)
                        .foregroundColor(.red)
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { viewModel.loadDashboard() }) {
                        Image(systemName: "arrow.clockwise")
                            .font(.subheadline)
                            .foregroundColor(Color(red: 0.07, green: 0.42, blue: 0.45))
                    }
                }
            }
            .sheet(item: $meetingTargetStudent) { student in
                PsychiatristMeetingSheet(
                    studentId: student.studentId,
                    studentName: student.name
                )
            }
        }
    }
    
    // MARK: - Hero Summary Card
    private var heroCard: some View {
        let totalStudents = viewModel.summary?.totalStressedStudents ?? viewModel.students.count
        let severeCnt = viewModel.summary?.severeStressStudents ?? 0
        let modCnt = viewModel.summary?.moderateStressStudents ?? 0
        let mildCnt = viewModel.summary?.mildStressStudents ?? 0
        let totalEvents = viewModel.summary?.totalStressEvents ?? 0
        
        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .font(.title2)
                VStack(alignment: .leading, spacing: 2) {
                    Text(viewModel.psychiatristName)
                        .font(.headline)
                        .fontWeight(.bold)
                    Text("Student Mental Health & Stress Triage")
                        .font(.caption2)
                        .opacity(0.85)
                }
                Spacer()
                Text("Clinical")
                    .font(.caption2)
                    .fontWeight(.bold)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(8)
            }
            .foregroundColor(.white)
            
            HStack(spacing: 10) {
                kpiBox(value: "\(totalStudents)", label: "Stressed Students", accent: .white)
                kpiBox(value: "\(severeCnt)", label: "Severe", accent: Color(red: 1.0, green: 0.55, blue: 0.55))
                kpiBox(value: "\(modCnt + mildCnt)", label: "Mod / Mild", accent: Color(red: 1.0, green: 0.85, blue: 0.45))
                kpiBox(value: "\(totalEvents)", label: "Total Flags", accent: Color(red: 0.55, green: 0.95, blue: 0.88))
            }
        }
        .padding(18)
        .background(clinicalGradient)
        .cornerRadius(18)
        .shadow(color: Color.black.opacity(0.14), radius: 8, x: 0, y: 4)
    }
    
    private func kpiBox(value: String, label: String, accent: Color) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.title3)
                .fontWeight(.heavy)
                .foregroundColor(accent)
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.82))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.13))
        .cornerRadius(10)
    }
    
    // MARK: - Search Bar
    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            TextField("Search stressed student by name or ID...", text: $viewModel.searchText)
                .font(.subheadline)
            if !viewModel.searchText.isEmpty {
                Button(action: { viewModel.searchText = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
    }
    
    // MARK: - Severity Filter Pills
    private var severityFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(filterOptions, id: \.self) { option in
                    let isSelected = viewModel.selectedFilter == option
                    Button(action: { viewModel.selectedFilter = option }) {
                        Text(option)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(
                                isSelected
                                ? Color(red: 0.07, green: 0.42, blue: 0.45)
                                : Color.white
                            )
                            .foregroundColor(isSelected ? .white : .primary)
                            .cornerRadius(20)
                            .shadow(color: Color.black.opacity(0.04), radius: 3, x: 0, y: 1)
                    }
                }
            }
        }
    }
    
    // MARK: - Stressed Students List
    private var stressedStudentsList: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Students with Recorded Stress")
                    .font(.headline)
                    .fontWeight(.bold)
                Spacer()
                Text("\(viewModel.filteredStudents.count) shown")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            if viewModel.filteredStudents.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "checkmark.shield.fill")
                        .font(.system(size: 42))
                        .foregroundColor(Color(red: 0.06, green: 0.70, blue: 0.48))
                    Text("No Stressed Students Found")
                        .font(.headline)
                    Text("Only students with recorded stress markers in EEG or chat telemetry appear in this portal.")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(32)
                .background(Color.white)
                .cornerRadius(16)
            } else {
                ForEach(viewModel.filteredStudents) { student in
                    stressedStudentCard(student)
                }
            }
        }
    }
    
    private func stressedStudentCard(_ student: StressedStudentItem) -> some View {
        let badgeColor = StressColorHelper.color(for: student.peakStressLevel)
        
        return VStack(spacing: 12) {
            NavigationLink(destination: PsychiatristStudentDetailView(student: student)) {
                HStack(spacing: 12) {
                    Circle()
                        .fill(badgeColor.opacity(0.14))
                        .frame(width: 46, height: 46)
                        .overlay(
                            Text(String(student.name.prefix(1)).uppercased())
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(badgeColor)
                        )
                    
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Text(student.name)
                                .font(.subheadline)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                            Spacer()
                            Text(student.peakStressLevel)
                                .font(.caption2)
                                .fontWeight(.bold)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(badgeColor.opacity(0.14))
                                .foregroundColor(badgeColor)
                                .cornerRadius(6)
                        }
                        
                        Text("\(student.studentId) • Sem \(student.semester) (\(student.sectionCode))")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        HStack(spacing: 10) {
                            Label("\(student.eegStressCount) EEG", systemImage: "waveform.path.ecg")
                            Label("\(student.chatStressCount) Chat", systemImage: "bubble.left.fill")
                            Spacer()
                            Text(student.latestStressTimeAgo)
                        }
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    }
                    
                    Image(systemName: "chevron.right")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }
            .buttonStyle(.plain)
            
            Divider()
            
            HStack(spacing: 10) {
                NavigationLink(destination: PsychiatristStudentDetailView(student: student)) {
                    HStack(spacing: 5) {
                        Image(systemName: "chart.xyaxis.line")
                        Text("EEG Graph & Messages")
                            .fontWeight(.semibold)
                    }
                    .font(.caption)
                    .foregroundColor(Color(red: 0.07, green: 0.42, blue: 0.45))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color(red: 0.07, green: 0.42, blue: 0.45).opacity(0.1))
                    .cornerRadius(8)
                }
                
                Button(action: { meetingTargetStudent = student }) {
                    HStack(spacing: 5) {
                        Image(systemName: "calendar.badge.plus")
                        Text("Meet In-Person")
                            .fontWeight(.semibold)
                    }
                    .font(.caption)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color(red: 0.07, green: 0.42, blue: 0.45))
                    .cornerRadius(8)
                }
            }
        }
        .padding(14)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
    }
}
