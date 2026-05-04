part of 'login_bloc.dart';

sealed class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object?> get props => [];
}

final class LoginPhoneSubmitted extends LoginEvent {
  const LoginPhoneSubmitted(this.phoneNumber);
  final String phoneNumber;
  @override
  List<Object?> get props => [phoneNumber];
}

final class LoginOtpSubmitted extends LoginEvent {
  const LoginOtpSubmitted(this.code);
  final String code;
  @override
  List<Object?> get props => [code];
}

final class LoginReset extends LoginEvent {
  const LoginReset();
}
