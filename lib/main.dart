import 'package:flutter/material.dart';
import 'screens/main_shell.dart';
import 'services/memory_box_state.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = MemoryBoxState();
  await appState.initialize();
  runApp(MemoryBoxApp(state: appState));
}

class MemoryBoxApp extends StatelessWidget {
  final MemoryBoxState state;

  const MemoryBoxApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return MemoryBoxScope(
      state: state,
      child: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          final accent = Color(state.profile.accentColorValue);
          return MaterialApp(
            title: 'MemoryBox',
            debugShowCheckedModeBanner: false,
            themeMode:
                state.profile.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            theme: AppTheme.lightTheme(accentColor: accent),
            darkTheme: AppTheme.darkTheme(accentColor: accent),
            home: const MainShell(),
          );
        },
      ),
    );
  }
}
