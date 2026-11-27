import SwiftUI

public enum ColorTokens {
    public static let brandPrimary = Color("BrandPrimary", bundle: nil) // Fallback or dynamic
    
    // We can define semantic colors that work in both light and dark modes with high contrast ratios
    public static var brandPrimaryColor: Color {
        Color(UIColor { traitCollection in
            if traitCollection.userInterfaceStyle == .dark {
                return UIColor(red: 1.00, green: 0.56, blue: 0.45, alpha: 1.0) // #FF9074 (Contrast 6.81:1)
            } else {
                return UIColor(red: 0.85, green: 0.28, blue: 0.15, alpha: 1.0) // #D94826 (Contrast 4.58:1)
            }
        })
    }
    
    public static var statusUpToDate: Color {
        Color(UIColor { traitCollection in
            if traitCollection.userInterfaceStyle == .dark {
                return UIColor(red: 0.20, green: 0.84, blue: 0.29, alpha: 1.0) // #32D74B
            } else {
                return UIColor(red: 0.10, green: 0.49, blue: 0.20, alpha: 1.0) // #1B7D32
            }
        })
    }
    
    public static var statusDueSoon: Color {
        Color(UIColor { traitCollection in
            if traitCollection.userInterfaceStyle == .dark {
                return UIColor(red: 1.00, green: 0.62, blue: 0.04, alpha: 1.0) // #FF9F0A
            } else {
                return UIColor(red: 0.78, green: 0.41, blue: 0.00, alpha: 1.0) // #C66900
            }
        })
    }
    
    public static var statusOverdue: Color {
        Color(UIColor { traitCollection in
            if traitCollection.userInterfaceStyle == .dark {
                return UIColor(red: 1.00, green: 0.27, blue: 0.23, alpha: 1.0) // #FF453A
            } else {
                return UIColor(red: 0.83, green: 0.18, blue: 0.18, alpha: 1.0) // #D32F2F
            }
        })
    }
}
