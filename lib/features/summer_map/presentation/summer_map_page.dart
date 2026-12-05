import '../../../core/localization/strings.dart';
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
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(tr(context, '夏めぐり'), style: Theme.of(context).textTheme.headlineMedium),
      Text(tr(context, 'あの日の夏を、少しずつ取り戻そう。')),
      const SizedBox(height: 12),
      Text(bilingual(context, '思い出の達成 ${widget.completedScenes.length} / ${scenes.length}', 'Memories ${widget.completedScenes.length} / ${scenes.length}')),
      const SizedBox(height: 6),
      LinearProgressIndicator(value: widget.completedScenes.length / scenes.length, color: const Color(0xffbfd6a4), backgroundColor: const Color(0xff34483a)),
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
            Positioned.fill(child: CustomPaint(painter: _MapPainter(visible.length, spacing))),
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
      if (selected != null) ...[
        const SizedBox(height: 12),
        _SceneDetails(index: selected, seconds: widget.sceneSeconds[selected] ?? 0,
          achieved: widget.completedScenes.contains(selected), unlocked: widget.unlocked(selected),
          onTap: widget.unlocked(selected) ? () => widget.choose(selected) : scenes[selected].paid ? () => widget.purchase(selected) : null),
      ],
      if (!widget.complete && List.generate(scenes.length, (i) => i).any((i) => scenes[i].paid && !widget.unlocked(i))) Card(child: ListTile(title: Text(tr(context, '特別な夏 コンプリートセット')), subtitle: Text(tr(context, '3風景＋広告解除・980円')), onTap: () => widget.purchase(6))),
      AdPlaceholder(hidden: widget.complete),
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
    final accent = achieved ? const Color(0xffc8e2ae) : scene.paid ? const Color(0xffd4b775) : const Color(0xffa7bfa9);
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
              color: !unlocked ? const Color(0xff344039) : achieved ? const Color(0xff52754a) : scene.paid ? const Color(0xff665434) : const Color(0xff345844),
              border: Border.all(color: selected ? const Color(0xffeef4d4) : accent, width: selected ? 3 : 2),
              boxShadow: [if (selected) BoxShadow(color: accent.withValues(alpha: 0.45), blurRadius: 14, spreadRadius: 2)],
            ),
            child: Stack(clipBehavior: Clip.none, children: [
              Center(child: Icon(scene.icon, size: 28, color: unlocked ? const Color(0xffedf3e6) : const Color(0xff9ba99c))),
              if (achieved || !unlocked)
                Positioned(top: -5, right: -5, child: DecoratedBox(
                  decoration: BoxDecoration(shape: BoxShape.circle, color: achieved ? const Color(0xffc8e2ae) : const Color(0xff25352c)),
                  child: Padding(padding: const EdgeInsets.all(4), child: Icon(achieved ? Icons.check : Icons.lock_outline, size: 14, color: achieved ? const Color(0xff24412b) : const Color(0xffcad6c7))),
                )),
            ]),
          ),
        ),
        const SizedBox(height: 7),
        Text(tr(context, scene.location), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xffedf3e6))),
        Text(status, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: accent)),
        if (unlocked) ...[
          const SizedBox(height: 4),
          SizedBox(width: 58, child: LinearProgressIndicator(minHeight: 3, value: (seconds / sceneGoalSeconds).clamp(0.0, 1.0).toDouble(), color: accent, backgroundColor: const Color(0xff34483a))),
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
  const _MapPainter(this.count, this.spacing);
  final int count;
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xff203b2e));
    // Quiet, stylized terrain, drawn locally without image assets.
    for (var i = 0; i < count + 1; i++) {
      final y = i * spacing + 18;
      final x = size.width * (i.isEven ? 0.02 : 0.98);
      canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: 116, height: 96), Paint()..color = const Color(0xff2a4935));
      canvas.drawOval(Rect.fromCenter(center: Offset(x, y + 8), width: 76, height: 66), Paint()..color = const Color(0xff36553b));
      for (var j = 0; j < 3; j++) {
        final tx = x + (i.isEven ? 1 : -1) * (12 + j * 15);
        final ty = y + 12 + j * 8;
        canvas.drawLine(Offset(tx, ty), Offset(tx, ty + 12), Paint()..color = const Color(0xff7a8260)..strokeWidth = 2);
        canvas.drawCircle(Offset(tx, ty), 7, Paint()..color = const Color(0xff4f7050));
      }
      final cloudX = size.width * (i.isEven ? 0.86 : 0.14);
      final cloudY = y + 45;
      final cloud = Paint()..color = const Color(0x226e8e87);
      canvas.drawOval(Rect.fromCenter(center: Offset(cloudX, cloudY), width: 48, height: 15), cloud);
      canvas.drawCircle(Offset(cloudX - 9, cloudY - 5), 9, cloud);
      canvas.drawCircle(Offset(cloudX + 6, cloudY - 7), 12, cloud);
    }
    if (count >= 3) {
      final y = spacing * 2.65;
      final river = Path()..moveTo(0, y)..cubicTo(size.width * 0.32, y - 22, size.width * 0.65, y + 26, size.width, y - 7);
      canvas.drawPath(river, Paint()..color = const Color(0xff4b7779)..style = PaintingStyle.stroke..strokeWidth = 22);
      canvas.drawPath(river, Paint()..color = const Color(0xff689193)..style = PaintingStyle.stroke..strokeWidth = 12);
    }
    final trail = Path();
    for (var i = 0; i < count; i++) {
      final x = _nodeX(size.width, i);
      final y = 43 + i * spacing;
      if (i == 0) {
        trail.moveTo(x, y);
      } else {
        final previousX = _nodeX(size.width, i - 1);
        final midY = y - spacing / 2;
        trail.cubicTo(previousX, midY, x, midY, x, y);
      }
    }
    canvas.drawPath(trail, Paint()..color = const Color(0xff536b4e)..style = PaintingStyle.stroke..strokeWidth = 13..strokeCap = StrokeCap.round);
    final dash = Paint()..color = const Color(0xffb8c4a0)..style = PaintingStyle.stroke..strokeWidth = 3..strokeCap = StrokeCap.round;
    for (final metric in trail.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 13) {
        canvas.drawPath(metric.extractPath(d, (d + 6).clamp(0.0, metric.length).toDouble()), dash);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MapPainter oldDelegate) => count != oldDelegate.count || spacing != oldDelegate.spacing;
}
