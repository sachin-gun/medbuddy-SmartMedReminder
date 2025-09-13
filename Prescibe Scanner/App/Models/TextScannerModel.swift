//
//  TextScannerModel.swift
//  Prescibe Scanner
//
//  Created by Sachin on 2025-07-10.
//

import Foundation
import AVFoundation
import Vision
import UIKit

// MARK: - Text Scanner Model
class TextScanner: NSObject, ObservableObject {
    private var captureSession: AVCaptureSession?
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var textRecognitionRequest: VNRecognizeTextRequest?
    private var completionHandler: ((String) -> Void)?
    private var videoDataOutput: AVCaptureVideoDataOutput?
    private var currentFrame: CGImage?
    private weak var currentView: UIView?
    
    override init() {
        super.init()
        setupTextRecognition()
    }
    
    deinit {
        stopCamera()
    }
    
    func checkPermissions() -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            return true
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    print("Camera permission granted: \(granted)")
                }
            }
            return false
        case .denied, .restricted:
            print("Camera access denied or restricted")
            return false
        @unknown default:
            return false
        }
    }
    
    func setupCamera(on view: UIView) {
        print("Setting up camera...")
        
        // Store reference to the view
        currentView = view
        
        // Check camera permission first
        guard AVCaptureDevice.authorizationStatus(for: .video) == .authorized else {
            print("Camera not authorized")
            return
        }
        
        captureSession = AVCaptureSession()
        captureSession?.sessionPreset = .high
        
        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else {
            print("No video capture device available")
            return
        }
        
        let videoInput: AVCaptureDeviceInput
        
        do {
            videoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)
        } catch {
            print("Error creating video input: \(error)")
            return
        }
        
        if (captureSession?.canAddInput(videoInput) == true) {
            captureSession?.addInput(videoInput)
            print("Video input added successfully")
        } else {
            print("Cannot add video input")
            return
        }
        
        // Setup video data output for frame capture
        videoDataOutput = AVCaptureVideoDataOutput()
        videoDataOutput?.setSampleBufferDelegate(self, queue: DispatchQueue.global(qos: .userInitiated))
        
        if let videoDataOutput = videoDataOutput,
           (captureSession?.canAddOutput(videoDataOutput) == true) {
            captureSession?.addOutput(videoDataOutput)
            print("Video data output added successfully")
        } else {
            print("Cannot add video data output")
        }
        
        previewLayer = AVCaptureVideoPreviewLayer(session: captureSession!)
        previewLayer?.frame = view.layer.bounds
        previewLayer?.videoGravity = .resizeAspectFill
        
        view.layer.addSublayer(previewLayer!)
        print("Preview layer added to view")
        
        DispatchQueue.global(qos: .background).async {
            self.captureSession?.startRunning()
            print("Capture session started")
        }
    }
    
    func stopCamera() {
        DispatchQueue.global(qos: .background).async {
            self.captureSession?.stopRunning()
            print("Capture session stopped")
        }
    }
    
    func isCameraRunning() -> Bool {
        return captureSession?.isRunning ?? false
    }
    
    func restartCamera() {
        stopCamera()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // Restart camera after a short delay
            if let view = self.currentView {
                self.setupCamera(on: view)
            }
        }
    }
    
    private func setupTextRecognition() {
        textRecognitionRequest = VNRecognizeTextRequest { [weak self] request, error in
            guard let observations = request.results as? [VNRecognizedTextObservation] else { 
                DispatchQueue.main.async {
                    self?.completionHandler?("No text detected")
                }
                return 
            }
            
            let recognizedStrings = observations.compactMap { observation in
                observation.topCandidates(1).first?.string
            }
            
            DispatchQueue.main.async {
                self?.completionHandler?(recognizedStrings.joined(separator: " "))
            }
        }
        
        textRecognitionRequest?.recognitionLevel = .accurate
        textRecognitionRequest?.usesLanguageCorrection = true
        textRecognitionRequest?.recognitionLanguages = ["en-US"]
    }
    
    func startScanning(completion: @escaping (String) -> Void) {
        completionHandler = completion
        
        guard let currentFrame = currentFrame else {
            completion("No frame available for scanning")
            return
        }
        
        let requestHandler = VNImageRequestHandler(cgImage: currentFrame, options: [:])
        
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try requestHandler.perform([self.textRecognitionRequest!])
            } catch {
                DispatchQueue.main.async {
                    completion("Error scanning text: \(error.localizedDescription)")
                }
            }
        }
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate
extension TextScanner: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        
        let ciImage = CIImage(cvImageBuffer: imageBuffer)
        let context = CIContext()
        
        guard let cgImage = context.createCGImage(ciImage, from: ciImage.extent) else { return }
        
        DispatchQueue.main.async {
            self.currentFrame = cgImage
        }
    }
}
