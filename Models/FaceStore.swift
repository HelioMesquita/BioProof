//
//  FaceStore.swift
//  BioProof
//
//  Created by Hélio Mesquita on 05/04/26.
//

import UIKit

class FaceStore {
    static let shared = FaceStore()

    private let key = "face_records"
    private(set) var records: [FaceRecord] = []

    init() { load() }

    func save(name: String, landmarks: [[CGPoint]]) {
        let record = FaceRecord(
            id: UUID(),
            name: name,
            landmarks: landmarks.map { $0.map { PointData($0) } }
        )
        records.append(record)
        persist()
    }

    private func persist() {
        let data = try? JSONEncoder().encode(records)
        UserDefaults.standard.set(data, forKey: key)
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key) else { return }
        records = (try? JSONDecoder().decode([FaceRecord].self, from: data)) ?? []
    }
}

struct FaceRecord: Codable {
    let id: UUID
    let name: String
    let landmarks: [[PointData]]  // cada região é um array de pontos
}

struct PointData: Codable {
    let x, y: CGFloat

    init(_ point: CGPoint) {
        x = point.x
        y = point.y
    }

    var cgPoint: CGPoint { CGPoint(x: x, y: y) }
}
