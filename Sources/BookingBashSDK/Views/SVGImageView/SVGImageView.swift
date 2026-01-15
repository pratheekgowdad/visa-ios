//
//  SVGImageView.swift
//  VisaActivity
//

import SwiftUI
import SDWebImageSVGCoder // ✅ New Import

struct SVGImageView: View {
    let url: URL
    @State private var uiImage: UIImage? = nil

    var body: some View {
        Group {
            if let img = uiImage {
                Image(uiImage: img)
                    .resizable()
                    .aspectRatio(contentMode: .fit) // Ensure it doesn't distort
                    .frame(width: 20, height: 14)
                    .clipShape(RoundedRectangle(cornerRadius: 2))
            } else {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 20, height: 14)
            }
        }
        .onAppear {
            loadSVG(from: url)
        }
        .onChange(of: url) { newURL in
            loadSVG(from: newURL)
        }
    }

    private func loadSVG(from url: URL) {
        uiImage = nil // Reset
        DispatchQueue.global(qos: .background).async {
            // ✅ Fetch data manually (same as before)
            guard let data = try? Data(contentsOf: url) else { return }
            
            // ✅ REPLACEMENT: Use SDImageSVGCoder to decode the data
            // This replaces 'SVGKImage(data: data)'
            if let generatedImage = SDImageSVGCoder.shared.decodedImage(with: data, options: nil) {
                DispatchQueue.main.async {
                    self.uiImage = generatedImage
                }
            }
        }
    }
}