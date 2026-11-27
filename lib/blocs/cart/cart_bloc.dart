import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/product.dart';
import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(const CartState()) {
    on<AddProductEvent>(_onAddProduct);
    on<RemoveProductEvent>(_onRemoveProduct);
    on<ClearCartEvent>(_onClearCart);
  }

  void _onAddProduct(AddProductEvent event, Emitter<CartState> emit) {
    final updatedList = List<Product>.from(state.items)..add(event.product);
    emit(CartState(items: updatedList));
  }

  void _onRemoveProduct(RemoveProductEvent event, Emitter<CartState> emit) {
    final updatedList = List<Product>.from(state.items);
    final index = updatedList.indexWhere((item) => item.id == event.productId);
    if (index != -1) {
      updatedList.removeAt(index);
    }
    emit(CartState(items: updatedList));
  }

  void _onClearCart(ClearCartEvent event, Emitter<CartState> emit) {
    emit(const CartState(items: []));
  }
}
