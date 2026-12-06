import 'package:flutter/material.dart';

enum SwipeDirection { left, right }

/// lets buttons trigger the same fly-out animation as a finger swipe
class SwipeController {
  SwipeCardState? _state;
  void swipe(SwipeDirection direction) => _state?.flyOut(direction);
}

/// draggable card
class SwipeCard extends StatefulWidget {
  const SwipeCard({
    super.key,
    required this.child,
    required this.onSwiped,
    this.controller,
    this.threshold = 110,
  });

  final Widget child;
  final ValueChanged<SwipeDirection> onSwiped;
  final SwipeController? controller;
  final double threshold;

  @override
  State<SwipeCard> createState() => SwipeCardState();
}

class SwipeCardState extends State<SwipeCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  Offset _offset = Offset.zero;
  Offset _from = Offset.zero;
  Offset _to = Offset.zero;
  bool _busy = false; // true while flying out

  @override
  void initState() {
    super.initState();
    widget.controller?._state = this;
    _anim =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 260),
        )..addListener(() {
          setState(() {
            _offset = Offset.lerp(
              _from,
              _to,
              Curves.easeOutCubic.transform(_anim.value),
            )!;
          });
        });
  }

  @override
  void dispose() {
    if (widget.controller?._state == this) widget.controller!._state = null;
    _anim.dispose();
    super.dispose();
  }

  void _animateTo(Offset target, {VoidCallback? onDone}) {
    _from = _offset;
    _to = target;
    _anim.forward(from: 0).then((_) {
      if (mounted) onDone?.call();
    });
  }

  void flyOut(SwipeDirection direction) {
    if (_busy) return;
    _busy = true;
    final width = MediaQuery.sizeOf(context).width;
    final dx = direction == SwipeDirection.right ? width * 1.4 : -width * 1.4;
    _animateTo(
      Offset(dx, _offset.dy),
      onDone: () => widget.onSwiped(direction),
    );
  }

  void _onPanEnd(DragEndDetails details) {
    if (_busy) return;
    final vx = details.velocity.pixelsPerSecond.dx;
    if (_offset.dx > widget.threshold || vx > 900) {
      flyOut(SwipeDirection.right);
    } else if (_offset.dx < -widget.threshold || vx < -900) {
      flyOut(SwipeDirection.left);
    } else {
      _animateTo(Offset.zero); // spring back
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_offset.dx / widget.threshold).clamp(-1.0, 1.0);
    final liking = progress > 0;
    return GestureDetector(
      onPanStart: (_) {
        if (!_busy) _anim.stop();
      },
      onPanUpdate: (d) {
        if (_busy) return;
        setState(() => _offset += d.delta);
      },
      onPanEnd: _onPanEnd,
      child: Transform.translate(
        offset: _offset,
        child: Transform.rotate(
          angle: (_offset.dx / 1200).clamp(-0.35, 0.35),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              widget.child,
              Positioned.fill(
                child: IgnorePointer(
                  child: Opacity(
                    opacity: progress.abs(),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        color:
                            (liking
                                    ? const Color(0xFF1B7F4B)
                                    : const Color(0xFFB3261E))
                                .withValues(alpha: 0.55),
                      ),
                      child: Center(
                        child: Icon(
                          liking
                              ? Icons.thumb_up_rounded
                              : Icons.thumb_down_rounded,
                          size: 96,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
