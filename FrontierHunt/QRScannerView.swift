//
//  QRScannerView.swift
//  FrontierHunt
//
//  Created by Ignatius Ivan Wijaya on 30/12/26.
//

import SwiftUI
import VisionKit
import Vision

struct QRScannerView: UIViewControllerRepresentable {
    var onScan: (String) -> Void
    
    func makeUIViewController(context: Context) -> DataScannerViewController {
        let scanner = DataScannerViewController(recognizedDataTypes: [.barcode(symbologies: [.qr])], qualityLevel: .balanced, recognizesMultipleItems: false, isHighlightingEnabled: true)
        scanner.delegate = context.coordinator
        return scanner
    }
    
    func updateUIViewController(_ scanner: DataScannerViewController, context: Context){
        try? scanner.startScanning()
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onScan: onScan)
    }
    
    
    final class Coordinator: NSObject, DataScannerViewControllerDelegate{
        let onScan: (String) ->Void
        private var didScan = false
        
        init(onScan: @escaping (String) -> Void) {
            self.onScan = onScan
        }
        
        func dataScanner(_ dataScanner: DataScannerViewController, didAdd addedItems:[RecognizedItem], allItems: [RecognizedItem]) {
            guard !didScan, let first = addedItems.first, case .barcode(let barcode) = first, let text = barcode.payloadStringValue
                    else { return
            }
            didScan = true
            dataScanner.stopScanning()
            onScan(text)
        }
    }
    
}

