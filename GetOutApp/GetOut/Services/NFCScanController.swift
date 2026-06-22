@preconcurrency import CoreNFC
import Foundation
import Observation

/// One generic "read the tag's unique key" controller, shared by onboarding
/// pairing and alarm dismissal verification.
///
/// Reads the hardware identifier (UID) of ISO 14443 / ISO 15693 / FeliCa tags,
/// so blank tags work out of the box — no NDEF payload required.
@MainActor
@Observable
final class NFCScanController: NSObject {
    enum Phase: Equatable {
        case idle
        case scanning
        /// Raw unique key read from a tag. Hash it with `PairedTag.digest(of:)`
        /// before storing or comparing.
        case read(Data)
        case failed(String)
    }

    private(set) var phase: Phase = .idle
    private var session: NFCTagReaderSession?

    var isAvailable: Bool {
        NFCTagReaderSession.readingAvailable
    }

    func beginScan(prompt: String) {
        guard NFCTagReaderSession.readingAvailable else {
            phase = .failed("NFC scanning isn't available on this device.")
            return
        }
        guard session == nil else { return }

        phase = .scanning
        let session = NFCTagReaderSession(pollingOption: [.iso14443, .iso15693], delegate: self, queue: nil)
        session?.alertMessage = prompt
        session?.begin()
        self.session = session
    }

    func reset() {
        session?.invalidate()
        session = nil
        phase = .idle
    }

    private func finish(with phase: Phase) {
        self.phase = phase
        session = nil
    }
}

extension NFCScanController: NFCTagReaderSessionDelegate {
    nonisolated func tagReaderSessionDidBecomeActive(_ session: NFCTagReaderSession) {}

    nonisolated func tagReaderSession(_ session: NFCTagReaderSession, didInvalidateWithError error: Error) {
        let nfcError = error as? NFCReaderError
        let userCanceled = nfcError?.code == .readerSessionInvalidationErrorUserCanceled
        let message = error.localizedDescription
        Task { @MainActor in
            // A successful read invalidates the session too — don't clobber it.
            if case .read = self.phase { return }
            self.finish(with: userCanceled ? .idle : .failed(message))
        }
    }

    nonisolated func tagReaderSession(_ session: NFCTagReaderSession, didDetect tags: [NFCTag]) {
        guard let detected = tags.first else { return }
        // CoreNFC delivers the connect completion on the session's own queue;
        // the session and tag are only ever touched there, never concurrently.
        nonisolated(unsafe) let session = session
        nonisolated(unsafe) let tag = detected
        session.connect(to: tag) { error in
            guard error == nil else {
                session.invalidate(errorMessage: "Couldn't connect to the tag. Try again.")
                return
            }
            guard let key = Self.uniqueKey(for: tag) else {
                session.invalidate(errorMessage: "This tag type isn't supported.")
                return
            }
            session.alertMessage = "Tag read."
            session.invalidate()
            Task { @MainActor in
                self.finish(with: .read(key))
            }
        }
    }

    private nonisolated static func uniqueKey(for tag: NFCTag) -> Data? {
        switch tag {
        case .miFare(let mifare): mifare.identifier
        case .iso15693(let iso15693): iso15693.identifier
        case .feliCa(let felica): felica.currentIDm
        case .iso7816(let iso7816): iso7816.identifier
        @unknown default: nil
        }
    }
}
