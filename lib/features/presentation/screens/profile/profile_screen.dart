import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/locale/locale_cubit.dart';
import '../../../../app/theme/theme_cubit.dart';
import '../../../../config/router/router.dart';
import '../../../../core/di/injection_container.dart';
import '../../bloc/auth/auth_bloc.dart';

@RoutePage()
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: BlocBuilder<AuthBloc, AuthState>(
        bloc: sl<AuthBloc>(),
        builder: (context, state) {
          final user = state.user;
          if (user == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: user.image,
                    width: 96,
                    height: 96,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  user.fullName,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              Center(child: Text(user.email)),
              const SizedBox(height: 32),
              const _ThemeRow(),
              const Divider(),
              const _LocaleRow(),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Sign out'),
                onTap: () {
                  sl<AuthBloc>().add(const AuthLoggedOut());
                  context.router.replaceAll([const PhoneInputRoute()]);
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ThemeRow extends StatelessWidget {
  const _ThemeRow();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      bloc: sl<ThemeCubit>(),
      builder: (context, mode) {
        return ListTile(
          leading: const Icon(Icons.brightness_6_outlined),
          title: const Text('Theme'),
          subtitle: Text(_label(mode)),
          trailing: PopupMenuButton<ThemeMode>(
            initialValue: mode,
            onSelected: (m) => sl<ThemeCubit>().set(m),
            itemBuilder: (_) => ThemeMode.values
                .map((m) => PopupMenuItem(value: m, child: Text(_label(m))))
                .toList(),
          ),
        );
      },
    );
  }

  String _label(ThemeMode m) => switch (m) {
    ThemeMode.system => 'System',
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
  };
}

class _LocaleRow extends StatelessWidget {
  const _LocaleRow();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      bloc: sl<LocaleCubit>(),
      builder: (context, locale) {
        return ListTile(
          leading: const Icon(Icons.language_outlined),
          title: const Text('Language'),
          subtitle: Text(_label(locale.languageCode)),
          trailing: PopupMenuButton<String>(
            initialValue: locale.languageCode,
            onSelected: (code) => sl<LocaleCubit>().set(Locale(code)),
            itemBuilder: (_) => const ['en', 'uz', 'ru']
                .map((c) => PopupMenuItem(value: c, child: Text(_label(c))))
                .toList(),
          ),
        );
      },
    );
  }

  String _label(String code) => switch (code) {
    'en' => 'English',
    'uz' => 'O\'zbek',
    'ru' => 'Русский',
    _ => code,
  };
}
