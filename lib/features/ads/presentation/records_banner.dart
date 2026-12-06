import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class RecordsBanner extends StatelessWidget {
  const RecordsBanner({required this.unit, super.key});

  final String unit;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth.floor();
      if (width < 200) return const SizedBox.shrink();
      return _BannerSlot(
        key: ValueKey((unit, width, MediaQuery.orientationOf(context))),
        unit: unit,
        width: width,
      );
    },
  );
}

class _BannerSlot extends StatefulWidget {
  const _BannerSlot({required this.unit, required this.width, super.key});

  final String unit;
  final int width;

  @override
  State<_BannerSlot> createState() => _BannerSlotState();
}

class _BannerSlotState extends State<_BannerSlot> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final size =
          await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
            widget.width,
          );
      if (size == null || !mounted) return;
      final ad = BannerAd(
        adUnitId: widget.unit,
        request: const AdRequest(),
        size: size,
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (mounted && identical(ad, _ad)) {
              setState(() => _loaded = true);
            }
          },
          onAdFailedToLoad: (ad, _) {
            if (identical(ad, _ad)) _discard();
          },
        ),
      );
      _ad = ad;
      await ad.load();
    } catch (_) {
      _discard();
    }
  }

  void _discard() {
    final ad = _ad;
    _ad = null;
    if (ad != null) unawaited(ad.dispose());
  }

  @override
  void dispose() {
    _discard();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (!_loaded || ad == null) return const SizedBox.shrink();
    return Center(
      child: SizedBox(
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
  }
}
