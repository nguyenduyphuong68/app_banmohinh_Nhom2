import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
// 🔧 Dùng alias để tránh xung đột với flutter/src/material/carousel.dart
import 'package:carousel_slider/carousel_slider.dart' as cs;

import '../providers/catalog_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/favorite_provider.dart';
import '../providers/theme_provider.dart';
import '../models/product.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final _fmt = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<CatalogProvider>().loadOnce());
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final catalog = context.watch<CatalogProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('XeModel.mobi'),
        actions: [
          IconButton(
            icon: Icon(
              context.watch<ThemeProvider>().mode == ThemeMode.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: () => context.read<ThemeProvider>().toggle(),
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () => Navigator.pushNamed(context, '/favorite'),
          ),
          Stack(
            alignment: Alignment.topRight,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: () => Navigator.pushNamed(context, '/cart'),
              ),
              if (cart.totalItems > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 9,
                    backgroundColor: Colors.red,
                    child: Text(
                      '${cart.totalItems}',
                      style: const TextStyle(fontSize: 11, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Column(
          children: [
            // 🔧 Banner dùng alias cs.
            cs.CarouselSlider(
              items: const [
                _BannerImage('assets/images/ferrari_488.jpg'),
                _BannerImage('assets/images/lamborghini_aventador.jpg'),
                _BannerImage('assets/images/bugatti_chiron.jpg'),
              ],
              options: cs.CarouselOptions(
                height: 150,
                autoPlay: true,
                enlargeCenterPage: true,
                viewportFraction: 0.9,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              decoration: InputDecoration(
                hintText: 'Tìm kiếm theo tên/brand/scale…',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (v) => context.read<CatalogProvider>().setSearch(v),
            ),
            const SizedBox(height: 10),
            const _BrandChips(),
            const SizedBox(height: 10),
            Expanded(
              child: GridView.builder(
                itemCount: catalog.products.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: .70,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemBuilder: (ctx, i) {
                  final Product p = catalog.products[i];
                  return InkWell(
                    onTap: () =>
                        Navigator.pushNamed(context, '/detail', arguments: p),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: Hero(
                                    tag: p.id,
                                    child: Image.asset(
                                      p.imageUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          const Center(
                                            child: Icon(
                                              Icons.image_not_supported,
                                            ),
                                          ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: Consumer<FavoriteProvider>(
                                    builder: (context, fav, _) =>
                                        GestureDetector(
                                          onTap: () => fav.toggle(p.id),
                                          child: Icon(
                                            fav.isFav(p.id)
                                                ? Icons.favorite
                                                : Icons.favorite_border,
                                            color: fav.isFav(p.id)
                                                ? Colors.redAccent
                                                : Colors.white,
                                            size: 26,
                                          ),
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${p.brand} • ${p.scale}',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _fmt.format(p.price),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    icon: const Icon(
                                      Icons.add_shopping_cart,
                                      size: 18,
                                    ),
                                    label: const Text('Thêm'),
                                    onPressed: () {
                                      context.read<CartProvider>().add(p);
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          backgroundColor: Colors.teal.shade700,
                                          content: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: const [
                                              Text('Đã thêm vào giỏ hàng'),
                                              Icon(
                                                Icons.check_circle,
                                                color: Colors.white,
                                              ),
                                            ],
                                          ),
                                          behavior: SnackBarBehavior.floating,
                                          margin: const EdgeInsets.all(12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerImage extends StatelessWidget {
  final String path;
  const _BannerImage(this.path);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset(
        path,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (_, __, ___) =>
            const Center(child: Icon(Icons.image_not_supported)),
      ),
    );
  }
}

class _BrandChips extends StatelessWidget {
  const _BrandChips();

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final brands = catalog.brands;
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemBuilder: (_, i) {
          if (i == 0) {
            return ChoiceChip(
              label: const Text('Tất cả'),
              selected: false,
              onSelected: (_) => context.read<CatalogProvider>().setBrand(null),
            );
          }
          final b = brands[i - 1];
          return ChoiceChip(
            label: Text(b),
            selected: false,
            onSelected: (_) => context.read<CatalogProvider>().setBrand(b),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemCount: brands.length + 1,
      ),
    );
  }
}
