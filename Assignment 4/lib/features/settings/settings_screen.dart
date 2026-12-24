import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/academic_constants.dart';
import '../../core/theme/veritas_theme.dart';
import '../../core/widgets/academic_crest.dart';
import '../../core/widgets/veritas_card.dart';
import '../../data/models/registrar_models.dart';
import '../../providers/registrar_providers.dart';
import '../onboarding/onboarding_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _showCloudConfigDialog(
    BuildContext context,
    WidgetRef ref,
    CloudConfig currentConfig,
  ) async {
    final urlController = TextEditingController(text: currentConfig.url);
    final keyController = TextEditingController(text: currentConfig.anonKey);
    final formKey = GlobalKey<FormState>();
    String? testMessage;
    bool testSucceeded = false;
    bool testing = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AlertDialog(
              title: const Text('Configure Supabase Connection'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Enter your Supabase project URL and public anon key. '
                        'Never enter a private service_role key on client devices.',
                        style: Theme.of(ctx).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        key: const Key('field_supabase_url'),
                        controller: urlController,
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                          labelText: 'Supabase Project URL',
                          hintText: 'https://your-project.supabase.co',
                        ),
                        validator: (value) {
                          final v = value?.trim() ?? '';
                          if (!v.startsWith('https://') &&
                              !v.startsWith('http://')) {
                            return 'Enter a valid https:// project URL';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        key: const Key('field_supabase_anon_key'),
                        controller: keyController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Public Anon Key',
                          hintText: 'eyJhbGciOi...',
                        ),
                        validator: (value) {
                          if ((value?.trim() ?? '').isEmpty) {
                            return 'Public anon key is required';
                          }
                          return null;
                        },
                      ),
                      if (testMessage != null) ...<Widget>[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: testSucceeded
                                ? VeritasPalette.statusSyncedBg
                                : VeritasPalette.statusFailedBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: <Widget>[
                              Icon(
                                testSucceeded
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.error_outline_rounded,
                                size: 16,
                                color: testSucceeded
                                    ? VeritasPalette.statusSynced
                                    : VeritasPalette.statusFailed,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  testMessage!,
                                  style: Theme.of(ctx)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: testSucceeded
                                            ? VeritasPalette.statusSynced
                                            : VeritasPalette.statusFailed,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: <Widget>[
                if (currentConfig.source == CloudConfigSource.preferences)
                  TextButton(
                    onPressed: () async {
                      await ref
                          .read(registrarControllerProvider.notifier)
                          .clearCloudConfiguration();
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                    child: const Text(
                      'Reset',
                      style: TextStyle(color: VeritasPalette.statusFailed),
                    ),
                  ),
                TextButton(
                  onPressed: testing
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          setModalState(() {
                            testing = true;
                            testMessage = null;
                          });
                          final ok = await ref
                              .read(registrarControllerProvider.notifier)
                              .testCloudConnection(
                                url: urlController.text,
                                anonKey: keyController.text,
                              );
                          if (!ctx.mounted) return;
                          setModalState(() {
                            testing = false;
                            testSucceeded = ok;
                            testMessage = ok
                                ? 'Connection verified against public.students!'
                                : 'Unable to reach Supabase table public.students. Check URL, key, and schema.';
                          });
                        },
                  child: Text(testing ? 'Testing...' : 'Test'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  key: const Key('btn_save_supabase_config'),
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    await ref
                        .read(registrarControllerProvider.notifier)
                        .saveCloudConfiguration(
                          url: urlController.text,
                          anonKey: keyController.text,
                        );
                    if (!ctx.mounted) return;
                    Navigator.of(ctx).pop();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Supabase cloud configuration saved locally.',
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    urlController.dispose();
    keyController.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(registrarControllerProvider);
    final controller = ref.read(registrarControllerProvider.notifier);
    final stats = state.stats;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          // 1. Local SQLite Database Statistics
          VeritasCard(
            accentBarColor: VeritasPalette.forestDeep,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const VeritasSectionHeader(
                  title: 'Local SQLite Database',
                  subtitle: 'On-device primary offline storage telemetry',
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _StatBox(
                        label: 'Active Records',
                        value: '${stats.activeStudents}',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _StatBox(
                        label: 'Tombstones',
                        value: '${stats.tombstoneCount}',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _StatBox(
                        label: 'Sync Logs',
                        value: '${stats.totalLogs}',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 2. Cloud Supabase Connection Status & Config
          VeritasCard(
            accentBarColor: VeritasPalette.emeraldRich,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                VeritasSectionHeader(
                  title: 'Cloud Supabase Connection',
                  subtitle: state.cloudConfig.source.label,
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: state.cloudConfig.isConfigured
                          ? VeritasPalette.statusSyncedBg
                          : VeritasPalette.goldSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      state.cloudConfig.isConfigured
                          ? 'Configured'
                          : 'Local Only',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: state.cloudConfig.isConfigured
                            ? VeritasPalette.statusSynced
                            : VeritasPalette.forestDeep,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: VeritasPalette.ivoryWarm,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: VeritasPalette.parchmentBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Endpoint Host',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: VeritasPalette.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        state.cloudConfig.maskedHost,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: VeritasPalette.forestDeep,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const Key('btn_configure_supabase'),
                    onPressed: () => _showCloudConfigDialog(
                      context,
                      ref,
                      state.cloudConfig,
                    ),
                    icon: const Icon(Icons.cloud_outlined),
                    label: const Text('Configure Supabase Connection'),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 3. Synchronization Preferences
          VeritasCard(
            accentBarColor: VeritasPalette.goldBurnished,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const VeritasSectionHeader(
                  title: 'Synchronization Preferences',
                  subtitle: 'Automatic reconnection & periodic retry policy',
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Automatic Background Sync',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: VeritasPalette.inkPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    'Automatically push pending records on edits and when internet returns.',
                    style: theme.textTheme.bodySmall,
                  ),
                  value: state.preferences.autoSyncEnabled,
                  onChanged: controller.setAutoSyncEnabled,
                ),
                const Divider(height: 20),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Background Retry Interval',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: VeritasPalette.inkPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Checks pending/failed queue periodically while online',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    DropdownButton<int>(
                      value: AcademicConstants.retryIntervalOptionsSeconds
                              .contains(state.preferences.retryIntervalSeconds)
                          ? state.preferences.retryIntervalSeconds
                          : 60,
                      items: AcademicConstants.retryIntervalOptionsSeconds
                          .map(
                            (sec) => DropdownMenuItem<int>(
                              value: sec,
                              child: Text(
                                sec < 60 ? '${sec}s' : '${sec ~/ 60} min',
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          controller.setRetryIntervalSeconds(value);
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 4. Onboarding & Walkthrough
          VeritasCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: VeritasPalette.emeraldSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.auto_stories_outlined,
                  color: VeritasPalette.forestDeep,
                ),
              ),
              title: Text(
                'Replay Registrar Onboarding',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: VeritasPalette.inkPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                'Review the 3-step offline-first architecture overview',
                style: theme.textTheme.bodySmall,
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const OnboardingScreen(isReplay: true),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // 5. Application Information
          VeritasCard(
            backgroundColor: VeritasPalette.forestDeep,
            borderColor: VeritasPalette.goldBurnished.withOpacity(0.5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const AcademicCrest(size: 52, darkBackground: true),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            AcademicConstants.appName,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: VeritasPalette.ivoryWarm,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Version ${AcademicConstants.appVersion} • ${AcademicConstants.studentRegistration}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: VeritasPalette.goldSoft,
                            ),
                          ),
                          Text(
                            'Developer: ${AcademicConstants.studentName} (${AcademicConstants.studentRegistration})',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: VeritasPalette.ivoryWarm.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Divider(color: VeritasPalette.ivoryWarm.withOpacity(0.18)),
                const SizedBox(height: 10),
                Text(
                  'Conflict Resolution Policy: Version + UTC Timestamp Last-Write-Wins without silent overwrite. '
                  'Strictly newer cloud revisions are preserved locally and recorded as conflict audit logs.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: VeritasPalette.ivoryWarm.withOpacity(0.82),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: VeritasPalette.ivoryWarm,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: VeritasPalette.parchmentBorder),
      ),
      child: Column(
        children: <Widget>[
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: VeritasPalette.forestDeep,
              fontWeight: FontWeight.w800,
              fontFeatures: VeritasTheme.tabularFigures,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: VeritasPalette.inkSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
