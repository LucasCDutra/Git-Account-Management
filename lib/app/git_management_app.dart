import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../injection/injection_container.dart';
import 'theme/app_theme.dart';
import 'theme/theme_cubit.dart';
import '../features/git_management/presentation/pages/git_management_page.dart';

class GitManagementApp extends StatelessWidget {
  const GitManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ThemeCubit>(),
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'Git Management',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: themeMode,
            home: const GitManagementPage(),
          );
        },
      ),
    );
  }
}
