//
//  SearchBarView.swift
//  NotesJSON
//
//  Created by Andrew Hershey on 10/16/25.
//

import SwiftUI

struct SearchBarView: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            TextField("Search notes...", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
                .disableAutocorrection(true)
        }
        .padding(10)
        .background(Color(.systemGray6))
        .cornerRadius(10)
        .padding(.horizontal)
        .padding(.top, 8)
    }
}

#Preview {
    SearchBarView(text: .constant("Sample search"))
}
