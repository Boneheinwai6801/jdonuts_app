import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoDatePicker, CupertinoDatePickerMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jdonuts_app/core/motion/app_motion.dart';
import 'package:jdonuts_app/core/result/failure.dart';
import 'package:jdonuts_app/core/result/result.dart';
import 'package:jdonuts_app/core/router/routes.dart';
import 'package:jdonuts_app/core/theme/app_colors.dart';
import 'package:jdonuts_app/core/theme/app_spacing.dart';
import 'package:jdonuts_app/core/theme/app_typography.dart';
import 'package:jdonuts_app/core/widgets/app_controls.dart';
import 'package:jdonuts_app/features/auth/data/auth_providers.dart';
import 'package:jdonuts_app/features/auth/domain/validators/dob_validator.dart';
import 'package:jdonuts_app/features/auth/domain/validators/name_validator.dart';
import 'package:jdonuts_app/features/auth/domain/validators/otp_validator.dart';
import 'package:jdonuts_app/features/auth/domain/validators/phone_validator.dart';
import 'package:jdonuts_app/features/auth/presentation/registration_state.dart';
import 'package:jdonuts_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class AuthStepScreen extends ConsumerStatefulWidget {
  const new({required this.step, super.key});
  final int step;
  @override
  ConsumerState<AuthStepScreen> createState() => _AuthStepScreenState();
}

class _AuthStepScreenState extends ConsumerState<AuthStepScreen> {
  final a = TextEditingController();
  final b = TextEditingController();
  final c = TextEditingController();
  final phoneFocus = FocusNode();
  Timer? timer;
  int remaining = 300;
  bool busy = false;
  bool touched = false;
  String? error;
  @override
  void initState() {
    super.initState();
    final data = ref.read(registrationProvider);
    phoneFocus.addListener(() {
      if (!phoneFocus.hasFocus && mounted && widget.step == 1) {
        setState(() => touched = true);
      }
    });
    if (widget.step == 1) a.text = data.phone.replaceFirst('+95', '');
    if (widget.step == 3) {
      a.text = data.firstName;
      b.text = data.lastName;
    }
    if (widget.step == 4) {
      a.text = data.month;
      b.text = data.day;
      c.text = data.year;
    }
    if (widget.step == 2) startTimer();
  }

  void startTimer() {
    timer?.cancel();
    remaining = 300;
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (remaining > 0) {
          remaining--;
        } else {
          timer?.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    phoneFocus.dispose();
    a.dispose();
    b.dispose();
    c.dispose();
    super.dispose();
  }

  Future<void> resendOtp() async {
    if (busy) return;
    setState(() => busy = true);
    final result = await ref
        .read(authRepositoryProvider)
        .sendOtp(ref.read(registrationProvider).phone);
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    setState(() {
      busy = false;
      error = result.isSuccess ? null : l.somethingWentWrong;
      if (result.isSuccess) {
        a.clear();
        startTimer();
      }
    });
  }

  Future<void> pickDateOfBirth() async {
    FocusScope.of(context).unfocus();
    final l = AppLocalizations.of(context);
    final today = DateUtils.dateOnly(DateTime.now());
    final year = int.tryParse(c.text);
    final month = int.tryParse(a.text);
    final day = int.tryParse(b.text);
    final firstDate = DateTime(earliestYear);
    final existingDate = year != null && month != null && day != null
        ? DateTime(year, month, day)
        : null;
    final eligibleYear = today.year - minimumAgeYears;
    final eligibleDay = today.day.clamp(
      1,
      DateUtils.getDaysInMonth(eligibleYear, today.month),
    );
    final initialDate =
        existingDate != null &&
            existingDate.year == year &&
            existingDate.month == month &&
            existingDate.day == day &&
            !existingDate.isBefore(firstDate) &&
            !existingDate.isAfter(today)
        ? existingDate
        : DateTime(eligibleYear, today.month, eligibleDay);
    var selectedDate = initialDate;
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      sheetAnimationStyle: AppMotion.sheetStyle(context),
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l.dobTitle,
                style: AppTypography.title,
                textAlign: TextAlign.center,
              ),
              SizedBox(
                height: (MediaQuery.sizeOf(sheetContext).height * .45).clamp(
                  0.0,
                  216.0,
                ),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: initialDate,
                  minimumDate: firstDate,
                  maximumDate: today,
                  minimumYear: earliestYear,
                  maximumYear: today.year,
                  onDateTimeChanged: (date) => selectedDate = date,
                ),
              ),
              PrimaryButton(
                label: MaterialLocalizations.of(sheetContext).okButtonLabel,
                onPressed: () => Navigator.pop(sheetContext, selectedDate),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || picked == null) return;
    final data = ref.read(registrationProvider);
    setState(() {
      data
        ..month = '${picked.month}'
        ..day = '${picked.day}'
        ..year = '${picked.year}';
      a.text = data.month;
      b.text = data.day;
      c.text = data.year;
      error = null;
    });
  }

  Future<void> submit() async {
    if (busy) return;
    final l = AppLocalizations.of(context);
    final data = ref.read(registrationProvider);
    final repo = ref.read(authRepositoryProvider);
    setState(() {
      busy = true;
      error = null;
      touched = true;
    });
    if (widget.step == 1) {
      final phone = validatePhone(a.text);
      if (phone is Success<String>) {
        data.phone = phone.value;
        if (data.login) {
          final exists = await repo.isPhoneRegistered(data.phone);
          if (exists is Success<bool> && !exists.value) {
            if (mounted) setState(() => error = l.phoneNotRegistered);
          } else if (exists is Err<bool>) {
            if (mounted) setState(() => error = l.somethingWentWrong);
          }
        }
        if (error == null) {
          final result = await repo.sendOtp(data.phone);
          if (mounted && result.isSuccess) {
            await context.push(AppRoutes.otp);
          } else if (mounted) {
            setState(() => error = l.somethingWentWrong);
          }
        }
      } else {
        error = l.phoneInvalid;
      }
    } else if (widget.step == 2) {
      final result = await repo.verifyOtp(phoneE164: data.phone, code: a.text);
      if (!mounted || ModalRoute.isCurrentOf(context) != true) return;
      a.clear();
      if (result is Err<void>) {
        final failure = result.failure;
        error =
            failure is AuthFailure &&
                failure.reason == AuthFailureReason.otpLocked
            ? l.otpLocked
            : l.otpInvalid;
      } else if (data.login) {
        FocusScope.of(context).unfocus();
        final login = await ref.read(sessionProvider).logIn(data.phone);
        if (mounted && login.isSuccess) {
          context.go(AppRoutes.home);
        } else {
          error = l.somethingWentWrong;
        }
      } else {
        FocusScope.of(context).unfocus();
        await context.push(AppRoutes.name);
      }
    } else if (widget.step == 3) {
      if (!validateFirstName(a.text).isSuccess ||
          !validateLastName(b.text).isSuccess) {
        error = a.text.trim().isEmpty ? l.nameRequired : l.nameInvalid;
      } else {
        data
          ..firstName = a.text.trim()
          ..lastName = b.text.trim();
        await context.push(AppRoutes.dob);
      }
    } else {
      final date = validateDateOfBirth(
        year: int.tryParse(c.text) ?? 0,
        month: int.tryParse(a.text) ?? 0,
        day: int.tryParse(b.text) ?? 0,
        now: DateTime.now(),
      );
      if (date is Err<DateTime>) {
        final failure = date.failure as ValidationFailure;
        error = switch (failure.code) {
          ValidationCode.dobInFuture => l.dobFuture,
          ValidationCode.dobTooYoung => l.dobTooYoung(minimumAgeYears),
          _ => l.dobInvalid,
        };
      } else if (date is Success<DateTime>) {
        final result = await ref
            .read(sessionProvider)
            .register(
              phone: data.phone,
              firstName: data.firstName,
              lastName: data.lastName,
              dateOfBirth: date.value,
            );
        if (mounted && result.isSuccess) {
          context.go(AppRoutes.welcome);
        } else {
          error = l.somethingWentWrong;
        }
      }
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final title = switch (widget.step) {
      1 => l.phoneTitle,
      2 => l.otpTitle,
      3 => l.nameTitle,
      _ => l.dobTitle,
    };
    final dateResult = widget.step == 4
        ? validateDateOfBirth(
            year: int.tryParse(c.text) ?? 0,
            month: int.tryParse(a.text) ?? 0,
            day: int.tryParse(b.text) ?? 0,
            now: DateTime.now(),
          )
        : null;
    final dateFailure = dateResult is Err<DateTime>
        ? dateResult.failure as ValidationFailure
        : null;
    final dateError =
        a.text.isEmpty ||
            b.text.isEmpty ||
            c.text.isEmpty ||
            dateFailure == null
        ? null
        : switch (dateFailure.code) {
            ValidationCode.dobInFuture => l.dobFuture,
            ValidationCode.dobTooYoung => l.dobTooYoung(minimumAgeYears),
            _ => l.dobInvalid,
          };
    final valid = widget.step == 1
        ? validatePhone(a.text).isSuccess
        : !(widget.step == 4) || dateResult!.isSuccess;
    final continueButton = PrimaryButton(
      label: l.continueLabel,
      loading: busy,
      onPressed: valid && !busy ? submit : null,
    );
    return RegistrationScaffold(
      progress: widget.step / 4,
      footer: widget.step == 2 ? null : continueButton,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.title),
          const SizedBox(height: AppSpacing.xl),
          if (widget.step == 1)
            AppTextField(
              controller: a,
              label: '+95  ${l.phoneLabel}',
              focusNode: phoneFocus,
              keyboardType: TextInputType.phone,
              error: error ?? (touched && !valid ? l.phoneInvalid : null),
              onChanged: (_) => setState(() {}),
              onEditingComplete: () => setState(() => touched = true),
            ),
          if (widget.step == 2) ...[
            OtpInput(
              controller: a,
              label: l.codeLabel,
              error: error,
              readOnly: busy,
              onChanged: (code) {
                if (validateOtpFormat(code).isSuccess) {
                  unawaited(submit());
                } else {
                  setState(() {});
                }
              },
            ),
            if (busy)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                child: MediaQuery.disableAnimationsOf(context)
                    ? Semantics(liveRegion: true, child: Text(l.loadingStatus))
                    : const LinearProgressIndicator(),
              ),
            TextButton(
              onPressed: remaining == 0 && !busy ? resendOtp : null,
              child: Text(
                remaining == 0
                    ? l.resend
                    : l.resendIn(
                        '${remaining ~/ 60}:${(remaining % 60).toString().padLeft(2, '0')}',
                      ),
              ),
            ),
          ],
          if (widget.step == 3) ...[
            AppTextField(controller: a, label: l.firstName, error: error),
            const SizedBox(height: AppSpacing.md),
            AppTextField(controller: b, label: l.lastName),
          ],
          if (widget.step == 4) ...[
            for (final (controller, label) in [
              (a, l.month),
              (b, l.day),
              (c, l.year),
            ]) ...[
              AppTextField(
                controller: controller,
                label: label,
                readOnly: true,
                onTap: busy ? null : pickDateOfBirth,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            if (error != null || dateError != null)
              Text(
                error ?? dateError!,
                style: const TextStyle(color: AppColors.error),
              ),
          ],
          if (widget.step == 1 && error == l.phoneNotRegistered)
            TextButton(
              onPressed: () => setState(() {
                ref.read(registrationProvider).login = false;
                error = null;
              }),
              child: Text(l.registerLink),
            ),
        ],
      ),
    );
  }
}
