import Foundation

enum MyCatDestination: Hashable {
    case shop
    case storage
}

enum ShopCategory: CaseIterable, Hashable {
    case food
    case interior
    case accessory

    var iconName: String {
        switch self {
        case .food: return "ic_food"
        case .interior: return "ic_interior"
        case .accessory: return "ic_cloth"
        }
    }
}

struct ShopItem: Identifiable {
    let id: String
    let name: String
    let imageName: String
    let starPrice: Int
    let category: ShopCategory
    var backgroundImageName: String? = nil
    var isDefaultOwned: Bool = false

    static let samples: [ShopItem] = [
        ShopItem(id: "bungeo",        name: "곤약 붕어빵",            imageName: "item_bungeo",        starPrice: 4,  category: .food),
        ShopItem(id: "tuna_churu",    name: "참치 단백질 츄르",       imageName: "item_tuna_churu",    starPrice: 5,  category: .food),
        ShopItem(id: "sweet_potato",  name: "고구마 식이섬유 큐브",    imageName: "item_sweet_potato",  starPrice: 6,  category: .food),
        ShopItem(id: "salmon_can",    name: "저지방 연어 통조림",      imageName: "item_salmon_can",    starPrice: 7,  category: .food),
        ShopItem(id: "chicken_churu", name: "단백질 닭가슴살 츄르",    imageName: "item_chicken_churu", starPrice: 8,  category: .food),
        ShopItem(id: "duck_can",      name: "저칼로리 오리 통조림",    imageName: "item_duck_can",      starPrice: 8,  category: .food),
        ShopItem(id: "probiotics",    name: "다이어트 프로바이오틱스", imageName: "item_probiotics",    starPrice: 8,  category: .food),
        ShopItem(id: "dried_fish",    name: "황태 단백질 큐브",        imageName: "item_dried_fish",    starPrice: 9,  category: .food),
        ShopItem(id: "salmon_treat",  name: "오븐에 구운 연어트릿",    imageName: "item_salmon_treat",  starPrice: 11, category: .food),
        ShopItem(id: "birthday_cake", name: "닭가슴살 생일 케이크",    imageName: "item_birthday_cake", starPrice: 25, category: .food),

        ShopItem(id: "room1",         name: "기본 방",                 imageName: "item_room1",         starPrice: 0,  category: .interior, backgroundImageName: "room1",         isDefaultOwned: true),
        ShopItem(id: "room2",         name: "햇살 드는 원룸",         imageName: "item_room2",         starPrice: 15, category: .interior, backgroundImageName: "room2"),
        ShopItem(id: "cafe1",         name: "물방울 욕실 카페",        imageName: "item_cafe1",         starPrice: 25, category: .interior, backgroundImageName: "cafe1"),
        ShopItem(id: "walkAaround",   name: "동네 산책길",             imageName: "item_walkAaround",   starPrice: 30, category: .interior, backgroundImageName: "walkAaround"),
        ShopItem(id: "knittingRoom",  name: "포근한 니트 방",          imageName: "item_knittingRoom",  starPrice: 45, category: .interior, backgroundImageName: "knittingRoom"),
        ShopItem(id: "balconyGarden", name: "베란다 텃밭",             imageName: "item_balconyGarden", starPrice: 35, category: .interior, backgroundImageName: "balconyGarden"),
        ShopItem(id: "yogaRoom",      name: "새벽 요가 매트",          imageName: "item_yogaRoom",      starPrice: 40, category: .interior, backgroundImageName: "yogaRoom"),
        ShopItem(id: "ainningStudy",  name: "비 오는 날 서재",          imageName: "item_ainningStudy",  starPrice: 45, category: .interior, backgroundImageName: "rainningStudy"),
        ShopItem(id: "cristmasRoom",  name: "눈 오는 크리스마스 방",    imageName: "item_cristmasRoom",  starPrice: 60, category: .interior, backgroundImageName: "cristmasRoom"),
        ShopItem(id: "nightSkyRoom",  name: "밤하늘 다락방",           imageName: "item_nightSkyRoom",  starPrice: 80, category: .interior, backgroundImageName: "nightSkyRoom"),
        ShopItem(id: "garden",        name: "고양이 정원 온실",         imageName: "item_garden",        starPrice: 100, category: .interior, backgroundImageName: "garden"),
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
