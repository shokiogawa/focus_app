import 'package:material_ui/material_ui.dart';
import '../domain/scene.dart';
import '../application/scene_controller.dart';
import 'scene_artwork.dart';
import '../../../shared/widgets/ad_placeholder.dart';

class SummerMapPage extends StatelessWidget {
  const SummerMapPage({super.key, required this.filter, required this.onFilter, required this.unlocked, required this.choose, required this.purchase, required this.complete, required this.sceneSeconds, required this.completedScenes});
  final int filter;
  final ValueChanged<int> onFilter, choose, purchase;
  final bool Function(int) unlocked;
  final bool complete;
  final Map<int, int> sceneSeconds;
  final Set<int> completedScenes;

  @override
  Widget build(BuildContext context) {
    final visible = List.generate(scenes.length, (i) => i).where((i) => filter == 0 || (filter == 1 && !scenes[i].paid) || (filter == 2 && scenes[i].paid)).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('夏めぐり', style: Theme.of(context).textTheme.headlineMedium),
      const Text('あの日の夏を、少しずつ取り戻そう。'),
      const SizedBox(height: 12),
      Text('思い出の達成 ${completedScenes.length} / ${scenes.length}'),
      const SizedBox(height: 6),
      LinearProgressIndicator(value: completedScenes.length / scenes.length),
      const SizedBox(height: 16),
      SegmentedButton<int>(segments: const [
        ButtonSegment(value: 0, label: Text('すべて')),
        ButtonSegment(value: 1, label: Text('日常')),
        ButtonSegment(value: 2, label: Text('特別な夏')),
      ], selected: {filter}, onSelectionChanged: (s) => onFilter(s.first)),
      const SizedBox(height: 16),
      DecoratedBox(
        decoration: BoxDecoration(color: const Color(0xff20372b), borderRadius: BorderRadius.circular(24)),
        child: LayoutBuilder(builder: (context, constraints) {
          const rowHeight = 142.0;
          final width = constraints.maxWidth;
          final nodeWidth = width * 0.65;
          final height = visible.length * rowHeight + 24;
          return SizedBox(height: height, child: Stack(children: [
            Positioned.fill(child: CustomPaint(painter: _TrailPainter(visible.length, rowHeight))),
            for (var position = 0; position < visible.length; position++)
              Positioned(
                top: 12 + position * rowHeight,
                left: position.isEven ? 12 : null,
                right: position.isOdd ? 12 : null,
                width: nodeWidth - 12,
                child: _ScenePoint(
                  index: visible[position],
                  seconds: sceneSeconds[visible[position]] ?? 0,
                  achieved: completedScenes.contains(visible[position]),
                  unlocked: unlocked(visible[position]),
                  onTap: unlocked(visible[position]) ? () => choose(visible[position]) : scenes[visible[position]].paid ? () => purchase(visible[position]) : null,
                ),
              ),
          ]));
        }),
      ),
      if (!complete) Card(child: ListTile(title: const Text('特別な夏 コンプリートセット'), subtitle: const Text('3風景＋広告解除・980円'), onTap: () => purchase(6))),
      AdPlaceholder(hidden: complete),
    ]);
  }
}

class _ScenePoint extends StatelessWidget {
  const _ScenePoint({required this.index, required this.seconds, required this.achieved, required this.unlocked, required this.onTap});
  final int index, seconds;
  final bool achieved, unlocked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scene = scenes[index];
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: const Color(0xff304b3b),
      child: InkWell(onTap: onTap, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(height: 60, width: double.infinity, child: Stack(fit: StackFit.expand, children: [
          SceneArtwork(scene: scene),
          if (!unlocked) const ColoredBox(color: Color(0x66000000)),
          Positioned(top: 6, right: 6, child: Icon(achieved ? Icons.check_circle : unlocked ? Icons.place : Icons.lock_outline, color: achieved ? const Color(0xffc8e2ae) : Colors.white)),
        ])),
        Padding(padding: const EdgeInsets.fromLTRB(10, 5, 10, 7), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(scene.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(achieved ? '達成！' : unlocked ? '${seconds ~/ 60} / 60分' : scene.paid ? '480円・買い切り' : '累計${scene.hours}時間で解放', maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 5),
          LinearProgressIndicator(value: (seconds / sceneGoalSeconds).clamp(0.0, 1.0).toDouble()),
        ])),
      ])),
    );
  }
}

class _TrailPainter extends CustomPainter {
  const _TrailPainter(this.count, this.rowHeight);
  final int count;
  final double rowHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    for (var i = 0; i < count; i++) {
      final x = size.width * (i.isEven ? 0.32 : 0.68);
      final y = 12 + i * rowHeight + 60;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        final previousX = size.width * (i.isOdd ? 0.32 : 0.68);
        path.cubicTo(previousX, y - rowHeight / 2, x, y - rowHeight / 2, x, y);
      }
    }
    canvas.drawPath(path, Paint()..color = const Color(0xffa8b29a)..style = PaintingStyle.stroke..strokeWidth = 3);
  }

  @override
  bool shouldRepaint(covariant _TrailPainter oldDelegate) => count != oldDelegate.count || rowHeight != oldDelegate.rowHeight;
}
