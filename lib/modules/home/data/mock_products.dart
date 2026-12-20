import '../../../data/models/product_model.dart';

const List<String> mockCategories = [
  'All',
  'Beauty',
  'Fragrances',
  'Furniture',
  'Groceries',
];

const List<ProductModel> mockProducts = [
  ProductModel(
    id: 1,
    title: 'Essence Mascara Lash Princess',
    description:
        'The Essence Mascara Lash Princess is a popular mascara known for its volumizing and lengthening effects.',
    category: 'beauty',
    price: 9.99,
    discountPercentage: 10.48,
    rating: 2.56,
    stock: 99,
    brand: 'Essence',
    thumbnail:
        'https://cdn.dummyjson.com/product-images/beauty/essence-mascara-lash-princess/thumbnail.webp',
    images: [
      'https://cdn.dummyjson.com/product-images/beauty/essence-mascara-lash-princess/1.webp',
    ],
  ),
  ProductModel(
    id: 2,
    title: 'Eyeshadow Palette with Mirror',
    description:
        'The Eyeshadow Palette with Mirror offers a versatile range of eyeshadow shades.',
    category: 'beauty',
    price: 19.99,
    discountPercentage: 18.19,
    rating: 2.86,
    stock: 34,
    brand: 'Glamour Beauty',
    thumbnail:
        'https://cdn.dummyjson.com/product-images/beauty/eyeshadow-palette-with-mirror/thumbnail.webp',
    images: [
      'https://cdn.dummyjson.com/product-images/beauty/eyeshadow-palette-with-mirror/1.webp',
    ],
  ),
  ProductModel(
    id: 6,
    title: 'Calvin Klein CK One',
    description:
        'CK One by Calvin Klein is a classic unisex fragrance, known for its fresh and clean scent.',
    category: 'fragrances',
    price: 49.99,
    discountPercentage: 1.89,
    rating: 4.37,
    stock: 29,
    brand: 'Calvin Klein',
    thumbnail:
        'https://cdn.dummyjson.com/product-images/fragrances/calvin-klein-ck-one/thumbnail.webp',
    images: [
      'https://cdn.dummyjson.com/product-images/fragrances/calvin-klein-ck-one/1.webp',
    ],
  ),
  ProductModel(
    id: 7,
    title: 'Chanel Coco Noir Eau De',
    description:
        'Coco Noir by Chanel is an elegant and mysterious fragrance.',
    category: 'fragrances',
    price: 129.99,
    discountPercentage: 16.51,
    rating: 4.26,
    stock: 58,
    brand: 'Chanel',
    thumbnail:
        'https://cdn.dummyjson.com/product-images/fragrances/chanel-coco-noir-eau-de/thumbnail.webp',
    images: [
      'https://cdn.dummyjson.com/product-images/fragrances/chanel-coco-noir-eau-de/1.webp',
    ],
  ),
  ProductModel(
    id: 3,
    title: 'Powder Canister',
    description:
        'The Powder Canister is a finely milled setting powder designed to set makeup and control shine.',
    category: 'beauty',
    price: 14.99,
    discountPercentage: 9.84,
    rating: 4.64,
    stock: 89,
    brand: 'Velvet Touch',
    thumbnail:
        'https://cdn.dummyjson.com/product-images/beauty/powder-canister/thumbnail.webp',
    images: [
      'https://cdn.dummyjson.com/product-images/beauty/powder-canister/1.webp',
    ],
  ),
  ProductModel(
    id: 10,
    title: 'Gucci Bloom Eau de',
    description:
        'Gucci Bloom by Gucci is a floral and captivating fragrance.',
    category: 'fragrances',
    price: 79.99,
    discountPercentage: 14.39,
    rating: 2.74,
    stock: 91,
    brand: 'Gucci',
    thumbnail:
        'https://cdn.dummyjson.com/product-images/fragrances/gucci-bloom-eau-de/thumbnail.webp',
    images: [
      'https://cdn.dummyjson.com/product-images/fragrances/gucci-bloom-eau-de/1.webp',
    ],
  ),
];
