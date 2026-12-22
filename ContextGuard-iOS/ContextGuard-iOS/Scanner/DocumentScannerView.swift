//
//  DocumentScannerView.swift
//  ContextGuard
//
//  Created by Mikhail Khinevich on 27.02.26.
//

import SwiftUI

import VisionKit

struct DocumentScannerView: UIViewControllerRepresentable {
    var onScan: ([CGImage]) -> Void
    var onCancel: () -> Void
    var onError: (any Error) -> Void

    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let scanner = VNDocumentCameraViewController()
        scanner.delegate = context.coordinator
        return scanner
    }
    
    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onScan: onScan, onCancel: onCancel, onError: onError)
    }
    
    @MainActor
    class Coordinator: NSObject, @MainActor VNDocumentCameraViewControllerDelegate {
        let onScan: ([CGImage]) -> Void
        let onCancel: () -> Void
        let onError: (any Error) -> Void
        
        init(
            onScan: @escaping ([CGImage]) -> Void,
            onCancel: @escaping () -> Void,
            onError: @escaping (any Error) -> Void
        ) {
            self.onScan = onScan
            self.onCancel = onCancel
            self.onError = onError
        }
        
        /// Hands the page images back; OCR happens in `TextRecognizer`, off the main actor.
        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
            let pages = (0..<scan.pageCount).compactMap { scan.imageOfPage(at: $0).cgImage }
            onScan(pages)
        }
        
        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            onCancel()
        }
        
        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: Error) {
            onError(error)
        }
    }
}
