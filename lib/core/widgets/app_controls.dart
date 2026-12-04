import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:jdonuts_app/core/motion/app_motion.dart';
import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:jdonuts_app/core/theme/app_spacing.dart';
import 'package:jdonuts_app/features/auth/domain/validators/otp_validator.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class PrimaryButton extends StatefulWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.loading = false,
    super.key,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool pressed = false;
  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Widget loadingIndicator = reduceMotion && widget.loading
        ? Semantics(
            key: const ValueKey('loading'),
            liveRegion: true,
            child: Text(AppLocalizations.of(context).loadingStatus),
          )
        : const SizedBox(
            key: ValueKey('loading'),
            width: AppSpacing.lg,
            height: AppSpacing.lg,
            child: CircularProgressIndicator(strokeWidth: AppSpacing.xs / 2),
          );
    return GestureDetector(
      onTapDown: widget.onPressed == null
          ? null
          : (_) => setState(() => pressed = true),
      onTapCancel: () => setState(() => pressed = false),
      onTapUp: (_) => setState(() => pressed = false),
      child: AnimatedScale(
        scale: pressed && !reduceMotion ? AppMotion.pressedScale : 1,
        duration: AppMotion.resolve(context, AppMotion.fast),
        child: SizedBox(
          width: double.infinity,
          height: AppSpacing.buttonHeight,
          child: FilledButton(
            onPressed: widget.loading ? null : widget.onPressed,
            child: AnimatedSwitcher(
              duration: AppMotion.resolve(context, AppMotion.fast),
              child: widget.loading
                  ? loadingIndicator
                  : Text(widget.label, key: const ValueKey('label')),
            ),
          ),
        ),
      ),
    );
  }
}

class AppTextField extends StatelessWidget {
  const new({
    required this.controller,
    required this.label,
    this.error,
    this.keyboardType,
    this.onChanged,
    this.onEditingComplete,
    this.autofillHints,
    this.formatters,
    this.focusNode,
    this.readOnly = false,
    this.onTap,
    super.key,
  });
  final TextEditingController controller;
  final String label;
  final String? error;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onEditingComplete;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? formatters;
  final FocusNode? focusNode;
  final bool readOnly;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    focusNode: focusNode,
    readOnly: readOnly,
    showCursor: readOnly ? false : null,
    enableInteractiveSelection: !readOnly,
    onTap: onTap,
    keyboardType: keyboardType,
    onChanged: onChanged,
    onEditingComplete: onEditingComplete,
    autofillHints: autofillHints,
    inputFormatters: formatters,
    decoration: InputDecoration(
      labelText: label,
      errorText: error,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusField),
      ),
    ),
  );
}

class ProgressRing extends StatelessWidget {
  const new({required this.progress, super.key});
  final double progress;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: progress),
    duration: AppMotion.resolve(context, AppMotion.medium),
    builder: (context, value, _) => SizedBox(
      width: AppSpacing.xl,
      height: AppSpacing.xl,
      child: AnimatedSwitcher(
        duration: AppMotion.resolve(context, AppMotion.fast),
        child: value >= 1
            ? const CircleAvatar(
                key: ValueKey('complete'),
                backgroundColor: AppColors.accent,
                child: Icon(
                  Icons.check,
                  size: AppSpacing.md,
                  color: AppColors.surface,
                ),
              )
            : CircularProgressIndicator(
                key: const ValueKey('progress'),
                value: value,
                color: AppColors.accent,
                strokeWidth: 6,
              ),
      ),
    ),
  );
}

class RegistrationScaffold extends StatelessWidget {
  const new({
    required this.progress,
    required this.child,
    this.footer,
    super.key,
  });
  final double progress;
  final Widget child;
  final Widget? footer;
  @override
  Widget build(BuildContext context) {
    final footer = this.footer;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.registrationBackground,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    BackButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    ProgressRing(progress: progress),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                Expanded(
                  child: footer == null
                      ? SingleChildScrollView(child: child)
                      : CustomScrollView(
                          slivers: [
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  child,
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: AppSpacing.xl,
                                    ),
                                    child: footer,
                                  ),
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
      ),
    );
  }
}

class OtpInput extends StatefulWidget {
  const new({
    required this.controller,
    required this.label,
    required this.onChanged,
    this.error,
    this.readOnly = false,
    super.key,
  });
  final TextEditingController controller;
  final String label;
  final ValueChanged<String> onChanged;
  final String? error;
  final bool readOnly;
  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput>
    with SingleTickerProviderStateMixin {
  late final AnimationController shake;
  @override
  void initState() {
    super.initState();
    shake = AnimationController(vsync: this, duration: AppMotion.shake);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) shake.reset();
  }

  @override
  void didUpdateWidget(covariant OtpInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.error != null &&
        oldWidget.error != widget.error &&
        !MediaQuery.disableAnimationsOf(context)) {
      shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final error = widget.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label),
        const SizedBox(height: AppSpacing.sm),
        AnimatedBuilder(
          animation: shake,
          builder: (context, child) => Transform.translate(
            offset: Offset(
              math.sin(shake.value * math.pi * 6) *
                  (1 - shake.value) *
                  AppSpacing.sm,
              0,
            ),
            child: child,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Row(
                children: [
                  for (var index = 0; index < otpLength; index++)
                    Expanded(
                      child: Container(
                        height: AppSpacing.buttonHeight,
                        margin: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: error == null
                                ? AppColors.textSecondary
                                : AppColors.error,
                          ),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusField,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          index < controller.text.length
                              ? controller.text[index]
                              : '',
                        ),
                      ),
                    ),
                ],
              ),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                readOnly: widget.readOnly,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(otpLength),
                ],
                onChanged: widget.onChanged,
                style: const TextStyle(color: Colors.transparent),
                cursorColor: Colors.transparent,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  counterText: '',
                ),
              ),
            ],
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Text(error, style: const TextStyle(color: AppColors.error)),
          ),
      ],
    );
  }
}
