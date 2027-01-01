import Foundation


class VoiceService {
    static let shared = VoiceService()
    private let network = NetworkManager()

    func uploadVoice(
        sessionId: Int,
        fileData: Data,
        fileName: String,
        emotion: String,
        onEvent: @escaping (VoiceStreamEvent) async -> Void
    ) async throws -> VoiceResponse {
        let endpoint = "/\(sessionId)/voice"
        let parameters = [
            "emotion": emotion,
            "stream": "true"
        ]

        let (bytes, _) = try await network.uploadFileStream(
            url: endpoint,
            fileData: fileData,
            fileName: fileName,
            parameters: parameters,
            bearerToken: AuthService.shared.advisorToken
        )

        let decoder = JSONDecoder()
        var finalResponse: VoiceResponse?

        for try await line in bytes.lines {
            guard !line.isEmpty, let data = line.data(using: .utf8) else {
                continue
            }

            let event = try decoder.decode(VoiceStreamEvent.self, from: data)
            await onEvent(event)

            if event.type == "error" {
                throw NSError(
                    domain: "VoiceStream",
                    code: 1,
                    userInfo: [
                        NSLocalizedDescriptionKey: event.message ?? "Voice processing failed"
                    ]
                )
            }
            if event.type == "complete" {
                finalResponse = event.data
            }
        }

        guard let finalResponse else {
            throw NSError(
                domain: "VoiceStream",
                code: 2,
                userInfo: [
                    NSLocalizedDescriptionKey: "The server ended the voice stream early"
                ]
            )
        }
        return finalResponse
    }
}
