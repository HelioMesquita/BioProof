//
//  RegisterViewController.swift
//  BioProof
//
//  Created by Hélio Mesquita on 05/04/26.
//

import UIKit
import Vision

class RegisterViewController: BaseCameraViewController {

    lazy var debugLabel: UILabel = {
        let title = UILabel()
        title.text = ""
        title.translatesAutoresizingMaskIntoConstraints = false
        title.numberOfLines = 0
        title.textAlignment = .center
        title.font = UIFont.preferredFont(forTextStyle: .title1)
        return title
    }()

    lazy var enableRectangleButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Disable Rectangle"

        let button = UIButton(configuration: config)
        button.addAction(UIAction { [weak self, weak button] _ in
            guard let self, let button else { return }

            self.faceLayer.isHidden.toggle()
            button.configuration?.title = self.faceLayer.isHidden ? "Enable Rectangle" : "Disable Rectangle"
        }, for: .touchUpInside)

        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    lazy var enableLandmarksButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Disable Landmarks"

        let button = UIButton(configuration: config)
        button.addAction(UIAction { [weak self, weak button] _ in
            guard let self, let button else { return }

            self.landmarksContainerLayer.isHidden.toggle()
            button.configuration?.title = self.landmarksContainerLayer.isHidden ? "Enable Landmarks" : "Disable Landmarks"
        }, for: .touchUpInside)

        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    lazy var registerButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Register User"

        let button = UIButton(configuration: config, primaryAction: UIAction { _ in
            self.showRegisterAlert()
        })
        button.translatesAutoresizingMaskIntoConstraints = false
        button.isEnabled = false
        return button
    }()

    lazy var stackButton: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [debugLabel, enableRectangleButton, enableLandmarksButton, registerButton])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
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

    override func didDetectFace(_ face: VNFaceObservation, landmarks: [VNFaceLandmarkRegion2D], yaw: Double, pitch: Double, roll: Double) {
        if abs(yaw) > 0.1 || abs(pitch) > 0.1 || abs(roll) > 0.1 {
            self.registerButton.isEnabled = false
            self.debugLabel.text = "Look straight to the camera"
        } else {
            self.debugLabel.text = ""
            self.registerButton.isEnabled = true
        }
    }

    override func didLoseFace() {
        self.registerButton.isEnabled = false
        self.debugLabel.text = "Tracking stopped — no face or multiple faces detected"
    }

    func showRegisterAlert() {
        let alert = UIAlertController(title: "Register User", message: "Enter your name", preferredStyle: .alert)

        alert.addTextField { textField in
            textField.placeholder = "Name"
            textField.autocapitalizationType = .words
        }

        let saveAction = UIAlertAction(title: "Save", style: .default) { [weak self, weak alert] _ in
            guard let self,
                  let name = alert?.textFields?.first?.text,
                  !name.isEmpty else { return }

            FaceStore.shared.save(name: name, landmarks: currentLandmarks)
            self.navigationController?.popViewController(animated: true) // ✅
        }

        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)

        alert.addAction(saveAction)
        alert.addAction(cancelAction)

        present(alert, animated: true)
    }
}
