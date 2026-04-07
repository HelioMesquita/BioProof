//
//  FaceMatcher.swift
//  BioProof
//
//  Created by Hélio Mesquita on 06/04/26.
//

import UIKit

class FaceMatcher {
    static let shared = FaceMatcher()

    // Returns the name of the closest person and the distance
    // Retorna o nome da pessoa mais próxima e a distância
    func identify(landmarks: [[CGPoint]], threshold: CGFloat = 0.05) -> (name: String, distance: CGFloat)? {
        let records = FaceStore.shared.records
        guard !records.isEmpty else { return nil }

        // Calculates the distance for each saved face
        // Calcula distância para cada rosto salvo
        let results = records.compactMap { record -> (String, CGFloat)? in
            let distance = self.distance(from: landmarks, to: record.landmarks.map { $0.map { $0.cgPoint } })
            return (record.name, distance)
        }

        // Gets the closest one
        // Pega o mais próximo
        guard let best = results.min(by: { $0.1 < $1.1 }) else { return nil }

        // If the distance is greater than the threshold, it doesn't recognize anyone
        // Se a distância for maior que o threshold, não reconhece ninguém
        guard best.1 < threshold else { return nil }

        return best
    }

    private func distance(from a: [[CGPoint]], to b: [[CGPoint]]) -> CGFloat {
        let flatA = a.flatMap { $0 }
        let flatB = b.flatMap { $0 }

        // Must have the same number of points to compare
        // Precisa ter o mesmo número de pontos para comparar
        guard flatA.count == flatB.count, !flatA.isEmpty else { return .infinity }

        let totalDistance = zip(flatA, flatB).reduce(CGFloat(0)) { sum, pair in
            let dx = pair.0.x - pair.1.x
            let dy = pair.0.y - pair.1.y
            return sum + sqrt(dx*dx + dy*dy)
        }

        // Average distance per point
        // Distância média por ponto
        return totalDistance / CGFloat(flatA.count)
    }
}
