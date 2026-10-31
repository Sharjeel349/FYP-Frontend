//
//  AtRiskRadarView.swift
//  FYP
//
//  Created for Academic Warning & At-Risk Radar screen matching Stitch.
//

import SwiftUI

struct AtRiskRadarView: View {
    let atRiskStudents: [AtRiskStudent]
    let backgroundColor = Color(red: 0.94, green: 0.95, blue: 0.97)
    
    var body: some View {
        ZStack {
            backgroundColor.ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Header Banner
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.red)
                        Text("Early Warning Intervention Radar")
                            .font(.headline)
                            .fontWeight(.bold)
                    }
                    .padding(.top, 8)
                    
                    Text("Students flagged below required semester CGPA thresholds or carrying prerequisite course failures.")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    if atRiskStudents.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "checkmark.shield.fill")
                                .font(.system(size: 44))
                                .foregroundColor(.green)
                            Text("All Advisees in Good Standing")
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 60)
                    } else {
                        ForEach(atRiskStudents) { student in
                            atRiskCard(student)
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 30)
            }
        }
        .navigationTitle("At-Risk Radar")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    @ViewBuilder
    private func atRiskCard(_ student: AtRiskStudent) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Circle()
                    .fill(Color.red.opacity(0.12))
                    .frame(width: 42, height: 42)
                    .overlay(
                        Image(systemName: "person.fill")
                            .foregroundColor(.red)
                    )
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(student.name)
                        .font(.subheadline)
                        .fontWeight(.bold)
                    Text("\(student.studentId) • Section \(student.sectionCode) (Sem \(student.semester))")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(String(format: "%.2f", student.cgpa ?? 0.0))
                        .font(.title3)
                        .fontWeight(.heavy)
                        .foregroundColor(.red)
                    Text("Target: \(String(format: "%.2f", student.minRequiredCgpa ?? 2.0))")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }
            
            Divider()
            
            // Risk Factors Tags
            VStack(alignment: .leading, spacing: 6) {
                ForEach(student.riskFactors ?? [], id: \.self) { factor in
                    HStack(spacing: 6) {
                        Circle().fill(Color.red).frame(width: 6, height: 6)
                        Text(factor)
                            .font(.caption)
                            .foregroundColor(.red.opacity(0.9))
                    }
                }
            }
            
            // Recommended Action Box
            HStack(spacing: 8) {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.orange)
                    .font(.caption)
                Text(student.recommendedAction ?? "Schedule advising meeting.")
                    .font(.caption2)
                    .foregroundColor(.black.opacity(0.8))
            }
            .padding(10)
            .background(Color.orange.opacity(0.08))
            .cornerRadius(8)
            
            NavigationLink(destination: StudentDossierView(studentId: student.studentId)) {
                HStack {
                    Text("View 360° Academic Dossier")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    Spacer()
                    Image(systemName: "arrow.right")
                }
                .foregroundColor(Color(red: 0.14, green: 0.36, blue: 0.58))
                .padding(.top, 4)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.red.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
    }
}
