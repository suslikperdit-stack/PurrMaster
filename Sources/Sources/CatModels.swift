import SwiftUI
import UIKit

enum CatPose: String, CaseIterable, Identifiable {
    case sitting = "Сидит"
    case lying = "Лежит"
    case sleeping = "Спит"
    case stretching = "Тянется"
    var id: String { rawValue }
}

enum RoomTheme: String, CaseIterable, Identifiable {
    case cozyRoom = "Уютный дом"
    case sakuraGarden = "Сад сакуры"
    case nightCastle = "Ночной замок"
    var id: String { rawValue }
    
    var skyColor: UIColor {
        switch self {
        case .cozyRoom: return UIColor(red: 0.95, green: 0.88, blue: 0.78, alpha: 1.0)
        case .sakuraGarden: return UIColor(red: 0.78, green: 0.90, blue: 0.98, alpha: 1.0)
        case .nightCastle: return UIColor(red: 0.14, green: 0.15, blue: 0.26, alpha: 1.0)
        }
    }
    
    var floorColor: UIColor {
        switch self {
        case .cozyRoom: return UIColor(red: 0.68, green: 0.50, blue: 0.35, alpha: 1.0)
        case .sakuraGarden: return UIColor(red: 0.34, green: 0.64, blue: 0.32, alpha: 1.0)
        case .nightCastle: return UIColor(red: 0.32, green: 0.33, blue: 0.40, alpha: 1.0)
        }
    }
    
    var rugColor: UIColor {
        switch self {
        case .cozyRoom: return UIColor(red: 0.82, green: 0.32, blue: 0.28, alpha: 1.0)
        case .sakuraGarden: return UIColor(red: 0.96, green: 0.72, blue: 0.80, alpha: 1.0)
        case .nightCastle: return UIColor(red: 0.45, green: 0.24, blue: 0.58, alpha: 1.0)
        }
    }
}

enum InteractionMode: String, CaseIterable, Identifiable {
    case pet = "Гладить"
    case laser = "Лазер"
    case rotate = "Обзор 3D"
    var id: String { rawValue }
}

struct CatBreed: Identifiable, Equatable {
    let id: Int
    let name: String
    let fur: UIColor
    let accent: UIColor
    let eyes: UIColor
    let fluffy: Bool
    let foldedEars: Bool
    let bigEars: Bool
    let cost: Int
    let incomePerSec: Int
    let maxLove: Int
}
let allCats: [CatBreed] = [
    CatBreed(id: 0, name: "1. Дворовый Рыжик", fur: .systemOrange, accent: .brown, eyes: .systemGreen, fluffy: false, foldedEars: false, bigEars: false, cost: 0, incomePerSec: 2, maxLove: 300),
    CatBreed(id: 1, name: "2. Европейский полосатый", fur: UIColor(white: 0.55, alpha: 1), accent: UIColor(white: 0.25, alpha: 1), eyes: .systemYellow, fluffy: false, foldedEars: false, bigEars: false, cost: 60, incomePerSec: 4, maxLove: 450),
    CatBreed(id: 2, name: "3. Русская голубая", fur: UIColor(red: 0.42, green: 0.48, blue: 0.56, alpha: 1), accent: UIColor(red: 0.32, green: 0.38, blue: 0.46, alpha: 1), eyes: .systemGreen, fluffy: false, foldedEars: false, bigEars: false, cost: 150, incomePerSec: 7, maxLove: 600),
    CatBreed(id: 3, name: "4. Британский короткошёрстный", fur: UIColor(red: 0.48, green: 0.52, blue: 0.58, alpha: 1), accent: UIColor(red: 0.35, green: 0.38, blue: 0.44, alpha: 1), eyes: .systemOrange, fluffy: true, foldedEars: false, bigEars: false, cost: 300, incomePerSec: 11, maxLove: 800),
    CatBreed(id: 4, name: "5. Шотландский вислоухий", fur: UIColor(white: 0.72, alpha: 1), accent: UIColor(white: 0.52, alpha: 1), eyes: .systemOrange, fluffy: true, foldedEars: true, bigEars: false, cost: 500, incomePerSec: 16, maxLove: 1000),
    CatBreed(id: 5, name: "6. Сиамская", fur: UIColor(red: 0.94, green: 0.89, blue: 0.80, alpha: 1), accent: UIColor(red: 0.22, green: 0.16, blue: 0.14, alpha: 1), eyes: .systemBlue, fluffy: false, foldedEars: false, bigEars: true, cost: 800, incomePerSec: 22, maxLove: 1200),
    CatBreed(id: 6, name: "7. Тайская", fur: UIColor(red: 0.92, green: 0.86, blue: 0.76, alpha: 1), accent: UIColor(red: 0.28, green: 0.20, blue: 0.16, alpha: 1), eyes: .systemCyan, fluffy: false, foldedEars: false, bigEars: false, cost: 1200, incomePerSec: 30, maxLove: 1400),
    CatBreed(id: 7, name: "8. Абиссинская", fur: UIColor(red: 0.78, green: 0.42, blue: 0.22, alpha: 1), accent: UIColor(red: 0.52, green: 0.24, blue: 0.12, alpha: 1), eyes: .systemGreen, fluffy: false, foldedEars: false, bigEars: true, cost: 1700, incomePerSec: 40, maxLove: 1600),
    CatBreed(id: 8, name: "9. Бомбейская пантера", fur: UIColor(white: 0.12, alpha: 1), accent: UIColor(white: 0.06, alpha: 1), eyes: .systemYellow, fluffy: false, foldedEars: false, bigEars: false, cost: 2400, incomePerSec: 52, maxLove: 1900),
    CatBreed(id: 9, name: "10. Турецкая ангора", fur: UIColor(white: 0.97, alpha: 1), accent: UIColor(red: 0.95, green: 0.78, blue: 0.82, alpha: 1), eyes: .systemCyan, fluffy: true, foldedEars: false, bigEars: false, cost: 3300, incomePerSec: 68, maxLove: 2200),
    CatBreed(id: 10, name: "11. Сфинкс", fur: UIColor(red: 0.88, green: 0.72, blue: 0.68, alpha: 1), accent: UIColor(red: 0.76, green: 0.58, blue: 0.55, alpha: 1), eyes: .systemGreen, fluffy: false, foldedEars: false, bigEars: true, cost: 4500, incomePerSec: 88, maxLove: 2500),
    CatBreed(id: 11, name: "12. Ориентальная", fur: UIColor(red: 0.35, green: 0.24, blue: 0.18, alpha: 1), accent: UIColor(red: 0.22, green: 0.14, blue: 0.10, alpha: 1), eyes: .systemGreen, fluffy: false, foldedEars: false, bigEars: true, cost: 6000, incomePerSec: 115, maxLove: 2800),
    CatBreed(id: 12, name: "13. Персидская", fur: UIColor(red: 0.96, green: 0.85, blue: 0.75, alpha: 1), accent: UIColor(red: 0.85, green: 0.70, blue: 0.60, alpha: 1), eyes: .systemOrange, fluffy: true, foldedEars: false, bigEars: false, cost: 8000, incomePerSec: 150, maxLove: 3200),
    CatBreed(id: 13, name: "14. Экзот", fur: UIColor(red: 0.88, green: 0.55, blue: 0.30, alpha: 1), accent: UIColor(red: 0.70, green: 0.40, blue: 0.20, alpha: 1), eyes: .systemOrange, fluffy: true, foldedEars: false, bigEars: false, cost: 10500, incomePerSec: 195, maxLove: 3600),
    CatBreed(id: 14, name: "15. Рэгдолл", fur: UIColor(red: 0.95, green: 0.92, blue: 0.88, alpha: 1), accent: UIColor(red: 0.38, green: 0.30, blue: 0.26, alpha: 1), eyes: .systemBlue, fluffy: true, foldedEars: false, bigEars: false, cost: 14000, incomePerSec: 250, maxLove: 4000),
    CatBreed(id: 15, name: "16. Бирманская", fur: UIColor(red: 0.96, green: 0.91, blue: 0.82, alpha: 1), accent: UIColor(red: 0.30, green: 0.22, blue: 0.18, alpha: 1), eyes: .systemBlue, fluffy: true, foldedEars: false, bigEars: false, cost: 18500, incomePerSec: 320, maxLove: 4500),
    CatBreed(id: 16, name: "17. Сибирская", fur: UIColor(red: 0.48, green: 0.38, blue: 0.30, alpha: 1), accent: UIColor(red: 0.28, green: 0.20, blue: 0.15, alpha: 1), eyes: .systemGreen, fluffy: true, foldedEars: false, bigEars: false, cost: 24000, incomePerSec: 410, maxLove: 5000),
    CatBreed(id: 17, name: "18. Невская маскарадная", fur: UIColor(red: 0.94, green: 0.92, blue: 0.90, alpha: 1), accent: UIColor(red: 0.26, green: 0.24, blue: 0.28, alpha: 1), eyes: .systemBlue, fluffy: true, foldedEars: false, bigEars: false, cost: 31000, incomePerSec: 520, maxLove: 5600),
    CatBreed(id: 18, name: "19. Норвежская лесная", fur: UIColor(red: 0.42, green: 0.34, blue: 0.28, alpha: 1), accent: UIColor(red: 0.22, green: 0.18, blue: 0.14, alpha: 1), eyes: .systemYellow, fluffy: true, foldedEars: false, bigEars: true, cost: 40000, incomePerSec: 660, maxLove: 6200),
    CatBreed(id: 19, name: "20. Бенгальская", fur: UIColor(red: 0.86, green: 0.56, blue: 0.22, alpha: 1), accent: UIColor(red: 0.25, green: 0.15, blue: 0.08, alpha: 1), eyes: .systemGreen, fluffy: false, foldedEars: false, bigEars: false, cost: 52000, incomePerSec: 840, maxLove: 7000),
    CatBreed(id: 20, name: "21. Оцикет", fur: UIColor(red: 0.82, green: 0.68, blue: 0.48, alpha: 1), accent: UIColor(red: 0.38, green: 0.26, blue: 0.16, alpha: 1), eyes: .systemYellow, fluffy: false, foldedEars: false, bigEars: false, cost: 68000, incomePerSec: 1050, maxLove: 7800),
    CatBreed(id: 21, name: "22. Египетская мау", fur: UIColor(white: 0.78, alpha: 1), accent: UIColor(white: 0.25, alpha: 1), eyes: .systemGreen, fluffy: false, foldedEars: false, bigEars: false, cost: 88000, incomePerSec: 1320, maxLove: 8600),
    CatBreed(id: 22, name: "23. Сомали", fur: UIColor(red: 0.80, green: 0.42, blue: 0.20, alpha: 1), accent: UIColor(red: 0.48, green: 0.20, blue: 0.08, alpha: 1), eyes: .systemYellow, fluffy: true, foldedEars: false, bigEars: true, cost: 115000, incomePerSec: 1680, maxLove: 9500),
    CatBreed(id: 23, name: "24. Курильский бобтейл", fur: UIColor(red: 0.65, green: 0.45, blue: 0.32, alpha: 1), accent: UIColor(red: 0.35, green: 0.22, blue: 0.14, alpha: 1), eyes: .systemYellow, fluffy: true, foldedEars: false, bigEars: false, cost: 150000, incomePerSec: 2150, maxLove: 10500),
    CatBreed(id: 24, name: "25. Мейн-кун", fur: UIColor(red: 0.32, green: 0.24, blue: 0.20, alpha: 1), accent: UIColor(red: 0.16, green: 0.12, blue: 0.10, alpha: 1), eyes: .systemYellow, fluffy: true, foldedEars: false, bigEars: true, cost: 200000, incomePerSec: 2800, maxLove: 12000),
    CatBreed(id: 25, name: "26. Американский кёрл", fur: UIColor(red: 0.88, green: 0.82, blue: 0.75, alpha: 1), accent: UIColor(red: 0.55, green: 0.45, blue: 0.38, alpha: 1), eyes: .systemBlue, fluffy: true, foldedEars: true, bigEars: false, cost: 260000, incomePerSec: 3600, maxLove: 13500),
    CatBreed(id: 26, name: "27. Тойгер", fur: UIColor(red: 0.92, green: 0.48, blue: 0.14, alpha: 1), accent: UIColor(white: 0.12, alpha: 1), eyes: .systemGreen, fluffy: false, foldedEars: false, bigEars: false, cost: 340000, incomePerSec: 4600, maxLove: 15000),
    CatBreed(id: 27, name: "28. Саванна", fur: UIColor(red: 0.85, green: 0.68, blue: 0.38, alpha: 1), accent: UIColor(white: 0.15, alpha: 1), eyes: .systemYellow, fluffy: false, foldedEars: false, bigEars: true, cost: 450000, incomePerSec: 6000, maxLove: 17000),
    CatBreed(id: 28, name: "29. Каракал", fur: UIColor(red: 0.78, green: 0.54, blue: 0.36, alpha: 1), accent: UIColor(white: 0.12, alpha: 1), eyes: .systemYellow, fluffy: false, foldedEars: false, bigEars: true, cost: 600000, incomePerSec: 8000, maxLove: 20000),
    CatBreed(id: 29, name: "30. Легендарный Манул", fur: UIColor(white: 0.52, alpha: 1), accent: UIColor(white: 0.28, alpha: 1), eyes: .systemYellow, fluffy: true, foldedEars: false, bigEars: false, cost: 1000000, incomePerSec: 12000, maxLove: 25000)
]
