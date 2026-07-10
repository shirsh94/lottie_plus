import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'core/composition.dart';
import 'core/model/marker.dart';
import 'core/raw_lottie.dart';

/// A normalized loop region on a Lottie timeline.
class LottieLoopRegion {
  const LottieLoopRegion(this.start, this.end)
    : assert(start >= 0.0 && start <= 1.0),
      assert(end >= 0.0 && end <= 1.0),
      assert(start <= end);

  /// Region start, between `0.0` and `1.0`.
  final double start;

  /// Region end, between `0.0` and `1.0`.
  final double end;
}

enum _LoopHandle { start, end }

/// Developer timeline controls for scrubbing, previewing, and marker jumps.
class LottieTimeline extends StatefulWidget {
  const LottieTimeline({
    super.key,
    required this.animation,
    this.composition,
    this.loopRegion,
    this.onLoopRegionChanged,
    this.onMarkerSelected,
    this.previewSize = 96.0,
    this.height = 164.0,
    this.showPreview = true,
    this.showFrameNumbers = true,
    this.showDuration = true,
    this.showMarkers = true,
    this.showLoopRegion = true,
  });

  /// Animation controller to scrub.
  final AnimationController animation;

  /// Optional loaded composition used for frame numbers, markers, and preview.
  final LottieComposition? composition;

  /// Optional controlled loop region.
  final LottieLoopRegion? loopRegion;

  /// Called when a loop-region handle is dragged.
  final ValueChanged<LottieLoopRegion>? onLoopRegionChanged;

  /// Called after a marker chip is selected.
  final ValueChanged<Marker>? onMarkerSelected;

  /// Size of the preview frame.
  final double previewSize;

  /// Height of the timeline track area.
  final double height;

  /// Show a live preview frame beside the timeline.
  final bool showPreview;

  /// Show current and total frame numbers.
  final bool showFrameNumbers;

  /// Show current and total duration.
  final bool showDuration;

  /// Show marker chips and marker ticks.
  final bool showMarkers;

  /// Show and edit the loop region.
  final bool showLoopRegion;

  @override
  State<LottieTimeline> createState() => _LottieTimelineState();
}

class _LottieTimelineState extends State<LottieTimeline> {
  static const _trackHeight = 48.0;
  static const _handleHitWidth = 24.0;

  LottieLoopRegion _internalLoopRegion = const LottieLoopRegion(0.0, 1.0);
  _LoopHandle? _draggingHandle;

  LottieLoopRegion get _loopRegion => widget.loopRegion ?? _internalLoopRegion;

  @override
  void didUpdateWidget(LottieTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation) {
      oldWidget.animation.removeListener(_handleAnimationChanged);
      widget.animation.addListener(_handleAnimationChanged);
    }
  }

  @override
  void initState() {
    super.initState();
    widget.animation.addListener(_handleAnimationChanged);
  }

  @override
  void dispose() {
    widget.animation.removeListener(_handleAnimationChanged);
    super.dispose();
  }

  void _handleAnimationChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _setProgress(double value) {
    widget.animation.value = value.clamp(0.0, 1.0);
  }

  void _setLoopRegion(LottieLoopRegion region) {
    if (widget.loopRegion == null) {
      setState(() {
        _internalLoopRegion = region;
      });
    }
    widget.onLoopRegionChanged?.call(region);
  }

  void _updateLoopHandle(_LoopHandle handle, double value) {
    final clamped = value.clamp(0.0, 1.0);
    final current = _loopRegion;
    final region =
        handle == _LoopHandle.start
            ? LottieLoopRegion(math.min(clamped, current.end), current.end)
            : LottieLoopRegion(current.start, math.max(clamped, current.start));
    _setLoopRegion(region);
  }

  void _handleTrackPointer(Offset localPosition, double width) {
    if (width <= 0) {
      return;
    }
    _setProgress(localPosition.dx / width);
  }

  void _handleLoopPanStart(Offset localPosition, double width) {
    final region = _loopRegion;
    final startX = region.start * width;
    final endX = region.end * width;
    final distanceToStart = (localPosition.dx - startX).abs();
    final distanceToEnd = (localPosition.dx - endX).abs();

    if (distanceToStart <= _handleHitWidth ||
        distanceToEnd <= _handleHitWidth) {
      _draggingHandle =
          distanceToStart <= distanceToEnd
              ? _LoopHandle.start
              : _LoopHandle.end;
      _updateLoopHandle(_draggingHandle!, localPosition.dx / width);
    } else {
      _draggingHandle = null;
      _handleTrackPointer(localPosition, width);
    }
  }

  void _handleLoopPanUpdate(Offset localPosition, double width) {
    final handle = _draggingHandle;
    if (handle == null) {
      _handleTrackPointer(localPosition, width);
      return;
    }
    _updateLoopHandle(handle, localPosition.dx / width);
  }

  double _currentFrame() {
    final composition = widget.composition;
    if (composition == null) {
      return widget.animation.value;
    }
    return composition.startFrame +
        composition.durationFrames * widget.animation.value;
  }

  String _durationLabel() {
    final composition = widget.composition;
    final total = composition?.duration ?? widget.animation.duration;
    final elapsed =
        total == null
            ? Duration.zero
            : total * widget.animation.value.clamp(0.0, 1.0);
    return '${_formatDuration(elapsed)} / ${_formatDuration(total)}';
  }

  String _formatDuration(Duration? duration) {
    if (duration == null) {
      return '--:--';
    }
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    final milliseconds = duration.inMilliseconds
        .remainder(1000)
        .toString()
        .padLeft(3, '0');
    return '$minutes:$seconds.$milliseconds';
  }

  void _jumpToMarker(Marker marker) {
    _setProgress(marker.start);
    widget.onMarkerSelected?.call(marker);
  }

  @override
  Widget build(BuildContext context) {
    final composition = widget.composition;
    final textStyle = DefaultTextStyle.of(context).style;
    final mutedStyle = textStyle.copyWith(
      fontSize: 12,
      color: textStyle.color?.withValues(alpha: 0.72),
    );

    final timeline = SizedBox(
      height: widget.height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TimelineHeader(
            currentFrame: _currentFrame(),
            totalFrames: composition?.durationFrames,
            durationLabel: _durationLabel(),
            showFrameNumbers: widget.showFrameNumbers,
            showDuration: widget.showDuration,
            style: mutedStyle,
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: _trackHeight,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) {
                    _handleTrackPointer(details.localPosition, width);
                  },
                  onHorizontalDragStart: (details) {
                    if (widget.showLoopRegion) {
                      _handleLoopPanStart(details.localPosition, width);
                    } else {
                      _handleTrackPointer(details.localPosition, width);
                    }
                  },
                  onHorizontalDragUpdate: (details) {
                    if (widget.showLoopRegion) {
                      _handleLoopPanUpdate(details.localPosition, width);
                    } else {
                      _handleTrackPointer(details.localPosition, width);
                    }
                  },
                  onHorizontalDragEnd: (_) {
                    _draggingHandle = null;
                  },
                  child: CustomPaint(
                    painter: _TimelinePainter(
                      progress: widget.animation.value,
                      loopRegion: widget.showLoopRegion ? _loopRegion : null,
                      markers:
                          widget.showMarkers
                              ? composition?.markers ?? const <Marker>[]
                              : const <Marker>[],
                      textDirection: Directionality.of(context),
                    ),
                  ),
                );
              },
            ),
          ),
          if (widget.showMarkers && (composition?.markers.isNotEmpty ?? false))
            _MarkerBar(
              markers: composition!.markers,
              onSelected: _jumpToMarker,
              style: mutedStyle,
            ),
        ],
      ),
    );

    if (!widget.showPreview) {
      return timeline;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: widget.previewSize,
          height: widget.previewSize,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0x33000000)),
              borderRadius: BorderRadius.circular(6),
            ),
            child: RawLottie(
              composition: composition,
              progress: widget.animation.value,
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: timeline),
      ],
    );
  }
}

class _TimelineHeader extends StatelessWidget {
  const _TimelineHeader({
    required this.currentFrame,
    required this.totalFrames,
    required this.durationLabel,
    required this.showFrameNumbers,
    required this.showDuration,
    required this.style,
  });

  final double currentFrame;
  final double? totalFrames;
  final String durationLabel;
  final bool showFrameNumbers;
  final bool showDuration;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        if (showFrameNumbers)
          Text(
            totalFrames == null
                ? 'Frame ${currentFrame.toStringAsFixed(2)}'
                : 'Frame ${currentFrame.toStringAsFixed(1)} / ${totalFrames!.toStringAsFixed(1)}',
            style: style,
          ),
        if (showDuration) Text(durationLabel, style: style),
      ],
    );
  }
}

class _MarkerBar extends StatelessWidget {
  const _MarkerBar({
    required this.markers,
    required this.onSelected,
    required this.style,
  });

  final List<Marker> markers;
  final ValueChanged<Marker> onSelected;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final marker in markers)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    onSelected(marker);
                  },
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0x33000000)),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Text(marker.name, style: style),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TimelinePainter extends CustomPainter {
  const _TimelinePainter({
    required this.progress,
    required this.loopRegion,
    required this.markers,
    required this.textDirection,
  });

  final double progress;
  final LottieLoopRegion? loopRegion;
  final List<Marker> markers;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    final trackRect = Rect.fromLTWH(0, centerY - 4, size.width, 8);
    final trackPaint =
        Paint()
          ..color = const Color(0x22000000)
          ..style = PaintingStyle.fill;
    final activePaint =
        Paint()
          ..color = const Color(0xFF2D6CDF)
          ..style = PaintingStyle.fill;
    final markerPaint =
        Paint()
          ..color = const Color(0xFF8A5CF6)
          ..strokeWidth = 2;
    final loopPaint =
        Paint()
          ..color = const Color(0x332D6CDF)
          ..style = PaintingStyle.fill;
    final handlePaint =
        Paint()
          ..color = const Color(0xFF1D4ED8)
          ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(trackRect, const Radius.circular(4)),
      trackPaint,
    );

    final progressX = _xFor(progress, size.width);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(0, centerY - 4, progressX, centerY + 4),
        const Radius.circular(4),
      ),
      activePaint,
    );

    final region = loopRegion;
    if (region != null) {
      final startX = _xFor(region.start, size.width);
      final endX = _xFor(region.end, size.width);
      canvas.drawRect(
        Rect.fromLTRB(startX, centerY - 16, endX, centerY + 16),
        loopPaint,
      );
      canvas.drawCircle(Offset(startX, centerY), 6, handlePaint);
      canvas.drawCircle(Offset(endX, centerY), 6, handlePaint);
    }

    for (final marker in markers) {
      final x = _xFor(marker.start, size.width);
      canvas.drawLine(Offset(x, 2), Offset(x, size.height - 2), markerPaint);
    }

    canvas.drawCircle(Offset(progressX, centerY), 7, activePaint);
  }

  double _xFor(double value, double width) {
    final clamped = value.clamp(0.0, 1.0);
    return textDirection == TextDirection.rtl
        ? width * (1.0 - clamped)
        : width * clamped;
  }

  @override
  bool shouldRepaint(covariant _TimelinePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.loopRegion != loopRegion ||
        oldDelegate.markers != markers ||
        oldDelegate.textDirection != textDirection;
  }
}
