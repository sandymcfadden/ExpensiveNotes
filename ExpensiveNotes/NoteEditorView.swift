//
//  NoteEditorView.swift
//  ExpensiveNotes
//
//  Created by Sandy McFadden on 2025-11-21.
//

import SwiftUI

struct NoteEditorView: View {
    @Bindable var note: Note
    @State private var isPreviewMode = false

    var body: some View {
        VStack(spacing: 0) {
            // Title field
            if isPreviewMode {
                Text(note.title.isEmpty ? "Untitled" : note.title)
                    .font(.title)
                    .bold()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.systemBackground))
            } else {
                TextField("Title", text: $note.title, axis: .vertical)
                    .font(.title)
                    .bold()
                    .padding()
                    .background(Color(.systemBackground))
            }

            Divider()

            // Body field
            if isPreviewMode {
                ScrollView {
                    if note.body.isEmpty {
                        Text("No content")
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                    } else {
                        MarkdownView(note: note)
                    }
                }
            } else {
                TextEditor(text: $note.body)
                    .font(.body)
                    .padding(.horizontal)
                    .scrollContentBackground(.hidden)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    isPreviewMode.toggle()
                }) {
                    Label(isPreviewMode ? "Edit" : "Preview", systemImage: isPreviewMode ? "pencil" : "eye")
                }
            }
        }
    }
}

struct MarkdownView: View {
    @Bindable var note: Note

    private let goldColor = Color(red: 1.0, green: 0.843, blue: 0.0) // #FFD700

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            let lines = note.body.components(separatedBy: .newlines)
            var inCodeBlock = false
            var codeBlockContent: [String] = []

            ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                renderLine(line, lineIndex: index)
            }
        }
        .padding()
        .textSelection(.enabled)
    }

    @ViewBuilder
    private func renderLine(_ line: String, lineIndex: Int) -> some View {
        // Code blocks
        if line.hasPrefix("```") {
            Divider()
        } else if isInCodeBlock(lineIndex) {
            Text(line)
                .font(.system(.body, design: .monospaced))
                .padding(.vertical, 2)
                .padding(.horizontal, 12)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(4)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        // Headings
        else if line.hasPrefix("# ") {
            Text(line.dropFirst(2))
                .font(.largeTitle)
                .bold()
                .frame(maxWidth: .infinity, alignment: .leading)
        } else if line.hasPrefix("## ") {
            Text(line.dropFirst(3))
                .font(.title)
                .bold()
                .frame(maxWidth: .infinity, alignment: .leading)
        } else if line.hasPrefix("### ") {
            Text(line.dropFirst(4))
                .font(.title2)
                .bold()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        // Checkboxes
        else if line.hasPrefix("- [x] ") || line.hasPrefix("- [ ] ") {
            let isChecked = line.hasPrefix("- [x] ")
            let text = String(line.dropFirst(6))

            HStack(alignment: .top, spacing: 8) {
                Button(action: {
                    toggleCheckbox(at: lineIndex)
                }) {
                    Image(systemName: isChecked ? "checkmark.square.fill" : "square")
                        .foregroundStyle(isChecked ? goldColor : .secondary)
                }
                .buttonStyle(.plain)

                renderInlineMarkdown(text)
            }
        }
        // Numbered lists
        else if line.range(of: #"^\d+\.\s"#, options: .regularExpression) != nil {
            if let match = line.range(of: #"^\d+\.\s"#, options: .regularExpression) {
                let number = String(line[match])
                let text = String(line[match.upperBound...])

                HStack(alignment: .top, spacing: 8) {
                    Text(number)
                    renderInlineMarkdown(text)
                }
            }
        }
        // Bullet lists
        else if line.hasPrefix("- ") {
            HStack(alignment: .top, spacing: 8) {
                Text("•")
                renderInlineMarkdown(String(line.dropFirst(2)))
            }
        }
        // Blockquotes
        else if line.hasPrefix("> ") {
            HStack(spacing: 8) {
                Rectangle()
                    .fill(goldColor.opacity(0.3))
                    .frame(width: 4)

                renderInlineMarkdown(String(line.dropFirst(2)))
                    .italic()
            }
            .padding(.vertical, 4)
        }
        // Regular text
        else if !line.isEmpty {
            renderInlineMarkdown(line)
        }
    }

    private func isInCodeBlock(_ lineIndex: Int) -> Bool {
        let lines = note.body.components(separatedBy: .newlines)
        var inBlock = false

        for (index, line) in lines.enumerated() {
            if line.hasPrefix("```") {
                if index < lineIndex {
                    inBlock.toggle()
                } else if index == lineIndex {
                    return false
                } else {
                    break
                }
            }
        }

        return inBlock
    }

    private func toggleCheckbox(at lineIndex: Int) {
        var lines = note.body.components(separatedBy: .newlines)

        guard lineIndex < lines.count else { return }

        let line = lines[lineIndex]
        if line.hasPrefix("- [x] ") {
            lines[lineIndex] = line.replacingOccurrences(of: "- [x] ", with: "- [ ] ")
        } else if line.hasPrefix("- [ ] ") {
            lines[lineIndex] = line.replacingOccurrences(of: "- [ ] ", with: "- [x] ")
        }

        note.body = lines.joined(separator: "\n")
    }

    @ViewBuilder
    private func renderInlineMarkdown(_ text: String) -> some View {
        let components = parseInlineComponents(text)

        HStack(spacing: 0) {
            ForEach(Array(components.enumerated()), id: \.offset) { _, component in
                switch component {
                case .text(let str):
                    Text(str)
                case .bold(let str):
                    Text(str).bold()
                case .italic(let str):
                    Text(str).italic()
                case .code(let str):
                    Text(str)
                        .font(.system(.body, design: .monospaced))
                        .foregroundColor(.purple)
                case .link(let linkText, let url):
                    if let url = URL(string: url) {
                        Link(linkText, destination: url)
                            .foregroundColor(goldColor)
                    } else {
                        Text("[\(linkText)](\(url))")
                            .foregroundColor(goldColor)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func parseInlineComponents(_ text: String) -> [InlineComponent] {
        var components: [InlineComponent] = []
        var currentText = text

        while !currentText.isEmpty {
            // Check for links [text](url)
            if let linkRange = currentText.range(of: #"\[([^\]]+)\]\(([^\)]+)\)"#, options: .regularExpression) {
                // Add text before link
                let beforeLink = String(currentText[..<linkRange.lowerBound])
                if !beforeLink.isEmpty {
                    components.append(.text(beforeLink))
                }

                // Extract link text and URL
                let linkMatch = String(currentText[linkRange])
                if let textMatch = linkMatch.range(of: #"\[([^\]]+)\]"#, options: .regularExpression),
                   let urlMatch = linkMatch.range(of: #"\(([^\)]+)\)"#, options: .regularExpression) {
                    let linkText = String(linkMatch[textMatch]).dropFirst().dropLast()
                    let url = String(linkMatch[urlMatch]).dropFirst().dropLast()
                    components.append(.link(String(linkText), String(url)))
                }

                currentText = String(currentText[linkRange.upperBound...])
            }
            // Check for bold
            else if let boldRange = currentText.range(of: #"\*\*(.*?)\*\*"#, options: .regularExpression) {
                let beforeBold = String(currentText[..<boldRange.lowerBound])
                if !beforeBold.isEmpty {
                    components.append(.text(beforeBold))
                }

                let boldText = String(String(currentText[boldRange]).dropFirst(2).dropLast(2))
                components.append(.bold(boldText))

                currentText = String(currentText[boldRange.upperBound...])
            }
            // Check for italic
            else if let italicRange = currentText.range(of: #"\*([^\*]+)\*"#, options: .regularExpression) {
                let beforeItalic = String(currentText[..<italicRange.lowerBound])
                let afterItalic = italicRange.upperBound < currentText.endIndex ? String(currentText[italicRange.upperBound]) : ""

                // Skip if this is part of a bold marker
                if beforeItalic.hasSuffix("*") || afterItalic.hasPrefix("*") {
                    components.append(.text(String(currentText.prefix(1))))
                    currentText = String(currentText.dropFirst())
                    continue
                }

                if !beforeItalic.isEmpty {
                    components.append(.text(beforeItalic))
                }

                let italicText = String(String(currentText[italicRange]).dropFirst(1).dropLast(1))
                components.append(.italic(italicText))

                currentText = String(currentText[italicRange.upperBound...])
            }
            // Check for inline code
            else if let codeRange = currentText.range(of: #"`([^`]+)`"#, options: .regularExpression) {
                let beforeCode = String(currentText[..<codeRange.lowerBound])
                if !beforeCode.isEmpty {
                    components.append(.text(beforeCode))
                }

                let codeText = String(String(currentText[codeRange]).dropFirst(1).dropLast(1))
                components.append(.code(codeText))

                currentText = String(currentText[codeRange.upperBound...])
            } else {
                components.append(.text(currentText))
                break
            }
        }

        return components
    }
}

enum InlineComponent {
    case text(String)
    case bold(String)
    case italic(String)
    case code(String)
    case link(String, String)
}

#Preview {
    NavigationStack {
        NoteEditorView(note: Note(title: "Sample Note", body: "# Heading 1\n\nThis is **bold** and this is *italic*.\n\n## Heading 2\n\n- Item 1\n- Item 2\n- Item 3\n\n```\ncode block\n```"))
    }
}
