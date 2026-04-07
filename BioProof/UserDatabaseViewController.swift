//
//  UserDatabaseViewController.swift
//  BioProof
//
//  Created by Hélio Mesquita on 05/04/26.
//

import UIKit

class UserDatabaseViewController: UIViewController {

    private var expandedIndexPaths: Set<IndexPath> = []

    private let regionNames = [
        "Face contour",
        "Left eyebrow",
        "Right eyebrow",
        "Left eye",
        "Right eye",
        "Outer lips"
    ]

    lazy var tableView: UITableView = {
        let table = UITableView(frame: .zero, style: .insetGrouped)
        table.translatesAutoresizingMaskIntoConstraints = false
        table.delegate = self
        table.dataSource = self
        table.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        return table
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Registered Users"
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }
}

extension UserDatabaseViewController: UITableViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int {
        FaceStore.shared.records.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        FaceStore.shared.records[section].name
    }

    // each section has 1 cell per landmark region
    // cada seção tem 1 célula por região de landmark
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let indexPath = IndexPath(row: 0, section: section)
        return expandedIndexPaths.contains(indexPath) ? regionNames.count : 0
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        let record = FaceStore.shared.records[indexPath.section]
        let regionName = regionNames[indexPath.row]

        // points of the corresponding region
        // pontos da região correspondente
        let points = record.landmarks[indexPath.row]
        let pointsText = points.map { "(\(String(format: "%.2f", $0.x)), \(String(format: "%.2f", $0.y)))" }.joined(separator: "  ")

        var content = cell.defaultContentConfiguration()
        content.text = regionName
        content.secondaryText = pointsText
        content.secondaryTextProperties.numberOfLines = 0
        content.secondaryTextProperties.font = .monospacedSystemFont(ofSize: 11, weight: .regular)
        cell.contentConfiguration = content
        cell.selectionStyle = .none

        return cell
    }
}

extension UserDatabaseViewController: UITableViewDelegate {

    // clicking the header expands/collapses the section
    // clique no header expande/colapsa a seção
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let record = FaceStore.shared.records[section]
        let indexPath = IndexPath(row: 0, section: section)
        let isExpanded = expandedIndexPaths.contains(indexPath)

        let header = UITableViewHeaderFooterView()
        var content = header.defaultContentConfiguration()
        content.text = record.name
        content.secondaryText = "\(record.landmarks.flatMap { $0 }.count) points"
        header.contentConfiguration = content

        // chevron
        // chevron
        let chevron = UIImageView(image: UIImage(systemName: isExpanded ? "chevron.up" : "chevron.down"))
        chevron.tintColor = .secondaryLabel
        chevron.translatesAutoresizingMaskIntoConstraints = false
        header.contentView.addSubview(chevron)
        NSLayoutConstraint.activate([
            chevron.trailingAnchor.constraint(equalTo: header.contentView.trailingAnchor, constant: -16),
            chevron.centerYAnchor.constraint(equalTo: header.contentView.centerYAnchor)
        ])

        let tap = HeaderTapGesture(target: self, action: #selector(handleHeaderTap(_:)))
        tap.section = section
        header.addGestureRecognizer(tap)

        return header
    }

    @objc func handleHeaderTap(_ gesture: HeaderTapGesture) {
        let section = gesture.section
        let indexPath = IndexPath(row: 0, section: section)
        let isExpanded = expandedIndexPaths.contains(indexPath)

        tableView.beginUpdates()
        if isExpanded {
            expandedIndexPaths.remove(indexPath)
        } else {
            expandedIndexPaths.insert(indexPath)
        }
        tableView.reloadSections(IndexSet(integer: section), with: .automatic)
        tableView.endUpdates()
    }
}

// custom gesture to carry the section index
// gesture customizado para carregar o índice da seção
class HeaderTapGesture: UITapGestureRecognizer {
    var section: Int = 0
}
