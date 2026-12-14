import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/game_settings.dart';
import '../state/game_provider.dart';
import '../theme/toybox_theme.dart';

/// Tabbed Toybox Workshop for Marbles, Backgrounds, Upgradeable Effects & Levels.
class SkinsScreen extends StatelessWidget {
  const SkinsScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final settings = provider.settings;

    return DefaultTabController(
      length: 4,
      initialIndex: initialTab.clamp(0, 3),
      child: Scaffold(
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
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  children: [
                    AppBar(
                      title: const Text('Toybox Workshop'),
                      actions: [
                        Padding(
                          padding: const EdgeInsets.only(right: 16),
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: ToyboxTheme.cardCream,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: ToyboxTheme.woodBorder,
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.toll_rounded,
                                      color: ToyboxTheme.brassGold, size: 18),
                                  const SizedBox(width: 5),
                                  Text(
                                    '${settings.totalCoins}',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const TabBar(
                      labelColor: ToyboxTheme.walnutDark,
                      indicatorColor: ToyboxTheme.feltGreen,
                      isScrollable: false,
                      tabs: [
                        Tab(text: 'Marbles'),
                        Tab(text: 'Themes'),
                        Tab(text: 'Effects'),
                        Tab(text: 'Levels'),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _MarblesTab(provider: provider),
                          _BackgroundsTab(provider: provider),
                          _EffectsTab(provider: provider),
                          _LevelsTab(provider: provider),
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

class _MarblesTab extends StatelessWidget {
  const _MarblesTab({required this.provider});

  final GameProvider provider;

  @override
  Widget build(BuildContext context) {
    final settings = provider.settings;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: MarbleSkin.values.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final skin = MarbleSkin.values[index];
        final unlocked = settings.unlockedSkins.contains(skin);
        final selected = settings.selectedSkin == skin;
        final canAfford = settings.totalCoins >= skin.cost;

        return WoodCard(
          borderColor:
              selected ? ToyboxTheme.feltGreen : ToyboxTheme.woodBorder,
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: ToyboxTheme.walnutDark, width: 2),
                  gradient: RadialGradient(
                    center: const Alignment(-0.35, -0.35),
                    colors: [
                      skin.highlightColor,
                      skin.primaryColor,
                      skin.shadowColor,
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            skin.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (skin.isRare) ...[
                          const SizedBox(width: 6),
                          const _RareBadge(),
                        ],
                      ],
                    ),
                    Text(
                      unlocked
                          ? (selected ? 'Equipped' : 'Unlocked')
                          : skin.isRare
                              ? 'Reach ${skin.unlockLevel!.unlockDepthMeters} m (${skin.unlockLevel!.title})'
                              : 'Buy for ${skin.cost} coins',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: ToyboxTheme.walnutMid,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: selected || (!unlocked && (skin.isRare || !canAfford))
                    ? null
                    : () {
                        HapticFeedback.selectionClick();
                        provider.selectOrUnlockSkin(skin);
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: selected
                      ? ToyboxTheme.feltGreen
                      : unlocked
                          ? ToyboxTheme.walnutMid
                          : ToyboxTheme.brassGold,
                ),
                child: Text(
                  selected
                      ? 'Active'
                      : unlocked
                          ? 'Equip'
                          : skin.isRare
                              ? 'Locked'
                              : '${skin.cost} 🪙',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BackgroundsTab extends StatelessWidget {
  const _BackgroundsTab({required this.provider});

  final GameProvider provider;

  @override
  Widget build(BuildContext context) {
    final settings = provider.settings;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: ToyboxBackground.values.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final bg = ToyboxBackground.values[index];
        final unlocked = settings.unlockedBackgrounds.contains(bg);
        final selected = settings.selectedBackground == bg;
        final canAfford = settings.totalCoins >= bg.cost;

        return WoodCard(
          borderColor:
              selected ? ToyboxTheme.feltGreen : ToyboxTheme.woodBorder,
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: bg.railEdgeColor, width: 2.5),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [bg.bgTop, bg.bgBottom],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            bg.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (bg.isRare) ...[
                          const SizedBox(width: 6),
                          const _RareBadge(),
                        ],
                      ],
                    ),
                    Text(
                      unlocked
                          ? (selected ? 'Active Background' : 'Unlocked')
                          : bg.isRare
                              ? 'Reach ${bg.unlockLevel!.unlockDepthMeters} m (${bg.unlockLevel!.title})'
                              : 'Buy for ${bg.cost} coins',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: ToyboxTheme.walnutMid,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: selected || (!unlocked && (bg.isRare || !canAfford))
                    ? null
                    : () {
                        HapticFeedback.selectionClick();
                        provider.selectOrUnlockBackground(bg);
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: selected
                      ? ToyboxTheme.feltGreen
                      : unlocked
                          ? ToyboxTheme.walnutMid
                          : ToyboxTheme.brassGold,
                ),
                child: Text(
                  selected
                      ? 'Active'
                      : unlocked
                          ? 'Equip'
                          : bg.isRare
                              ? 'Locked'
                              : '${bg.cost} 🪙',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EffectsTab extends StatelessWidget {
  const _EffectsTab({required this.provider});

  final GameProvider provider;

  @override
  Widget build(BuildContext context) {
    final settings = provider.settings;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: UpgradeableEffect.values.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final effect = UpgradeableEffect.values[index];
        final level = settings.effectLevel(effect);
        final isMax = level >= effect.maxLevel;
        final nextCost = effect.costForNextLevel(level);
        final canAfford = !isMax && settings.totalCoins >= nextCost;

        return WoodCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor:
                        effect.accentColor.withValues(alpha: 0.16),
                    child: Icon(effect.icon, color: effect.accentColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          effect.label,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Level $level / ${effect.maxLevel}',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: effect.accentColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: canAfford
                        ? () {
                            HapticFeedback.mediumImpact();
                            provider.upgradeEffect(effect);
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isMax
                          ? ToyboxTheme.feltGreen
                          : ToyboxTheme.brassGold,
                    ),
                    child: Text(
                      isMax
                          ? 'MAX'
                          : level == 0
                              ? 'Buy $nextCost 🪙'
                              : 'Up $nextCost 🪙',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                effect.description,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: ToyboxTheme.walnutMid,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (var i = 1; i <= effect.maxLevel; i++)
                    Expanded(
                      child: Container(
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: i <= level
                              ? effect.accentColor
                              : ToyboxTheme.birchWarm,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: ToyboxTheme.woodBorder,
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LevelsTab extends StatelessWidget {
  const _LevelsTab({required this.provider});

  final GameProvider provider;

  @override
  Widget build(BuildContext context) {
    final settings = provider.settings;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: GameLevel.values.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final level = GameLevel.values[index];
        final unlocked = settings.unlockedLevels.contains(level);
        final selected = settings.selectedLevel == level;
        final rareSkins =
            MarbleSkin.values.where((s) => s.unlockLevel == level).toList();
        final rareBgs = ToyboxBackground.values
            .where((b) => b.unlockLevel == level)
            .toList();

        return WoodCard(
          borderColor:
              selected ? level.accentColor : ToyboxTheme.woodBorder,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      level.title,
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: !unlocked || selected
                        ? null
                        : () {
                            HapticFeedback.selectionClick();
                            provider.selectLevel(level);
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: selected
                          ? ToyboxTheme.feltGreen
                          : level.accentColor,
                    ),
                    child: Text(
                      selected
                          ? 'Selected'
                          : unlocked
                              ? 'Select'
                              : '${level.unlockDepthMeters} m',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                level.subtitle,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: ToyboxTheme.walnutMid,
                ),
              ),
              if (rareSkins.isNotEmpty || rareBgs.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final s in rareSkins)
                      Chip(
                        avatar: const Icon(Icons.auto_awesome_rounded,
                            size: 14, color: Color(0xFF7C3AED)),
                        label: Text('Rare Ball: ${s.label}'),
                        visualDensity: VisualDensity.compact,
                      ),
                    for (final b in rareBgs)
                      Chip(
                        avatar: const Icon(Icons.wallpaper_rounded,
                            size: 14, color: Color(0xFF7C3AED)),
                        label: Text('Rare Theme: ${b.label}'),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _RareBadge extends StatelessWidget {
  const _RareBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFEDE9FE),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFF7C3AED)),
      ),
      child: const Text(
        'RARE',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: Color(0xFF6D28D9),
        ),
      ),
    );
  }
}
