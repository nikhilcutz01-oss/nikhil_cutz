import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../content/site_content.dart';
import '../pages/home_page.dart';
import '../theme/app_theme.dart';
import 'embed.dart';
import 'web_painters.dart';

/// Opens a full-screen lightbox that streams [url]. Nothing loads until opened.
Future<void> openVideo(BuildContext context, {required String url, required String title}) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close video',
    barrierColor: Colors.black.withValues(alpha: .88),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (_, _, _) => isEmbeddableVideo(url) ? _EmbedLightbox(url: url, title: title) : _VideoLightbox(url: url, title: title),
    transitionBuilder: (_, a, _, child) => isEmbeddableVideo(url) ? child : FadeTransition(opacity: a, child: child),
  );
}

class _EmbedLightbox extends StatelessWidget {
  const _EmbedLightbox({required this.url, required this.title});
  final String url, title;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final mobile = context.isMobile;
    final maxH = math.min(size.height * (mobile ? .74 : .8), 760.0);
    final w = mobile ? math.min(size.width * .95, 440.0) : math.min(maxH * 9 / 16, size.width * .92);
    final h = math.min(maxH, w * 16 / 9);
    return Center(
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: math.max(w, 280),
              child: Row(
                children: [
                  Expanded(
                    child: Text(title, style: AppText.display(mobile ? 18 : 22), overflow: TextOverflow.ellipsis),
                  ),
                  IconButton(
                    tooltip: 'Open in new tab',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => openLink(url),
                    icon: Icon(Icons.open_in_new_rounded, color: Colors.white70, size: mobile ? 18 : 22),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: Colors.white, size: mobile ? 22 : 30),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: w,
              height: h,
              child: videoEmbedPlayer(url),
            ),
          ],
        ),
      ),
    );
  }
}

class _VideoLightbox extends StatefulWidget {
  const _VideoLightbox({required this.url, required this.title});
  final String url, title;
  @override
  State<_VideoLightbox> createState() => _VideoLightboxState();
}

class _VideoLightboxState extends State<_VideoLightbox> {
  late final VideoPlayerController _c = VideoPlayerController.networkUrl(Uri.parse(widget.url));
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _c
        .initialize()
        .then((_) {
          if (!mounted) return;
          setState(() {});
          _c.play();
        })
        .catchError((_) {
          if (mounted) setState(() => _error = true);
        });
    _c.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final mobile = context.isMobile;
    final ready = _c.value.isInitialized;
    final ar = ready ? _c.value.aspectRatio : 16 / 9;
    double w = size.width * (mobile ? .94 : .78);
    double h = w / ar;
    final maxH = size.height * .78;
    if (h > maxH) {
      h = maxH;
      w = h * ar;
    }
    return Center(
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: w,
              child: Row(
                children: [
                  Expanded(
                    child: Text(widget.title, style: AppText.display(mobile ? 18 : 26), overflow: TextOverflow.ellipsis),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: Colors.white, size: mobile ? 22 : 30),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: w,
              height: h,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.red, width: 2),
                boxShadow: const [
                  BoxShadow(color: AppColors.blue, offset: Offset(8, 8)),
                  BoxShadow(color: Color(0x88E8202A), blurRadius: 60),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: _error
                  ? Center(child: Text('This video could not be loaded.', style: AppText.body(15)))
                  : !ready
                  ? const Center(child: _WebSpinner())
                  : GestureDetector(
                      onTap: () => _c.value.isPlaying ? _c.pause() : _c.play(),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          VideoPlayer(_c),
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 200),
                            opacity: _c.value.isPlaying ? 0 : 1,
                            child: Container(
                              color: Colors.black38,
                              child: Center(child: Icon(Icons.play_arrow_rounded, size: mobile ? 44 : 80, color: Colors.white)),
                            ),
                          ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: VideoProgressIndicator(
                              _c,
                              allowScrubbing: true,
                              padding: const EdgeInsets.all(0),
                              colors: const VideoProgressColors(playedColor: AppColors.red, bufferedColor: Color(0x552563FF), backgroundColor: Colors.white12),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            if (ready)
              SizedBox(
                width: w,
                child: Row(
                  children: [
                    IconButton(
                      tooltip: _c.value.isPlaying ? 'Pause' : 'Play',
                      visualDensity: VisualDensity.compact,
                      iconSize: mobile ? 18 : 24,
                      onPressed: () => _c.value.isPlaying ? _c.pause() : _c.play(),
                      icon: Icon(_c.value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white),
                    ),
                    IconButton(
                      tooltip: _c.value.volume == 0 ? 'Unmute' : 'Mute',
                      visualDensity: VisualDensity.compact,
                      iconSize: mobile ? 18 : 24,
                      onPressed: () => _c.setVolume(_c.value.volume == 0 ? 1 : 0),
                      icon: Icon(_c.value.volume == 0 ? Icons.volume_off_rounded : Icons.volume_up_rounded, color: Colors.white),
                    ),
                    const Spacer(),
                    Text('${_fmt(_c.value.position)} / ${_fmt(_c.value.duration)}', style: AppText.body(mobile ? 11.5 : 13)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _fmt(Duration d) => '${d.inMinutes.remainder(60).toString().padLeft(2, '0')}:${d.inSeconds.remainder(60).toString().padLeft(2, '0')}';
}

class _WebSpinner extends StatefulWidget {
  const _WebSpinner();
  @override
  State<_WebSpinner> createState() => _WebSpinnerState();
}

class _WebSpinnerState extends State<_WebSpinner> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 90,
    height: 90,
    child: AnimatedBuilder(
      animation: _c,
      builder: (_, _) => Transform.rotate(
        angle: _c.value * 6.283,
        child: CustomPaint(
          painter: WebPainter(
            progress: (_c.value * 2).clamp(0, 1),
            sway: _c.value,
            anchor: const Offset(.5, .5),
            opacity: .6,
            spokes: 8,
            rings: 4,
            radiusFactor: .5,
          ),
        ),
      ),
    ),
  );
}

/// Muted inline preview that only loads while [active] is true (hover on desktop).
class HoverPreview extends StatefulWidget {
  const HoverPreview({super.key, required this.url, required this.active});
  final String url;
  final bool active;
  @override
  State<HoverPreview> createState() => _HoverPreviewState();
}

class _HoverPreviewState extends State<HoverPreview> {
  VideoPlayerController? _c;
  Timer? _debounce;

  @override
  void didUpdateWidget(HoverPreview old) {
    super.didUpdateWidget(old);
    if (widget.active != old.active) {
      _debounce?.cancel();
      if (widget.active) {
        _debounce = Timer(const Duration(milliseconds: 350), _start);
      } else {
        _stop();
      }
    }
  }

  Future<void> _start() async {
    if (isEmbeddableVideo(widget.url)) return; // no inline previews for embeds
    final c = VideoPlayerController.networkUrl(Uri.parse(widget.url), videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true));
    _c = c;
    try {
      await c.setVolume(0);
      await c.initialize();
      await c.setLooping(true);
      if (!mounted || _c != c) {
        c.dispose();
        return;
      }
      await c.play();
      setState(() {});
    } catch (_) {
      // Poster stays visible on failure.
    }
  }

  void _stop() {
    final c = _c;
    _c = null;
    c?.dispose();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    final ready = c != null && c.value.isInitialized;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 400),
      opacity: ready ? 1 : 0,
      child: ready
          ? FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(width: c.value.size.width, height: c.value.size.height, child: VideoPlayer(c)),
            )
          : const SizedBox.shrink(),
    );
  }
}

/// Generated poster art (no image downloads): gradient, halftone, web corner, icon.
class Poster extends StatelessWidget {
  const Poster({super.key, required this.icon, this.seed = 0, this.label});
  final IconData icon;
  final int seed;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final redFirst = seed.isEven;
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-1 + (seed % 3) * .3, -1),
                end: const Alignment(1, 1),
                colors: redFirst
                    ? const [Color(0xFF3A0A12), Color(0xFF0D0F1E), Color(0xFF0A1A4A)]
                    : const [Color(0xFF0A1A4A), Color(0xFF0D0F1E), Color(0xFF3A0A12)],
              ),
            ),
          ),
          RepaintBoundary(child: CustomPaint(painter: HalftonePainter(color: redFirst ? AppColors.red : AppColors.blue, spacing: 12, maxDot: 2.4, opacity: .4))),
          RepaintBoundary(
            child: CustomPaint(
              painter: WebPainter(progress: 1, sway: seed * .13, anchor: Offset(seed.isEven ? 1 : 0, 0), opacity: .16, spokes: 10, rings: 6, radiusFactor: .8),
            ),
          ),
          Center(child: Icon(icon, size: 64, color: Colors.white.withValues(alpha: .12))),
        ],
      ),
    );
  }
}

/// Pulsing play button.
class PlayBadge extends StatefulWidget {
  const PlayBadge({super.key, this.size = 64, this.hot = false});
  final double size;
  final bool hot;
  @override
  State<PlayBadge> createState() => _PlayBadgeState();
}

class _PlayBadgeState extends State<PlayBadge> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didUpdateWidget(PlayBadge old) {
    super.didUpdateWidget(old);
    if (widget.hot != old.hot) {
      if (widget.hot && !MediaQuery.disableAnimationsOf(context)) {
        _c.repeat();
      } else {
        _c.stop();
        _c.value = 0;
      }
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return RepaintBoundary(
      child: SizedBox(
        width: s * 1.6,
        height: s * 1.6,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (widget.hot)
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (_, _) => CustomPaint(painter: _PulseRingPainter(t: _c.value, size: s)),
                ),
              )
            else
              Positioned.fill(
                child: CustomPaint(painter: _PulseRingPainter(t: .22, size: s)),
              ),
            AnimatedScale(
              duration: const Duration(milliseconds: 220),
              scale: widget.hot ? 1.12 : 1,
              child: Container(
                width: s,
                height: s,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.red,
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: const [BoxShadow(color: AppColors.blue, offset: Offset(4, 4))],
                ),
                child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: s * .6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PulseRingPainter extends CustomPainter {
  _PulseRingPainter({required this.t, required this.size});
  final double t;
  final double size;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final c = canvasSize.center(Offset.zero);
    for (final off in const [0.0, .5]) {
      final v = (t + off) % 1;
      final r = size * (1 + v * .8) * .5;
      final color = off == 0 ? AppColors.red : AppColors.blue;
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = color.withValues(alpha: (1 - v) * .7),
      );
    }
  }

  @override
  bool shouldRepaint(_PulseRingPainter old) => old.t != t || old.size != size;
}
