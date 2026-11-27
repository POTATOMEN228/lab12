import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasks/blocs/auth/auth_cubit.dart';
import 'package:tasks/blocs/auth/auth_state.dart';
import 'package:tasks/blocs/cart/cart_bloc.dart';
import 'package:tasks/blocs/cart/cart_event.dart';
import 'package:tasks/blocs/cart/cart_state.dart';
import 'package:tasks/main.dart';
import 'package:tasks/models/product.dart';

void main() {
  group('AuthCubit State Machine Tests', () {
    test('Initial state is AuthInitial', () {
      final cubit = AuthCubit();
      expect(cubit.state, const AuthInitial());
    });

    test('login with empty credentials emits AuthError', () async {
      final cubit = AuthCubit();
      final expectedStates = [
        const AuthLoading(),
        const AuthError('Email and password cannot be empty'),
      ];

      expectLater(cubit.stream, emitsInOrder(expectedStates));
      await cubit.login('', '');
    });

    test('login with valid student credentials emits AuthSuccess', () async {
      final cubit = AuthCubit();
      final expectedStates = [
        const AuthLoading(),
        const AuthSuccess(
          username: 'Narxoz Student',
          email: 'student@narxoz.kz',
        ),
      ];

      expectLater(cubit.stream, emitsInOrder(expectedStates));
      await cubit.login('student@narxoz.kz', '123456');
    });
  });

  group('CartBloc Event-Driven Tests', () {
    test('Initial state has empty items list', () {
      final bloc = CartBloc();
      expect(bloc.state.items, isEmpty);
      expect(bloc.state.count, 0);
      expect(bloc.state.totalPrice, 0.0);
    });

    test('AddProductEvent, RemoveProductEvent, and ClearCartEvent update state', () async {
      final bloc = CartBloc();
      const product1 = Product(
        id: 'p1',
        title: 'Item 1',
        price: 50.0,
        category: 'Test',
      );
      const product2 = Product(
        id: 'p2',
        title: 'Item 2',
        price: 30.0,
        category: 'Test',
      );

      // Add product 1
      bloc.add(const AddProductEvent(product1));
      await expectLater(
        bloc.stream,
        emits(const CartState(items: [product1])),
      );
      expect(bloc.state.count, 1);
      expect(bloc.state.totalPrice, 50.0);

      // Add product 2
      bloc.add(const AddProductEvent(product2));
      await expectLater(
        bloc.stream,
        emits(const CartState(items: [product1, product2])),
      );
      expect(bloc.state.count, 2);
      expect(bloc.state.totalPrice, 80.0);

      // Remove product 1
      bloc.add(const RemoveProductEvent('p1'));
      await expectLater(
        bloc.stream,
        emits(const CartState(items: [product2])),
      );
      expect(bloc.state.count, 1);
      expect(bloc.state.totalPrice, 30.0);

      // Clear cart
      bloc.add(const ClearCartEvent());
      await expectLater(
        bloc.stream,
        emits(const CartState(items: [])),
      );
      expect(bloc.state.count, 0);
      expect(bloc.state.totalPrice, 0.0);
    });
  });

  group('Widget & Application Flow Integration Tests', () {
    testWidgets('Full User Journey: Login -> Catalog -> Cart -> Live Badge', (tester) async {
      await tester.pumpWidget(const EnterpriseApp());
      await tester.pumpAndSettle();

      // 1. Verify Login Screen renders
      expect(find.text('Enterprise Login'), findsOneWidget);
      expect(find.byKey(const Key('login_button')), findsOneWidget);

      // 2. Perform Login with default pre-filled credentials
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pump(); // Start loading
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle(); // Finish async delay & navigate

      // 3. Verify Navigation to Catalog Screen
      expect(find.text('Welcome, Narxoz Student!'), findsOneWidget);
      expect(find.text('Enterprise Product Catalog'), findsOneWidget);

      // 4. Add items to cart
      final addHeadphonesBtn = find.byKey(const Key('add_button_p1'));
      await tester.tap(addHeadphonesBtn);
      await tester.pumpAndSettle();

      final addWatchBtn = find.byKey(const Key('add_button_p2'));
      await tester.tap(addWatchBtn);
      await tester.pumpAndSettle();

      // 5. Verify live Cart Badge counter displays 2
      expect(find.byKey(const Key('cart_badge')), findsOneWidget);
      expect(find.text('2'), findsOneWidget);

      // 6. Navigate to Cart Screen
      await tester.tap(find.byKey(const Key('cart_icon_button')));
      await tester.pumpAndSettle();

      expect(find.text('Shopping Cart'), findsOneWidget);
      expect(find.text('Wireless Headphones'), findsOneWidget);
      expect(find.text('Smart Watch Pro'), findsOneWidget);
      expect(find.text('\$299.49'), findsOneWidget); // Total price: 99.99 + 199.50 = 299.49

      // 7. Clear Cart
      await tester.tap(find.byKey(const Key('clear_cart_button')));
      await tester.pumpAndSettle();

      expect(find.text('Your Shopping Cart is Empty'), findsOneWidget);
    });
  });
}
