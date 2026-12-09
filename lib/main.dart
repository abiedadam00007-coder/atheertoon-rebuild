import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/config/app_config.dart';
import 'core/repositories/manhwa_repository.dart';
import 'core/router/app_router.dart';
import 'core/services/app_state_controller.dart';
import 'theme/app_theme_builder.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ManhwaZoneApp());
}

class ManhwaZoneApp extends StatelessWidget {
  const ManhwaZoneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ManhwaRepository>(create: (_) => ManhwaRepository()),
        ChangeNotifierProvider<AppStateController>(create: (_) => AppStateController()),
      ],
      child: Consumer<AppStateController>(
        builder: (context, state, _) {
          return MaterialApp.router(
            title: AppConfig.appName,
            debugShowCheckedModeBanner: false,
            locale: const Locale('ar'),
            supportedLocales: const [
              Locale('ar'),
              Locale('en'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppThemeBuilder.build(state.themePreset),
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}
