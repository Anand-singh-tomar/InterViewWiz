//
//  FullScreenTextView.swift
//  IntervieWiz
//
//  Created by Anand Singh on 19/12/25.
//

import SwiftUI

import SwiftUI

struct FullScreenTextView: View {

    let title: String
    let isEditable: Bool

    // For editable text
    @Binding var text: String

    @Environment(\.dismiss) private var dismiss
    @State private var fontSize: CGFloat = 18

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {

                // MARK: - HEADER
                HStack {
                    Text(title)
                        .font(.headline)

                    Spacer()

                    Button {
                        fontSize += 2
                    } label: {
                        Image(systemName: "plus.magnifyingglass")
                    }

                    Button {
                        fontSize = max(12, fontSize - 2)
                    } label: {
                        Image(systemName: "minus.magnifyingglass")
                    }
                }
                .padding()
                .background(Color(.systemBackground))

                Divider()

                // MARK: - CONTENT
                ScrollView {
                    if isEditable {
                        TextEditor(text: $text)
                            .font(.system(size: fontSize))
                            .padding()
                            .frame(minHeight: 300)
                    } else {
                        Text(text)
                            .font(.system(size: fontSize))
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }

                // MARK: - FOOTER
                Button {
                    dismiss()
                } label: {
                    Text(isEditable ? "Save & Close" : "Close")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(14)
                        .padding()
                }
            }
            .navigationBarHidden(true)
        }
    }
}

#Preview {
//    FullScreenTextView(title: "", isEditable: false, text: @Binding(""))
}
