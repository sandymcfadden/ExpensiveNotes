//
//  NoteListView.swift
//  ExpensiveNotes
//
//  Created by Sandy McFadden on 2025-11-21.
//

import SwiftUI
import SwiftData

struct NoteListView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @Query(sort: \Note.timestamp, order: .reverse) private var notes: [Note]
    @Binding var selectedNote: Note?
    @Binding var columnVisibility: NavigationSplitViewVisibility
    @State private var searchText = ""
    @State private var showPaywall = false

    private var filteredNotes: [Note] {
        if searchText.isEmpty {
            return notes
        } else {
            return notes.filter { note in
                note.title.localizedCaseInsensitiveContains(searchText) ||
                note.body.localizedCaseInsensitiveContains(searchText)
            }
        }
    }

    var body: some View {
        List(selection: $selectedNote) {
            ForEach(filteredNotes) { note in
                NavigationLink(value: note) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(note.title.isEmpty ? "Untitled" : note.title)
                            .font(.headline)
                            .lineLimit(1)

                        if !note.firstLine.isEmpty {
                            Text(note.firstLine)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .onDelete(perform: deleteNotes)
        }
        .navigationTitle("Notes")
        .searchable(text: $searchText, prompt: "Search notes")
        .toolbar {
            ToolbarItem(placement: .principal) {
                HStack(spacing: 8) {
                    Text("Notes")
                        .font(.headline)
                    if subscriptionManager.isSubscribed {
                        Text("PRO")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color(red: 1.0, green: 0.843, blue: 0.0))
                            .cornerRadius(6)
                    }
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: addNote) {
                    Label("Add Note", systemImage: "plus")
                }
            }
            ToolbarItem(placement: .navigationBarLeading) {
                EditButton()
            }
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }

    private func addNote() {
        // Check if user can add a note
        if subscriptionManager.canAddNote(currentNoteCount: notes.count) {
            withAnimation {
                let newNote = Note(title: "", body: "")
                modelContext.insert(newNote)
                selectedNote = newNote
                // Hide the sidebar on iPhone to show the editor
                columnVisibility = .detailOnly
            }
        } else {
            // Show paywall
            showPaywall = true
        }
    }

    private func deleteNotes(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(filteredNotes[index])
            }
        }
    }
}
