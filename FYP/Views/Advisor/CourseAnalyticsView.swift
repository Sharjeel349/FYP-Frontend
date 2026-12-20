//
//  CourseAnalyticsView.swift
//  FYP
//
//  Course Analytics & Grade Bell Curve Distribution Screen
//  100% Real Database Offerings & Enrolment Data
//

import SwiftUI

struct CourseAnalyticsView: View {
    let courses: [CourseOfferingItem]
    var subjectStress: [SubjectStressItem] = []
    
    @State private var selectedIndex = 0
    @State private var animateBars = false
    @State private var expandedStressCourseId: String? = nil
    
    // Stitch Theme Colors
    private let pageBackground = Color(red: 0.96, green: 0.98, blue: 1.0)
    private let cardBackground = Color.white
    private let primaryGradient = LinearGradient(
        gradient: Gradient(colors: [
            Color(red: 0.14, green: 0.36, blue: 0.58),
            Color(red: 0.04, green: 0.11, blue: 0.18)
        ]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    var body: some View {
        ZStack {
            pageBackground.ignoresSafeArea()
            
            if courses.isEmpty && subjectStress.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "chart.bar.xaxis")
                        .font(.system(size: 40))
                        .foregroundColor(.gray.opacity(0.6))
                    Text("No Assigned Course Offerings")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color(red: 0.09, green: 0.11, blue: 0.13))
                    Text("No active courses assigned to this instructor in the database.")
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                }
                .padding(30)
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        if !courses.isEmpty {
                            let validIndex = min(selectedIndex, max(0, courses.count - 1))
                            let currentCourse = courses[validIndex]
                            let viewModel = CourseAnalyticsViewModel(course: currentCourse)

                            // 1. Sub-Header & Scope Filter
                            scopeFilterSection(course: currentCourse)

                            // 2. Horizontal Course Selector Pills
                            courseSelectorPills

                            // 3. Course KPI Hero Card (Enrolled, Avg GPA, Pass Rate)
                            courseKpiHeroCard(viewModel: viewModel)

                            // 4. Grade Bell Curve Distribution Card
                            bellCurveDistributionCard(viewModel: viewModel)

                            // 5. Students Needing Support Warning Card
                            supportWarningCard(viewModel: viewModel)
                        }

                        if !subjectStress.isEmpty {
                            // 6. Subject-Wise Student Stress Breakdown
                            subjectStressBreakdownCard
                        }

                        Spacer(minLength: 28)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                }
            }
        }
        .navigationTitle("Course Analytics")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animateBars = true
            }
        }
    }
    
    // MARK: - 1. Scope Filter Section
    private func scopeFilterSection(course: CourseOfferingItem) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("COHORT DIAGNOSTICS")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.gray)
                Text(course.courseTitle ?? "Course Analytics")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(Color(red: 0.09, green: 0.11, blue: 0.13))
            }
            
            Spacer()
            
            HStack(spacing: 4) {
                Text(course.sectionCode ?? "Section")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color(red: 0.0, green: 0.27, blue: 0.47))
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(Color(red: 0.0, green: 0.27, blue: 0.47))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color(red: 0.89, green: 0.92, blue: 0.96))
            .cornerRadius(16)
        }
    }
    
    // MARK: - 2. Dynamic Course Selector Pills
    private var courseSelectorPills: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(0..<courses.count, id: \.self) { idx in
                    let c = courses[idx]
                    let isSel = selectedIndex == idx
                    let code = c.courseId ?? "CS"
                    let title = c.courseTitle ?? "Course"
                    
                    Button(action: {
                        withAnimation {
                            selectedIndex = idx
                        }
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "book.closed.fill")
                                .font(.system(size: 13))
                            Text("\(code): \(title)")
                                .font(.system(size: 13, weight: isSel ? .bold : .medium))
                        }
                        .foregroundColor(isSel ? .white : Color(red: 0.35, green: 0.4, blue: 0.48))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(
                            Group {
                                if isSel {
                                    primaryGradient
                                } else {
                                    cardBackground
                                }
                            }
                        )
                        .cornerRadius(20)
                        .shadow(color: Color.black.opacity(isSel ? 0.12 : 0.03), radius: 4, x: 0, y: 2)
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }
    
    // MARK: - 3. Course KPI Hero Card
    private func courseKpiHeroCard(viewModel: CourseAnalyticsViewModel) -> some View {
        let course = viewModel.course
        let enrolled = viewModel.enrolled
        let avgGpa = viewModel.averageGPA
        let passRate = viewModel.passRate

        return VStack(spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(course.courseTitle ?? "Course Offering")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color(red: 0.09, green: 0.11, blue: 0.13))
                    HStack(spacing: 4) {
                        Image(systemName: "graduationcap.fill")
                            .font(.system(size: 11))
                            .foregroundColor(.gray)
                        Text("\(course.courseId ?? "") • Section \(course.sectionCode ?? "") • \(course.creditHours ?? 3) Credits")
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                    }
                }
                Spacer()
                Text(course.session ?? "Active Term")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(Color(red: 0.22, green: 0.28, blue: 0.35))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color(red: 0.83, green: 0.89, blue: 0.98))
                    .cornerRadius(8)
            }
            
            // 3-Column Stats Grid
            HStack(spacing: 8) {
                // Enrolled
                VStack(spacing: 3) {
                    Text("ENROLLED")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.gray)
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text("\(enrolled)")
                            .font(.system(size: 24, weight: .heavy))
                            .foregroundColor(Color(red: 0.09, green: 0.11, blue: 0.13))
                        Text("std")
                            .font(.system(size: 10))
                            .foregroundColor(.gray)
                    }
                    Text("Active DB")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(Color(red: 0.06, green: 0.73, blue: 0.51))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                
                // Avg GPA (Highlighted Center Tile)
                VStack(spacing: 3) {
                    Text("AVG GPA")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(Color(red: 0.0, green: 0.27, blue: 0.47))
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text(String(format: "%.2f", avgGpa))
                            .font(.system(size: 24, weight: .heavy))
                            .foregroundColor(Color(red: 0.0, green: 0.27, blue: 0.47))
                        Text("/4.0")
                            .font(.system(size: 10))
                            .foregroundColor(Color(red: 0.0, green: 0.27, blue: 0.47))
                    }
                    Text(viewModel.gradeLabel)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(Color(red: 0.25, green: 0.3, blue: 0.38))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(Color(red: 0.93, green: 0.96, blue: 0.98))
                .cornerRadius(10)
                
                // Pass Rate
                VStack(spacing: 3) {
                    Text("PASS RATE")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.gray)
                    HStack(alignment: .firstTextBaseline, spacing: 1) {
                        Text("\(passRate)")
                            .font(.system(size: 24, weight: .heavy))
                            .foregroundColor(Color(red: 0.09, green: 0.11, blue: 0.13))
                        Text("%")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(Color(red: 0.09, green: 0.11, blue: 0.13))
                    }
                    HStack(spacing: 2) {
                        Image(systemName: passRate >= 80 ? "arrow.up.right" : "arrow.down.right")
                            .font(.system(size: 9, weight: .bold))
                        Text(passRate >= 80 ? "Healthy" : "Attention")
                            .font(.system(size: 10, weight: .bold))
                    }
                    .foregroundColor(passRate >= 80 ? Color(red: 0.06, green: 0.73, blue: 0.51) : Color(red: 0.85, green: 0.15, blue: 0.15))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
        }
        .padding(16)
        .background(cardBackground)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
    }
    
    // MARK: - 4. Grade Bell Curve Distribution Card
    private func bellCurveDistributionCard(viewModel: CourseAnalyticsViewModel) -> some View {
        let total = max(viewModel.totalGraded, 1)
        let atRiskCount = viewModel.atRisk

        return VStack(spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        Text("Bell Curve Grade Distribution")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color(red: 0.09, green: 0.11, blue: 0.13))
                        Image(systemName: "info.circle")
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                    }
                    Text("Real Database Enrollments (\(total) Students Graded)")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                Spacer()
                Text("Standard Scale")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(.gray)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color(red: 0.91, green: 0.93, blue: 0.96))
                    .cornerRadius(8)
            }
            
            // Bars Flex Grid
            HStack(alignment: .bottom, spacing: 14) {
                barColumn(grade: "A", points: "4.0", count: viewModel.gradeA, viewModel: viewModel, color: Color(red: 0.0, green: 0.27, blue: 0.47))
                barColumn(grade: "B", points: "3.0", count: viewModel.gradeB, viewModel: viewModel, color: Color(red: 0.14, green: 0.36, blue: 0.58))
                barColumn(grade: "C", points: "2.0", count: viewModel.gradeC, viewModel: viewModel, color: Color(red: 0.31, green: 0.52, blue: 0.75))
                barColumn(grade: "D", points: "1.0", count: viewModel.gradeD, viewModel: viewModel, color: Color(red: 0.72, green: 0.78, blue: 0.87))
                barColumn(grade: "F", points: "0.0", count: viewModel.gradeF, viewModel: viewModel, color: Color(red: 0.85, green: 0.15, blue: 0.15))
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 10)
            
            // Median Annotation Banner
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.system(size: 13))
                        .foregroundColor(Color(red: 0.0, green: 0.27, blue: 0.47))
                    Text("Top Cohort: \(viewModel.gradeA) A's • \(viewModel.gradeB) B's")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(red: 0.09, green: 0.11, blue: 0.13))
                }
                Spacer()
                HStack(spacing: 4) {
                    Circle()
                        .fill(atRiskCount > 0 ? Color(red: 0.85, green: 0.15, blue: 0.15) : Color(red: 0.06, green: 0.73, blue: 0.51))
                        .frame(width: 6, height: 6)
                    Text(atRiskCount > 0 ? "\(atRiskCount) At Failure Risk" : "0 Failure Risk")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(atRiskCount > 0 ? Color(red: 0.85, green: 0.15, blue: 0.15) : Color(red: 0.06, green: 0.73, blue: 0.51))
                }
            }
            .padding(10)
            .background(Color(red: 0.94, green: 0.96, blue: 0.98))
            .cornerRadius(10)
        }
        .padding(16)
        .background(cardBackground)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
    }
    
    private func barColumn(grade: String, points: String, count: Int, viewModel: CourseAnalyticsViewModel, color: Color) -> some View {
        let pct = viewModel.percentage(count)
        let targetHeight = CGFloat(count) / CGFloat(viewModel.largestCount) * 120.0 + 16.0
        
        return VStack(spacing: 4) {
            Text("\(count)")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(color)
            
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(color)
                    .frame(width: 36, height: animateBars ? targetHeight : 16)
                
                if count > 0 {
                    Text("\(pct)%")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.bottom, 4)
                }
            }
            
            VStack(spacing: 1) {
                Text(grade)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color(red: 0.09, green: 0.11, blue: 0.13))
                Text(points)
                    .font(.system(size: 9))
                    .foregroundColor(.gray)
            }
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - 5. Support Warning Card
    private func supportWarningCard(viewModel: CourseAnalyticsViewModel) -> some View {
        let hasIssue = viewModel.needsSupport

        return HStack(spacing: 12) {
            Circle()
                .fill(hasIssue ? Color(red: 1.0, green: 0.85, blue: 0.85) : Color(red: 0.85, green: 0.98, blue: 0.90))
                .frame(width: 36, height: 36)
                .overlay(
                    Image(systemName: hasIssue ? "exclamationmark.triangle.fill" : "checkmark.seal.fill")
                        .font(.system(size: 16))
                        .foregroundColor(hasIssue ? Color(red: 0.85, green: 0.15, blue: 0.15) : Color(red: 0.06, green: 0.73, blue: 0.51))
                )
            
            VStack(alignment: .leading, spacing: 2) {
                Text(hasIssue ? "Students Needing Support" : "Satisfactory Cohort Standing")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(red: 0.09, green: 0.11, blue: 0.13))
                Text(viewModel.supportSummary)
                    .font(.system(size: 12))
                    .foregroundColor(Color(red: 0.35, green: 0.4, blue: 0.48))
                    .lineSpacing(2)
            }
            
            Spacer()
        }
        .padding(14)
        .background(cardBackground)
        .cornerRadius(14)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
    }

    // MARK: - 6. Subject-Wise Stress Breakdown
    private var subjectStressBreakdownCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("SUBJECT-WISE STRESS RADAR")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.gray)
                    Text("Student Stress by Course")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color(red: 0.09, green: 0.11, blue: 0.13))
                }
                Spacer()
                Text("\(subjectStress.count) Courses")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(Color(red: 0.85, green: 0.15, blue: 0.15))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color(red: 1.0, green: 0.90, blue: 0.90))
                    .cornerRadius(12)
            }

            SubjectStressChart(subjects: subjectStress.map(\.summary))
                .foregroundStyle(.primary)

            ForEach(subjectStress) { item in
                let isExpanded = expandedStressCourseId == item.courseId
                VStack(alignment: .leading, spacing: 8) {
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            expandedStressCourseId = isExpanded ? nil : item.courseId
                        }
                    }) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(item.courseId) • \(item.courseTitle)")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(Color(red: 0.09, green: 0.11, blue: 0.13))
                                    .multilineTextAlignment(.leading)
                                Text("\(item.stressMessagesCount) stressed message(s)")
                                    .font(.system(size: 11))
                                    .foregroundColor(.gray)
                            }
                            Spacer()
                            HStack(spacing: 6) {
                                Text("\(item.stressedStudentsCount) Stressed")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(Color(red: 0.85, green: 0.15, blue: 0.15))
                                    .cornerRadius(10)
                                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(.gray)
                            }
                        }
                    }

                    if isExpanded && !item.students.isEmpty {
                        VStack(spacing: 6) {
                            ForEach(item.students) { st in
                                HStack {
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(st.name)
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundColor(Color(red: 0.09, green: 0.11, blue: 0.13))
                                        Text("\(st.studentId) • Sem \(st.semester) (\(st.sectionCode))")
                                            .font(.system(size: 10))
                                            .foregroundColor(.gray)
                                    }
                                    Spacer()
                                    VStack(alignment: .trailing, spacing: 1) {
                                        Text(st.latestEmotion)
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundColor(Color(red: 0.85, green: 0.15, blue: 0.15))
                                        if let cgpa = st.cgpa {
                                            Text(String(format: "CGPA %.2f", cgpa))
                                                .font(.system(size: 10))
                                                .foregroundColor(.gray)
                                        }
                                    }
                                }
                                .padding(8)
                                .background(Color(red: 0.96, green: 0.98, blue: 1.0))
                                .cornerRadius(8)
                            }
                        }
                        .padding(.top, 2)
                    }
                }
                .padding(12)
                .background(Color(red: 0.98, green: 0.99, blue: 1.0))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.12), lineWidth: 1)
                )
            }
        }
        .padding(16)
        .background(cardBackground)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
    }
}
