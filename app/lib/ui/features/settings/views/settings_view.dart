import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../view_models/news_controller.dart';
import '../../../view_models/settings_controller.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({
    super.key,
    required this.newsController,
    required this.settingsController,
  });

  final NewsController newsController;
  final SettingsController settingsController;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([newsController, settingsController]),
      builder: (context, _) {
        final settings = settingsController.settings;
        final sources = newsController.availableSources();

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 16,
            title: const Text('الإعدادات'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _SectionTitle(label: 'المظهر والقراءة'),
              const SizedBox(height: 8),
              _SettingsCard(
                children: [
                  SwitchListTile.adaptive(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    secondary: Icon(
                      settings.isDarkMode
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      color: theme.sportsAccent,
                    ),
                    title: Text(
                      'الوضع الداكن',
                      style: theme.textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      settings.isDarkMode ? 'مفعّل افتراضياً لراحة العين' : 'الوضع الفاتح مفعّل',
                      style: theme.textTheme.bodySmall,
                    ),
                    value: settings.isDarkMode,
                    activeTrackColor: theme.sportsAccent,
                    onChanged: (_) => settingsController.toggleThemeMode(),
                  ),
                  Divider(color: theme.subtleBorder),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.text_fields_rounded,
                              size: 20,
                              color: theme.sportsAccent,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'حجم الخط',
                              style: theme.textTheme.titleSmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SegmentedButton<double>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment<double>(
                              value: AppConstants.fontScaleSmall,
                              label: Text('صغير'),
                            ),
                            ButtonSegment<double>(
                              value: AppConstants.fontScaleNormal,
                              label: Text('متوسط'),
                            ),
                            ButtonSegment<double>(
                              value: AppConstants.fontScaleLarge,
                              label: Text('كبير'),
                            ),
                          ],
                          selected: {_closestFontScale(settings.fontScale)},
                          onSelectionChanged: (selection) {
                            settingsController.setFontScale(selection.first);
                          },
                          style: ButtonStyle(
                            backgroundColor:
                                WidgetStateProperty.resolveWith((states) {
                              if (states.contains(WidgetState.selected)) {
                                return theme.sportsAccent.withValues(alpha: 0.16);
                              }
                              return theme.chipSurface;
                            }),
                            foregroundColor:
                                WidgetStateProperty.resolveWith((states) {
                              if (states.contains(WidgetState.selected)) {
                                return theme.sportsAccent;
                              }
                              return theme.textSecondaryColor;
                            }),
                            side: WidgetStatePropertyAll(
                              BorderSide(color: theme.subtleBorder),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(color: theme.subtleBorder),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.bookmark_added_outlined,
                              size: 20,
                              color: theme.sportsAccent,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'التصنيف الافتراضي عند فتح التطبيق',
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  Text(
                                    'تُحفظ تفضيلاتك تلقائياً وتُطبّق في الرئيسية',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: AppConstants.categories.map((category) {
                            final selected =
                                settings.defaultCategory == category;
                            return ChoiceChip(
                              label: Text(category),
                              selected: selected,
                              showCheckmark: false,
                              selectedColor:
                                  theme.sportsAccent.withValues(alpha: 0.16),
                              backgroundColor: theme.chipSurface,
                              side: BorderSide(
                                color: selected
                                    ? theme.sportsAccent
                                    : theme.subtleBorder,
                              ),
                              labelStyle:
                                  theme.textTheme.labelMedium?.copyWith(
                                color: selected
                                    ? theme.sportsAccent
                                    : theme.textSecondaryColor,
                              ),
                              onSelected: (_) => settingsController
                                  .setDefaultCategory(category),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  const _SectionTitle(label: 'المصادر المفعّلة'),
                  const Spacer(),
                  if (settings.disabledSources.isNotEmpty)
                    TextButton(
                      onPressed: settingsController.enableAllSources,
                      child: Text(
                        'تفعيل الكل',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.sportsAccent,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              _SettingsCard(
                children: [
                  for (var i = 0; i < sources.length; i++) ...[
                    if (i > 0) Divider(color: theme.subtleBorder),
                    SwitchListTile.adaptive(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 2,
                      ),
                      title: Text(
                        sources[i],
                        style: theme.textTheme.titleSmall,
                      ),
                      value: settings.isSourceEnabled(sources[i]),
                      activeTrackColor: theme.sportsAccent,
                      onChanged: (enabled) => settingsController
                          .setSourceEnabled(sources[i], enabled),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 22),
              const _SectionTitle(label: 'إشعارات Firebase والتخزين'),
              const SizedBox(height: 8),
              _SettingsCard(
                children: [
                  SwitchListTile.adaptive(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    secondary: Icon(
                      Icons.notifications_active_outlined,
                      color: theme.breakingAccent,
                    ),
                    title: Text(
                      'إشعارات الأخبار العاجلة',
                      style: theme.textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      'Topic: ${AppConstants.topicBreakingNews}',
                      style: theme.textTheme.bodySmall,
                    ),
                    value: settings.breakingAlertsEnabled,
                    activeTrackColor: theme.sportsAccent,
                    onChanged: settingsController.setBreakingAlertsEnabled,
                  ),
                  Divider(color: theme.subtleBorder),
                  SwitchListTile.adaptive(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    secondary: Icon(
                      Icons.emoji_events_outlined,
                      color: theme.sportsAccent,
                    ),
                    title: Text(
                      'إشعارات الدوري السعودي',
                      style: theme.textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      'Topic: ${AppConstants.topicSaudiLeague}',
                      style: theme.textTheme.bodySmall,
                    ),
                    value: settings.saudiAlertsEnabled,
                    activeTrackColor: theme.sportsAccent,
                    onChanged: settingsController.setSaudiAlertsEnabled,
                  ),
                  Divider(color: theme.subtleBorder),
                  SwitchListTile.adaptive(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    secondary: Icon(
                      Icons.sports_soccer_outlined,
                      color: theme.sportsAccent,
                    ),
                    title: Text(
                      'إشعارات الدوريات الأوروبية',
                      style: theme.textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      'Topic: ${AppConstants.topicEuropeanLeagues}',
                      style: theme.textTheme.bodySmall,
                    ),
                    value: settings.europeanAlertsEnabled,
                    activeTrackColor: theme.sportsAccent,
                    onChanged: settingsController.setEuropeanAlertsEnabled,
                  ),
                  Divider(color: theme.subtleBorder),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    leading: Icon(
                      Icons.cleaning_services_outlined,
                      color: theme.textSecondaryColor,
                    ),
                    title: Text(
                      'مسح الذاكرة المؤقتة',
                      style: theme.textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      'يمسح كاش الأخبار والمباريات دون حذف المفضلة',
                      style: theme.textTheme.bodySmall,
                    ),
                    onTap: () async {
                      await newsController.clearCache();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم مسح الذاكرة المؤقتة بنجاح.'),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const _SectionTitle(label: 'حول التطبيق'),
              const SizedBox(height: 8),
              _SettingsCard(
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: theme.chipSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: theme.subtleBorder),
                      ),
                      child: Icon(
                        Icons.sports_soccer_rounded,
                        color: theme.sportsAccent,
                      ),
                    ),
                    title: Text(
                      AppConstants.appName,
                      style: theme.textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      'الإصدار ${AppConstants.appVersion}\n${AppConstants.appTagline}',
                      style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
                    ),
                  ),
                  Divider(color: theme.subtleBorder),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'تُجمع الأخبار تلقائياً كل 20 دقيقة عبر خلاصات RSS الرسمية، وتُفتح المقالات الكاملة في المتصفح المدمج احتراماً لحقوق الناشرين.',
                      style: theme.textTheme.bodySmall?.copyWith(height: 1.6),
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

  double _closestFontScale(double value) {
    final options = [
      AppConstants.fontScaleSmall,
      AppConstants.fontScaleNormal,
      AppConstants.fontScaleLarge,
    ];
    return options.reduce(
      (a, b) => (value - a).abs() <= (value - b).abs() ? a : b,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.cardSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.subtleBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}
