//
//  NoteListView.swift
//  NotesJSON
//
//  Created by Andrew Hershey on 10/16/25.
//

import SwiftUI
import CoreData

struct NoteListView: View {
    var notes: FetchedResults<Note>
    @Environment(\.managedObjectContext) private var ctx
    @State private var selectedNote: Note?

    var body: some View {
        List {
            ForEach(notes) { note in
                Button {
                    selectedNote = note
                } label: {
                    NoteRowView(note: note)
                }
                .buttonStyle(.plain)
            }
            .onDelete(perform: deleteNotes)
        }
        .listStyle(.plain)
        .sheet(item: $selectedNote) { note in
            AddNoteView(existingNote: note)
        }
    }

    private func deleteNotes(at offsets: IndexSet) {
        for index in offsets {
            let note = notes[index]
            ctx.delete(note)
        }
        do {
            try ctx.save()
        } catch {
            print("Failed to delete note:", error.localizedDescription)
        }
    }
}

#Preview {
    let ctx = PersistenceController.shared.container.viewContext
    let request: NSFetchRequest<Note> = Note.fetchRequest()
    let _ = try? ctx.fetch(request)

    return Text("NoteListView Preview")
}
