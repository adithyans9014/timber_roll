import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/game_settings.dart';
import '../state/game_provider.dart';
import '../theme/toybox_theme.dart';
import 'game_screen.dart';
import 'settings_screen.dart';
import 'skins_screen.dart';

/// Playful Wooden Toybox main menu for TimberRoll.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final settings = provider.settings;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [ToyboxTheme.birchLight, ToyboxTheme.birchWarm],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    WoodCard(
                      color: ToyboxTheme.cardCream,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          _MarbleEmblem(skin: settings.selectedSkin),
                          const SizedBox(height: 10),
                          const Text(
                            'TIMBER ROLL',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                              color: ToyboxTheme.walnutDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${settings.selectedLevel.title} • ${settings.selectedBackground.label}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: ToyboxTheme.walnutMid,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _StatPlaque(
                            icon: Icons.straighten_rounded,
                            label: 'Best Depth',
                            value: '${settings.bestDistanceMeters} m',
                            accent: ToyboxTheme.feltGreen,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatPlaque(
                            icon: Icons.emoji_events_rounded,
                            label: 'High Score',
                            value: '${settings.bestScore}',
                            accent: ToyboxTheme.walnutMid,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatPlaque(
                            icon: Icons.toll_rounded,
                            label: 'Gear Coins',
                            value: '${settings.totalCoins}',
                            accent: ToyboxTheme.brassGold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const GameScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ToyboxTheme.feltGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded, size: 28),
                      label: const Text(
                        'PLAY ENDLESS RUN',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const SkinsScreen(
                                    initialTab: 0,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.storefront_rounded),
                            label: const Text('Workshop'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const SkinsScreen(
                                    initialTab: 3,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.layers_rounded),
                            label: const Text('Levels'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const SettingsScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.tune_rounded),
                            label: const Text('Controls'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    WoodCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.sports_esports_rounded,
                                color: ToyboxTheme.walnutMid,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Active Controls: ${settings.controlScheme.label}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            '• Steer: Tilt phone, touch Left/Right paddles, or A/D / Arrows\n'
                            '• Updraft Gust: Hold Gust button, Space/W/Up, or blow mic\n'
                            '• Shockwave Pulse: Tap Pulse, Shift/E, shake phone, or clap',
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.45,
                              color: ToyboxTheme.walnutDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MarbleEmblem extends StatelessWidget {
  const _MarbleEmblem({required this.skin});

  final MarbleSkin skin;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ToyboxTheme.walnutDark, width: 2.5),
        gradient: RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: [
            skin.highlightColor,
            skin.primaryColor,
            skin.shadowColor,
          ],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x404A2C16),
            offset: Offset(0, 4),
          ),
        ],
      ),
    );
  }
}

class _StatPlaque extends StatelessWidget {
  const _StatPlaque({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return WoodCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Column(
        children: [
          Icon(icon, color: accent, size: 22),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: ToyboxTheme.walnutDark,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              color: ToyboxTheme.walnutMid,
            ),
          ),
        ],
      ),
    );
  }
}
