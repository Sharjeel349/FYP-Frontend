import Foundation
import Combine

@MainActor
class PsychiatristStudentDetailViewModel: ObservableObject {
    @Published var eegSessions: [StudentEEGSession] = []
    @Published var stressedMessages: [StressedMessageItem] = []
    @Published var selectedSessionId: Int?
    @Published var clampArtifacts = true
    @Published var isLoading = true
    @Published var errorMessage: String?

    let capLimit = 5.0

    var selectedSession: StudentEEGSession? {
        eegSessions.first { $0.sessionId == selectedSessionId } ?? eegSessions.first
    }

    var hasBrainwaveData: Bool {
        guard let session = selectedSession else { return false }
        return session.dataPoints.contains { point in
            point.alphaPower != 0 || point.betaPower != 0 || point.thetaPower != 0
        }
    }

    var maximumRatio: Double {
        selectedSession?.dataPoints.map { $0.ratio }.max() ?? 3.5
    }

    var chartUpperBound: Double {
        let upper = maximumRatio * 1.1
        return max(3.6, clampArtifacts ? min(upper, capLimit) : upper)
    }

    func plottedRatio(_ ratio: Double) -> Double {
        clampArtifacts ? min(ratio, capLimit) : ratio
    }

    func loadStudentClinicalData(studentId: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let service = PsychiatristService.shared
            async let sessions = service.fetchStudentEEGSessions(studentId: studentId)
            async let messages = service.fetchStudentStressedMessages(studentId: studentId)
            let (loadedSessions, loadedMessages) = try await (sessions, messages)
            eegSessions = loadedSessions
            stressedMessages = loadedMessages
            selectedSessionId = selectedSession?.sessionId
        } catch {
            errorMessage = "Could not load clinical telemetry: \(error.localizedDescription)"
        }
    }
}
