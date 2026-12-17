//
//  UIColorMarshaling.swift
//  TrackerPracticum
//
//  Created by Konstantin on 25.12.2026.
//

import UIKit

final class UIColorMarshalling {
    // Сериализация: UIColor -> String (HEX)
    func serialize(_ color: UIColor) -> String {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)

        return String(format: "#%02x%02x%02x",
                      Int(red * 255),
                      Int(green * 255),
                      Int(blue * 255))
    }

    func deserialize(_ string: String) -> UIColor? {
        var hex = string.trimmingCharacters(in: .whitespacesAndNewlines)
        hex = hex.replacingOccurrences(of: "#", with: "")

        guard hex.count == 6 else { return nil }

        var value: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&value)

        return UIColor(
            red:   CGFloat((value & 0xFF0000) >> 16) / 255.0,
            green: CGFloat((value & 0x00FF00) >> 8)  / 255.0,
            blue:  CGFloat(value & 0x0000FF)         / 255.0,
            alpha: 1.0
        )
    }
}
