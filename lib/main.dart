import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'state/game_provider.dart';
import 'theme/toybox_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TimberRollApp());
}

/// Root widget for TimberRoll across Android, Windows, and Linux.
class TimberRollApp extends StatelessWidget {
  const TimberRollApp({super.key, this.provider});

  final GameProvider? provider;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<GameProvider>(
      create: (_) => (provider ?? GameProvider())..initialize(),
      child: MaterialApp(
        title: 'TimberRoll',
        debugShowCheckedModeBanner: false,
        theme: ToyboxTheme.build(),
        home: const _AppGate(),
      ),
    );
  }
}

class _AppGate extends StatelessWidget {
  const _AppGate();

  @override
  Widget build(BuildContext context) {
    final isLoaded = context.select<GameProvider, bool>((p) => p.isLoaded);
    if (!isLoaded) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: ToyboxTheme.walnutMid),
        ),
      );
    }
    return const HomeScreen();
  }
}
