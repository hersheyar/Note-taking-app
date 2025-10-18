//
//  AddNoteView.swift
//  NotesJSON
//
//  Created by Andrew Hershey on 10/16/25.
//

import SwiftUI
import CoreData

struct AddNoteView: View {
    @Environment(\.managedObjectContext) private var ctx
    @Environment(\.dismiss) private var dismiss
    
    @State private var title = ""
    @State private var content = ""
    
    // Optional note to edit
    var existingNote: Note?
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Title") {
                    TextField("Enter note title", text: $title)
                        .textInputAutocapitalization(.sentences)
                }
                
                Section("Content") {
                    TextEditor(text: $content)
                        .frame(minHeight: 200)
                }
            }
            .navigationTitle(existingNote == nil ? "New Note" : "Edit Note")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveNote()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                // If editing, load note data into fields
                if let note = existingNote {
                    title = note.title ?? ""
                    content = note.content ?? ""
                }
            }
        }
    }
    
    private func saveNote() {
        let note = existingNote ?? Note(context: ctx)
        note.title = title
        note.content = content
        note.timestamp = Date()
        
        do {
            try ctx.save()
            dismiss()
        } catch {
            print("Failed to save note:", error.localizedDescription)
        }
    }
}

#Preview {
    AddNoteView()
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
}
