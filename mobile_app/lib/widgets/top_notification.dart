import 'package:flutter/material.dart';

enum TopNotificationType { success, error, info, warning }

class TopNotification extends StatefulWidget {
  final String message;
  final TopNotificationType type;
  final VoidCallback onDismiss;

  const TopNotification({
    super.key,
    required this.message,
    this.type = TopNotificationType.info,
    required this.onDismiss,
  });

  static void show(
    BuildContext context,
    String message, {
    TopNotificationType type = TopNotificationType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (context) => TopNotification(
        message: message,
        type: type,
        onDismiss: () {
          entry.remove();
        },
      ),
    );

    overlay.insert(entry);

    Future.delayed(duration, () {
      if (entry.mounted) {
        entry.remove();
      }
    });
  }

  @override
  State<TopNotification> createState() => _TopNotificationState();
}

class _TopNotificationState extends State<TopNotification> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0.0, -1.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    ));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gold = const Color(0xFFD4AF37);
    final charcoal = const Color(0xFF1A1A1A);
    
    Color bgColor;
    IconData icon;
    Color iconColor;

    switch (widget.type) {
      case TopNotificationType.success:
        bgColor = charcoal;
        icon = Icons.check_circle_outline;
        iconColor = Colors.green;
        break;
      case TopNotificationType.error:
        bgColor = const Color(0xFF330000);
        icon = Icons.error_outline;
        iconColor = Colors.redAccent;
        break;
      case TopNotificationType.warning:
        bgColor = const Color(0xFF332200); // Dark Amber/Orange
        icon = Icons.warning_amber_rounded;
        iconColor = Colors.orangeAccent;
        break;
      case TopNotificationType.info:
      default:
        bgColor = charcoal;
        icon = Icons.info_outline;
        iconColor = gold;
        break;
    }

    return Directionality(
      textDirection: TextDirection.ltr,
      child: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: SlideTransition(
            position: _offsetAnimation,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: gold.withOpacity(0.3), width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, color: iconColor, size: 20),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          widget.message,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Roboto',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
