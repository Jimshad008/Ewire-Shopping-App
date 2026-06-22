import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/order_placed_popup.dart';
import '../bloc/cart_bloc.dart';

class ProductCartPage extends StatelessWidget {
  final String userId;

  const ProductCartPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Cart"),
        actions: [
          BlocBuilder<CartBloc, CartState>(
            builder: (context, state) {
              if (state is CartLoaded && state.items.isNotEmpty) {
                return TextButton(
                  onPressed: () {
                    _showClearCartDialog(context);
                  },
                  child: const Text(
                    "Clear",
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                );
              }
              return const SizedBox();
            },
          )
        ],
      ),
      body: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          if (state is CartLoading) {
            return const Center(child: CupertinoActivityIndicator());
          } else if (state is CartFailure) {
            return Center(
              child: Text("Error loading cart: ${state.message}"),
            );
          } else if (state is CartLoaded) {
            final items = state.items;

            if (items.isEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(24.r),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        CupertinoIcons.shopping_cart,
                        size: 80.r,
                        color: theme.disabledColor,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        "Your Cart is Empty",
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        "Explore our items and add them to your cart!",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: theme.disabledColor),
                      ),
                      SizedBox(height: 24.h),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 12.h),
                        ),
                        child: const Text(
                          "Go Shopping",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Column(
              children: [
                // Scrollable cart items list
                Expanded(
                  child: ListView.builder(
                      padding: EdgeInsets.all(16.r),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final cartItem = items[index];
                      final product = cartItem.product;

                      return Card(
                        margin: EdgeInsets.only(bottom: 16.h),
                        clipBehavior: Clip.antiAlias,
                        child: Padding(
                          padding: EdgeInsets.all(12.r),
                          child: Row(
                            children: [
                              // Product Thumbnail
                              Container(
                                width: 80.w,
                                height: 80.h,
                                padding: EdgeInsets.all(6.r),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: CachedNetworkImage(
                                  imageUrl: product.image,
                                  fit: BoxFit.contain,
                                  placeholder: (context, url) => const Center(
                                    child: CupertinoActivityIndicator(radius: 10),
                                  ),
                                  errorWidget: (context, url, error) => const Icon(Icons.broken_image_outlined),
                                ),
                              ),
                              SizedBox(width: 16.w),
                              // Product details
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontSize: 15.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    Text(
                                      product.category,
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        color: theme.colorScheme.secondary,
                                      ),
                                    ),
                                    SizedBox(height: 8.h),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "\$${product.price.toStringAsFixed(2)}",
                                          style: TextStyle(
                                            fontSize: 15.sp,
                                            fontWeight: FontWeight.bold,
                                            color: theme.colorScheme.primary,
                                          ),
                                        ),
                                        // Quantity counter
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              onPressed: () {
                                                context.read<CartBloc>().add(
                                                      CartUpdateQuantity(
                                                        productId: product.id,
                                                        quantity: cartItem.quantity - 1,
                                                      ),
                                                    );
                                              },
                                              icon: const Icon(Icons.remove_circle_outline, size: 20),
                                              constraints: const BoxConstraints(),
                                              padding: EdgeInsets.zero,
                                            ),
                                             Padding(
                                               padding: EdgeInsets.symmetric(horizontal: 8.w),
                                               child: Text(
                                                 cartItem.quantity.toString(),
                                                 style: TextStyle(
                                                   fontWeight: FontWeight.bold,
                                                   fontSize: 14.sp,
                                                 ),
                                               ),
                                             ),
                                            IconButton(
                                              onPressed: () {
                                                context.read<CartBloc>().add(CartAddItem(product));
                                              },
                                              icon: const Icon(Icons.add_circle_outline, size: 20),
                                              constraints: const BoxConstraints(),
                                              padding: EdgeInsets.zero,
                                            ),
                                          ],
                                        )
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 8.w),
                              // Delete Button
                              IconButton(
                                onPressed: () {
                                  context.read<CartBloc>().add(CartRemoveItem(product.id));
                                },
                                icon: const Icon(CupertinoIcons.trash, color: Colors.red, size: 20),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Summary & Checkout Panel
          _buildSummaryPanel(context, state, theme, isDark),
              ],
            );
          }
          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildSummaryPanel(
    BuildContext context,
    CartLoaded cartState,
    ThemeData theme,
    bool isDark,
  ) {
    final subtotal = cartState.totalAmount;
    final shipping = subtotal > 100.0 ? 0.0 : 5.0;
    final tax = subtotal * 0.08; // 8% VAT
    final grandTotal = subtotal + shipping + tax;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, -4),
            blurRadius: 12,
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Subtotal row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Subtotal"),
              Text("\$${subtotal.toStringAsFixed(2)}"),
            ],
          ),
          SizedBox(height: 8.h),
          // Shipping row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Shipping"),
              Text(shipping == 0.0 ? "Free" : "\$${shipping.toStringAsFixed(2)}"),
            ],
          ),
          SizedBox(height: 8.h),
          // Tax row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Tax (8%)"),
              Text("\$${tax.toStringAsFixed(2)}"),
            ],
          ),
          SizedBox(height: 12.h),
          const Divider(),
          SizedBox(height: 12.h),
          // Total row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Grand Total",
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 18.sp,
                ),
              ),
              Text(
                "\$${grandTotal.toStringAsFixed(2)}",
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          // Checkout button
          SizedBox(
            width: double.infinity,
            height: 52.h,
            child: ElevatedButton(
              onPressed: () {
                // Show order success popup
                showOrderPlacedPoPup(context: context, width: screenWidth, height: screenHeight);

                // Clear the cart on successful checkout
                context.read<CartBloc>().add(CartClear());
              },
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26.r),
                ),
              ),
              child: Text(
                "Proceed to Checkout",
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showClearCartDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Clear Cart"),
          content: const Text("Are you sure you want to remove all items from your cart?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                context.read<CartBloc>().add(CartClear());
                Navigator.pop(context);
              },
              child: const Text(
                "Clear All",
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }
}
