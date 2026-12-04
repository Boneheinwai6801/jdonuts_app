import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:jdonuts_app/core/motion/app_motion.dart';
import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:jdonuts_app/core/theme/app_spacing.dart';
import 'package:jdonuts_app/core/theme/app_typography.dart';
import 'package:jdonuts_app/core/widgets/skeleton_loading.dart';
import 'package:jdonuts_app/features/catalog/presentation/catalog_widgets.dart';
import 'package:jdonuts_app/features/catalog/presentation/home_screen.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _rewardsCyan = Color(0xFF52CBE7);

class RewardsScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation;
  int _tab = 0;
  bool? _reduceMotion;

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(vsync: this, duration: AppMotion.ringSweep)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && _reduceMotion == false) {
          _startPulse();
        }
      });
  }

  void _startPulse() {
    _animation.repeat(min: .88, reverse: true, period: AppMotion.ringSweep);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion == reduceMotion) return;
    _reduceMotion = reduceMotion;
    if (reduceMotion) {
      _animation
        ..stop()
        ..value = 1;
    } else if (_animation.isCompleted) {
      _startPulse();
    } else {
      _animation.forward();
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return MainScaffold(
      index: 1,
      backgroundColor: AppColors.surface,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, _) {
          final reducedMotion = MediaQuery.disableAnimationsOf(context);
          final time = reducedMotion ? 1.0 : _animation.value;
          return ColoredBox(
            color: AppColors.homeBackground,
            child: ListView(
              padding: EdgeInsets.only(
                bottom: AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                ColoredBox(
                  color: AppColors.surface,
                  child: RecordView(
                    table: 'members',
                    loading: const _RewardsLoading(),
                    builder: (members) => _RewardsSummary(
                      member: members.firstOrNull,
                      time: time,
                    ),
                  ),
                ),
                _RewardsTabs(
                  selected: _tab,
                  onSelect: (tab) => setState(() => _tab = tab),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    AppSpacing.md,
                    AppSpacing.screenPadding,
                    0,
                  ),
                  child: AnimatedSwitcher(
                    duration: AppMotion.resolve(context, AppMotion.medium),
                    child: _tab == 1
                        ? Center(
                            key: const ValueKey('gift'),
                            child: Text(l.noItems),
                          )
                        : RecordView(
                            key: const ValueKey('challenges'),
                            table: 'challenges',
                            loading: const _ChallengesLoading(),
                            builder: (items) => items.isEmpty
                                ? Center(child: Text(l.noItems))
                                : Column(
                                    children: [
                                      for (final (index, item) in items.indexed)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: AppSpacing.md,
                                          ),
                                          child: _ChallengeCard(
                                            item: item,
                                            time: time,
                                            index: index,
                                            pulse: !reducedMotion,
                                          ),
                                        ),
                                    ],
                                  ),
                          ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RewardsLoading extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(AppSpacing.screenPadding),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonBox(width: 176, height: 26),
        SizedBox(height: 34),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: Column(
                children: [
                  SkeletonBox(height: 30),
                  SizedBox(height: 36),
                  SkeletonBox(height: 30),
                  SizedBox(height: 36),
                  SkeletonBox(height: 30),
                ],
              ),
            ),
            SizedBox(width: AppSpacing.lg),
            Expanded(
              flex: 3,
              child: AspectRatio(
                aspectRatio: 1,
                child: SkeletonBox(radius: AppSpacing.radiusPill),
              ),
            ),
          ],
        ),
        SizedBox(height: 32),
      ],
    ),
  );
}

class _ChallengesLoading extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < 3; i++)
        const Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.md),
          child: SkeletonBox(height: 144, radius: AppSpacing.radiusCard),
        ),
    ],
  );
}

class _RewardsSummary extends StatelessWidget {
  const new({required this.member, required this.time});

  final Map<String, dynamic>? member;
  final double time;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final member = this.member;
    final count = member?['rewardsBadgeCount'] as int? ?? 0;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: 32),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: AppSpacing.screenPadding,
                    end: AppSpacing.sm,
                  ),
                  child: Text(
                    l.rewardsTitle,
                    style: AppTypography.title.copyWith(fontSize: 23),
                  ),
                ),
              ),
              if (member != null)
                Semantics(
                  label: l.rewardCount(count),
                  excludeSemantics: true,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      color: AppColors.badge,
                      borderRadius: BorderRadiusDirectional.horizontal(
                        start: Radius.circular(AppSpacing.radiusPill),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        16,
                        9,
                        9,
                        9,
                      ),
                      child: Row(
                        children: [
                          Text(
                            l.rewards,
                            style: AppTypography.button.copyWith(
                              letterSpacing: 0,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          DecoratedBox(
                            decoration: const BoxDecoration(
                              color: AppColors.surface,
                              shape: BoxShape.circle,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Text(
                                '$count',
                                style: AppTypography.caption,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 34),
          if (member == null)
            Text(l.noItems)
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final ringSize = math.min<double>(width * .59, 260);
                final sweep = const Interval(
                  0,
                  .8,
                  curve: AppMotion.enter,
                ).transform(time);
                return Row(
                  children: [
                    SizedBox(
                      width: width - ringSize * .87,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: AppSpacing.screenPadding,
                          end: AppSpacing.xs,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: ringSize),
                          child: _TierLadder(member: member),
                        ),
                      ),
                    ),
                    Expanded(
                      child: SizedBox(
                        height: ringSize,
                        child: ClipRect(
                          child: OverflowBox(
                            alignment: AlignmentDirectional.centerStart,
                            minWidth: ringSize,
                            maxWidth: ringSize,
                            child: _PointsDonut(
                              progress:
                                  (member['tierProgress'] as num).toDouble() *
                                  sweep,
                              total: ((member['totalPoints'] as int) * sweep)
                                  .round(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class _TierLadder extends StatelessWidget {
  const new({required this.member});

  final Map<String, dynamic> member;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final labels = [l.silver, l.gold, l.platinum];
    const badgeColors = [
      Color(0xFFBFC2C3),
      Color(0xFFF2DA82),
      Color(0xFF94D5E6),
    ];
    final current = switch (member['tier']) {
      'gold' => 1,
      'platinum' => 2,
      _ => 0,
    };
    final remaining = member['pointsToNextTier'] as int?;
    return Stack(
      alignment: AlignmentDirectional.centerStart,
      fit: StackFit.passthrough,
      children: [
        PositionedDirectional(
          start: 15,
          top: 16,
          bottom: 16,
          child: Container(width: 2, color: AppColors.homeBackground),
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < labels.length; i++)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TierBadge(color: badgeColors[i], letter: ['S', 'G', 'P'][i]),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          labels[i],
                          style: AppTypography.body.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (i >= current)
                          Text(
                            i == current
                                ? l.currentTier
                                : i == current + 1 && remaining != null
                                ? l.rewardTierRemaining(
                                    NumberFormat.decimalPattern(l.localeName)
                                        .format(remaining),
                                    labels[i],
                                  )
                                : l.rewardTierUpcoming,
                            style: AppTypography.caption.copyWith(height: 1.25),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _TierBadge extends StatelessWidget {
  const new({required this.color, required this.letter});

  final Color color;
  final String letter;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 32,
    height: 36,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Icon(Icons.shield, size: 35, color: color),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star, size: 9, color: AppColors.textSecondary),
            Text(
              letter,
              textScaler: TextScaler.noScaling,
              style: AppTypography.caption.copyWith(
                fontSize: 11,
                height: 1,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _PointsDonut extends StatelessWidget {
  const new({required this.progress, required this.total});

  final double progress;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return RepaintBoundary(
      child: CustomPaint(
        painter: _DonutRingPainter(progress),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 42),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l.rewardTotalPoints,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    NumberFormat.decimalPattern(l.localeName).format(total),
                    style: AppTypography.title.copyWith(
                      color: AppColors.accent,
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

class _DonutRingPainter extends CustomPainter {
  const new(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const start = -math.pi / 2 + .18;
    final sweep = progress.clamp(0.0, 1.0) * math.pi * 2;
    final stroke = size.shortestSide * .21;
    final bounds = (Offset.zero & size).deflate(stroke / 2 + 1);
    final track = Paint()
      ..color = AppColors.homeBackground
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final frosting = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFE83B87), Color(0xFFFA82B5), Color(0xFFE9418C)],
        stops: [.54, .79, 1],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(bounds, track);
    if (sweep == 0) return;
    canvas.drawArc(bounds, start, sweep, false, frosting);

    final sprinkle = Paint()
      ..color = const Color(0x85FFD4E9)
      ..strokeWidth = stroke * .09
      ..strokeCap = StrokeCap.round;
    for (final (index, turn) in <double>[
      .035,
      .08,
      .14,
      .19,
      .24,
      .31,
      .37,
      .42,
      .48,
      .54,
      .59,
      .65,
      .7,
      .78,
      .83,
      .89,
      .94,
      .98,
    ].indexed) {
      if (turn * math.pi * 2 > sweep) break;
      final angle = start + turn * math.pi * 2;
      final radius = bounds.width / 2 + (index.isEven ? -.22 : .24) * stroke;
      final center =
          bounds.center + Offset(math.cos(angle), math.sin(angle)) * radius;
      final tilt = angle + (index.isEven ? .16 : 1.1);
      final half = Offset(math.cos(tilt), math.sin(tilt)) * (stroke * .17);
      canvas.drawLine(center - half, center + half, sprinkle);
    }
  }

  @override
  bool shouldRepaint(covariant _DonutRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _RewardsTabs extends StatelessWidget {
  const new({required this.selected, required this.onSelect});

  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final labels = [l.eatMore, l.gift];
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.surface,
            AppColors.surface,
            AppColors.homeBackground,
            AppColors.homeBackground,
          ],
          stops: [0, .5, .5, 1],
        ),
      ),
      child: Center(
        child: Wrap(
          spacing: AppSpacing.xs,
          alignment: WrapAlignment.center,
          children: [
            for (final (index, label) in labels.indexed)
              Semantics(
                button: true,
                selected: index == selected,
                child: Material(
                  color: index == selected
                      ? _rewardsCyan
                      : AppColors.homeBackground,
                  shape: const StadiumBorder(
                    side: BorderSide(color: AppColors.surface, width: 2),
                  ),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => onSelect(index),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Text(
                        label,
                        style: AppTypography.body.copyWith(
                          color: index == selected
                              ? AppColors.surface
                              : AppColors.textPrimary,
                          fontWeight: index == selected
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const new({
    required this.item,
    required this.time,
    required this.index,
    required this.pulse,
  });

  final Map<String, dynamic> item;
  final double time;
  final int index;
  final bool pulse;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final start = (.25 + index * .12).clamp(0.0, .7);
    final entrance = Interval(
      start,
      (start + .3).clamp(0.0, 1.0),
      curve: AppMotion.enter,
    ).transform(time);
    final progress = item['progress'] as int;
    final goal = item['goal'] as int;
    final fraction = goal > 0 ? (progress / goal).clamp(0.0, 1.0) : 0.0;
    final completed = goal > 0 && progress >= goal;
    final scale = pulse && completed && time >= .88
        ? 1 + math.sin((time - .88) / .12 * math.pi) * .05
        : 1.0;
    return Opacity(
      opacity: entrance,
      child: Transform.translate(
        offset: Offset(0, (1 - entrance) * AppSpacing.md),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: LayoutBuilder(
              builder: (context, constraints) => Row(
                children: [
                  SizedBox.square(
                    dimension: math.min(constraints.maxWidth * .32, 112),
                    child: _ChallengeArtwork(
                      coffee: item['kind'] == 'coffee',
                      fraction: fraction * entrance,
                      item: item,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title'] as String,
                          style: AppTypography.productName,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text('$progress/$goal', style: AppTypography.body),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.sm,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Transform.scale(
                              scale: scale,
                              child: FilledButton(
                                onPressed: completed ? () {} : null,
                                style: FilledButton.styleFrom(
                                  backgroundColor: _rewardsCyan,
                                  disabledBackgroundColor: AppColors.disabled,
                                  disabledForegroundColor: AppColors.surface,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                ),
                                child: Text(l.earn.toUpperCase()),
                              ),
                            ),
                            Text(
                              '${item['rewardPts']} ${l.points}',
                              style: AppTypography.body,
                            ),
                          ],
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
    );
  }
}

class _ChallengeArtwork extends StatelessWidget {
  const new({required this.coffee, required this.fraction, required this.item});

  final bool coffee;
  final double fraction;
  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context) {
    final artwork = CatalogImage(
      record: {
        ...item,
        'imageAsset':
            item['imageAsset'] ??
            (coffee
                ? 'assets/images/reward_coffee.png'
                : 'assets/images/reward_donut.png'),
      },
      fit: BoxFit.contain,
      backgroundColor: AppColors.transparent,
    );
    if (coffee) {
      return CustomPaint(
        foregroundPainter: _CoffeeProgressPainter(fraction),
        child: Align(
          alignment: const Alignment(0, .44),
          child: FractionallySizedBox(heightFactor: .64, child: artwork),
        ),
      );
    }
    if (fraction == 1) return artwork;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColorFiltered(
          colorFilter: const ColorFilter.matrix([
            .19,
            .47,
            .07,
            0,
            67,
            .19,
            .47,
            .07,
            0,
            67,
            .19,
            .47,
            .07,
            0,
            67,
            0,
            0,
            0,
            1,
            0,
          ]),
          child: artwork,
        ),
        ClipPath(clipper: _DonutProgressClipper(fraction), child: artwork),
      ],
    );
  }
}

class _DonutProgressClipper extends CustomClipper<Path> {
  const new(this.fraction);

  final double fraction;

  @override
  Path getClip(Size size) {
    final center = size.center(Offset.zero);
    return Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(
        Rect.fromCircle(center: center, radius: size.longestSide),
        -math.pi / 2,
        fraction * math.pi * 2,
        false,
      )
      ..close();
  }

  @override
  bool shouldReclip(covariant _DonutProgressClipper oldClipper) =>
      oldClipper.fraction != fraction;
}

class _CoffeeProgressPainter extends CustomPainter {
  const new(this.fraction);

  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = (Offset.zero & size).deflate(6);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..color = AppColors.homeBackground;
    canvas.drawArc(bounds, math.pi, math.pi, false, stroke);
    if (fraction > 0) {
      canvas.drawArc(
        bounds,
        math.pi,
        math.pi * fraction,
        false,
        stroke..color = AppColors.badge,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CoffeeProgressPainter oldDelegate) =>
      oldDelegate.fraction != fraction;
}
