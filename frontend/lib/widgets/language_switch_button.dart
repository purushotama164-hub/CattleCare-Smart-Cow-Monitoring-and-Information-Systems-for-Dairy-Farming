import 'package:flutter/material.dart';
import 'package:frontend/core/app_translations.dart';
import 'package:frontend/core/theme.dart';

class LanguageSwitchPill extends StatelessWidget {
  final bool compact;
  const LanguageSwitchPill({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppTranslations.currentLocale,
      builder: (context, locale, _) {
        final isKn = locale == 'kn';

        return Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.grey.shade300, width: 1),
          ),
          padding: const EdgeInsets.all(3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLangTab(
                label: 'English',
                isSelected: !isKn,
                onTap: () async {
                  if (isKn) {
                    await AppTranslations.setLanguage('en');
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Language switched to English'),
                          duration: Duration(seconds: 1),
                          backgroundColor: CattleCareTheme.dairyGreen,
                        ),
                      );
                    }
                  }
                },
              ),
              const SizedBox(width: 2),
              _buildLangTab(
                label: 'ಕನ್ನಡ',
                isSelected: isKn,
                onTap: () async {
                  if (!isKn) {
                    await AppTranslations.setLanguage('kn');
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('ಭಾಷೆಯನ್ನು ಕನ್ನಡಕ್ಕೆ ಬದಲಾಯಿಸಲಾಗಿದೆ'),
                          duration: Duration(seconds: 1),
                          backgroundColor: CattleCareTheme.dairyGreen,
                        ),
                      );
                    }
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLangTab({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 14,
          vertical: compact ? 4 : 6,
        ),
        decoration: BoxDecoration(
          color: isSelected ? CattleCareTheme.dairyGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: CattleCareTheme.dairyGreen.withValues(alpha: 0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: compact ? 11 : 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }
}

class LanguageAppBarAction extends StatelessWidget {
  const LanguageAppBarAction({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppTranslations.currentLocale,
      builder: (context, locale, _) {
        final isKn = locale == 'kn';
        return Tooltip(
          message: isKn ? 'Change to English' : 'ಕನ್ನಡಕ್ಕೆ ಬದಲಾಯಿಸಿ',
          child: TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              minimumSize: const Size(60, 36),
            ),
            onPressed: () async {
              await AppTranslations.toggleLanguage();
              if (context.mounted) {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppTranslations.isKannada
                          ? 'ಭಾಷೆಯನ್ನು ಕನ್ನಡಕ್ಕೆ ಬದಲಾಯಿಸಲಾಗಿದೆ'
                          : 'Language switched to English',
                    ),
                    duration: const Duration(seconds: 1),
                    backgroundColor: CattleCareTheme.dairyGreen,
                  ),
                );
              }
            },
            icon: const Icon(Icons.language, size: 18),
            label: Text(
              isKn ? 'ಕನ್ನಡ' : 'EN',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
        );
      },
    );
  }
}
