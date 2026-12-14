import 'package:material_ui/material_ui.dart';

/// How the player controls the rolling marble.
enum ControlScheme {
  hybrid('Hybrid (Recommended)', 'Tilt sensors + touch buttons + keyboard'),
  sensors('Tilt Sensors', 'Accelerometer & gyroscope steering + shake pulse'),
  touch('On-Screen Buttons', 'Left/Right wooden paddles + Gust & Pulse'),
  keyboard('Keyboard', 'A/D or Left/Right, W/Space Gust, Shift/E Pulse');

  const ControlScheme(this.label, this.description);

  final String label;
  final String description;
}

/// Arcade scrolling & gravity pace.
enum GameSpeed {
  chill('Chill', 0.82),
  arcade('Arcade', 1.0),
  turbo('Turbo', 1.24);

  const GameSpeed(this.label, this.multiplier);

  final String label;
  final double multiplier;
}

/// Toybox levels unlocked by reaching cumulative best-depth milestones.
enum GameLevel {
  birchToybox(
    title: 'Sunlit Birch Toybox',
    subtitle: 'Classic handcrafted ramps, felt bumpers & starter crates.',
    unlockDepthMeters: 0,
    speedFactor: 1.0,
    coinMultiplier: 1,
    accentColor: Color(0xFFF59E0B),
  ),
  pineCanopy(
    title: 'Pine Canopy Mill',
    subtitle: 'Faster wooden windmills & denser coin lines. Unlocks Rare gear at 100 m!',
    unlockDepthMeters: 100,
    speedFactor: 1.12,
    coinMultiplier: 1,
    accentColor: Color(0xFF16A34A),
  ),
  clockworkFoundry(
    title: 'Clockwork Foundry',
    subtitle: 'Patrolling saw hazards & rich balsa shortcuts. Unlocks Rare gear at 220 m!',
    unlockDepthMeters: 220,
    speedFactor: 1.22,
    coinMultiplier: 2,
    accentColor: Color(0xFF0EA5E9),
  ),
  starlightAttic(
    title: 'Starlight Attic',
    subtitle: 'High-speed cosmic toybox with 2x coins! Unlocks Mythic gear at 380 m!',
    unlockDepthMeters: 380,
    speedFactor: 1.34,
    coinMultiplier: 2,
    accentColor: Color(0xFF8B5CF6),
  );

  const GameLevel({
    required this.title,
    required this.subtitle,
    required this.unlockDepthMeters,
    required this.speedFactor,
    required this.coinMultiplier,
    required this.accentColor,
  });

  final String title;
  final String subtitle;
  final int unlockDepthMeters;
  final double speedFactor;
  final int coinMultiplier;
  final Color accentColor;
}

/// Standard shop-purchasable and rare level-unlocked marble skins.
enum MarbleSkin {
  brass(
    'Polished Brass',
    0,
    null,
    false,
    Color(0xFFF59E0B),
    Color(0xFF92400E),
    Color(0xFFFEF3C7),
  ),
  cobalt(
    'Cobalt Glass',
    20,
    null,
    false,
    Color(0xFF38BDF8),
    Color(0xFF1E3A8A),
    Color(0xFFE0F2FE),
  ),
  walnut(
    'Walnut Wood',
    45,
    null,
    false,
    Color(0xFFB45309),
    Color(0xFF451A03),
    Color(0xFFFDE68A),
  ),
  emerald(
    'Emerald Jade',
    80,
    null,
    false,
    Color(0xFF34D399),
    Color(0xFF065F46),
    Color(0xFFD1FAE5),
  ),
  ruby(
    'Ruby Garnet',
    130,
    null,
    false,
    Color(0xFFF43F5E),
    Color(0xFF881337),
    Color(0xFFFFE4E6),
  ),
  cherryCeramic(
    'Cherry Ceramic',
    190,
    null,
    false,
    Color(0xFFF472B6),
    Color(0xFF831843),
    Color(0xFFFDF2F8),
  ),
  amberHoney(
    'Amber Honey',
    0,
    GameLevel.pineCanopy,
    true,
    Color(0xFFFBBF24),
    Color(0xFFB45309),
    Color(0xFFFFFBEB),
  ),
  clockworkCopper(
    'Clockwork Copper',
    0,
    GameLevel.clockworkFoundry,
    true,
    Color(0xFFFB923C),
    Color(0xFF7C2D12),
    Color(0xFFFFEDD5),
  ),
  obsidianStar(
    'Obsidian Star',
    0,
    GameLevel.starlightAttic,
    true,
    Color(0xFFA78BFA),
    Color(0xFF1E1B4B),
    Color(0xFFEDE9FE),
  );

  const MarbleSkin(
    this.label,
    this.cost,
    this.unlockLevel,
    this.isRare,
    this.primaryColor,
    this.shadowColor,
    this.highlightColor,
  );

  final String label;
  final int cost;
  final GameLevel? unlockLevel;
  final bool isRare;
  final Color primaryColor;
  final Color shadowColor;
  final Color highlightColor;
}

/// Arena visual themes (purchasable with coins or unlocked via levels).
enum ToyboxBackground {
  birchWorkbench(
    'Birch Workbench',
    0,
    null,
    false,
    Color(0xFFFBF0DA),
    Color(0xFFF0D7AC),
    Color(0xFF714526),
    Color(0xFF4A2C16),
    Color(0xFFA46B39),
    Color(0x1E8B5A2B),
  ),
  sageFelt(
    'Sage Felt Table',
    35,
    null,
    false,
    Color(0xFFDCFCE7),
    Color(0xFFBBF7D0),
    Color(0xFF5C3A21),
    Color(0xFF14532D),
    Color(0xFFB47844),
    Color(0x22166534),
  ),
  slateBlueprint(
    'Slate Blueprint',
    75,
    null,
    false,
    Color(0xFF0F172A),
    Color(0xFF1E293B),
    Color(0xFF334155),
    Color(0xFF020617),
    Color(0xFF38BDF8),
    Color(0x2838BDF8),
  ),
  cherryMahogany(
    'Cherry Mahogany',
    130,
    null,
    false,
    Color(0xFFFEE2E2),
    Color(0xFFFECACA),
    Color(0xFF7F1D1D),
    Color(0xFF450A0A),
    Color(0xFFB91C1C),
    Color(0x207F1D1D),
  ),
  midnightWorkshop(
    'Midnight Workshop',
    0,
    GameLevel.pineCanopy,
    true,
    Color(0xFF172554),
    Color(0xFF1E1B4B),
    Color(0xFF312E81),
    Color(0xFF090D24),
    Color(0xFFF59E0B),
    Color(0x24F59E0B),
  ),
  auroraConservatory(
    'Aurora Conservatory',
    0,
    GameLevel.starlightAttic,
    true,
    Color(0xFF042F2E),
    Color(0xFF1E1B4B),
    Color(0xFF115E59),
    Color(0xFF021414),
    Color(0xFF34D399),
    Color(0x2634D399),
  );

  const ToyboxBackground(
    this.label,
    this.cost,
    this.unlockLevel,
    this.isRare,
    this.bgTop,
    this.bgBottom,
    this.railColor,
    this.railEdgeColor,
    this.plankColor,
    this.seamColor,
  );

  final String label;
  final int cost;
  final GameLevel? unlockLevel;
  final bool isRare;
  final Color bgTop;
  final Color bgBottom;
  final Color railColor;
  final Color railEdgeColor;
  final Color plankColor;
  final Color seamColor;
}

/// Purchasable & gradually upgradeable gameplay/visual effects (Lv 0..5).
enum UpgradeableEffect {
  cometTrail(
    'Comet Trail',
    'Leaves a glowing ribbon behind the marble & boosts distance score (+5%/lv).',
    25,
    5,
    Color(0xFFF59E0B),
    Icons.auto_awesome_rounded,
  ),
  coinMagnet(
    'Gear Magnet',
    'Pulls nearby coins & shields toward your marble (+0.65m pull radius/lv).',
    35,
    5,
    Color(0xFF0EA5E9),
    Icons.sensors_rounded,
  ),
  shockwaveMastery(
    'Pulse Amplifier',
    'Widens Shockwave Pulse radius & lowers cooldown (-0.25s/lv).',
    40,
    5,
    Color(0xFFEF4444),
    Icons.waves_rounded,
  ),
  windTurbine(
    'Wind Turbine',
    'Boosts Updraft Gust lift & faster recharge (+18%/lv).',
    30,
    5,
    Color(0xFF16A34A),
    Icons.air_rounded,
  );

  const UpgradeableEffect(
    this.label,
    this.description,
    this.baseCost,
    this.maxLevel,
    this.accentColor,
    this.icon,
  );

  final String label;
  final String description;
  final int baseCost;
  final int maxLevel;
  final Color accentColor;
  final IconData icon;

  /// Gradual escalating cost to buy (Lv 0 -> 1) or upgrade (Lv N -> N+1).
  int costForNextLevel(int currentLevel) {
    if (currentLevel >= maxLevel) return 0;
    // Escalates cleanly: base, ~1.8x, ~2.8x, ~4.0x, ~5.4x
    final mult = 1.0 + currentLevel * 0.8 + currentLevel * currentLevel * 0.1;
    return (baseCost * mult / 5).round() * 5;
  }
}

/// Persisted controller configuration, shop unlocks, upgrades, and player stats.
class GameSettings {
  const GameSettings({
    this.controlScheme = ControlScheme.hybrid,
    this.tiltSensitivity = 1.25,
    this.invertTilt = false,
    this.shakeShockwaveEnabled = true,
    this.micGustEnabled = false,
    this.gameSpeed = GameSpeed.arcade,
    this.soundEnabled = true,
    this.hapticsEnabled = true,
    this.showOnScreenControls = true,
    this.selectedLevel = GameLevel.birchToybox,
    this.unlockedLevels = const {GameLevel.birchToybox},
    this.selectedSkin = MarbleSkin.brass,
    this.unlockedSkins = const {MarbleSkin.brass},
    this.selectedBackground = ToyboxBackground.birchWorkbench,
    this.unlockedBackgrounds = const {ToyboxBackground.birchWorkbench},
    this.effectLevels = const {},
    this.bestDistanceMeters = 0,
    this.bestScore = 0,
    this.totalCoins = 0,
    this.runsPlayed = 0,
  });

  final ControlScheme controlScheme;
  final double tiltSensitivity;
  final bool invertTilt;
  final bool shakeShockwaveEnabled;
  final bool micGustEnabled;
  final GameSpeed gameSpeed;
  final bool soundEnabled;
  final bool hapticsEnabled;
  final bool showOnScreenControls;
  final GameLevel selectedLevel;
  final Set<GameLevel> unlockedLevels;
  final MarbleSkin selectedSkin;
  final Set<MarbleSkin> unlockedSkins;
  final ToyboxBackground selectedBackground;
  final Set<ToyboxBackground> unlockedBackgrounds;
  final Map<UpgradeableEffect, int> effectLevels;
  final int bestDistanceMeters;
  final int bestScore;
  final int totalCoins;
  final int runsPlayed;

  int effectLevel(UpgradeableEffect effect) =>
      (effectLevels[effect] ?? 0).clamp(0, effect.maxLevel);

  bool get usesSensors =>
      controlScheme == ControlScheme.hybrid ||
      controlScheme == ControlScheme.sensors;

  bool get usesTouchButtons =>
      controlScheme == ControlScheme.touch ||
      (controlScheme == ControlScheme.hybrid && showOnScreenControls);

  GameSettings copyWith({
    ControlScheme? controlScheme,
    double? tiltSensitivity,
    bool? invertTilt,
    bool? shakeShockwaveEnabled,
    bool? micGustEnabled,
    GameSpeed? gameSpeed,
    bool? soundEnabled,
    bool? hapticsEnabled,
    bool? showOnScreenControls,
    GameLevel? selectedLevel,
    Set<GameLevel>? unlockedLevels,
    MarbleSkin? selectedSkin,
    Set<MarbleSkin>? unlockedSkins,
    ToyboxBackground? selectedBackground,
    Set<ToyboxBackground>? unlockedBackgrounds,
    Map<UpgradeableEffect, int>? effectLevels,
    int? bestDistanceMeters,
    int? bestScore,
    int? totalCoins,
    int? runsPlayed,
  }) {
    return GameSettings(
      controlScheme: controlScheme ?? this.controlScheme,
      tiltSensitivity: tiltSensitivity ?? this.tiltSensitivity,
      invertTilt: invertTilt ?? this.invertTilt,
      shakeShockwaveEnabled:
          shakeShockwaveEnabled ?? this.shakeShockwaveEnabled,
      micGustEnabled: micGustEnabled ?? this.micGustEnabled,
      gameSpeed: gameSpeed ?? this.gameSpeed,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      showOnScreenControls: showOnScreenControls ?? this.showOnScreenControls,
      selectedLevel: selectedLevel ?? this.selectedLevel,
      unlockedLevels: unlockedLevels ?? this.unlockedLevels,
      selectedSkin: selectedSkin ?? this.selectedSkin,
      unlockedSkins: unlockedSkins ?? this.unlockedSkins,
      selectedBackground: selectedBackground ?? this.selectedBackground,
      unlockedBackgrounds: unlockedBackgrounds ?? this.unlockedBackgrounds,
      effectLevels: effectLevels ?? this.effectLevels,
      bestDistanceMeters: bestDistanceMeters ?? this.bestDistanceMeters,
      bestScore: bestScore ?? this.bestScore,
      totalCoins: totalCoins ?? this.totalCoins,
      runsPlayed: runsPlayed ?? this.runsPlayed,
    );
  }

  Map<String, dynamic> toJson() => {
        'controlScheme': controlScheme.name,
        'tiltSensitivity': tiltSensitivity,
        'invertTilt': invertTilt,
        'shakeShockwaveEnabled': shakeShockwaveEnabled,
        'micGustEnabled': micGustEnabled,
        'gameSpeed': gameSpeed.name,
        'soundEnabled': soundEnabled,
        'hapticsEnabled': hapticsEnabled,
        'showOnScreenControls': showOnScreenControls,
        'selectedLevel': selectedLevel.name,
        'unlockedLevels': unlockedLevels.map((e) => e.name).toList(),
        'selectedSkin': selectedSkin.name,
        'unlockedSkins': unlockedSkins.map((s) => s.name).toList(),
        'selectedBackground': selectedBackground.name,
        'unlockedBackgrounds':
            unlockedBackgrounds.map((b) => b.name).toList(),
        'effectLevels': {
          for (final entry in effectLevels.entries) entry.key.name: entry.value,
        },
        'bestDistanceMeters': bestDistanceMeters,
        'bestScore': bestScore,
        'totalCoins': totalCoins,
        'runsPlayed': runsPlayed,
      };

  factory GameSettings.fromJson(Map<String, dynamic> json) {
    final scheme = ControlScheme.values.firstWhere(
      (e) => e.name == json['controlScheme'],
      orElse: () => ControlScheme.hybrid,
    );
    final speed = GameSpeed.values.firstWhere(
      (e) => e.name == json['gameSpeed'],
      orElse: () => GameSpeed.arcade,
    );
    final level = GameLevel.values.firstWhere(
      (e) => e.name == json['selectedLevel'],
      orElse: () => GameLevel.birchToybox,
    );
    final unlockedLevels =
        (json['unlockedLevels'] as List<dynamic>? ?? const [])
            .map((n) => GameLevel.values.where((l) => l.name == n).firstOrNull)
            .whereType<GameLevel>()
            .toSet()
          ..add(GameLevel.birchToybox);

    final skin = MarbleSkin.values.firstWhere(
      (e) => e.name == json['selectedSkin'],
      orElse: () => MarbleSkin.brass,
    );
    final unlockedSkins = (json['unlockedSkins'] as List<dynamic>? ?? const [])
        .map((n) => MarbleSkin.values.where((s) => s.name == n).firstOrNull)
        .whereType<MarbleSkin>()
        .toSet()
      ..add(MarbleSkin.brass);

    final bg = ToyboxBackground.values.firstWhere(
      (e) => e.name == json['selectedBackground'],
      orElse: () => ToyboxBackground.birchWorkbench,
    );
    final unlockedBgs =
        (json['unlockedBackgrounds'] as List<dynamic>? ?? const [])
            .map((n) =>
                ToyboxBackground.values.where((b) => b.name == n).firstOrNull)
            .whereType<ToyboxBackground>()
            .toSet()
          ..add(ToyboxBackground.birchWorkbench);

    final rawEffects = json['effectLevels'] as Map<String, dynamic>? ?? const {};
    final parsedEffects = <UpgradeableEffect, int>{};
    for (final entry in rawEffects.entries) {
      final effect = UpgradeableEffect.values
          .where((e) => e.name == entry.key)
          .firstOrNull;
      if (effect != null) {
        parsedEffects[effect] =
            (entry.value as num).toInt().clamp(0, effect.maxLevel);
      }
    }

    return GameSettings(
      controlScheme: scheme,
      tiltSensitivity:
          ((json['tiltSensitivity'] as num?)?.toDouble() ?? 1.25)
              .clamp(0.5, 2.5),
      invertTilt: json['invertTilt'] as bool? ?? false,
      shakeShockwaveEnabled: json['shakeShockwaveEnabled'] as bool? ?? true,
      micGustEnabled: json['micGustEnabled'] as bool? ?? false,
      gameSpeed: speed,
      soundEnabled: json['soundEnabled'] as bool? ?? true,
      hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
      showOnScreenControls: json['showOnScreenControls'] as bool? ?? true,
      selectedLevel: unlockedLevels.contains(level) ? level : GameLevel.birchToybox,
      unlockedLevels: unlockedLevels,
      selectedSkin: unlockedSkins.contains(skin) ? skin : MarbleSkin.brass,
      unlockedSkins: unlockedSkins,
      selectedBackground:
          unlockedBgs.contains(bg) ? bg : ToyboxBackground.birchWorkbench,
      unlockedBackgrounds: unlockedBgs,
      effectLevels: parsedEffects,
      bestDistanceMeters: (json['bestDistanceMeters'] as num?)?.toInt() ?? 0,
      bestScore: (json['bestScore'] as num?)?.toInt() ?? 0,
      totalCoins: (json['totalCoins'] as num?)?.toInt() ?? 0,
      runsPlayed: (json['runsPlayed'] as num?)?.toInt() ?? 0,
    );
  }
}
