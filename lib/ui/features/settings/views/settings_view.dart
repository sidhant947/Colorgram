import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/tangible_button.dart';
import '../../../providers.dart';

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  void _showResetConfirmationDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.bg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.border,
              width: 1.0,
            ),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFEF4444),
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                'RESET PROGRESS?',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppColors.headingDark,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Are you sure you want to reset all your game progress? This action cannot be undone.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.subtext,
                ),
              ),
              const SizedBox(height: 24),
              TangibleButton(
                text: 'Reset Progress',
                onPressed: () async {
                  await ref.read(progressRepositoryProvider).resetProgress();
                  ref.read(homeViewModelProvider.notifier).loadProgress();
                  if (!dialogContext.mounted) return;
                  Navigator.pop(dialogContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('All progress has been reset.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(
                  'CANCEL',
                  style: TextStyle(
                    color: AppColors.subtext,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showColorPickerDialog(
    BuildContext context, {
    required String title,
    required Color initialColor,
    required ValueChanged<Color> onApply,
  }) async {
    HSVColor hsv = HSVColor.fromColor(initialColor);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) {
          final currentColor = hsv.toColor();
          final hueColor = HSVColor.fromAHSV(1.0, hsv.hue, 1.0, 1.0).toColor();

          void updateSatVal(Offset localPosition, Size size) {
            setState(() {
              hsv = hsv
                  .withSaturation((localPosition.dx / size.width).clamp(0.0, 1.0))
                  .withValue(1.0 - (localPosition.dy / size.height).clamp(0.0, 1.0));
            });
          }

          return Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border, width: 1.0),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title.toUpperCase(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.headingDark,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final boxSize = Size(constraints.maxWidth, 180);
                      return GestureDetector(
                        onPanDown: (d) => updateSatVal(d.localPosition, boxSize),
                        onPanUpdate: (d) => updateSatVal(d.localPosition, boxSize),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: boxSize.width,
                            height: boxSize.height,
                            child: Stack(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [Colors.white, hueColor],
                                    ),
                                  ),
                                ),
                                Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [Colors.transparent, Colors.black],
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: hsv.saturation * boxSize.width - 10,
                                  top: (1.0 - hsv.value) * boxSize.height - 10,
                                  child: Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: currentColor,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: currentColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.border, width: 1.5),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            void updateHue(Offset localPosition) {
                              final ratio = (localPosition.dx / constraints.maxWidth).clamp(0.0, 1.0);
                              setState(() {
                                hsv = hsv.withHue(ratio * 360.0);
                              });
                            }

                            return GestureDetector(
                              onPanDown: (d) => updateHue(d.localPosition),
                              onPanUpdate: (d) => updateHue(d.localPosition),
                              child: SizedBox(
                                height: 28,
                                child: Stack(
                                  alignment: Alignment.centerLeft,
                                  children: [
                                    Container(
                                      height: 14,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(7),
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFFFF0000),
                                            Color(0xFFFFFF00),
                                            Color(0xFF00FF00),
                                            Color(0xFF00FFFF),
                                            Color(0xFF0000FF),
                                            Color(0xFFFF00FF),
                                            Color(0xFFFF0000),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      left: ((hsv.hue / 360.0) * (constraints.maxWidth - 20)).clamp(0.0, constraints.maxWidth - 20),
                                      child: Container(
                                        width: 20,
                                        height: 20,
                                        decoration: BoxDecoration(
                                          color: hueColor,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 2.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: Text(
                          'CANCEL',
                          style: TextStyle(
                            color: AppColors.subtext,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () {
                          onApply(currentColor);
                          Navigator.pop(dialogContext);
                        },
                        child: Text(
                          'APPLY',
                          style: TextStyle(
                            color: AppColors.headingDark,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildColorPickerTile(
    BuildContext context, {
    required String title,
    required Color defaultColor,
    required Color selectedColor,
    required ValueChanged<Color> onSelect,
  }) {
    final isDefault = selectedColor.toARGB32() == defaultColor.toARGB32();
    final customIconColor =
        ThemeData.estimateBrightnessForColor(selectedColor) == Brightness.dark
            ? Colors.white
            : Colors.black;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w900,
          color: AppColors.headingDark,
          letterSpacing: 0.8,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => onSelect(defaultColor),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: defaultColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDefault ? Colors.white : AppColors.border,
                  width: isDefault ? 2.5 : 1.5,
                ),
              ),
              child: isDefault
                  ? const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 18,
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => _showColorPickerDialog(
              context,
              title: title,
              initialColor: selectedColor,
              onApply: onSelect,
            ),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDefault ? null : selectedColor,
                gradient: isDefault
                    ? const SweepGradient(
                        colors: [
                          Color(0xFFFF0000),
                          Color(0xFFFFFF00),
                          Color(0xFF00FF00),
                          Color(0xFF00FFFF),
                          Color(0xFF0000FF),
                          Color(0xFFFF00FF),
                          Color(0xFFFF0000),
                        ],
                      )
                    : null,
                border: Border.all(
                  color: !isDefault ? Colors.white : AppColors.border,
                  width: !isDefault ? 2.5 : 1.5,
                ),
              ),
              child: Icon(
                Icons.colorize_rounded,
                color: isDefault ? Colors.white : customIconColor,
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'SETTINGS',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: AppColors.headingDark,
            letterSpacing: 1.0,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.headingDark),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          children: [
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              title: Text(
                'Haptic Feedback',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppColors.headingDark,
                  letterSpacing: 0.8,
                ),
              ),
              trailing: Switch(
                value: ref.watch(progressRepositoryProvider).hapticsEnabled,
                activeThumbColor: Colors.white,
                activeTrackColor: Colors.grey[700],
                inactiveThumbColor: AppColors.subtext,
                inactiveTrackColor: AppColors.surface,
                onChanged: (val) {
                  ref.read(progressRepositoryProvider).toggleHaptics();
                },
              ),
            ),
            Divider(color: AppColors.border.withValues(alpha: 0.3), height: 1),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              title: Text(
                'Long Press to Cross',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppColors.headingDark,
                  letterSpacing: 0.8,
                ),
              ),
              trailing: Switch(
                value: ref.watch(progressRepositoryProvider).longPressToCrossEnabled,
                activeThumbColor: Colors.white,
                activeTrackColor: Colors.grey[700],
                inactiveThumbColor: AppColors.subtext,
                inactiveTrackColor: AppColors.surface,
                onChanged: (val) {
                  ref.read(progressRepositoryProvider).toggleLongPressToCross();
                },
              ),
            ),
            Divider(color: AppColors.border.withValues(alpha: 0.3), height: 1),
            _buildColorPickerTile(
              context,
              title: 'Game Background',
              defaultColor: AppColors.defaultGameBg,
              selectedColor: ref.watch(progressRepositoryProvider).gameBgColor,
              onSelect: (color) {
                ref.read(progressRepositoryProvider).setGameBgColor(color);
              },
            ),
            Divider(color: AppColors.border.withValues(alpha: 0.3), height: 1),
            _buildColorPickerTile(
              context,
              title: 'Grid Cell Border',
              defaultColor: AppColors.defaultGridBorder,
              selectedColor: ref.watch(progressRepositoryProvider).gridBorderColor,
              onSelect: (color) {
                ref.read(progressRepositoryProvider).setGridBorderColor(color);
              },
            ),
            Divider(color: AppColors.border.withValues(alpha: 0.3), height: 1),
            const SizedBox(height: 36),
            TangibleButton(
              text: 'Reset Progress',
              isSecondary: true,
              icon: Icons.restore_rounded,
              onPressed: () => _showResetConfirmationDialog(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}
