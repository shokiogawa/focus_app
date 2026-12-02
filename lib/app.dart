import 'package:flutter_localizations/flutter_localizations.dart' as l10n;
import 'core/localization/strings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/providers/preferences_provider.dart';
import 'core/theme/app_theme.dart';
import 'app_shell.dart';

class SummerApp extends StatelessWidget {
  const SummerApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    onGenerateTitle: (context) => tr(context, 'あの夏のつづき'),
    supportedLocales: const [Locale('ja'), Locale('en')],
    localizationsDelegates: l10n.GlobalMaterialLocalizations.delegates,
    theme: AppTheme.dark,
    home: const _WelcomeGate(),
  );
}

class _WelcomeGate extends ConsumerStatefulWidget {
  const _WelcomeGate();
  @override
  ConsumerState<_WelcomeGate> createState() => _WelcomeGateState();
}

class _WelcomeGateState extends ConsumerState<_WelcomeGate> {
  bool _done = false;
  bool _saving = false;
  int _page = 0;
  static const _titles = ['夏を巡ろう', '集中しよう', '思い出を集めよう'];
  static const _details = [
    '夏めぐりマップから好きな風景を選びましょう。',
    '夏の風景と音楽の中でタイマーを使って作業しましょう。',
    '同じ場所で合計1時間集中すると、スポットを達成できます。',
  ];
  static const _icons = [Icons.map_outlined, Icons.timer_outlined, Icons.flag_outlined];

  Future<void> _complete() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final saved = await ref.read(preferencesProvider).setBool('onboarding_v1_done', true);
      if (!mounted) return;
      if (!saved) {
        setState(() => _saving = false);
        return;
      }
      setState(() => _done = true);
    } catch (_) {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_done || (ref.watch(preferencesProvider).getBool('onboarding_v1_done') ?? false)) {
      return const SummerHome();
    }
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Align(alignment: Alignment.centerRight, child: TextButton(onPressed: _saving ? null : _complete, child: Text(tr(context, 'スキップ')))),
              Expanded(child: Center(child: SingleChildScrollView(child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_icons[_page], size: 80),
                  const SizedBox(height: 24),
                  Text(tr(context, _titles[_page]), style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  Text(tr(context, _details[_page]), textAlign: TextAlign.center),
                ],
              )))),
              Text('${_page + 1} / 3'),
              const SizedBox(height: 16),
              FilledButton(onPressed: _saving ? null : () {
                if (_page == 2) { _complete(); } else { setState(() => _page++); }
              }, child: Text(_page == 2 ? tr(context, 'はじめる') : tr(context, '次へ'))),
            ],
          ),
        ),
      ),
    );
  }
}
