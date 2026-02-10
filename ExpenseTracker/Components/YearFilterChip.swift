//
//  YearFilterChip.swift
//  ExpenseTracker
//

import SwiftUI

struct YearFilterChip: View {
    let availableYears: [Int]
    @Binding var selectedYear: Int?

    private let chipCornerRadius: CGFloat = 20
    private let chipVerticalPadding: CGFloat = 10
    private let chipHorizontalPadding: CGFloat = 16

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                chipButton(title: "All", isSelected: selectedYear == nil) {
                    selectedYear = nil
                }

                ForEach(availableYears, id: \.self) { year in
                    chipButton(title: String(year), isSelected: selectedYear == year) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedYear = year
                        }
                    }
                }
            }
            .padding(.horizontal, 4)
            .padding(.vertical, 4)
        }
    }

    private func chipButton(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .medium)
                .foregroundStyle(isSelected ? .white : .primary)
                .padding(.horizontal, chipHorizontalPadding)
                .padding(.vertical, chipVerticalPadding)
        }
        .buttonStyle(.plain)
        .background(
            Group {
                if isSelected {
                    RoundedRectangle(cornerRadius: chipCornerRadius, style: .continuous)
                        .fill(Color.accentColor)
                } else {
                    RoundedRectangle(cornerRadius: chipCornerRadius, style: .continuous)
                        .fill(Color.primary.opacity(0.08))
                }
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: chipCornerRadius, style: .continuous)
                .strokeBorder(
                    isSelected ? Color.clear : Color.primary.opacity(0.12),
                    lineWidth: 1
                )
        )
    }
}
