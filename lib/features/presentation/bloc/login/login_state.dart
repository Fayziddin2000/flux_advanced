part of 'login_bloc.dart';

enum LoginStep { phone, otp, success }

enum LoginStatus { idle, submitting, error }

final class LoginState extends Equatable {
  const LoginState({
    this.step = LoginStep.phone,
    this.status = LoginStatus.idle,
    this.phoneNumber = '',
    this.session,
    this.errorMessage,
  });

  final LoginStep step;
  final LoginStatus status;
  final String phoneNumber;
  final AuthSessionEntity? session;
  final String? errorMessage;

  LoginState copyWith({
    LoginStep? step,
    LoginStatus? status,
    String? phoneNumber,
    AuthSessionEntity? session,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LoginState(
      step: step ?? this.step,
      status: status ?? this.status,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      session: session ?? this.session,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [step, status, phoneNumber, session, errorMessage];
}
