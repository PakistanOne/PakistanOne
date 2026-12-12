import 'package:flutter/material.dart';

class FloatingAssistantButton extends StatefulWidget {
  const FloatingAssistantButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;

  final VoidCallback onPressed;

  @override
  State<FloatingAssistantButton> createState() =>
      _FloatingAssistantButtonState();
}

class _FloatingAssistantButtonState extends State<FloatingAssistantButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1550),
  );
  late final Animation<double> _offset = Tween<double>(
    begin: 2,
    end: -3,
  ).animate(CurvedAnimation(parent: _float, curve: Curves.easeInOutSine));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _float.reset();
    } else if (!_float.isAnimating) {
      _float.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.label,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: widget.label,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: widget.onPressed,
            child: SizedBox.square(
              dimension: 52,
              child: AnimatedBuilder(
                animation: _offset,
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, _offset.value),
                  transformHitTests: false,
                  child: child,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const SizedBox.expand(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            colors: [
                              Color(0xAA20BF78),
                              Color(0x5528C887),
                              Color(0x0028C887),
                            ],
                            stops: [0.15, 0.52, 1],
                          ),
                        ),
                      ),
                    ),
                    Image.asset(
                      'assets/images/assistant_robot_emerald.png',
                      width: 45,
                      height: 45,
                      excludeFromSemantics: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
