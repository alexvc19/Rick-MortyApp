//
//  RMCharacterCardView.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//

import SwiftUI

struct CharacterCardView: View {
    let name: String
    let imageURL: String
    let species: String
    let status: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            AsyncImage(url: URL(string: imageURL)) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .frame(height: 150)
                case .success(let image):
                    image.resizable()
                        .scaledToFill()
                        .frame(height: 150)
                        .clipped()
                case .failure(_):
                    Image(systemName: "photo")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 150)
                        .foregroundColor(.gray)
                @unknown default:
                    EmptyView()
                }
            }
            Text(name)
                .font(.headline)
                .lineLimit(1)
                .foregroundStyle(.black)
            
            HStack {
                Text(species)
                    .font(.subheadline)
                    .foregroundStyle(.gray)
                Spacer()
                Text(status)
                    .font(.subheadline)
                    .foregroundStyle(statusColor)
            }
        }
        .padding()
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(radius: 4, y: 2)
    }
    
    private var statusColor: Color {
        switch status.lowercased() {
        case "alive": return .green
        case "dead": return .red
        default: return .gray
        }
    }
}
