import '../models/product.dart';

/// Filter tabs displayed on the Home screen and used as categories in Admin.
const List<String> categories = [
  'All',
  'Rings',
  'Bracelets',
  'Necklaces',
  'Earrings',
];

/// Built-in default jewelry collection bundled with the app.
const List<Product> products = [
  Product(
    id: 'r1',
    name: 'Soleil Ring',
    category: 'Rings',
    price: 450,
    description:
        'A delicate 18k gold solitaire ring with a sparkling stone. '
        'Light, elegant and made to be worn every day.',
    imagePath: 'assets/images/ring1.jpg',
    weightGrams: 2.8,
  ),
  Product(
    id: 'r2',
    name: 'Perle Ring',
    category: 'Rings',
    price: 520,
    description:
        'An elegant gold ring topped with a soft pearl. '
        'A timeless piece for gifts and special moments.',
    imagePath: 'assets/images/ring2.jpg',
    weightGrams: 3.1,
  ),
  Product(
    id: 'b1',
    name: 'Aurore Bracelet',
    category: 'Bracelets',
    price: 780,
    description:
        'A fine cable-chain bracelet in 18k gold with a secure clasp. '
        'Comfortable enough to wear all day.',
    imagePath: 'assets/images/bracelet1.jpg',
    weightGrams: 4.5,
  ),
  Product(
    id: 'b2',
    name: 'Étoile Bracelet',
    category: 'Bracelets',
    price: 690,
    description:
        'A lightweight stacked bangle with a little star charm. '
        'Easy to layer with your favorite pieces.',
    imagePath: 'assets/images/bracelet2.jpg',
    weightGrams: 3.9,
  ),
  Product(
    id: 'n1',
    name: 'Perle Necklace',
    category: 'Necklaces',
    price: 840,
    description:
        'A delicate ball chain with a single pearl pendant. '
        'Soft, feminine and effortlessly chic.',
    imagePath: 'assets/images/necklace1.jpg',
    weightGrams: 5.2,
  ),
  Product(
    id: 'n2',
    name: 'Médaille Necklace',
    category: 'Necklaces',
    price: 910,
    description:
        'A fine chain with an engraved gold medallion. '
        'A meaningful gift that lasts a lifetime.',
    imagePath: 'assets/images/necklace2.jpg',
    weightGrams: 5.8,
  ),
  Product(
    id: 'e1',
    name: 'Créoles Earrings',
    category: 'Earrings',
    price: 610,
    description:
        'Classic gold hoops finished with a small pearl. '
        'Lightweight and perfect for any outfit.',
    imagePath: 'assets/images/earrings1.jpg',
    weightGrams: 4.2,
  ),
  Product(
    id: 'e2',
    name: 'Rosée Earrings',
    category: 'Earrings',
    price: 560,
    description:
        'Drop earrings with a gold stud and a pearl drop. '
        'Graceful movement and a soft glow.',
    imagePath: 'assets/images/earrings2.jpg',
    weightGrams: 3.4,
  ),
];
