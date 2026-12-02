import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'audio/empire_audio.dart';
import 'screens/management_screen.dart';
import 'screens/start_screen.dart';
import 'settings/game_settings.dart';
import 'theme/empire_theme.dart';

const String appVersionLabel = 'الإصدار 4.3.0+64';

void main() {
  runApp(const LifeApp());
}

/// التطبيق كله عربي وباتجاه يمين إلى يسار، بهوية داكنة عصرية.
/// يفتح دائماً على شاشة البداية أولاً، والحفظ محلي فقط عبر shared_preferences.
class LifeApp extends StatelessWidget {
  const LifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'إمبراطورية الذكاء الاصطناعي',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: buildEmpireTheme(),
      home: const _AppEntryGate(),
    );
  }
}

class _AppEntryGate extends StatefulWidget {
  const _AppEntryGate();

  @override
  State<_AppEntryGate> createState() => _AppEntryGateState();
}

class _AppEntryGateState extends State<_AppEntryGate> {
  static const _saveKey = 'ai_management_v1';
  static const _historyKey = 'ai_management_history_v1';
  static const _storyKey = 'ai_story_v40';
  static const _settingsKey = 'ai_settings_v40';
  static const _nameKey = 'ai_company_name_v1';

  bool _loading = true;
  bool _hasSave = false;
  int? _savedWeek;
  int? _savedCash;
  String? _savedName;
  GameSettings _settings = const GameSettings();

  @override
  void initState() {
    super.initState();
    _refreshFromPrefs();
  }

  Future<void> _refreshFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    GameSettings loadedSettings = const GameSettings();
    final rawSettings = prefs.getString(_settingsKey);
    if (rawSettings != null) {
      try {
        loadedSettings = GameSettings.fromJson(
          jsonDecode(rawSettings) as Map<String, dynamic>,
        );
      } catch (_) {}
    }

    bool hasSave = false;
    int? savedWeek;
    int? savedCash;
    final rawSave = prefs.getString(_saveKey);
    if (rawSave != null && rawSave.isNotEmpty) {
      try {
        final map = jsonDecode(rawSave) as Map<String, dynamic>;
        hasSave = true;
        savedWeek = (map['week'] as num?)?.toInt();
        savedCash = (map['cash'] as num?)?.toInt();
      } catch (_) {}
    }

    final savedName = prefs.getString(_nameKey);

    if (!mounted) return;
    setState(() {
      _settings = loadedSettings;
      _hasSave = hasSave;
      _savedWeek = savedWeek;
      _savedCash = savedCash;
      _savedName = savedName;
      _loading = false;
    });
  }

  Future<void> _persistSettings(GameSettings next) async {
    setState(() => _settings = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(next.toJson()));
  }

  Future<void> _clearSavedGame() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_saveKey);
    await prefs.remove(_historyKey);
    await prefs.remove(_storyKey);
    await _refreshFromPrefs();
  }

  Future<void> _startNewGame() async {
    EmpireAudioEngine.instance.play(EmpireSfx.click, settings: _settings);
    if (_hasSave) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('بدء لعبة جديدة؟'),
          content: const Text(
            'سيؤدي بدء لعبة جديدة إلى مسح التقدم المحفوظ حالياً والبدء من الأسبوع الأول.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('ابدأ من جديد'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      await _clearSavedGame();
    }
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ManagementScreen()),
    );
    await _refreshFromPrefs();
  }

  Future<void> _continueGame() async {
    EmpireAudioEngine.instance.play(EmpireSfx.click, settings: _settings);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ManagementScreen()),
    );
    await _refreshFromPrefs();
  }

  Future<void> _openStartSettings() async {
    EmpireAudioEngine.instance.play(EmpireSfx.click, settings: _settings);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: EmpireColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        GameSettings local = _settings;
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.settings_rounded,
                          color: EmpireColors.cyan,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'الإعدادات',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: EmpireColors.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => Navigator.of(sheetCtx).pop(),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const Divider(),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('تفعيل المؤثرات الصوتية'),
                      value: local.soundEnabled,
                      activeThumbColor: EmpireColors.gold,
                      onChanged: (v) async {
                        final next = local.copyWith(soundEnabled: v);
                        setSheetState(() => local = next);
                        await _persistSettings(next);
                        if (v) {
                          EmpireAudioEngine.instance.play(
                            EmpireSfx.click,
                            settings: next,
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Text(
                          'مستوى الصوت',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        Text('${(local.volume * 100).round()}%'),
                      ],
                    ),
                    SliderTheme(
                      data: SliderTheme.of(sheetCtx).copyWith(
                        activeTrackColor: EmpireColors.gold,
                        thumbColor: EmpireColors.gold,
                      ),
                      child: Slider(
                        value: local.volume,
                        min: 0.0,
                        max: 1.0,
                        divisions: 10,
                        onChanged: local.soundEnabled
                            ? (v) async {
                                final next = local.copyWith(volume: v);
                                setSheetState(() => local = next);
                                await _persistSettings(next);
                              }
                            : null,
                        onChangeEnd: local.soundEnabled
                            ? (_) {
                                EmpireAudioEngine.instance.play(
                                  EmpireSfx.click,
                                  settings: local,
                                );
                              }
                            : null,
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('الاهتزاز اللمسي'),
                      value: local.hapticsEnabled,
                      activeThumbColor: EmpireColors.gold,
                      onChanged: (v) async {
                        final next = local.copyWith(hapticsEnabled: v);
                        setSheetState(() => local = next);
                        await _persistSettings(next);
                      },
                    ),
                    const Divider(),
                    if (_hasSave) ...[
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: EmpireColors.coral,
                          side: const BorderSide(color: EmpireColors.coral),
                        ),
                        icon: const Icon(Icons.delete_forever_rounded),
                        label: const Text('إعادة تعيين الحفظ'),
                        onPressed: () async {
                          final ok = await showDialog<bool>(
                            context: sheetCtx,
                            builder: (dCtx) => AlertDialog(
                              title: const Text('تأكيد إعادة تعيين الحفظ'),
                              content: const Text(
                                'هل تريد حذف الشركة المحفوظة نهائياً؟ لا يمكن التراجع عن هذا الإجراء.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(dCtx).pop(false),
                                  child: const Text('إلغاء'),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.of(dCtx).pop(true),
                                  child: const Text('حذف الحفظ'),
                                ),
                              ],
                            ),
                          );
                          if (ok == true) {
                            await _clearSavedGame();
                            if (sheetCtx.mounted) {
                              Navigator.of(sheetCtx).pop();
                            }
                          }
                        },
                      ),
                      const SizedBox(height: 10),
                    ],
                    const Text(
                      '$appVersionLabel • حفظ محلي دون إنترنت',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: EmpireColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return StartScreen(
      onStart: _startNewGame,
      onContinue: _hasSave ? _continueGame : null,
      onOpenSettings: _openStartSettings,
      savedName: _savedName,
      savedWeek: _savedWeek,
      savedCash: _savedCash,
      livesPlayed: 0,
      versionLabel: appVersionLabel,
    );
  }
}
