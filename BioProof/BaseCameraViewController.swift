//
//  BaseCameraViewController.swift
//  BioProof
//
//  Created by Hélio Mesquita on 05/04/26.
//

import AVFoundation
import UIKit
import Vision

enum CameraError: Error {
    case inputProblem
    case outoutProblem
    case frontalCameraNotFound
}

class BaseCameraViewController: UIViewController {

    // MARK: - Layers

    lazy var faceLayer: CAShapeLayer = {
        let layer = CAShapeLayer()
        layer.borderColor = UIColor.green.cgColor
        layer.borderWidth = 2
        return layer
    }()

    lazy var landmarksContainerLayer: CALayer = {
        let layer = CALayer()
        return layer
    }()

    lazy var previewLayer: AVCaptureVideoPreviewLayer = {
        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.frame = view.bounds
        previewLayer.videoGravity = .resizeAspectFill
        return previewLayer
    }()

    // MARK: - Capture

    lazy var session: AVCaptureSession = {
        let session = AVCaptureSession()
        session.sessionPreset = .high
        return session
    }()

    private let sessionQueue = DispatchQueue(label: "camera.session.queue")

    // MARK: - State

    private(set) var currentLandmarks: [[CGPoint]] = []
    private var faceYaw: NSNumber = 0
    private var facePitch: NSNumber = 0
    private var faceRoll: NSNumber = 0

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupPreviewLayer()
        setupOverlayLayers()
        setupSession()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer.frame = view.bounds
        landmarksContainerLayer.frame = view.bounds
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if session.isRunning {
            session.stopRunning()
        }
    }

    // MARK: - Setup

    private func setupPreviewLayer() {
        view.layer.addSublayer(previewLayer)
    }

    private func setupOverlayLayers() {
        view.layer.addSublayer(faceLayer)
        view.layer.addSublayer(landmarksContainerLayer)
        landmarksContainerLayer.frame = view.bounds
    }

    private func setupSession() {
        sessionQueue.async { [weak self] in
            do {
                self?.session.beginConfiguration()
                try self?.setupInput()
                try self?.setupOutput()
                self?.session.commitConfiguration()
                self?.session.startRunning()
            } catch {
                print(error)
            }
        }
    }

    private func setupInput() throws {
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front) else {
            throw CameraError.frontalCameraNotFound
        }
        let input = try AVCaptureDeviceInput(device: device)
        guard session.canAddInput(input) else { throw CameraError.inputProblem }
        session.addInput(input)
    }

    private func setupOutput() throws {
        let output = AVCaptureVideoDataOutput()
        output.setSampleBufferDelegate(self, queue: DispatchQueue(label: "videoQueue"))
        guard session.canAddOutput(output) else { throw CameraError.outoutProblem }
        session.addOutput(output)
    }

    // MARK: - Coordinate Conversion

    func convertVisionRect(_ boundingBox: CGRect, bufferSize: CGSize, viewSize: CGSize) -> CGRect {
        let scaleX = viewSize.width / bufferSize.width
        let scaleY = viewSize.height / bufferSize.height
        let scale = max(scaleX, scaleY)

        let scaledWidth = bufferSize.width * scale
        let scaledHeight = bufferSize.height * scale

        let offsetX = (scaledWidth - viewSize.width) / 2
        let offsetY = (scaledHeight - viewSize.height) / 2

        let x = boundingBox.origin.x * scaledWidth - offsetX
        let y = (1 - boundingBox.origin.y - boundingBox.height) * scaledHeight - offsetY
        let width = boundingBox.width * scaledWidth
        let height = boundingBox.height * scaledHeight

        return CGRect(x: x, y: y, width: width, height: height)
    }

    func convertLandmarkPoint(_ point: CGPoint, faceBoundingBox: CGRect, bufferSize: CGSize, viewSize: CGSize) -> CGPoint {
        let faceRect = convertVisionRect(faceBoundingBox, bufferSize: bufferSize, viewSize: viewSize)
        let x = faceRect.origin.x + point.x * faceRect.width
        let y = faceRect.origin.y + (1 - point.y) * faceRect.height
        return CGPoint(x: x, y: y)
    }

    // MARK: - Landmark Rendering

    func makePointLayer(at point: CGPoint, color: UIColor = .green, radius: CGFloat = 2) -> CAShapeLayer {
        let layer = CAShapeLayer()
        let rect = CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2)
        layer.path = UIBezierPath(ovalIn: rect).cgPath
        layer.fillColor = color.cgColor
        return layer
    }

    func clearLandmarkPoints() {
        landmarksContainerLayer.sublayers?.forEach { $0.removeFromSuperlayer() }
    }

    // MARK: - Vision Callback (override in subclasses)
    // MARK: - Vision Callback (override nas subclasses)

    /// Called when only one face is detected with all landmarks present
    /// Chamado quando apenas um rosto é detectado com todos os landmarks presentes
    func didDetectFace(_ face: VNFaceObservation, landmarks: [VNFaceLandmarkRegion2D], yaw: Double, pitch: Double, roll: Double) {}

    /// Called when no face or more than one face is detected
    /// Chamado quando nenhum rosto ou mais de um é detectado
    func didLoseFace() {}

}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate

extension BaseCameraViewController: AVCaptureVideoDataOutputSampleBufferDelegate {

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }

        let bufferWidth = CVPixelBufferGetWidth(pixelBuffer)
        let bufferHeight = CVPixelBufferGetHeight(pixelBuffer)
        let bufferSize = CGSize(width: bufferHeight, height: bufferWidth)

        let requestRectangle = VNDetectFaceRectanglesRequest { [weak self] request, error in
            self?.handleRectangleResult(request: request, error: error)
        }

        let requestLandmark = VNDetectFaceLandmarksRequest { [weak self] request, error in
            self?.handleLandmarksResult(request: request, error: error, bufferSize: bufferSize)
        }

        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .leftMirrored, options: [:])
        try? handler.perform([requestRectangle, requestLandmark])
    }

    // Only FaceRectangle returns the pitch value
    // Somente FaceRectangle retorna o valor de pitch
    private func handleRectangleResult(request: VNRequest, error: Error?) {
        guard let results = request.results as? [VNFaceObservation],
              error == nil,
              results.count == 1,
              let face = results.first else { return }

        print("yaw: \(String(describing: face.yaw))")
        print("pitch: \(String(describing: face.pitch))")
        print("roll: \(String(describing: face.roll))")

        faceYaw = face.yaw ?? 0
        facePitch = face.pitch ?? 0
        faceRoll = face.roll ?? 0
    }

    private func handleLandmarksResult(request: VNRequest, error: Error?, bufferSize: CGSize) {
        guard let results = request.results as? [VNFaceObservation], error == nil else { return }

        guard results.count == 1, let face = results.first, let landmarks = face.landmarks else {
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                didLoseFace()
            }
            return
        }

        let regions: [VNFaceLandmarkRegion2D?] = [
            landmarks.faceContour,
            landmarks.leftEyebrow,
            landmarks.rightEyebrow,
            landmarks.leftEye,
            landmarks.rightEye,
            landmarks.outerLips
        ]

        guard !regions.contains(where: { $0 == nil }) else { return }
        let selectedRegions = regions.compactMap { $0 }
        currentLandmarks = selectedRegions.map { $0.normalizedPoints }

        // Update overlay on the main thread
        // Atualiza overlay na main thread
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }

            let finalRect = self.convertVisionRect(face.boundingBox, bufferSize: bufferSize, viewSize: self.view.bounds.size)
            self.faceLayer.frame = finalRect

            self.clearLandmarkPoints()
            for region in selectedRegions {
                for point in region.normalizedPoints {
                    let converted = self.convertLandmarkPoint(point, faceBoundingBox: face.boundingBox, bufferSize: bufferSize, viewSize: self.view.bounds.size)
                    self.landmarksContainerLayer.addSublayer(self.makePointLayer(at: converted))
                }
            }
            didDetectFace(face, landmarks: selectedRegions, yaw: faceYaw.doubleValue, pitch: facePitch.doubleValue, roll: faceRoll.doubleValue)
        }
    }
}
