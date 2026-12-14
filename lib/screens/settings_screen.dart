import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/game_settings.dart';
import '../state/game_provider.dart';
import '../theme/toybox_theme.dart';

/// Controller scheme, sensor calibration, speed, and audio/haptics customization.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  AppBar(title: const Text('Controls & Settings')),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          WoodCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Controller Mode',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                for (final scheme in ControlScheme.values) ...[
                                  _SchemeOption(
                                    scheme: scheme,
                                    selected: settings.controlScheme == scheme,
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      provider.updateSettings(
                                        settings.copyWith(controlScheme: scheme),
                                      );
                                    },
                                  ),
                                  if (scheme != ControlScheme.values.last)
                                    const SizedBox(height: 8),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          WoodCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Motion & Sensor Tuning',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  provider.hasMotionHardware
                                      ? 'Live Tilt Preview (tilt phone left/right)'
                                      : 'No accelerometer detected on this device (use Touch or Keyboard).',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: ToyboxTheme.walnutMid,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                _TiltLevelBar(steer: provider.tiltSteer),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Tilt Sensitivity',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600),
                                    ),
                                    Text(
                                      '${settings.tiltSensitivity.toStringAsFixed(2)}x',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: ToyboxTheme.walnutMid,
                                      ),
                                    ),
                                  ],
                                ),
                                Slider(
                                  value: settings.tiltSensitivity,
                                  min: 0.5,
                                  max: 2.5,
                                  divisions: 8,
                                  activeColor: ToyboxTheme.feltGreen,
                                  onChanged: (v) => provider.updateSettings(
                                    settings.copyWith(tiltSensitivity: v),
                                  ),
                                ),
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  value: settings.invertTilt,
                                  activeThumbColor: Colors.white,
                                  activeTrackColor: ToyboxTheme.feltGreen,
                                  title: const Text('Invert Tilt Direction'),
                                  onChanged: (v) => provider.updateSettings(
                                    settings.copyWith(invertTilt: v),
                                  ),
                                ),
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  value: settings.shakeShockwaveEnabled,
                                  activeThumbColor: Colors.white,
                                  activeTrackColor: ToyboxTheme.feltGreen,
                                  title: const Text('Shake Phone for Shockwave'),
                                  onChanged: (v) => provider.updateSettings(
                                    settings.copyWith(shakeShockwaveEnabled: v),
                                  ),
                                ),
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  value: settings.showOnScreenControls,
                                  activeThumbColor: Colors.white,
                                  activeTrackColor: ToyboxTheme.feltGreen,
                                  title:
                                      const Text('Show Touch Paddles in Hybrid'),
                                  onChanged: (v) => provider.updateSettings(
                                    settings.copyWith(showOnScreenControls: v),
                                  ),
                                ),
                                if (provider.supportsMicSensor)
                                  SwitchListTile(
                                    contentPadding: EdgeInsets.zero,
                                    value: settings.micGustEnabled,
                                    activeThumbColor: Colors.white,
                                    activeTrackColor: ToyboxTheme.windSky,
                                    title: const Text(
                                      'Microphone Blow/Clap Controls',
                                    ),
                                    subtitle: const Text(
                                      'Blow = Updraft Gust • Clap = Shockwave Pulse',
                                    ),
                                    onChanged: (v) async {
                                      final ok = await provider.setMicEnabled(v);
                                      if (!context.mounted) return;
                                      if (v && !ok) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Microphone permission is required for blow/clap controls.',
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          WoodCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Pace & Feedback',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    for (final spd in GameSpeed.values)
                                      ChoiceChip(
                                        label: Text(spd.label),
                                        selected: settings.gameSpeed == spd,
                                        onSelected: (_) =>
                                            provider.updateSettings(
                                          settings.copyWith(gameSpeed: spd),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  value: settings.soundEnabled,
                                  activeThumbColor: Colors.white,
                                  activeTrackColor: ToyboxTheme.brassGold,
                                  title: const Text('Arcade Sound Effects'),
                                  onChanged: (v) => provider.updateSettings(
                                    settings.copyWith(soundEnabled: v),
                                  ),
                                ),
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  value: settings.hapticsEnabled,
                                  activeThumbColor: Colors.white,
                                  activeTrackColor: ToyboxTheme.brassGold,
                                  title: const Text('Haptic Bumps & Vibrations'),
                                  onChanged: (v) => provider.updateSettings(
                                    settings.copyWith(hapticsEnabled: v),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SchemeOption extends StatelessWidget {
  const _SchemeOption({
    required this.scheme,
    required this.selected,
    required this.onTap,
  });

  final ControlScheme scheme;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFDFF7E6) : ToyboxTheme.birchLight,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? ToyboxTheme.feltGreen : ToyboxTheme.woodBorder,
              width: selected ? 2 : 1.2,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: selected ? ToyboxTheme.feltGreen : ToyboxTheme.walnutMid,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      scheme.label,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      scheme.description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: ToyboxTheme.walnutMid,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TiltLevelBar extends StatelessWidget {
  const _TiltLevelBar({required this.steer});

  final double steer;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: ToyboxTheme.birchWarm,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: ToyboxTheme.woodBorder, width: 1.5),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final travel = (constraints.maxWidth - 20) / 2;
          final offset = (steer.clamp(-1.0, 1.0) + 1.0) * travel;
          return Stack(
            alignment: Alignment.centerLeft,
            children: [
              Center(
                child: Container(
                  width: 2,
                  height: 16,
                  color: ToyboxTheme.woodBorder,
                ),
              ),
              Positioned(
                left: offset,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ToyboxTheme.feltGreen,
                    border:
                        Border.all(color: ToyboxTheme.walnutDark, width: 1.5),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
