import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'injection_container.dart' as di;
import 'core/navigation/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/jobs/presentation/bloc/job_bloc.dart';
import 'features/jobs/presentation/bloc/preferences_bloc.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => di.sl<AuthBloc>(),
        ),
        BlocProvider(
          create: (_) => di.sl<JobBloc>(),
        ),
        BlocProvider(
          create: (_) => di.sl<PreferencesBloc>(),
        ),
      ],
      child: MaterialApp.router(
        title: 'Filmylog Job Board',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        routerConfig: appRouter,
      ),
    );
  }
}
