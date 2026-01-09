//
//  CTNoteCard.swift
//  WWDC2025
//
//  Created by bx11 on 2024/11/20.
//

import SwiftUI

struct CTNoteCard: View {
  let note: CTNote
  
  var body: some View {
    
    HStack(alignment: .center, spacing: 8) {
        Image(note.icon)
          .resizable()
          .aspectRatio(contentMode: .fit)
          .frame(width: 52, height: 52)
          .shadow(radius: 4)
        
        VStack(alignment: .leading) {
          
          Text(note.title)
            .bold()
            .font(.body)
          
          Text(note.content)
            .lineLimit(2, reservesSpace: true)
            .font(.footnote)
        }
        .foregroundStyle(.primary)
        Spacer()
      }
  }
}

#Preview {
  CTNoteCard(note: AppModel.notes[5])
    .background(.blue)
}
