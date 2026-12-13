import SwiftUI
import UIKit

struct CatBreed: Identifiable, Equatable {
    let id: Int
    let name: String
    let title: String
    let storyText: String
    let furColor: UIColor
    let darkAccentColor: UIColor
    let eyeColor: UIColor
    let isFluffy: Bool
    let requiredLove: Int
}

enum RoomTheme: String, CaseIterable, Identifiable {
    case livingRoom = "Гостиная"
    case garden = "Сад"
    case castle = "Замок"
    var id: String { rawValue }
    
    var skyColor: UIColor {
        switch self {
        case .livingRoom: return UIColor(red: 0.96, green: 0.91, blue: 0.84, alpha: 1.0)
        case .garden: return UIColor(red: 0.72, green: 0.89, blue: 0.98, alpha: 1.0)
        case .castle: return UIColor(red: 0.22, green: 0.20, blue: 0.32, alpha: 1.0)
        }
    }
    
    var floorColor: UIColor {
        switch self {
        case .livingRoom: return UIColor(red: 0.76, green: 0.58, blue: 0.42, alpha: 1.0)
        case .garden: return UIColor(red: 0.36, green: 0.68, blue: 0.34, alpha: 1.0)
        case .castle: return UIColor(red: 0.42, green: 0.42, blue: 0.48, alpha: 1.0)
        }
    }
}

enum InteractionMode: String, CaseIterable, Identifiable {
    case pet = "Гладить"
    case laser = "Лазер"
    case rotate = "Крутить 3D"
    var id: String { rawValue }
}

let allCats: [CatBreed] = [
    CatBreed(
        id: 0, name: "Рыжик", title: "Глава 1: Скиталец",
        storyText: "Погладь его для мурлыканья, покорми или включи лазер.",
        furColor: UIColor(red: 0.94, green: 0.52, blue: 0.18, alpha: 1.0),
        darkAccentColor: UIColor(red: 0.75, green: 0.32, blue: 0.08, alpha: 1.0),
        eyeColor: UIColor(red: 0.20, green: 0.75, blue: 0.30, alpha: 1.0),
        isFluffy: false, requiredLove: 100
    ),
    CatBreed(
        id: 1, name: "Барсик (Британец)", title: "Глава 2: Аристократ",
        storyText: "Любит рыбку и лениво следит за красной точкой.",
        furColor: UIColor(red: 0.46, green: 0.50, blue: 0.56, alpha: 1.0),
        darkAccentColor: UIColor(red: 0.32, green: 0.36, blue: 0.42, alpha: 1.0),
        eyeColor: UIColor(red: 0.95, green: 0.62, blue: 0.10, alpha: 1.0),
        isFluffy: true, requiredLove: 250
    ),
    CatBreed(
        id: 2, name: "Луна (Сиамская)", title: "Глава 3: Принцесса",
        storyText: "Обожает охоту за лазерной указкой!",
        furColor: UIColor(red: 0.94, green: 0.89, blue: 0.82, alpha: 1.0),
        darkAccentColor: UIColor(red: 0.24, green: 0.17, blue: 0.14, alpha: 1.0),
        eyeColor: UIColor(red: 0.15, green: 0.65, blue: 0.98, alpha: 1.0),
        isFluffy: false, requiredLove: 450
    ),
    CatBreed(
        id: 3, name: "Зевс (Мейн-кун)", title: "Глава 4: Хранитель",
        storyText: "Огромный лесной кот. Завоюй его доверие!",
        furColor: UIColor(red: 0.32, green: 0.25, blue: 0.20, alpha: 1.0),
        darkAccentColor: UIColor(red: 0.16, green: 0.12, blue: 0.10, alpha: 1.0),
        eyeColor: UIColor(red: 0.92, green: 0.76, blue: 0.18, alpha: 1.0),
        isFluffy: true, requiredLove: 700
    )
]
