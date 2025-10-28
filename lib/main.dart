import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

// App imports
import 'providers/working_notes_provider.dart';
import 'providers/settings_provider.dart';
import 'theme/enhanced_app_theme.dart';
import 'screens/working_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  runApp(const NotesApp());
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => WorkingNotesProvider()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          return MaterialApp(
            title: 'Premium Notes',
            debugShowCheckedModeBanner: false,
            theme: EnhancedAppTheme.lightTheme(settings.themeVariant),
            darkTheme: EnhancedAppTheme.darkTheme(settings.themeVariant),
            themeMode: settings.useSystemTheme
                ? ThemeMode.system
                : (settings.isDarkMode ? ThemeMode.dark : ThemeMode.light),
            home: const WorkingHomeScreen(),
          );
        },
      ),
    );
  }
}
