import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/interceptors/session_interceptor.dart';
import '../../../../core/resources/data_state.dart';
import '../../../../core/services/token_service.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../domain/entities/auth/user_entity.dart';
import '../../../../domain/usecases/auth/get_current_user_usecase.dart';
import '../../../../domain/usecases/auth/logout_usecase.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required GetCurrentUserUseCase getCurrentUser,
    required LogoutUseCase logout,
    required TokenService tokenService,
    required SessionInterceptor sessionInterceptor,
  }) : _getCurrentUser = getCurrentUser,
       _logout = logout,
       _tokens = tokenService,
       super(const AuthState.unknown()) {
    on<AuthStarted>(_onStarted);
    on<AuthLoggedIn>(_onLoggedIn);
    on<AuthLoggedOut>(_onLoggedOut);
    on<AuthSessionExpired>(_onSessionExpired);

    _expiredSub = sessionInterceptor.onSessionExpired.listen(
      (_) => add(const AuthSessionExpired()),
    );
  }

  final GetCurrentUserUseCase _getCurrentUser;
  final LogoutUseCase _logout;
  final TokenService _tokens;
  StreamSubscription<void>? _expiredSub;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    if (!_tokens.isAuthenticated) {
      emit(const AuthState.unauthenticated());
      return;
    }
    final result = await _getCurrentUser(const NoParams());
    switch (result) {
      case DataSuccess(:final data):
        emit(AuthState.authenticated(data));
      case DataFailure():
        emit(const AuthState.unauthenticated());
    }
  }

  void _onLoggedIn(AuthLoggedIn event, Emitter<AuthState> emit) {
    emit(AuthState.authenticated(event.user));
  }

  Future<void> _onLoggedOut(
    AuthLoggedOut event,
    Emitter<AuthState> emit,
  ) async {
    await _logout(const NoParams());
    emit(const AuthState.unauthenticated());
  }

  void _onSessionExpired(AuthSessionExpired event, Emitter<AuthState> emit) {
    emit(const AuthState.unauthenticated());
  }

  @override
  Future<void> close() async {
    await _expiredSub?.cancel();
    return super.close();
  }
}
