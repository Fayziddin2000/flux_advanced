import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../../config/router/router.dart';
import '../../../../core/di/injection_container.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/login/login_bloc.dart';

@RoutePage()
class OtpVerifyScreen extends StatelessWidget {
  const OtpVerifyScreen({super.key, required this.phoneNumber});

  final String phoneNumber;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LoginBloc>(
      create: (_) => sl<LoginBloc>()..add(LoginPhoneSubmitted(phoneNumber)),
      child: _OtpVerifyView(phoneNumber: phoneNumber),
    );
  }
}

class _OtpVerifyView extends StatelessWidget {
  const _OtpVerifyView({required this.phoneNumber});

  final String phoneNumber;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: BlocConsumer<LoginBloc, LoginState>(
        listener: (context, state) {
          final session = state.session;
          if (state.step == LoginStep.success && session != null) {
            sl<AuthBloc>().add(AuthLoggedIn(session.user));
            context.router.replaceAll([const HomeRoute()]);
          }
        },
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),
                Text(
                  'Verify your number',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter the 4-digit code sent to $phoneNumber\n(any 4 digits will work for the demo)',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 32),
                MaterialPinField(
                  length: 4,
                  autoFocus: true,
                  onCompleted: (String code) =>
                      context.read<LoginBloc>().add(LoginOtpSubmitted(code)),
                ),
                if (state.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    state.errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const Spacer(),
                if (state.status == LoginStatus.submitting)
                  const Center(child: CircularProgressIndicator()),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }
}
