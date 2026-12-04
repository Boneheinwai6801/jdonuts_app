import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:jdonuts_app/core/motion/app_motion.dart';
import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:jdonuts_app/core/theme/app_spacing.dart';
import 'package:jdonuts_app/core/theme/app_typography.dart';
import 'package:jdonuts_app/features/catalog/presentation/home_screen.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class RewardsScreen extends StatefulWidget {
  const new({super.key});
  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  int tab = 0;
  bool pulsing = false;
  @override
  void initState() {
    super.initState();
    controller = AnimationController(vsync: this, duration: AppMotion.ringSweep)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed &&
            !pulsing &&
            mounted &&
            !MediaQuery.disableAnimationsOf(context)) {
          pulsing = true;
          controller.repeat(
            min: .88,
            reverse: true,
            period: AppMotion.ringSweep,
          );
        }
      })
      ..forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      controller
        ..stop()
        ..value = 1;
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return MainScaffold(
      index: 1,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final time = MediaQuery.disableAnimationsOf(context)
              ? 1.0
              : controller.value;
          final sweep = const Interval(
            0,
            .8,
            curve: AppMotion.enter,
          ).transform(time);
          return ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              RecordView(
                table: 'members',
                builder: (members) {
                  if (members.isEmpty) return Text(l.noItems);
                  final member = members.first;
                  final badgeScale = const Interval(
                    .5,
                    .85,
                    curve: AppMotion.pop,
                  ).transform(time);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.sm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(l.rewards, style: AppTypography.title),
                          Transform.scale(
                            scale: badgeScale,
                            child: Chip(
                              backgroundColor: AppColors.badge,
                              label: Text(
                                l.rewardCount(
                                  member['rewardsBadgeCount'] as int,
                                ),
                                style: AppTypography.button,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: [
                          Expanded(
                            child: TierLadder(
                              member: member,
                              time: (time / .88).clamp(0.0, 1.0),
                            ),
                          ),
                          Expanded(
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: RepaintBoundary(
                                child: CustomPaint(
                                  painter: RingPainter(
                                    sweep *
                                        (member['tierProgress'] as num)
                                            .toDouble(),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${NumberFormat.decimalPattern().format(((member['totalPoints'] as int) * sweep).round())}\n${l.points}',
                                      textAlign: TextAlign.center,
                                      style: AppTypography.title,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              SegmentedButton<int>(
                segments: [
                  ButtonSegment(value: 0, label: Text(l.eatMore)),
                  ButtonSegment(value: 1, label: Text(l.gift)),
                ],
                selected: {tab},
                onSelectionChanged: (value) =>
                    setState(() => tab = value.first),
              ),
              const SizedBox(height: AppSpacing.md),
              AnimatedSwitcher(
                duration: AppMotion.resolve(context, AppMotion.medium),
                child: tab == 1
                    ? Center(
                        key: const ValueKey('gift'),
                        child: Text(l.noItems),
                      )
                    : RecordView(
                        key: const ValueKey('challenges'),
                        table: 'challenges',
                        builder: (items) => items.isEmpty
                            ? Text(l.noItems)
                            : Column(
                                children: [
                                  for (
                                    var index = 0;
                                    index < items.length;
                                    index++
                                  )
                                    ChallengeCard(
                                      item: items[index],
                                      time: time,
                                      index: index,
                                    ),
                                ],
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

class TierLadder extends StatelessWidget {
  const new({required this.member, required this.time, super.key});
  final Map<String, dynamic> member;
  final double time;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final labels = [l.silver, l.gold, l.platinum];
    final tier = switch (member['tier']) {
      'gold' => 1,
      'platinum' => 2,
      _ => 0,
    };
    return SizedBox(
      height: AppSpacing.xl * 6,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: TierPainter(
            progress:
                ((tier + (member['tierProgress'] as num).toDouble()) / 2).clamp(
                  0,
                  1,
                ) *
                time,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < labels.length; i++)
                Opacity(
                  opacity: Interval(
                    i * .2,
                    .55 + i * .2,
                    curve: AppMotion.enter,
                  ).transform(time),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: AppSpacing.md,
                        backgroundColor: [
                          AppColors.silver,
                          AppColors.gold,
                          AppColors.platinum,
                        ][i],
                        child: Icon(
                          i == tier ? Icons.star : Icons.star_border,
                          color: AppColors.surface,
                          size: AppSpacing.md,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(labels[i], style: AppTypography.body),
                            if (i == tier)
                              Text(l.currentTier, style: AppTypography.caption),
                          ],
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

class TierPainter extends CustomPainter {
  new({required this.progress});
  final double progress;
  @override
  void paint(Canvas canvas, Size size) {
    const x = AppSpacing.md;
    const top = AppSpacing.md;
    final end = size.height - AppSpacing.md;
    final track = Paint()
      ..color = AppColors.disabled
      ..strokeWidth = AppSpacing.xs / 2;
    final fill = Paint()
      ..color = AppColors.accent
      ..strokeWidth = AppSpacing.xs / 2;
    canvas
      ..drawLine(const Offset(x, top), Offset(x, end), track)
      ..drawLine(
        const Offset(x, top),
        Offset(x, top + (end - top) * progress),
        fill,
      );
  }

  @override
  bool shouldRepaint(covariant TierPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class ChallengeCard extends StatelessWidget {
  const new({
    required this.item,
    required this.time,
    required this.index,
    super.key,
  });
  final Map<String, dynamic> item;
  final double time;
  final int index;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final start = (.25 + index * .12).clamp(0.0, .7);
    final entrance = Interval(
      start,
      (start + .3).clamp(0.0, 1.0),
      curve: AppMotion.enter,
    ).transform(time);
    final fraction = (item['progress'] as int) / (item['goal'] as int);
    final completed = fraction >= 1;
    final pulse = completed && time >= .88
        ? 1 + math.sin((time - .88) / .12 * math.pi) * .08
        : 1.0;
    return Opacity(
      opacity: entrance,
      child: Transform.translate(
        offset: Offset(0, (1 - entrance) * AppSpacing.lg),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                SizedBox(
                  width: AppSpacing.xl * 3,
                  height: AppSpacing.xl * 3,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: RingPainter(
                        fraction * entrance,
                        segments: item['kind'] == 'donut'
                            ? item['goal'] as int
                            : 1,
                        color: item['kind'] == 'coffee'
                            ? AppColors.badge
                            : AppColors.accent,
                      ),
                      child: Center(
                        child: Icon(
                          item['kind'] == 'coffee'
                              ? Icons.local_cafe
                              : Icons.donut_large,
                          color: AppColors.textSecondary,
                          size: AppSpacing.xl,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['title'] as String, style: AppTypography.title),
                      Text('${item['progress']}/${item['goal']}'),
                      Wrap(
                        spacing: AppSpacing.sm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Transform.scale(
                            scale: pulse,
                            child: FilledButton(
                              onPressed: completed ? () {} : null,
                              child: Text(l.earn),
                            ),
                          ),
                          Text('${item['rewardPts']} ${l.points}'),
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
    );
  }
}

class RingPainter extends CustomPainter {
  new(this.progress, {this.color = AppColors.accent, this.segments = 1});
  final double progress;
  final Color color;
  final int segments;
  static const double segmentGap = .08;
  @override
  void paint(Canvas canvas, Size size) {
    final bounds = (Offset.zero & size).deflate(AppSpacing.sm);
    final track = Paint()
      ..color = AppColors.disabled
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSpacing.sm;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSpacing.sm
      ..strokeCap = StrokeCap.round;
    final arc = math.pi * 2 / segments;
    final gap = segments > 1 ? segmentGap : 0.0;
    for (var i = 0; i < segments; i++) {
      final start = -math.pi / 2 + arc * i + gap / 2;
      final sweep = arc - gap;
      final filled = (progress * segments - i).clamp(0.0, 1.0);
      canvas.drawArc(bounds, start, sweep, false, track);
      if (filled > 0) {
        canvas.drawArc(bounds, start, sweep * filled, false, fill);
      }
    }
  }

  @override
  bool shouldRepaint(covariant RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.segments != segments;
}
