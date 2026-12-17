import 'package:flutter/foundation.dart';

class ShopReview {
  const ShopReview({
    required this.author,
    required this.rating,
    required this.text,
    required this.date,
  });
  final String author;
  final int rating;
  final String text;
  final String date;
}

/// Демо сэтгэгдлүүд (shopId → жагсаалт) — backend холбогдох хүртэл.
final demoReviews = <String, List<ShopReview>>{
  'shop_toyota': const [
    ShopReview(
      author: 'Бат-Эрдэнэ',
      rating: 5,
      text: 'Prius-ийн оношилгоог маш сайн хийж өглөө. Захиалсан цагаасаа 10 минуттаар бэлэн байсан.',
      date: '2026-11-28',
    ),
    ShopReview(
      author: 'Энхбат',
      rating: 4,
      text: 'Оригинал сэлбэг ашигладаг, чанар сайн.',
      date: '2026-10-30',
    ),
  ],
  'shop_bz': const [
    ShopReview(
      author: 'Соронзонбаатар',
      rating: 4,
      text: 'Сэлбэгийн үлдэгдэл нь үнэн зөв байна. Хүлээлт бага.',
      date: '2026-11-15',
    ),
    ShopReview(
      author: 'Наранбаатар',
      rating: 5,
      text: 'Хурдны хайрцгийн засварыг маш сайн хийсэн.',
      date: '2026-09-20',
    ),
  ],
  'shop_kh': const [
    ShopReview(
      author: 'Болд',
      rating: 5,
      text: 'Сэлбэгийн сонголт их, үнэ нь бодит.',
      date: '2026-11-02',
    ),
  ],
  'shop_sk': const [
    ShopReview(
      author: 'Цэцэгмаа',
      rating: 3,
      text: 'Кузов засварын ажил чанартай.',
      date: '2026-10-11',
    ),
  ],
  'shop_song': const [
    ShopReview(
      author: 'Дорж',
      rating: 4,
      text: 'Хямд, яаралтай үед тохиромжтой.',
      date: '2026-08-19',
    ),
  ],
  'shop_gun': const [
    ShopReview(
      author: 'Эрдэнэ-Oчир',
      rating: 3,
      text: 'Хуучин машины сэлбэг олдох.',
      date: '2026-07-05',
    ),
  ],
};

/// Хэрэглэгчийн өөрийн үнэлгээ (shopId → 1-5 од).
final userRatings = ValueNotifier<Map<String, int>>({});

void rateShop(String shopId, int stars) {
  userRatings.value = {...userRatings.value, shopId: stars};
}
