
//
//  ExportImport.swift
//  NotesJSON
//
//  Created by Andrew Hershey on 10/14/25.
//

import Foundation
import CoreData

public struct NoteDTO: Codable, Hashable {
    public let title: String
    public let content: String
    public let timestamp: Date
}

struct NoteKey: Hashable {
    let title: String
    let timestamp: Date
}

public func makeDTO(from notes: [Note]) -> [NoteDTO] {
    notes.compactMap { n in
        guard let title = n.title,
              let content = n.content,
              let ts = n.timestamp else { return nil }
        return NoteDTO(title: title, content: content, timestamp: ts)
    }
}

public func fetchAllNotes(_ ctx: NSManagedObjectContext) throws -> [Note] {
    let req: NSFetchRequest<Note> = Note.fetchRequest()
    req.sortDescriptors = [NSSortDescriptor(key: "timestamp", ascending: false)]
    return try ctx.fetch(req)
}

public func documentsURL() -> URL {
    let u = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    print("Documents URL:", u.path)
    return u
}

@discardableResult
public func exportNotesToDocuments(_ notes: [Note]) throws -> URL {
    let dtos = makeDTO(from: notes)
    let data = try JSONEncoder().encode(dtos)
    let stamp = ISO8601DateFormatter().string(from: Date()).replacingOccurrences(of: ":", with: "-")
    let url = documentsURL().appendingPathComponent("notes-\(stamp).json")
    try data.write(to: url, options: .atomic)
    print("Exported to:", url.path)
    return url
}

public func decodeNoteDTOs(from url: URL, into ctx: NSManagedObjectContext, replace: Bool) throws {
    let data = try Data(contentsOf: url)
    let dtos = try JSONDecoder().decode([NoteDTO].self, from: data)
    try importNotes(from: dtos, into: ctx, replace: replace)
}

public func importNotes(from dtos: [NoteDTO], into ctx: NSManagedObjectContext, replace: Bool) throws {
    if replace {
        try deleteAllNotes(in: ctx)
    }
    
    var existingKeys = Set<NoteKey>()
    
    if !replace {
        let existing = try fetchAllNotes(ctx)
        existingKeys = Set(existing.compactMap { keyFor($0) })
    }
    
    for dto in dtos {
        let key = NoteKey(title: dto.title, timestamp: dto.timestamp)
        if replace || !existingKeys.contains(key) {
            let n = Note(context: ctx)
            n.title = dto.title
            n.content = dto.content
            n.timestamp = dto.timestamp
        }
    }
    
    try ctx.save()
    print("Import complete. replace=\(replace) count=\(dtos.count)")
}

public func deleteAllNotes(in ctx: NSManagedObjectContext) throws {
    let f: NSFetchRequest<NSFetchRequestResult> = Note.fetchRequest()
    let d = NSBatchDeleteRequest(fetchRequest: f)
    try ctx.execute(d)
    try ctx.save()
    print("All notes deleted.")
}

private func keyFor(_ note: Note) -> NoteKey? {
    guard let title = note.title,
          let ts = note.timestamp else { return nil }
    return NoteKey(title: title, timestamp: ts)
}
