import Foundation

enum MyCatDestination: Hashable {
    case shop
    case storage
}

enum ShopCategory: CaseIterable, Hashable {
    case food
    case can
    case accessory

    var iconName: String {
        switch self {
        case .food: return "ic_food"
        case .can: return "ic_interior"
        case .accessory: return "ic_home"
        }
    }
}

struct ShopItem: Identifiable {
    let id: String
    let name: String
    let imageName: String
    let starPrice: Int
    let category: ShopCategory
    
    static let samples: [ShopItem] = [
        ShopItem(id: "bungeo",        name: "곤약 붕어빵",         imageName: "item_bungeo",        starPrice: 4,  category: .food),
        ShopItem(id: "tuna_churu",    name: "참치 단백질 츄르",    imageName: "item_tuna_churu",    starPrice: 5,  category: .food),
        ShopItem(id: "sweet_potato",  name: "고구마 식이섬유 큐브", imageName: "item_sweet_potato",  starPrice: 6,  category: .food),
        ShopItem(id: "salmon_can",    name: "저지방 연어 통조림",  imageName: "item_salmon_can",    starPrice: 7,  category: .food),
        ShopItem(id: "chicken_churu", name: "단백질 닭가슴살 츄르", imageName: "item_chicken_churu", starPrice: 8,  category: .food),
        ShopItem(id: "duck_can",      name: "저칼로리 오리 통조림", imageName: "item_duck_can",      starPrice: 8,  category: .food),
        ShopItem(id: "probiotics",    name: "다이어트 프로바이오틱스", imageName: "item_probiotics", starPrice: 8,  category: .food),
        ShopItem(id: "dried_fish",    name: "황태 단백질 큐브",    imageName: "item_dried_fish",    starPrice: 9,  category: .food),
        ShopItem(id: "salmon_treat",  name: "오븐에 구운 연어트릿", imageName: "item_salmon_treat",  starPrice: 11, category: .food),
        ShopItem(id: "birthday_cake", name: "닭가슴살 생일 케이크", imageName: "item_birthday_cake", starPrice: 25, category: .food),
    ]
}

struct StorageItem: Identifiable {
    let id = UUID()
    let name: String
    let imageName: String
    var quantity: Int
    let category: ShopCategory

    static let samples: [StorageItem] = [
        StorageItem(name: "붕어빵", imageName: "item_bungeo", quantity: 4, category: .food),
        StorageItem(name: "연어맛 통조림", imageName: "item_salmon_can", quantity: 99, category: .food),
        StorageItem(name: "닭고기맛 츄르", imageName: "item_churu", quantity: 18, category: .food),
    ]
}
