import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/auth/auth_cubit.dart';
import '../blocs/auth/auth_state.dart';
import '../blocs/cart/cart_bloc.dart';
import '../blocs/cart/cart_event.dart';
import '../blocs/cart/cart_state.dart';
import '../data/sample_products.dart';
import 'cart_screen.dart';
import 'login_screen.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  IconData _getIconData(String name) {
    switch (name) {
      case 'headphones':
        return Icons.headphones;
      case 'watch':
        return Icons.watch;
      case 'keyboard':
        return Icons.keyboard;
      case 'mouse':
        return Icons.mouse;
      case 'speaker':
        return Icons.speaker;
      case 'sd_card':
        return Icons.sd_card;
      default:
        return Icons.shopping_bag;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    String userGreeting = 'Catalog';
    if (authState is AuthSuccess) {
      userGreeting = 'Welcome, ${authState.username}!';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          userGreeting,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          // Live Cart Badge Counter using BlocBuilder<CartBloc, CartState>
          BlocBuilder<CartBloc, CartState>(
            builder: (context, cartState) {
              return Badge(
                key: const Key('cart_badge'),
                label: Text('${cartState.count}'),
                isLabelVisible: cartState.count > 0,
                backgroundColor: Colors.deepOrange,
                child: IconButton(
                  key: const Key('cart_icon_button'),
                  icon: const Icon(Icons.shopping_cart),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CartScreen()),
                    );
                  },
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthCubit>().logout();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Colors.deepPurple.shade50,
            child: Row(
              children: [
                const Icon(Icons.storefront, color: Colors.deepPurple),
                const SizedBox(width: 8),
                Text(
                  'Enterprise Product Catalog',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple.shade900,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: sampleProducts.length,
              itemBuilder: (context, index) {
                final product = sampleProducts[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: Colors.deepPurple.shade100,
                      child: Icon(
                        _getIconData(product.iconName),
                        color: Colors.deepPurple,
                      ),
                    ),
                    title: Text(
                      product.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${product.category} • \$${product.price.toStringAsFixed(2)}',
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                    trailing: ElevatedButton.icon(
                      key: Key('add_button_${product.id}'),
                      onPressed: () {
                        // Dispatch AddProductEvent to CartBloc
                        context.read<CartBloc>().add(AddProductEvent(product));
                        ScaffoldMessenger.of(context)
                          ..clearSnackBars()
                          ..showSnackBar(
                            SnackBar(
                              content: Text('Added "${product.title}" to cart!'),
                              duration: const Duration(seconds: 1),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                      },
                      icon: const Icon(Icons.add_shopping_cart, size: 18),
                      label: const Text('Add'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
