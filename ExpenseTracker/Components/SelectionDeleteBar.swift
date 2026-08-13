//
//  SelectionDeleteBar.swift
//  ExpenseTracker
//
//  Bottom action bar shown while multi-selecting expenses in the list.
//

import SwiftUI

struct SelectionDeleteBar: View {
    let selectedCount: Int
    let totalCount: Int
    var onSelectAll: () -> Void
    var onDelete: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Divider()
            HStack {
                Button(action: onSelectAll) {
                    Text("Select All")
                        .font(.subheadline)
                }
                .disabled(selectedCount == totalCount)

                Spacer()

                Button(role: .destructive, action: onDelete) {
                    Text(selectedCount == 0 ? "Delete" : "Delete (\(selectedCount))")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                .disabled(selectedCount == 0)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(.bar)
        }
    }
}
