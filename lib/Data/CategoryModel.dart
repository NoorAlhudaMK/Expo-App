import 'ProductModel.dart';

class Category {
  final String name;
  final List<Product> products;

  Category({required this.name, required this.products});
}

// بيانات وهمية محدثة بروابط صور حقيقية
final List<Category> mockCategories = [
  Category(
      name: 'لحوم',
      products: List.generate(5, (i) => Product(
          id: '1$i',
          name: 'لحم بقري طازج $i',
          description: 'قطع لحم بقري فاخرة من المزرعة مباشرة',
          imageUrl: 'https://i.pinimg.com/736x/f7/87/39/f78739d2917a745d70c37b7bb0bc2ecf.jpg',
          price: 26000
      ))
  ),
  Category(
      name: 'فواكه',
      products: List.generate(5, (i) => Product(
          id: '2$i',
          name: 'تفاح أحمر سكري $i',
          description: 'تفاح طازج ومقرمش غني بالفيتامينات',
          imageUrl: 'https://i.pinimg.com/1200x/62/a8/bd/62a8bd58fbc9bb5d7e5517ac0d2d1ce6.jpg',
          price: 2000
      ))
  ),
  Category(
      name: 'خضار',
      products: List.generate(5, (i) => Product(
          id: '3$i',
          name: 'خضار مشكلة $i',
          description: 'مجموعة من الخضروات الموسمية الطازجة',
          imageUrl: 'https://i.pinimg.com/1200x/31/52/ff/3152ffcaea2d4a3f468fe3010bc9f138.jpg',
          price: 3000
      ))
  ),
  Category(
      name: 'بقالة',
      products: List.generate(5, (i) => Product(
          id: '4$i',
          name: 'زيت زيتون بكر $i',
          description: 'زيت زيتون نقي معصور على البارد',
          imageUrl: 'https://i.pinimg.com/1200x/8c/3f/43/8c3f43e3301a16f8f89862842100aa9f.jpg',
          price: 6000
      ))
  ),
  Category(
      name: 'شيبسات',
      products: List.generate(5, (i) => Product(
          id: '5$i',
          name: 'رقائق بطاطس $i',
          description: 'مقرمشات لذيذة بنكهات متنوعة',
          imageUrl: 'https://i.pinimg.com/736x/f6/5e/5e/f65e5e19724e570401ddd017919a0cbd.jpg',
          price: 750
      ))
  ),
  Category(
      name: 'مشروبات',
      products: List.generate(5, (i) => Product(
          id: '6$i',
          name: 'عصير طبيعي $i',
          description: 'عصير طازج محضر يومياً بدون سكر مضاف',
          imageUrl: 'https://i.pinimg.com/1200x/66/e8/b9/66e8b914563be53f4a0565a1f62065b1.jpg',
          price: 500
      ))
  ),
  Category(
      name: 'خبز',
      products: List.generate(5, (i) => Product(
          id: '7$i',
          name: 'خبز طازج $i',
          description: 'خبز مخبوز يدوياً على الطريقة التقليدية',
          imageUrl: 'https://i.pinimg.com/1200x/01/72/8f/01728f6a83603d7e7d2a12c3818cbc95.jpg',
          price: 1500
      ))
  ),
  Category(
      name: 'معجنات',
      products: List.generate(5, (i) => Product(
          id: '8$i',
          name: 'حلويات ومعجنات $i',
          description: 'تشكيلة فاخرة من المعجنات الفرنسية',
          imageUrl: 'https://i.pinimg.com/1200x/1b/a2/9e/1ba29e2093e280ebb2df90e2eef44f0b.jpg',
          price: 4000
      ))
  ),
];