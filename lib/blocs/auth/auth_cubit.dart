import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthInitial());

  Future<void> login(String email, String password) async {
    emit(const AuthLoading());

    // Simulated network delay
    await Future.delayed(const Duration(milliseconds: 800));

    final trimmedEmail = email.trim();
    final trimmedPassword = password.trim();

    if (trimmedEmail.isEmpty || trimmedPassword.isEmpty) {
      emit(const AuthError('Email and password cannot be empty'));
      return;
    }

    if (!trimmedEmail.contains('@') || !trimmedEmail.contains('.')) {
      emit(const AuthError('Please enter a valid email address'));
      return;
    }

    // Default student validation check
    if (trimmedEmail == 'student@narxoz.kz' && trimmedPassword == '123456') {
      emit(const AuthSuccess(
        username: 'Narxoz Student',
        email: 'student@narxoz.kz',
      ));
      return;
    }

    if (trimmedPassword.length < 6) {
      emit(const AuthError('Invalid credentials. Password must be at least 6 characters.'));
      return;
    }

    final namePart = trimmedEmail.split('@').first;
    final formattedName = namePart.isNotEmpty
        ? namePart[0].toUpperCase() + namePart.substring(1)
        : 'User';

    emit(AuthSuccess(
      username: formattedName,
      email: trimmedEmail,
    ));
  }

  void logout() {
    emit(const AuthInitial());
  }
}
