//
//  AmountField.swift
//  ExpenseTracker
//
//  A labelled decimal amount field that sanitises input as the user types and
//  writes the parsed value back through a binding. Parsing logic lives in the
//  testable `AmountInputFormatter`.
//

import SwiftUI

struct AmountField: View {
    @Binding var value: Double
    @State private var text: String = ""

    var body: some View {
        HStack {
            Text("Amount (€)")
                .foregroundStyle(.secondary)

            Spacer()

            TextField("0,00", text: $text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .onChange(of: text) { _, newValue in
                    let sanitized = AmountInputFormatter.sanitize(newValue)
                    if sanitized != newValue {
                        text = sanitized
                    }
                    let parsed = AmountInputFormatter.parse(sanitized)
                    if parsed != value {
                        value = parsed
                    }
                }
        }
    }
}
