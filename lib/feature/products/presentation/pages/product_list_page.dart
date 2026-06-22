import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/common/loader.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/utils/logout_alert.dart';
import '../../data/model/product_model.dart';
import '../bloc/cart_bloc.dart';
import '../bloc/product_bloc.dart';
import 'product_cart_page.dart';
import 'product_detail_page.dart';

class ProductListPage extends StatefulWidget {
  final String data;
  final String id;

  const ProductListPage({super.key, required this.data, required this.id});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  String _searchQuery = "";
  String _selectedCategory = "All";

  final List<String> _categories = [
    "All",
    "electronics",
    "jewelery",
    "men's clothing",
    "women's clothing"
  ];

  @override
  void initState() {
    super.initState();
    context.read<ProductBloc>().add(ProductFetch());
    context.read<CartBloc>().add(CartLoad());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Premium Store"),
        actions: [
          // Theme Switcher
          IconButton(
            onPressed: () {
              context.read<ThemeCubit>().toggleTheme();
            },
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
          ),
          // Cart Badge
          BlocBuilder<CartBloc, CartState>(
            builder: (context, state) {
              int count = 0;
              if (state is CartLoaded) {
                count = state.itemCount;
              }
              return IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    CupertinoPageRoute(
                      builder: (context) => ProductCartPage(userId: widget.id),
                    ),
                  );
                },
                icon: Badge(
                  label: Text(
                    count.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  isLabelVisible: count > 0,
                  backgroundColor: theme.colorScheme.secondary,
                  child: const Icon(CupertinoIcons.shopping_cart, size: 26),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: Drawer(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                      : [const Color(0xFF4F46E5), const Color(0xFF818CF8)],
                ),
              ),
              currentAccountPicture: CircleAvatar(
                backgroundColor: isDark ? Colors.grey[800] : Colors.white,
                child: Text(
                  widget.data.isNotEmpty ? widget.data[0].toUpperCase() : "U",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF4F46E5),
                  ),
                ),
              ),
              accountName: Text(
                widget.data.isNotEmpty ? widget.data : "User",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              accountEmail: Text("ID: ${widget.id.length > 8 ? widget.id.substring(0, 8) : widget.id}..."),
            ),
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text("Products"),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.shopping_bag_outlined),
              title: const Text("My Cart"),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  CupertinoPageRoute(
                    builder: (context) => ProductCartPage(userId: widget.id),
                  ),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
              title: Text(isDark ? "Light Mode" : "Dark Mode"),
              onTap: () {
                context.read<ThemeCubit>().toggleTheme();
              },
            ),
            const Spacer(),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: Colors.red),
              title: const Text("Logout", style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                showLogoutDialog(context);
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar & Filters
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Column(
                children: [
                  // Beautiful Rounded Search Field
                  TextField(
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: "Search products...",
                      prefixIcon: const Icon(CupertinoIcons.search, size: 20),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(CupertinoIcons.clear_circled_solid, size: 18),
                              onPressed: () {
                                setState(() {
                                  _searchQuery = "";
                                });
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: isDark ? Colors.grey[850] : Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30.r),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 16.w),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  // Horizontal Category Chips
                  SizedBox(
                    height: 40.h,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      itemBuilder: (context, index) {
                        final catName = _categories[index];
                        final isSelected = _selectedCategory.toLowerCase() == catName.toLowerCase();
                        return Padding(
                           padding: EdgeInsets.only(right: 8.w),
                          child: FilterChip(
                            label: Text(
                              catName == "All"
                                  ? "All"
                                  : catName[0].toUpperCase() + catName.substring(1),
                            ),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                _selectedCategory = catName;
                              });
                            },
                            checkmarkColor: Colors.white,
                            selectedColor: theme.primaryColor,
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : (isDark ? Colors.white70 : Colors.black87),
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                             shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            // Product Grid Content
            Expanded(
              child: BlocBuilder<ProductBloc, ProductState>(
                builder: (context, state) {
                  if (state is ProductLoading) {
                    return const Center(child: Loader());
                  } else if (state is ProductFailure) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline_rounded, size: 48.r, color: theme.colorScheme.error),
                          SizedBox(height: 12.h),
                          Text("Error: ${state.message}"),
                          SizedBox(height: 12.h),
                          ElevatedButton(
                            onPressed: () {
                              context.read<ProductBloc>().add(ProductFetch());
                            },
                            child: const Text("Retry"),
                          )
                        ],
                      ),
                    );
                  } else if (state is ProductSuccess) {
                    // Apply filtering logic
                    var filteredList = state.products.where((p) {
                      final matchesSearch = p.title.toLowerCase().contains(_searchQuery.toLowerCase());
                      final matchesCat = _selectedCategory == "All" ||
                          p.category.toLowerCase() == _selectedCategory.toLowerCase();
                      return matchesSearch && matchesCat;
                    }).toList();

                    if (filteredList.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(CupertinoIcons.search_circle, size: 60.r, color: theme.disabledColor),
                            SizedBox(height: 12.h),
                            Text(
                              "No products match your criteria.",
                              style: TextStyle(color: theme.disabledColor),
                            ),
                          ],
                        ),
                      );
                    }

                    return GridView.builder(
                      padding: EdgeInsets.all(16.r),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.7,
                        crossAxisSpacing: 16.w,
                        mainAxisSpacing: 16.h,
                      ),
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final product = filteredList[index];
                        return _ProductCard(product: product);
                      },
                    );
                  }
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductModel product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          CupertinoPageRoute(
            builder: (context) => ProductDetailPage(product: product),
          ),
        );
      },
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image Section
            Expanded(
              child: Stack(
                children: [
                  Container(
                    color: Colors.white, // Ensure white background for transparent product pngs
                    width: double.infinity,
                    height: double.infinity,
                    padding: const EdgeInsets.all(12),
                    child: CachedNetworkImage(
                      imageUrl: product.image,
                      fit: BoxFit.contain,
                      placeholder: (context, url) => const Center(
                        child: CupertinoActivityIndicator(),
                      ),
                      errorWidget: (context, url, error) => const Icon(Icons.image_not_supported_outlined),
                    ),
                  ),
                  // Rating Badge on top left
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.65),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star_rounded, color: Colors.amber, size: 14.r),
                          SizedBox(width: 4.w),
                          Text(
                            product.rating.rate.toString(),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Info Section
            Padding(
              padding: EdgeInsets.all(12.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.category.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 14.sp,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "\$${product.price.toStringAsFixed(2)}",
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      // Quick Add to Cart button
                      BlocBuilder<CartBloc, CartState>(
                        builder: (context, state) {
                          bool inCart = false;
                          int qty = 0;
                          if (state is CartLoaded) {
                            final idx = state.items.indexWhere((item) => item.product.id == product.id);
                            if (idx != -1) {
                              inCart = true;
                              qty = state.items[idx].quantity;
                            }
                          }

                          if (inCart) {
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    context.read<CartBloc>().add(
                                          CartUpdateQuantity(
                                            productId: product.id,
                                            quantity: qty - 1,
                                          ),
                                        );
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(4.r),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(Icons.remove, size: 14.r, color: theme.colorScheme.primary),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                                  child: Text(
                                    qty.toString(),
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    context.read<CartBloc>().add(CartAddItem(product));
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(4.r),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(Icons.add, size: 14.r, color: Colors.white),
                                  ),
                                ),
                              ],
                            );
                          }

                           return InkWell(
                            onTap: () {
                              context.read<CartBloc>().add(CartAddItem(product));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("${product.title} added to cart!"),
                                  duration: const Duration(seconds: 1),
                                  action: SnackBarAction(
                                    label: "View",
                                    textColor: Colors.white,
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        CupertinoPageRoute(
                                          builder: (context) => ProductCartPage(userId: ""),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              padding: EdgeInsets.all(6.r),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Icon(
                                CupertinoIcons.add,
                                color: Colors.white,
                                size: 16.r,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
