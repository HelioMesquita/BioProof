//
//  LivenessViewController.swift
//  BioProof
//
//  Created by Hélio Mesquita on 06/04/26.
//


import UIKit
import Vision

enum LivenessStep {
    case lookStraight   // look straight at the camera
                        // olhar direto para a câmera
    case turnLeft       // turn left
                        // virar para a esquerda
    case turnRight      // turn right
                        // virar para a direita
    case lookUp         // look up
                        // olhar para cima
    case blink          // blink
                        // piscar
    case completed      // passed everything
                        // passou em tudo
}

class LivenessViewController: BaseCameraViewController {

    lazy var debugLabel: UILabel = {
        let title = UILabel()
        title.text = ""
        title.translatesAutoresizingMaskIntoConstraints = false
        title.numberOfLines = 0
        title.textAlignment = .center
        title.font = UIFont.preferredFont(forTextStyle: .title1)
        return title
    }()

    lazy var startCheckButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Start Checking"

        let button = UIButton(configuration: config, primaryAction: UIAction { _ in
            self.startCheckButton.isEnabled = false
            self.startVerification = true
            self.currentStep = .turnLeft
            self.debugLabel.text = ""
            self.blinkCount = 0
            self.leftEyeWasClosed = false
            self.updateUI()
        })
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    lazy var stackButton: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [debugLabel, startCheckButton])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private var currentStep: LivenessStep = .turnLeft
    private var blinkCount = 0
    private var leftEyeWasClosed = false
    private var startVerification = false

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        faceLayer.isHidden = true
        landmarksContainerLayer.isHidden = true
    }

    func setupView() {
        view.backgroundColor = .systemBackground
        view.addSubview(stackButton)
        NSLayoutConstraint.activate([
            stackButton.bottomAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            stackButton.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: 11),
            stackButton.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: -11)
        ])
    }

    override func didLoseFace() {
        self.debugLabel.text = "Tracking stopped — no face or multiple faces detected"
    }

    override func didDetectFace(_ face: VNFaceObservation, landmarks: [VNFaceLandmarkRegion2D], yaw: Double, pitch: Double, roll: Double) {
        guard startVerification else { return }

        switch currentStep {
        case .lookStraight:
            // Wait for the face to be centered before starting
            // Espera o rosto estar centralizado antes de começar
            if abs(yaw) < 0.1 && abs(pitch) < 0.1 {
                advanceStep()
            }

        case .turnLeft:
            // negative yaw = turned left
            // yaw negativo = virou para a esquerda
            if yaw < -0.4 {
                advanceStep()
            }

        case .turnRight:
            // positive yaw = turned right
            // yaw positivo = virou para a direita
            if yaw > 0.4 {
                advanceStep()
            }

        case .lookUp:
            // positive pitch = looked up
            // pitch positivo = olhou para cima
            if pitch < -0.3 {
                advanceStep()
            }

        case .blink:
            let ear = calculateEAR(points: landmarks[3].normalizedPoints)
            let isClosed = ear < 0.2

            // Count only when the eye reopens (transition closed -> open)
            // Conta apenas quando o olho reabre (transição fechado → aberto)
            if leftEyeWasClosed && !isClosed {
                blinkCount += 1
            }
            leftEyeWasClosed = isClosed

            if blinkCount >= 5 {
                advanceStep()
            }

        case .completed:
            break
        }

        updateUI()
    }

    private func advanceStep() {
        switch currentStep {
        case .lookStraight: currentStep = .turnLeft
        case .turnLeft:     currentStep = .turnRight
        case .turnRight:    currentStep = .lookUp
        case .lookUp:       currentStep = .blink
        case .blink:        currentStep = .completed
        case .completed:    break
        }
    }

    private func updateUI() {
        switch self.currentStep {
        case .lookStraight: self.debugLabel.text = "Look straight at the camera"
        case .turnLeft:     self.debugLabel.text = "Turn your head left"
        case .turnRight:    self.debugLabel.text = "Turn your head right"
        case .lookUp:       self.debugLabel.text = "Look up"
        case .blink:        self.debugLabel.text = "Blink 5 times (\(self.blinkCount)/5)"
        case .completed:    self.handleLivenessCompleted()
        }
    }

    private func handleLivenessCompleted() {
        debugLabel.text = "Liveness confirmed!"
        // here you call FaceMatcher to identify who it is
        // aqui você chama o FaceMatcher para identificar quem é
        checkIdentity()
    }

    private func checkIdentity() {
        self.startCheckButton.isEnabled = true

        guard let match = FaceMatcher.shared.identify(landmarks: currentLandmarks) else {
            debugLabel.text = "Liveness confirmed! Hello, Unknown person"
            return
        }
        debugLabel.text = "Liveness confirmed! Hello, \(match.name)!"
    }

    private func calculateEAR(points: [CGPoint]) -> CGFloat {
        guard points.count >= 6 else { return 1 }
        let vertical   = distance(points[1], points[5]) + distance(points[2], points[4])
        let horizontal = distance(points[0], points[3]) * 2
        return vertical / horizontal
    }

    private func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
        sqrt(pow(a.x - b.x, 2) + pow(a.y - b.y, 2))
    }

}
