import 'package:appdelivery/core/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ThemeSwitcher extends ConsumerWidget {
  const ThemeSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.isDarkMode;

    return IconButton(
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder:
            (child, anim) => RotationTransition(
              turns:
                  child.key == const ValueKey('icon1')
                      ? Tween<double>(begin: 1, end: 0.75).animate(anim)
                      : Tween<double>(begin: 0.75, end: 1).animate(anim),
              child: child,
            ),
        child:
            isDark
                ? const Icon(Icons.light_mode, key: ValueKey('icon1'))
                : const Icon(Icons.dark_mode, key: ValueKey('icon2')),
      ),
      onPressed: () => ref.themeNotifier.toggleTheme(),
    );
  }
}
