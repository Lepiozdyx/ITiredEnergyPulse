import SwiftUI
import CoreText

enum DesignSystem {
    enum Colors {
        static let background = Color(hex: "010101")
        static let cardBackground = Color(hex: "191919")
        static let yellow = Color(hex: "FFE100")
        static let tabBackground = Color(hex: "343232")
        static let darkBlue = Color(hex: "071034")
        static let gray = Color(hex: "969494")
        
        enum Morning {
            static let card = Color(hex: "0D1F64")
            static let header = Color(hex: "03124D")
            static let negative = Color(hex: "AE0000")
            static let positive = Color(hex: "049C4B")
        }
        
        enum Evening {
            static let card = Color(hex: "005327")
            static let header = Color(hex: "00411E")
        }
        
        enum Status {
            static let negative = Color(hex: "FF0000")
            static let positive = Color(hex: "00FF77")
        }
    }
    
    enum Fonts {
        static func bold(size: CGFloat) -> Font {
            Font.custom("Montserrat-Bold", size: size)
        }
        
        static func medium(size: CGFloat) -> Font {
            Font.custom("Montserrat-Medium", size: size)
        }
        
        static func regular(size: CGFloat) -> Font {
            Font.custom("Montserrat-Regular", size: size)
        }
    }
    
    static func registerFonts() {
        let fonts = [
            "Montserrat-Bold.ttf",
            "Montserrat-Medium.ttf",
            "Montserrat-Regular.ttf"
        ]
        
        for font in fonts {
            // Check in Resources/Fonts/ subdirectory
            let url = Bundle.main.url(forResource: font, withExtension: nil) ?? 
                      Bundle.main.url(forResource: font, withExtension: nil, subdirectory: "Resources/Fonts")
            
            guard let fontUrl = url else {
                continue
            }
            
            var error: Unmanaged<CFError>?
            if !CTFontManagerRegisterFontsForURL(fontUrl as CFURL, .process, &error) {
                print("Error registering font: \(error?.takeRetainedValue().localizedDescription ?? "unknown error")")
            }
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

