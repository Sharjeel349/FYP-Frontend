//
//  MuseManager.swift
//  FYP
//
//  Created by Sharjeel Ahmed on 26/04/2026.
//

import Foundation
import SwiftUI
import Combine
import CoreBluetooth

class MuseManager: ObservableObject, XvMuseDelegate {
    static let shared = MuseManager()
    
    @Published var isConnecting = false
    @Published var isConnected = false
    
    // Associated chat session ID so the backend tags the EEG stream with the current session
    var activeSessionId: Int? = nil
    
    var muse: XvMuse
    
    // Internal buffer for raw 4-channel samples: [[tp9, af7, af8, tp10], ...]
    private var rawBuffer: [[Double]] = []
    private let bufferQueue = DispatchQueue(label: "com.fyp.eeg.stream.queue")
    private var isSending = false
    private let network = NetworkManager()
    
    private init() {
        self.muse = XvMuse()
        self.muse.delegate = self
    }
    
    // MARK: - App Controls
    func connectHeadset() {
        print("Attempting to connect to Muse headband via Bluetooth...")
        DispatchQueue.main.async {
            self.isConnecting = true
        }
        muse.lookForNearbyMuses()
    }
    
    func disconnectHeadset() {
        print("Disconnecting headset...")
        muse.bluetooth.disconnect()
        DispatchQueue.main.async {
            self.isConnected = false
            self.isConnecting = false
        }
    }
    
    func endSession() {
        if isConnected || isConnecting {
            disconnectHeadset()
        }
        activeSessionId = nil
        bufferQueue.async {
            self.rawBuffer.removeAll()
        }
    }

    func startStreamingData() {
        print("Starting Muse EEG stream...")
        muse.startMuse()
    }
    
    func pauseStreamingData() {
        print("Pausing Muse EEG stream...")
        muse.bluetooth.pauseStreaming()
    }
    
    // MARK: - XvMuseDelegate Connection Protocol
    func museIsAttemptingConnection() {
        print("Muse is attempting connection...")
    }
    
    func museIsConnecting() {
        print("Muse is connecting...")
    }
    
    func didFindNearby(muses: [CBPeripheral]) {
        if let foundHeadband = muses.first {
            print("Found headband: \(foundHeadband.name ?? "Unknown"), connecting...")
            muse.userSelectedMuse(museDevice: foundHeadband)
        }
    }
    
    func museDidConnect() {
        DispatchQueue.main.async {
            self.isConnecting = false
            self.isConnected = true
            print("SUCCESS: Muse Connected! Starting raw EEG stream to backend...")
            self.startStreamingData()
        }
    }
    
    func museDidDisconnect() {
        DispatchQueue.main.async {
            self.isConnected = false
            self.isConnecting = false
        }
    }
    
    func museLostConnection() {
        DispatchQueue.main.async {
            self.isConnected = false
            self.isConnecting = false
        }
    }
    
    // MARK: - Raw EEG Stream Ingestion & Backend Transmission
    func didReceiveRawEEG(samples: [[Double]]) {
        // Collect raw 4-channel microvolts (TP9, AF7, AF8, TP10) without any frontend math
        bufferQueue.async { [weak self] in
            guard let self = self else { return }
            self.rawBuffer.append(contentsOf: samples)
            
            // Limit buffer size to avoid unbounded memory if connection drops
            if self.rawBuffer.count > 2560 {
                self.rawBuffer.removeFirst(self.rawBuffer.count - 2560)
            }
            
            // Dispatch chunk if not currently transmitting and at least 64 samples (~0.25s) are ready
            if !self.isSending && self.rawBuffer.count >= 64 {
                self.dispatchNextChunk()
            }
        }
    }
    
    private func dispatchNextChunk() {
        guard !rawBuffer.isEmpty && !isSending else { return }
        isSending = true
        
        let countToSend = min(128, rawBuffer.count)
        let chunk = Array(rawBuffer.prefix(countToSend))
        rawBuffer.removeFirst(countToSend)
        
        let sessionId = self.activeSessionId
        
        Task {
            defer {
                self.bufferQueue.async { [weak self] in
                    guard let self = self else { return }
                    self.isSending = false
                    // Continue streaming if more data accumulated
                    if self.rawBuffer.count >= 64 {
                        self.dispatchNextChunk()
                    }
                }
            }
            
            var body: [String: Any] = [
                "samples": chunk
            ]
            if let sid = sessionId {
                body["session_id"] = sid
            }
            
            do {
                _ = try await self.network.request(url: "/eeg/stream", method: "POST", body: body)
                print("📡 [MuseManager] Successfully streamed \(chunk.count) samples to backend (session_id=\(sessionId ?? -1))")
            } catch {
                print("❌ [MuseManager] Streaming error to /eeg/stream: \(error.localizedDescription)")
            }
        }
    }
    
    func didReceive(eegPacket: XvEEGPacket) {
        // Raw streaming is handled via didReceiveRawEEG
    }
    
    func didReceive(commandResponse: [String : Any]) {
        print("Muse System Update: \(commandResponse)")
    }
}

public struct XvEEGPacket {
    public var sensors: [XvEEGSensorPacket]
}

public struct XvEEGSensorPacket {
    public var area: String
    public var index: Int
    public var spectrum: [Double]
}

public enum XvEEGScalpLocation: String {
    case TP = "TP"
    case AF = "AF"
}
