//
//  ErrorView.swift
//  FlickrSearch
//
//  Created by Daniel Allbrand on 2026-02-13.
//

import SwiftUI

struct ErrorAlertView: View {
    let message: String
    var body: some View {
        HStack(spacing: 0) {
            UnevenRoundedRectangle(
                topLeadingRadius: 8,
                bottomLeadingRadius: 8
            )
            .fill(.red.gradient)
            .frame(width: 8)
            Text(message)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
        }
        .multilineTextAlignment(.leading)
        .background {
            RoundedRectangle(
                cornerRadius: 8
            )
            .fill(
                LinearGradient(
                    colors: [
                        Color.red.opacity(
                            0.2
                        ),
                        Color.red.opacity(0.2),
                        Color.clear
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
        }
        .containerShape(RoundedRectangle(
            cornerRadius: 8
        ))
    }
}
