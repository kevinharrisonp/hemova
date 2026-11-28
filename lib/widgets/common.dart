import 'package:flutter/material.dart';
import '../models.dart';
import '../theme.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool trailingIcon;
  final VoidCallback? onPressed;
  final bool loading;
  final double radius;
  const PrimaryButton({
    super.key,
    required this.label,
    this.icon,
    this.trailingIcon = false,
    this.onPressed,
    this.loading = false,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Container(
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: enabled ? HC.buttonShadow : null,
      ),
      child: Material(
        color: enabled ? HC.primary : HC.primary.withOpacity(0.5),
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: enabled ? onPressed : null,
          child: Center(
            child: loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.5, color: Colors.white))
                : Row(mainAxisSize: MainAxisSize.min, children: [
                    if (icon != null && !trailingIcon) ...[
                      Icon(icon, color: Colors.white, size: 22),
                      const SizedBox(width: 8),
                    ],
                    Text(label,
                        style: HText.labelLg.copyWith(color: Colors.white)),
                    if (icon != null && trailingIcon) ...[
                      const SizedBox(width: 8),
                      Icon(icon, color: Colors.white, size: 18),
                    ],
                  ]),
          ),
        ),
      ),
    );
  }
}

class OutlineButtonPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  const OutlineButtonPill(
      {super.key, required this.label, required this.icon, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final c = enabled ? HC.primary : HC.onSurfaceVariant.withOpacity(0.5);
    return SizedBox(
      height: 56,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20, color: c),
        label: Text(label, style: HText.labelLg.copyWith(color: c)),
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: BorderSide(color: c.withOpacity(0.25)),
          shape: const StadiumBorder(),
        ),
      ),
    );
  }
}

class HemovaField extends StatelessWidget {
  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final bool obscure;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final TextInputAction? action;
  const HemovaField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.obscure = false,
    this.suffix,
    this.keyboardType,
    this.validator,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c, [double w = 0]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: w == 0 ? BorderSide.none : BorderSide(color: c, width: w));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(label.toUpperCase(),
              style: HText.labelSm.copyWith(color: HC.onSurfaceVariant)),
        ),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          textInputAction: action,
          validator: validator,
          style: HText.bodyMd,
          cursorColor: HC.primary,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: HText.bodyMd.copyWith(color: const Color(0xFFB0ADAD)),
            prefixIcon: Icon(icon, color: HC.tertiaryContainer),
            suffixIcon: suffix,
            filled: true,
            fillColor: HC.surfaceContainer,
            contentPadding: const EdgeInsets.symmetric(vertical: 18),
            border: border(Colors.transparent),
            enabledBorder: border(Colors.transparent),
            focusedBorder: border(HC.primary, 2),
            errorBorder: border(HC.error, 1.5),
            focusedErrorBorder: border(HC.error, 2),
          ),
        ),
      ],
    );
  }
}

class StatusPill extends StatelessWidget {
  final String text;
  final Color color;
  final Color? bg;
  const StatusPill(this.text, {super.key, this.color = HC.success, this.bg});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
            color: bg ?? color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(99)),
        child: Text(text.toUpperCase(),
            style: inter(10, FontWeight.w600, color: color, letter: 0.5)),
      );
}

/// Round avatar with blood-group badge, falls back to person icon / initials.
class DonorAvatar extends StatelessWidget {
  final Donor donor;
  final double size;
  const DonorAvatar({super.key, required this.donor, this.size = 56});

  @override
  Widget build(BuildContext context) {
    final dim = !donor.canContact;
    Widget face;
    if (donor.avatarAsset != null) {
      face = ClipOval(
          child: Image.asset(donor.avatarAsset!,
              width: size, height: size, fit: BoxFit.cover));
    } else if (donor.anonymous) {
      face = _circle(
          Icon(Icons.person_outline, color: HC.onSurfaceVariant, size: size * 0.43));
    } else {
      final initials = donor.name
          .split(' ')
          .where((p) => p.isNotEmpty)
          .take(2)
          .map((p) => p[0].toUpperCase())
          .join();
      face = _circle(Text(initials,
          style: inter(size * 0.34, FontWeight.w700, color: HC.primary)),
          bg: HC.primaryFixed);
    }
    return SizedBox(
      width: size + 4,
      height: size + 4,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned(left: 0, top: 0, child: face),
        Positioned(
          right: -2,
          bottom: -2,
          child: Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: dim ? HC.surfaceContainerHighest : HC.primary,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Text(donor.bloodGroup,
                style: inter(10, FontWeight.w700,
                    color: dim ? HC.onSurfaceVariant : Colors.white)),
          ),
        ),
      ]),
    );
  }

  Widget _circle(Widget child, {Color bg = HC.surfaceContainerHigh}) =>
      Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: child);
}

class CardBox extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final VoidCallback? onTap;
  final Color color;
  const CardBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = 16,
    this.onTap,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(radius),
            boxShadow: HC.softShadow),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(radius),
          child: InkWell(
              borderRadius: BorderRadius.circular(radius),
              onTap: onTap,
              child: Padding(padding: padding, child: child)),
        ),
      );
}

class HemovaTopBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onBell;
  const HemovaTopBar({super.key, this.onBell});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.95), boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 1))
        ]),
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: 64,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: HC.margin),
              child: Row(children: [
                Image.asset('assets/images/logo.png', height: 32),
                const SizedBox(width: 8),
                Text('HEMOVA',
                    style: HText.headlineSm
                        .copyWith(color: HC.primary, letterSpacing: -0.2)),
                const Spacer(),
                IconButton(
                    onPressed: onBell,
                    icon: const Icon(Icons.notifications_none,
                        color: HC.onSurfaceVariant)),
              ]),
            ),
          ),
        ),
      );
}

void showSnack(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg)));
}
