//
//  BioProofScanView.swift
//  BioProof
//
//  Created by Hélio Mesquita on 06/04/26.
//

import UIKit

// MARK: - 1. Main Scan View (UIKit)
// MARK: - 1. A View Principal de Scan (UIKit)
class BioProofScanView: UIView {

    // Colors based on the PoC visual identity
    // Cores baseadas na identidade visual da PoC
    private let themeBlue = UIColor(red: 0.22, green: 0.61, blue: 0.96, alpha: 1.0) // #399CF5
    private let darkBackground = UIColor(white: 0.1, alpha: 1.0)

    // Layers for high-performance vector drawing
    // Layers para desenho vetorial de alta performance
    private let backgroundLayer = CALayer()
    private let frameLayer = CAShapeLayer()
    private let faceMeshLayer = CAShapeLayer()

    // MARK: - Initializers
    // MARK: - Inicializadores
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    // MARK: - Setup
    private func setupView() {
        backgroundColor = .clear
        // The rounded background will be drawn by the layer
        // O fundo arredondado será desenhado pela layer

        // A. Background Layer (The dark rounded card)
        // A. Layer de Fundo (O card escuro arredondado)
        backgroundLayer.backgroundColor = darkBackground.cgColor
        backgroundLayer.cornerRadius = 24
        backgroundLayer.masksToBounds = true
        layer.addSublayer(backgroundLayer)

        // B. Frame Layer (The corners/brackets)
        // B. Layer da Moldura (Os cantos/brackets)
        frameLayer.strokeColor = themeBlue.withAlphaComponent(0.6).cgColor
        frameLayer.lineWidth = 2
        frameLayer.fillColor = nil
        layer.addSublayer(frameLayer)

        // C. Face Mesh Layer (The face with landmarks)
        // C. Layer da Malha Facial (O rosto com landmarks)
        faceMeshLayer.strokeColor = themeBlue.cgColor
        faceMeshLayer.lineWidth = 1
        faceMeshLayer.fillColor = nil
        // Stroke only, no fill
        // Não preencher, apenas linhas

        // Adding Glow effect - Crucial for the "Tech" look
        // Adicionando o efeito de brilho (Glow) - Crucial para o visual "Tech"
        faceMeshLayer.shadowColor = themeBlue.cgColor
        faceMeshLayer.shadowRadius = 4
        faceMeshLayer.shadowOpacity = 1.0
        faceMeshLayer.shadowOffset = .zero

        // Optional: Dash effect (dotted lines) as seen in the original reference
        // Opcional: Efeito de dash (linhas pontilhadas) como na imagem original
        // faceMeshLayer.lineDashPattern = [2, 2]

        layer.addSublayer(faceMeshLayer)

        // D. "Am I alive?" Label (Recreating the top part of the image)
        // D. Label "am I alive?" (Recriando o topo da imagem)
    }

    // MARK: - Layout (Where the drawing happens)
    // MARK: - Layout (Onde o desenho acontece)
    override func layoutSubviews() {
        super.layoutSubviews()

        // 1. Define basic frames
        // 1. Definir os frames básicos
        backgroundLayer.frame = bounds

        // Define the central scan area (20px internal padding)
        // Definir a área central de scan (20px de padding interno)
        let scanArea = bounds.insetBy(dx: 20, dy: 60)

        // 2. Draw the frame corners
        // 2. Desenhar os cantos da moldura
        frameLayer.path = createScanningFramePath(in: scanArea).cgPath

        // 3. Draw the stylized face mesh
        // 3. Desenhar a malha facial estilizada
        // In a real app, this path would come from Vision's VNFaceLandmarks2D
        // Em um app real, este path viria dos VNFaceLandmarks2D do Vision
        faceMeshLayer.path = createStaticFaceMeshPath(in: scanArea).cgPath
    }

    // MARK: - Path Helpers (Vector Drawing)
    // MARK: - Path Helpers (Desenho Vetorial)

    /// Creates the path for the four corners of the scanning frame
    /// Cria o caminho para os quatro cantos da moldura
    private func createScanningFramePath(in rect: CGRect) -> UIBezierPath {
        let path = UIBezierPath()
        let cornerLength: CGFloat = 20

        // Top Left
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + cornerLength))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX + cornerLength, y: rect.minY))

        // Top Right
        path.move(to: CGPoint(x: rect.maxX - cornerLength, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + cornerLength))

        // Bottom Right
        path.move(to: CGPoint(x: rect.maxX, y: rect.maxY - cornerLength))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX - cornerLength, y: rect.maxY))

        // Bottom Left
        path.move(to: CGPoint(x: rect.minX + cornerLength, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - cornerLength))

        return path
    }

    /// Creates a static, stylized face mesh simulating landmark detection
    /// Cria uma malha facial estática e estilizada que simula a detecção de landmarks
    private func createStaticFaceMeshPath(in rect: CGRect) -> UIBezierPath {
        let path = UIBezierPath()
        let center = CGPoint(x: rect.midX, y: rect.midY - 10)

        // Simple relative coordinates to draw a symbolic face
        // Coordenadas relativas simples para desenhar um rosto simbólico
        let scale: CGFloat = rect.width * 0.4

        // 1. Face Contour (A simple oval)
        // 1. Contorno do rosto (Um oval simples)
        let faceRect = CGRect(x: center.x - scale, y: center.y - scale * 1.3, width: scale * 2, height: scale * 2.6)
        path.append(UIBezierPath(ovalIn: faceRect))

        // 2. Eyes (Landmarks) and Eyebrows
        // 2. Olhos (Landmarks) e Sobrancelhas
        let eyeY = center.y - scale * 0.3
        let eyeOffset = scale * 0.4
        let eyebrowY = center.y - scale * 0.6

        // Helper to add landmark points (small circles)
        // Helper para adicionar pontos (pequenos círculos)
        func addPoint(at point: CGPoint) {
            let p = UIBezierPath(arcCenter: point, radius: 2, startAngle: 0, endAngle: .pi * 2, clockwise: true)
            path.append(p)
        }

        // Draw Left Eye (3 connected points)
        // Desenhar Olho Esquerdo (3 pontos conectados)
        let leftEye = CGPoint(x: center.x - eyeOffset, y: eyeY)
        let le1 = CGPoint(x: leftEye.x - 10, y: leftEye.y)
        let le2 = CGPoint(x: leftEye.x + 10, y: leftEye.y)
        addPoint(at: le1); addPoint(at: le2)
        path.move(to: le1); path.addLine(to: le2)

        // Left Eyebrow (Landmarks in an arc)
        // Sobrancelha Esquerda (Landmarks em arco)
        let leb1 = CGPoint(x: center.x - eyeOffset - 15, y: eyebrowY)
        let leb2 = CGPoint(x: center.x - eyeOffset, y: eyebrowY - 5)
        let leb3 = CGPoint(x: center.x - eyeOffset + 15, y: eyebrowY)
        addPoint(at: leb1); addPoint(at: leb2); addPoint(at: leb3)
        path.move(to: leb1); path.addLine(to: leb2); path.addLine(to: leb3)

        // Draw Right Eye (Mirrored logic)
        // Desenhar Olho Direito (Mesma lógica espelhada)
        let rightEye = CGPoint(x: center.x + eyeOffset, y: eyeY)
        let re1 = CGPoint(x: rightEye.x - 10, y: rightEye.y)
        let re2 = CGPoint(x: rightEye.x + 10, y: rightEye.y)
        addPoint(at: re1); addPoint(at: re2)
        path.move(to: re1); path.addLine(to: re2)

        // Right Eyebrow
        // Sobrancelha Direita
        let reb1 = CGPoint(x: center.x + eyeOffset - 15, y: eyebrowY)
        let reb2 = CGPoint(x: center.x + eyeOffset, y: eyebrowY - 5)
        let reb3 = CGPoint(x: center.x + eyeOffset + 15, y: eyebrowY)
        addPoint(at: reb1); addPoint(at: reb2); addPoint(at: reb3)
        path.move(to: reb1); path.addLine(to: reb2); path.addLine(to: reb3)

        // 3. Nose (Connected points in an inverted T-shape)
        // 3. Nariz (Pontos conectados em T invertido)
        let noseTop = CGPoint(x: center.x, y: center.y - 10)
        let noseBottom = CGPoint(x: center.x, y: center.y + scale * 0.3)
        let noseLeft = CGPoint(x: center.x - 15, y: center.y + scale * 0.3)
        let noseRight = CGPoint(x: center.x + 15, y: center.y + scale * 0.3)
        addPoint(at: noseTop); addPoint(at: noseBottom); addPoint(at: noseLeft); addPoint(at: noseRight)
        path.move(to: noseTop); path.addLine(to: noseBottom)
        path.move(to: noseLeft); path.addLine(to: noseRight)

        // 4. Lips (Points and arc)
        // 4. Lábios (Pontos e arco)
        let lipsY = center.y + scale * 0.6
        let lipsLeft = CGPoint(x: center.x - 25, y: lipsY)
        let lipsCenterBottom = CGPoint(x: center.x, y: lipsY + 10)
        let lipsRight = CGPoint(x: center.x + 25, y: lipsY)
        addPoint(at: lipsLeft); addPoint(at: lipsCenterBottom); addPoint(at: lipsRight)
        path.move(to: lipsLeft); path.addLine(to: lipsCenterBottom); path.addLine(to: lipsRight)
        path.addLine(to: lipsLeft) // Close lower lip
        // Fechar lábio inferior

        return path
    }
}
