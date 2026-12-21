//
//  AppLayout.swift
//  ContextGuard
//
//  Created by Mikhail Khinevich on 27.02.26.
//

import SwiftUI

/// Spacing of a screen, which depends on its width. Fixed values are in `CTXSpacing`.
struct AppLayout {
    let horizontalPadding: CGFloat
    let cardSpacing: CGFloat
    let sectionSpacing: CGFloat

    /// Compact = iPhone, Regular = iPad
    static func current(for sizeClass: UserInterfaceSizeClass?) -> AppLayout {
        if sizeClass == .compact {
            AppLayout(
                horizontalPadding: CTXSpacing.s5,
                cardSpacing: CTXSpacing.s3,
                sectionSpacing: CTXSpacing.s6
            )
        } else {
            AppLayout(
                horizontalPadding: CTXSpacing.s8,
                cardSpacing: CTXSpacing.s5,
                sectionSpacing: CTXSpacing.s7
            )
        }
    }
}
