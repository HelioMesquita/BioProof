//
//  HomeViewController.swift
//  iamalive
//
//  Created by Hélio Mesquita on 04/04/26.
//

import UIKit

class HomeViewController: UIViewController {

    let guide = UILayoutGuide()

    lazy var logo: UIView = {
        let scanView = BioProofScanView()
        scanView.translatesAutoresizingMaskIntoConstraints = false
        return scanView
    }()

    lazy var titleLabel: UILabel = {
        let title = UILabel()
        title.text = "BioProof"
        title.translatesAutoresizingMaskIntoConstraints = false
        title.numberOfLines = 0
        title.textAlignment = .center
        title.font = UIFont.preferredFont(forTextStyle: .title1)
        return title
    }()

    lazy var subtitleLabel: UILabel = {
        let title = UILabel()
        title.text = "Proof of Concept: Secure Facil biometric identification and active liveness verification"
        title.translatesAutoresizingMaskIntoConstraints = false
        title.numberOfLines = 0
        title.textAlignment = .center
        title.font = UIFont.preferredFont(forTextStyle: .body)
        return title
    }()

    lazy var allRegisteredButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "User Database"
        config.image = UIImage(systemName: "list.bullet")
        config.imagePadding = 8

        let button = UIButton(configuration: config, primaryAction: UIAction { _ in
            self.navigationController?.pushViewController(UserDatabaseViewController(), animated: true)
        })
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    lazy var registerButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Register New Face"
        config.image = UIImage(systemName: "person.fill.viewfinder")
        config.imagePadding = 8

        let button = UIButton(configuration: config, primaryAction: UIAction { _ in
            self.navigationController?.pushViewController(RegisterViewController(), animated: true)
        })
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    lazy var detectButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Verify Liveness"
        config.image = UIImage(systemName: "faceid")
        config.imagePadding = 8

        let button = UIButton(configuration: config, primaryAction: UIAction { _ in
            self.navigationController?.pushViewController(LivenessViewController(), animated: true)
        })
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    lazy var stackButton: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [registerButton, detectButton, allRegisteredButton])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .systemBackground

        view.addSubview(titleLabel)
        view.addSubview(subtitleLabel)
        view.addSubview(stackButton)
        view.addLayoutGuide(guide)
        view.addSubview(logo)

        NSLayoutConstraint.activate([
            guide.topAnchor.constraint(equalTo: view.topAnchor),
            guide.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 2.0/3.0),

            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: 11),
            titleLabel.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: -11),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 11),
            subtitleLabel.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: 11),
            subtitleLabel.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: -11),

            logo.centerYAnchor.constraint(equalTo: self.view.centerYAnchor),
            logo.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            logo.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.8), // 80% da largura da tela
            logo.heightAnchor.constraint(equalTo: logo.widthAnchor, multiplier: 0.75), // Proporção 4:5

            stackButton.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            stackButton.topAnchor.constraint(equalTo: guide.bottomAnchor),
            stackButton.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: 11),
            stackButton.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: -11)
        ])
    }

}
