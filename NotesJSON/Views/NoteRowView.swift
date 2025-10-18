//
//  NoteRowView.swift
//  NotesJSON
//
//  Created by Andrew Hershey on 10/16/25.
//

import SwiftUI
import CoreData

struct NoteRowView: View {
    let note: Note
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(note.title ?? "Untitled")
                .font(.headline)
            Text(note.content ?? "")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)
            if let ts = note.timestamp {
                Text(ts, style: .date)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    let context = PersistenceController.shared.container.viewContext
    let example = Note(context: context)
    example.title = "Sample Note"
    example.content = "This is an example note."
    example.timestamp = Date()
    
    return NoteRowView(note: example)
        .padding()
}

