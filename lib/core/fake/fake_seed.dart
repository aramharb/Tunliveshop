import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/features/auth/domain/app_user.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/profile/domain/delivery_address.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/shop/domain/shop.dart';

/// Ids the dev login signs in as.
abstract final class FakeIds {
  static const String devSeller = 's1';
  static const String devBuyer = 'b1';

  /// Exists only with the admin examples (`seedAdminDemo`).
  static const String devAdmin = 'admin1';

  /// Fake buyers that press Buy during a simulated live.
  static const List<String> simulatedBuyers = ['b2', 'b3', 'b4', 'b5'];
}

/// Seed data for mock mode: 6 sellers, 23 articles and 3 lives, in Arabizi.
/// The dev seller (s1) has articles but no live, so the full
/// "prepare, go live, pin, sell" path can be tried from scratch.
class FakeSeed {
  FakeSeed(this.now);

  final DateTime now;

  List<AppUser> get users => const [
    AppUser(
      id: 's1',
      displayName: 'Boutique Lina',
      isSeller: true,
      city: 'Tunis',
    ),
    AppUser(id: 's2', displayName: 'Sabbat Sami', isSeller: true, city: 'Sfax'),
    AppUser(
      id: 's3',
      displayName: 'Beauty by Amira',
      isSeller: true,
      city: 'Sousse',
    ),
    AppUser(
      id: 's4',
      displayName: 'Tech Hamma',
      isSeller: true,
      city: 'Nabeul',
    ),
    AppUser(id: 's5', displayName: 'Dar Zina', isSeller: true, city: 'Bizerte'),
    // In the dev buyer's governorate, so Locale is not empty.
    AppUser(
      id: 's6',
      displayName: 'Fripe Ariana',
      isSeller: true,
      city: 'Ariana',
    ),
    AppUser(
      id: 'b1',
      displayName: 'Yassine',
      city: 'Ariana',
      username: 'yassine',
      phone: '+21622123456',
    ),
    AppUser(id: 'b2', displayName: 'Mariem', city: 'Monastir'),
    AppUser(id: 'b3', displayName: 'Oussema', city: 'Gabes'),
    AppUser(id: 'b4', displayName: 'Ines', city: 'Kairouan'),
    AppUser(id: 'b5', displayName: 'Hedi', city: 'Ben Arous'),
  ];

  /// The dev buyer starts with one default address.
  List<DeliveryAddress> get addresses => const [
    DeliveryAddress(
      id: 'a-b1-1',
      userId: 'b1',
      label: 'Dar',
      recipientName: 'Yassine',
      phone: '+21622123456',
      governorate: Governorate.ariana,
      delegation: 'Ariana Ville',
      street: 'Nahj el Yasmine 12',
      isDefault: true,
    ),
  ];

  /// Shops of the seeded sellers except the dev seller (s1), who makes one
  /// from the studio.
  List<Shop> get shops => [
    Shop(
      sellerId: 's2',
      name: 'Sabbat Sami',
      description: 'Sbabet jdod w mesta3mlin, kol 9yes.',
      categories: [Categories.shoes],
      governorate: Governorate.sfax,
      city: 'Sfax',
      contactPhone: '+21625111222',
      defaultDeliveryFeeMillimes: 8000,
      deliveryFees: {Governorate.sfax: 5000},
      returnPolicy: 'Rajja3 fi 3 iyem ken el 9yes mayjich.',
      deliveryDays: 2,
    ),
    Shop(
      sellerId: 's3',
      name: 'Beauty by Amira',
      categories: [Categories.beauty],
      governorate: Governorate.sousse,
      city: 'Sousse',
    ),
    Shop(
      sellerId: 's4',
      name: 'Tech Hamma',
      categories: [Categories.tech],
      governorate: Governorate.nabeul,
      city: 'Nabeul',
    ),
    Shop(
      sellerId: 's5',
      name: 'Dar Zina',
      categories: [Categories.home],
      governorate: Governorate.bizerte,
      city: 'Bizerte',
      // Opened this week: shows under "new sellers" on the home page.
      createdAt: now.subtract(const Duration(days: 3)),
    ),
    Shop(
      sellerId: 's6',
      name: 'Fripe Ariana',
      categories: [Categories.clothes],
      governorate: Governorate.ariana,
      city: 'Ariana',
    ),
  ];

  List<SellerItem> get items => const [
    // s1: 7wayej
    SellerItem(
      id: 's1-1',
      sellerId: 's1',
      code: 1,
      title: 'Robe a7mar',
      category: 'hwayej.robe',
      tags: ['nsa', 'coton', 'sif'],
      priceMillimes: 45000,
      stock: 3,
      size: 'M',
      color: 'a7mar',
      condition: ItemCondition.brandNew,
    ),
    SellerItem(
      id: 's1-2',
      sellerId: 's1',
      code: 2,
      title: 'Jacket jean zr9a',
      category: 'hwayej.vestoett',
      tags: ['unisex', 'denim', 'casual'],
      priceMillimes: 60000,
      stock: 2,
      size: 'L',
      color: 'azra9',
      condition: ItemCondition.brandNew,
    ),
    SellerItem(
      id: 's1-3',
      sellerId: 's1',
      code: 3,
      title: 'Kabbout ak7el',
      category: 'hwayej.kabbout',
      tags: ['rjel', 'souf', 'chta', 'fripe'],
      priceMillimes: 85000,
      stock: 1,
      size: 'XL',
      color: 'ak7el',
      condition: ItemCondition.secondHand,
    ),
    SellerItem(
      id: 's1-4',
      sellerId: 's1',
      code: 4,
      title: 'Foulard 7rir asfar',
      category: 'accessoires.foulard',
      tags: ['nsa', 'hrir', 'cadeau'],
      priceMillimes: 25000,
      stock: 5,
      color: 'asfar',
      condition: ItemCondition.brandNew,
    ),
    // s2: sbabet
    SellerItem(
      id: 's2-1',
      sellerId: 's2',
      code: 1,
      title: 'Sbadri Nike abyedh',
      category: 'sbabet.sbadri',
      tags: ['sportif', 'marque', 'fripe'],
      priceMillimes: 120000,
      stock: 1,
      size: '42',
      color: 'abyedh',
      condition: ItemCondition.secondHand,
    ),
    SellerItem(
      id: 's2-2',
      sellerId: 's2',
      code: 2,
      title: 'Sandale jeld',
      category: 'sbabet.sandale',
      tags: ['nsa', 'jeld', 'sif'],
      priceMillimes: 55000,
      stock: 4,
      size: '38',
      color: 'kahwi',
      condition: ItemCondition.brandNew,
    ),
    SellerItem(
      id: 's2-3',
      sellerId: 's2',
      code: 3,
      title: 'Botte ak7el',
      category: 'sbabet.botte',
      tags: ['nsa', 'jeld', 'chta'],
      priceMillimes: 95000,
      stock: 2,
      size: '40',
      color: 'ak7el',
      condition: ItemCondition.brandNew,
    ),
    SellerItem(
      id: 's2-4',
      sellerId: 's2',
      code: 4,
      title: 'Sabbat 3ers dhahbi',
      category: 'sbabet.talon',
      tags: ['nsa', 'chic', 'ers'],
      priceMillimes: 70000,
      stock: 1,
      size: '37',
      color: 'dhahbi',
      condition: ItemCondition.brandNew,
    ),
    // s3: maquillage
    SellerItem(
      id: 's3-1',
      sellerId: 's3',
      code: 1,
      title: 'Rouge a levres a7mar',
      category: 'maquillage.levres',
      tags: ['nsa', 'sahra'],
      priceMillimes: 18000,
      stock: 10,
      color: 'a7mar',
      condition: ItemCondition.brandNew,
    ),
    SellerItem(
      id: 's3-2',
      sellerId: 's3',
      code: 2,
      title: 'Palette ya3jbek',
      category: 'maquillage.yeux',
      tags: ['nsa', 'promo'],
      priceMillimes: 42000,
      stock: 6,
      condition: ItemCondition.brandNew,
    ),
    SellerItem(
      id: 's3-3',
      sellerId: 's3',
      code: 3,
      title: 'Parfum 50ml',
      category: 'maquillage.parfum',
      tags: ['original', 'cadeau'],
      priceMillimes: 89000,
      stock: 3,
      condition: ItemCondition.brandNew,
    ),
    SellerItem(
      id: 's3-4',
      sellerId: 's3',
      code: 4,
      title: 'Creme lel wjah',
      category: Categories.beauty,
      priceMillimes: 32000,
      stock: 8,
      condition: ItemCondition.brandNew,
    ),
    // s4: electronique
    SellerItem(
      id: 's4-1',
      sellerId: 's4',
      code: 1,
      title: 'Casque bluetooth ak7el',
      category: 'electronique.casque',
      tags: ['original'],
      priceMillimes: 75000,
      stock: 4,
      color: 'ak7el',
      condition: ItemCondition.brandNew,
    ),
    SellerItem(
      id: 's4-2',
      sellerId: 's4',
      code: 2,
      title: 'Chargeur rapide',
      category: 'electronique.chargeur',
      tags: ['promo'],
      priceMillimes: 25000,
      stock: 12,
      condition: ItemCondition.brandNew,
    ),
    SellerItem(
      id: 's4-3',
      sellerId: 's4',
      code: 3,
      title: 'Montre connectee',
      category: 'electronique.montre',
      tags: ['cadeau'],
      priceMillimes: 110000,
      stock: 2,
      condition: ItemCondition.brandNew,
    ),
    SellerItem(
      id: 's4-4',
      sellerId: 's4',
      code: 4,
      title: 'Haut-parleur sghir',
      category: Categories.tech,
      priceMillimes: 48500,
      stock: 5,
      condition: ItemCondition.secondHand,
    ),
    // s5: dar
    SellerItem(
      id: 's5-1',
      sellerId: 's5',
      code: 1,
      title: 'Tapis berbere',
      category: 'dar.tapis',
      tags: ['souf', 'traditionnel', 'faitmain'],
      priceMillimes: 150000,
      stock: 1,
      size: '2x3 m',
      condition: ItemCondition.brandNew,
    ),
    SellerItem(
      id: 's5-2',
      sellerId: 's5',
      code: 2,
      title: 'Ta9m fnajel',
      category: 'koujina.fnajel',
      tags: ['cadeau'],
      priceMillimes: 38000,
      stock: 3,
      condition: ItemCondition.brandNew,
    ),
    SellerItem(
      id: 's5-3',
      sellerId: 's5',
      code: 3,
      title: 'Lampe 5achab',
      category: 'dar.lampe',
      tags: ['khchab', 'faitmain'],
      priceMillimes: 64000,
      stock: 2,
      condition: ItemCondition.brandNew,
    ),
    SellerItem(
      id: 's5-4',
      sellerId: 's5',
      code: 4,
      title: 'Mrayet dar',
      category: 'dar.mraya',
      tags: ['vintage'],
      priceMillimes: 52000,
      stock: 2,
      condition: ItemCondition.secondHand,
    ),
    // s6: fripe
    SellerItem(
      id: 's6-1',
      sellerId: 's6',
      code: 1,
      title: 'Veste jeld kahwi',
      category: 'hwayej.vestoett',
      priceMillimes: 90000,
      stock: 1,
      size: 'L',
      color: 'kahwi',
      condition: ItemCondition.secondHand,
      description: 'Jeld 7a9i9i, 7ala bahia barcha.',
    ),
    SellerItem(
      id: 's6-2',
      sellerId: 's6',
      code: 2,
      title: 'Pull souf abyedh',
      category: 'hwayej.pull',
      priceMillimes: 22000,
      stock: 2,
      size: 'M',
      color: 'abyedh',
      condition: ItemCondition.secondHand,
    ),
    SellerItem(
      id: 's6-3',
      sellerId: 's6',
      code: 3,
      title: 'Sac 9dim vintage',
      category: 'accessoires.sac',
      priceMillimes: 15000,
      stock: 1,
      sellingMethod: SellingMethod.auction,
      condition: ItemCondition.secondHand,
    ),
  ];

  /// When each product was added: s5's this week (shown as new).
  DateTime itemAddedAt(SellerItem item) {
    const daysAgo = {'s1': 60, 's2': 45, 's3': 30, 's4': 20, 's5': 3, 's6': 10};
    return now.subtract(
      Duration(days: daysAgo[item.sellerId]!, hours: item.code),
    );
  }

  List<LiveSession> get lives => [
    const LiveSession(
      id: 'l1',
      sellerId: 's2',
      title: 'Sbadri jdod w mosta3mlin, soum mezyen',
      category: Categories.shoes,
      status: LiveStatus.live,
      viewerCount: 128,
    ),
    const LiveSession(
      id: 'l2',
      sellerId: 's3',
      title: 'Maquillage el 3id, promo lyoum',
      category: Categories.beauty,
      status: LiveStatus.live,
      viewerCount: 64,
    ),
    LiveSession(
      id: 'l3',
      sellerId: 's4',
      title: 'Electronique b soum el jomla',
      category: Categories.tech,
      status: LiveStatus.scheduled,
      scheduledAt: now.add(const Duration(days: 1)),
    ),
  ];

  Map<String, String> get pinned => {'l1': 's2-1', 'l2': 's3-1'};
}
