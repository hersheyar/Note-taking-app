//
//  NotesView.swift
//  NotesJSON
//
//  Created by Andrew Hershey on 10/14/25.
//

import SwiftUI
import CoreData
import UniformTypeIdentifiers

struct NotesView: View {
    @Environment(\.managedObjectContext) private var ctx

    @State private var searchText = ""
    @State private var showAddNote = false
    @State private var showSettings = false
    @State private var showImporter = false
    @State private var showExporter = false
    @State private var exportURL: URL?
    @State private var selectedNote: Note?

    @FetchRequest private var notes: FetchedResults<Note>

    init() {
        let request: NSFetchRequest<Note> = Note.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Note.timestamp, ascending: false)]
        _notes = FetchRequest(fetchRequest: request, animation: .default)
    }

    var body: some View {
        NavigationStack {
            VStack {
                SearchBarView(text: $searchText)
                    .onChange(of: searchText) {
                        applySearchFilter()
                    }

                if notes.isEmpty {
                    Spacer()
                    Text("No notes found")
                        .foregroundStyle(.secondary)
                    Spacer()
                } else {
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
                }
            }
            .navigationTitle("Notes")
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        showImporter = true
                    } label: {
                        Image(systemName: "square.and.arrow.down")
                    }

                    Button {
                        handleExport()
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }

                    Button {
                        showAddNote = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }

                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $showAddNote) {
                AddNoteView()
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .sheet(item: $selectedNote) { note in
                AddNoteView(existingNote: note)
            }
            .fileExporter(
                isPresented: $showExporter,
                document: exportURL.flatMap { url in
                    try? JSONFile(data: Data(contentsOf: url))
                },
                contentType: .json,
                defaultFilename: "notes-export"
            ) { result in
                if case .failure(let error) = result {
                    print("Export failed:", error.localizedDescription)
                }
            }
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.json]) { result in
                handleImport(result)
            }
        }
    }

    // MARK: - Filtering
    private func applySearchFilter() {
        if searchText.isEmpty {
            notes.nsPredicate = nil
        } else {
            let titlePredicate = NSPredicate(format: "title CONTAINS[cd] %@", searchText)
            let contentPredicate = NSPredicate(format: "content CONTAINS[cd] %@", searchText)
            notes.nsPredicate = NSCompoundPredicate(orPredicateWithSubpredicates: [titlePredicate, contentPredicate])
        }
    }

    // MARK: - Export / Import
    private func handleExport() {
        do {
            let allNotes = try fetchAllNotes(ctx)
            exportURL = try exportNotesToDocuments(allNotes)
            showExporter = true
        } catch {
            print("Export failed:", error.localizedDescription)
        }
    }

    private func handleImport(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            do {
                try decodeNoteDTOs(from: url, into: ctx, replace: false)
                print("Imported successfully from:", url.lastPathComponent)
            } catch {
                print("Import failed:", error.localizedDescription)
            }
        case .failure(let error):
            print("File import error:", error.localizedDescription)
        }
    }

    // MARK: - Delete Functions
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
    NotesView()
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
}
