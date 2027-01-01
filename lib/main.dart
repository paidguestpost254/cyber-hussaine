import 'package:flutter/material.dart';
import 'screens/chat_screen.dart';
import 'screens/settings_screen.dart';

void main() => runApp(const CyberHussaineApp());

const neon = Color(0xFF00F5A0);
const blood = Color(0xFFFF2448);
const voidBlack = Color(0xFF08090D);

class CyberHussaineApp extends StatelessWidget {
  const CyberHussaineApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'CYBER HUSSAINE', debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark, scaffoldBackgroundColor: voidBlack,
      colorScheme: const ColorScheme.dark(primary: neon, secondary: blood, surface: Color(0xFF14161D)),
      appBarTheme: const AppBarTheme(backgroundColor: voidBlack, elevation: 0, centerTitle: false),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Color(0xFF101116), indicatorColor: Color(0xFF173A30),
        labelTextStyle: WidgetStatePropertyAll(TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1)),
      ),
      inputDecorationTheme: const InputDecorationTheme(labelStyle: TextStyle(color: Colors.white70)),
    ),
    home: const HomeShell(),
  );
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override State<HomeShell> createState() => _HomeShellState();
}
class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(index: _index, children: const [ChatScreen(), SettingsScreen()]),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _index, onDestinationSelected: (i) => setState(() => _index = i),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.terminal), selectedIcon: Icon(Icons.bolt), label: 'TERMINAL'),
        NavigationDestination(icon: Icon(Icons.tune), selectedIcon: Icon(Icons.security), label: 'CONTROL'),
      ],
    ),
  );
}
