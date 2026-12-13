import '../../../core/localization/strings.dart';
import '../../../core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import '../domain/scene.dart';
import '../application/scene_controller.dart';
import '../../../shared/widgets/ad_placeholder.dart';

class SummerMapPage extends StatefulWidget {
  const SummerMapPage({super.key, required this.filter, required this.onFilter, required this.unlocked, required this.choose, required this.purchase, required this.complete, required this.sceneSeconds, required this.completedScenes});
  final int filter;
  final ValueChanged<int> onFilter, choose, purchase;
  final bool Function(int) unlocked;
  final bool complete;
  final Map<int, int> sceneSeconds;
  final Set<int> completedScenes;

  @override
  State<SummerMapPage> createState() => _SummerMapPageState();
}

class _SummerMapPageState extends State<SummerMapPage> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final visible = List.generate(scenes.length, (i) => i).where((i) => widget.filter == 0 || (widget.filter == 1 && !scenes[i].paid) || (widget.filter == 2 && scenes[i].paid)).toList();
    final selected = visible.contains(_selected) ? _selected : null;
    return Column(children: [
      Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 10), children: [
      Text(tr(context, '夏めぐり'), style: Theme.of(context).textTheme.headlineMedium),
      Text(tr(context, 'あの日の夏を、少しずつ取り戻そう。')),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(bilingual(context, '思い出の達成 ${widget.completedScenes.length} / ${scenes.length}', 'Memories ${widget.completedScenes.length} / ${scenes.length}')),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: widget.completedScenes.length / scenes.length,
              color: AppTheme.sunrise,
              backgroundColor: AppTheme.outline,
              borderRadius: const BorderRadius.all(Radius.circular(3)),
            ),
          ]),
        ),
      ),
      const SizedBox(height: 16),
      SegmentedButton<int>(segments: [
        ButtonSegment(value: 0, label: Text(tr(context, 'すべて'))),
        ButtonSegment(value: 1, label: Text(tr(context, '日常'))),
        ButtonSegment(value: 2, label: Text(tr(context, '特別な夏'))),
      ], selected: {widget.filter}, onSelectionChanged: (s) {
        setState(() => _selected = null);
        widget.onFilter(s.first);
      }),
      const SizedBox(height: 16),
      ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: LayoutBuilder(builder: (context, constraints) {
          const spacing = 126.0;
          final width = constraints.maxWidth;
          final height = visible.length * spacing + 20;
          final nodeWidth = (width * 0.46).clamp(0.0, 156.0).toDouble();
          return SizedBox(height: height, child: Stack(children: [
            Positioned.fill(child: CustomPaint(painter: _MapPainter(visible, spacing, widget.completedScenes))),
            for (var p = 0; p < visible.length; p++)
              Positioned(
                top: 14 + p * spacing,
                left: _nodeX(width, p) - nodeWidth / 2,
                width: nodeWidth,
                child: _MapNode(
                  index: visible[p],
                  seconds: widget.sceneSeconds[visible[p]] ?? 0,
                  achieved: widget.completedScenes.contains(visible[p]),
                  unlocked: widget.unlocked(visible[p]),
                  selected: selected == visible[p],
                  onTap: () => setState(() => _selected = visible[p]),
                ),
              ),
          ]));
        }),
      ),
      if (!widget.complete && List.generate(scenes.length, (i) => i).any((i) => scenes[i].paid && !widget.unlocked(i))) Card(child: ListTile(title: Text(tr(context, '特別な夏 コンプリートセット')), subtitle: Text(tr(context, '3風景＋広告解除・980円')), onTap: () => widget.purchase(6))),
      AdPlaceholder(hidden: widget.complete),
      ])),
      if (selected != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
          child: _SceneDetails(
            index: selected,
            seconds: widget.sceneSeconds[selected] ?? 0,
            achieved: widget.completedScenes.contains(selected),
            unlocked: widget.unlocked(selected),
            onTap: widget.unlocked(selected)
                ? () => widget.choose(selected)
                : scenes[selected].paid
                    ? () => widget.purchase(selected)
                    : null,
          ),
        ),
    ]);
  }
}

double _nodeX(double width, int position) => width * (position % 4 == 0 ? 0.50 : position % 4 == 1 ? 0.73 : position % 4 == 2 ? 0.50 : 0.27);

class _MapNode extends StatelessWidget {
  const _MapNode({required this.index, required this.seconds, required this.achieved, required this.unlocked, required this.selected, required this.onTap});
  final int index, seconds;
  final bool achieved, unlocked, selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scene = scenes[index];
    final status = achieved ? tr(context, '達成！') : unlocked ? bilingual(context, '${seconds ~/ 60} / 60分', '${seconds ~/ 60} / 60 min') : scene.paid ? tr(context, '特別な夏') : bilingual(context, '累計${scene.hours}時間で解放', 'Unlock at ${scene.hours} h');
    final accent = achieved ? AppTheme.sunrise : unlocked ? AppTheme.accent : AppTheme.muted;
    return Semantics(button: true, selected: selected, label: '${tr(context, scene.title)} · $status', child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        AnimatedScale(
          scale: selected ? 1.12 : 1,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 58, height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? AppTheme.selection : achieved ? const Color(0xff423a35) : const Color(0xff203b52),
              border: Border.all(color: selected ? AppTheme.accent : accent, width: selected ? 3 : 1.5),
              boxShadow: [if (selected) BoxShadow(color: AppTheme.accent.withValues(alpha: 0.25), spreadRadius: 4)],
            ),
            child: Stack(clipBehavior: Clip.none, children: [
              Center(child: Icon(scene.icon, size: 28, color: achieved ? AppTheme.sunrise : unlocked ? AppTheme.text : AppTheme.muted)),
              if (achieved || !unlocked)
                Positioned(top: -5, right: -5, child: DecoratedBox(
                  decoration: BoxDecoration(shape: BoxShape.circle, color: achieved ? AppTheme.sunrise : AppTheme.panel),
                  child: Padding(padding: const EdgeInsets.all(4), child: Icon(achieved ? Icons.check : Icons.lock_outline, size: 14, color: achieved ? AppTheme.background : AppTheme.muted)),
                )),
            ]),
          ),
        ),
        const SizedBox(height: 7),
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppTheme.background.withValues(alpha: 0.90),
            borderRadius: BorderRadius.circular(8),
            border: selected ? Border.all(color: AppTheme.outline) : null,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(tr(context, scene.location), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.text)),
              Text(status, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: accent)),
            ]),
          ),
        ),
        if (unlocked) ...[
          const SizedBox(height: 4),
          SizedBox(width: 58, child: LinearProgressIndicator(minHeight: 3, value: (seconds / sceneGoalSeconds).clamp(0.0, 1.0).toDouble(), color: accent, backgroundColor: AppTheme.outline)),
        ],
      ]),
    ));
  }
}

class _SceneDetails extends StatelessWidget {
  const _SceneDetails({required this.index, required this.seconds, required this.achieved, required this.unlocked, required this.onTap});
  final int index, seconds;
  final bool achieved, unlocked;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final scene = scenes[index];
    return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(tr(context, scene.title), style: Theme.of(context).textTheme.titleMedium),
      Text(achieved ? tr(context, '達成済み') : unlocked ? bilingual(context, 'あと${((sceneGoalSeconds - seconds).clamp(0, sceneGoalSeconds) / 60).ceil()}分で達成', '${((sceneGoalSeconds - seconds).clamp(0, sceneGoalSeconds) / 60).ceil()} min left') : scene.paid ? tr(context, '480円・買い切り') : bilingual(context, '累計${scene.hours}時間で解放', 'Unlock at ${scene.hours} h')),
      const SizedBox(height: 8),
      SizedBox(width: double.infinity, child: FilledButton(onPressed: onTap, child: Text(unlocked ? tr(context, 'この風景へ行く') : scene.paid ? tr(context, '購入して解放') : tr(context, '未解放')))),
    ])));
  }
}

class _MapPainter extends CustomPainter {
  const _MapPainter(this.visible, this.spacing, this.achieved);
  final List<int> visible;
  final double spacing;
  final Set<int> achieved;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xff142d43));
    final bank = Paint()..color = const Color(0xff1c3d52);
    final inner = Paint()..color = const Color(0xff214257);
    final tree = Paint()..color = const Color(0xff416a79);
    final contour = Paint()
      ..color = const Color(0xff365b6c)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i <= visible.length; i++) {
      final y = i * spacing + 38;
      final x = size.width * (i.isEven ? .05 : .95);
      final edge = i.isEven ? 1 : -1;
      canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: 155, height: 115), bank);
      canvas.drawOval(Rect.fromCenter(center: Offset(x, y + 6), width: 106, height: 75), inner);
      for (var ring = 0; ring < 2; ring++) {
        canvas.drawOval(Rect.fromCenter(
          center: Offset(x, y + 8),
          width: 120 + ring * 18.0,
          height: 88 + ring * 12.0,
        ), contour);
      }
      for (var j = 0; j < 3; j++) {
        final tx = x + edge * (12 + j * 15);
        final ty = y + j * 6;
        final pine = Path()
          ..moveTo(tx, ty - 9)
          ..lineTo(tx + 5, ty - 1)
          ..lineTo(tx + 3, ty - 1)
          ..lineTo(tx + 7, ty + 5)
          ..lineTo(tx + 1, ty + 5)
          ..lineTo(tx + 1, ty + 8)
          ..lineTo(tx - 1, ty + 8)
          ..lineTo(tx - 1, ty + 5)
          ..lineTo(tx - 7, ty + 5)
          ..lineTo(tx - 3, ty - 1)
          ..lineTo(tx - 5, ty - 1)
          ..close();
        canvas.drawPath(pine, tree);
      }
    }

    if (visible.length >= 3) {
      final y = spacing * 2.67;
      final river = Path()
        ..moveTo(0, y + 10)
        ..cubicTo(size.width * .28, y - 24, size.width * .67, y + 30, size.width, y - 9);
      canvas.drawPath(river, _stroke(const Color(0xff254f68), 29));
      canvas.drawPath(river, _stroke(const Color(0xff3b7590), 19));
      canvas.drawPath(river, _stroke(const Color(0xff659cad), 1.4));
    }

    for (var i = 1; i < visible.length; i++) {
      final fromX = _nodeX(size.width, i - 1);
      final fromY = 43 + (i - 1) * spacing;
      final x = _nodeX(size.width, i);
      final y = 43 + i * spacing;
      final midY = (fromY + y) / 2;
      final segment = Path()
        ..moveTo(fromX, fromY)
        ..cubicTo(fromX, midY, x, midY, x, y);
      canvas.drawPath(segment, _stroke(const Color(0xff274c64), 13));
      final dashColor = achieved.contains(visible[i - 1])
          ? AppTheme.sunrise
          : const Color(0xff769aac);
      for (final metric in segment.computeMetrics()) {
        for (var d = 0.0; d < metric.length; d += 12) {
          canvas.drawPath(metric.extractPath(d, (d + 4).clamp(0.0, metric.length).toDouble()), _stroke(dashColor, 2.6));
        }
      }
    }
  }

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = width;

  @override
  bool shouldRepaint(_MapPainter oldDelegate) =>
      oldDelegate.visible != visible ||
      oldDelegate.spacing != spacing ||
      oldDelegate.achieved != achieved;
}
