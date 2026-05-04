import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/resources/data_state.dart';
import '../../../../domain/entities/auth/auth_session_entity.dart';
import '../../../../domain/usecases/auth/send_otp_usecase.dart';
import '../../../../domain/usecases/auth/verify_otp_usecase.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc(this._sendOtp, this._verifyOtp) : super(const LoginState()) {
    on<LoginPhoneSubmitted>(_onPhone);
    on<LoginOtpSubmitted>(_onOtp);
    on<LoginReset>((_, emit) => emit(const LoginState()));
  }

  final SendOtpUseCase _sendOtp;
  final VerifyOtpUseCase _verifyOtp;

  Future<void> _onPhone(
    LoginPhoneSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(
      state.copyWith(
        status: LoginStatus.submitting,
        phoneNumber: event.phoneNumber,
        clearError: true,
      ),
    );
    final result = await _sendOtp(event.phoneNumber);
    switch (result) {
      case DataSuccess():
        emit(state.copyWith(step: LoginStep.otp, status: LoginStatus.idle));
      case DataFailure(:final message):
        emit(state.copyWith(status: LoginStatus.error, errorMessage: message));
    }
  }

  Future<void> _onOtp(LoginOtpSubmitted event, Emitter<LoginState> emit) async {
    emit(state.copyWith(status: LoginStatus.submitting, clearError: true));
    final result = await _verifyOtp(
      VerifyOtpParams(phoneNumber: state.phoneNumber, code: event.code),
    );
    switch (result) {
      case DataSuccess(:final data):
        emit(
          state.copyWith(
            step: LoginStep.success,
            status: LoginStatus.idle,
            session: data,
          ),
        );
      case DataFailure(:final message):
        emit(state.copyWith(status: LoginStatus.error, errorMessage: message));
    }
  }
}
