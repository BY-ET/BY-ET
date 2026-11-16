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
        ShopItem(id: "bungeo",     name: "붕어빵",        imageName: "item_bungeo",     starPrice: 4, category: .food),
        ShopItem(id: "salmon_can", name: "연어맛 통조림", imageName: "item_salmon_can", starPrice: 7, category: .food),
        ShopItem(id: "churu",      name: "닭고기맛 츄르", imageName: "item_churu",      starPrice: 8, category: .food),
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
