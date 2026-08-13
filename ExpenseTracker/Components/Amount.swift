//
//  Amount.swift
//  ExpenseTracker
//
//  Created by Vincent Vincent - JobRad on 13.08.26.
//

import SwiftUI

struct Amount: View {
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
