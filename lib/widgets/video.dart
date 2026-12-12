import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../content/site_content.dart';
import '../pages/home_page.dart';
import '../theme/app_theme.dart';
import 'embed.dart';
import 'web_painters.dart';

/// Captures the global screen rectangle of [context] for shared-element modal expansion.
Rect? rectOfContext(BuildContext context) {
  final box = context.findRenderObject() as RenderBox?;
  if (box == null || !box.hasSize || !box.attached) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// Opens a UI-Layouts style shared-element Media Modal that smoothly expands from [originRect]
/// over a blurred dark backdrop. Nothing streams until opened.
Future<void> openVideo(
  BuildContext context, {
  required String url,
  required String title,
  Rect? originRect,
}) {
  final embed = isEmbeddableVideo(url);
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close dialog',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 340),
    pageBuilder: (_, anim, _) => _MediaModalDialog(
      url: url,
      title: title,
      embed: embed,
      originRect: originRect,
      animation: anim,
    ),
    transitionBuilder: (_, anim, _, child) => child,
  );
}

class _MediaModalDialog extends StatelessWidget {
  const _MediaModalDialog({
    required this.url,
    required this.title,
    required this.embed,
    required this.originRect,
    required this.animation,
  });

  final String url, title;
  final bool embed;
  final Rect? originRect;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final mobile = context.isMobile;
    final w = mobile ? math.min(size.width * .92, 420.0) : math.min(size.width * .78, 520.0);
    final h = mobile ? math.min(size.height * .76, w * 1.48) : math.min(size.height * .84, 660.0);
    final targetRect = Rect.fromCenter(center: size.center(Offset.zero), width: w, height: h);
    final startRect = originRect ?? Rect.fromCenter(center: size.center(Offset.zero), width: w * .86, height: h * .86);
    final curve = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);

    return AnimatedBuilder(
      animation: curve,
      builder: (context, _) {
        final t = curve.value.clamp(0.0, 1.0);
        final rect = Rect.lerp(startRect, targetRect, t)!;
        final radius = lerpDouble(14, 24, t)!;
        final settled = t >= .88;

        return Stack(
          children: [
            // Blurred scrim matching ui-layouts bg-background/80 backdrop-blur-xs
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(context).pop(),
                child: Opacity(
                  opacity: t,
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
                    child: const ColoredBox(color: Color(0xCC06070C)),
                  ),
                ),
              ),
            ),
            Positioned.fromRect(
              rect: rect,
              child: Material(
                type: MaterialType.transparency,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF0E111D),
                    borderRadius: BorderRadius.circular(radius),
                    border: Border.all(color: const Color(0xFF28304A), width: 1.5),
                    boxShadow: [
                      BoxShadow(color: AppColors.red.withValues(alpha: .16 * t), blurRadius: 44, offset: const Offset(-6, -4)),
                      BoxShadow(color: AppColors.blue.withValues(alpha: .2 * t), blurRadius: 48, offset: const Offset(6, 6)),
                      BoxShadow(color: Colors.black.withValues(alpha: .65 * t), blurRadius: 32),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      if (rect.height > 96)
                        Opacity(
                          opacity: ((t - .35) / .65).clamp(0.0, 1.0),
                          child: _MediaModalHeader(title: title, url: url, mobile: mobile),
                        ),
                      Expanded(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            _MorphThumbBackdrop(url: url),
                            if (settled)
                              embed
                                  ? videoEmbedPlayer(url, inModal: true)
                                  : _VideoInlinePlayer(url: url, mobile: mobile),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MediaModalHeader extends StatelessWidget {
  const _MediaModalHeader({required this.title, required this.url, required this.mobile});
  final String title, url;
  final bool mobile;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: mobile ? 50 : 54,
      padding: EdgeInsets.fromLTRB(mobile ? 16 : 20, 8, mobile ? 10 : 14, 8),
      decoration: const BoxDecoration(
        color: Color(0xFF131727),
        border: Border(bottom: BorderSide(color: Color(0xFF232842))),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(right: 10),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [AppColors.red, AppColors.blueGlow]),
            ),
          ),
          Expanded(
            child: Text(title, style: AppText.display(mobile ? 16 : 19), maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 8),
          _ModalSquareButton(
            tooltip: 'Open in new tab',
            icon: Icons.open_in_new_rounded,
            size: mobile ? 32 : 34,
            iconSize: mobile ? 16 : 18,
            onTap: () => openLink(url),
          ),
          const SizedBox(width: 8),
          _ModalSquareButton(
            tooltip: 'Close dialog',
            icon: Icons.close_rounded,
            size: mobile ? 32 : 34,
            iconSize: mobile ? 18 : 20,
            onTap: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

class _ModalSquareButton extends StatefulWidget {
  const _ModalSquareButton({
    required this.tooltip,
    required this.icon,
    required this.size,
    required this.iconSize,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final double size, iconSize;
  final VoidCallback onTap;

  @override
  State<_ModalSquareButton> createState() => _ModalSquareButtonState();
}

class _ModalSquareButtonState extends State<_ModalSquareButton> {
  bool _h = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        label: widget.tooltip,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _h = true),
          onExit: (_) => setState(() => _h = false),
          child: GestureDetector(
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                color: _h ? const Color(0xFF283050) : const Color(0xFF1C2138),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: _h ? AppColors.blueGlow.withValues(alpha: .5) : const Color(0xFF2A314D)),
              ),
              child: Icon(widget.icon, color: Colors.white, size: widget.iconSize),
            ),
          ),
        ),
      ),
    );
  }
}

class _MorphThumbBackdrop extends StatelessWidget {
  const _MorphThumbBackdrop({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    final local = localThumbnailFor(url);
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Color(0xFF06070C)),
        if (local != null)
          Image.asset(local, fit: BoxFit.cover, color: Colors.black45, colorBlendMode: BlendMode.darken),
        const Center(child: _WebSpinner()),
      ],
    );
  }
}

class _VideoInlinePlayer extends StatefulWidget {
  const _VideoInlinePlayer({required this.url, required this.mobile});
  final String url;
  final bool mobile;
  @override
  State<_VideoInlinePlayer> createState() => _VideoInlinePlayerState();
}

class _VideoInlinePlayerState extends State<_VideoInlinePlayer> {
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
    final ready = _c.value.isInitialized;
    final mobile = widget.mobile;
    return Column(
      children: [
        Expanded(
          child: ColoredBox(
            color: Colors.black,
            child: _error
                ? Center(child: Text('This video could not be loaded.', style: AppText.body(15)))
                : !ready
                ? const Center(child: _WebSpinner())
                : GestureDetector(
                    onTap: () => _c.value.isPlaying ? _c.pause() : _c.play(),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Center(
                          child: AspectRatio(
                            aspectRatio: _c.value.aspectRatio > 0 ? _c.value.aspectRatio : 16 / 9,
                            child: VideoPlayer(_c),
                          ),
                        ),
                        AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: _c.value.isPlaying ? 0 : 1,
                          child: Container(
                            color: Colors.black38,
                            child: Center(child: Icon(Icons.play_arrow_rounded, size: mobile ? 44 : 64, color: Colors.white)),
                          ),
                        ),
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: VideoProgressIndicator(
                            _c,
                            allowScrubbing: true,
                            padding: EdgeInsets.zero,
                            colors: const VideoProgressColors(playedColor: AppColors.red, bufferedColor: Color(0x552563FF), backgroundColor: Colors.white12),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
        if (ready)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            color: const Color(0xFF131727),
            child: Row(
              children: [
                IconButton(
                  tooltip: _c.value.isPlaying ? 'Pause' : 'Play',
                  visualDensity: VisualDensity.compact,
                  iconSize: mobile ? 18 : 22,
                  onPressed: () => _c.value.isPlaying ? _c.pause() : _c.play(),
                  icon: Icon(_c.value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white),
                ),
                IconButton(
                  tooltip: _c.value.volume == 0 ? 'Unmute' : 'Mute',
                  visualDensity: VisualDensity.compact,
                  iconSize: mobile ? 18 : 22,
                  onPressed: () => _c.setVolume(_c.value.volume == 0 ? 1 : 0),
                  icon: Icon(_c.value.volume == 0 ? Icons.volume_off_rounded : Icons.volume_up_rounded, color: Colors.white),
                ),
                const Spacer(),
                Text('${_fmt(_c.value.position)} / ${_fmt(_c.value.duration)}', style: AppText.body(mobile ? 11.5 : 13)),
              ],
            ),
          ),
      ],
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
