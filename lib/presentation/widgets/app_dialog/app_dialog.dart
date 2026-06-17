import 'package:flutter/material.dart';

enum AppDialogType { success, error, warning, info, loading }

class AppDialogData {
  final String message;
  final AppDialogType type;
  final Duration duration;

  const AppDialogData({
    required this.message,
    this.type = AppDialogType.info,
    this.duration = const Duration(seconds: 3),
  });
}

Future<void> showAppDialog(BuildContext context, AppDialogData data) async {
  final isPermanent = data.type == AppDialogType.loading;
  await showDialog(
    context: context,
    barrierDismissible: isPermanent ? false : true,
    barrierColor: Colors.black26,
    builder: (_) => AppDialog(data: data, isPermanent: isPermanent),
  );
}

class AppDialog extends StatefulWidget {
  final AppDialogData data;
  final bool isPermanent;

  const AppDialog({super.key, required this.data, this.isPermanent = false});

  @override
  State<AppDialog> createState() => _AppDialogState();
}

class _AppDialogState extends State<AppDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnim =
        CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
    _controller.forward();
    _autoDismiss();
  }

  void _autoDismiss() {
    if (widget.isPermanent) return;
    Future.delayed(widget.data.duration, () {
      if (mounted) _fadeOut();
    });
  }

  void _fadeOut() {
    _controller.reverse().then((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getColor() {
    switch (widget.data.type) {
      case AppDialogType.success:
        return const Color(0xFF17A589);
      case AppDialogType.error:
        return const Color(0xFFE74C3C);
      case AppDialogType.warning:
        return const Color(0xFFF39C12);
      case AppDialogType.info:
        return const Color(0xFF3498DB);
      case AppDialogType.loading:
        return const Color(0xFF95A5A6);
    }
  }

  Widget _getIconWidget() {
    if (widget.data.type == AppDialogType.loading) {
      return SizedBox(
        width: 32,
        height: 32,
        child: CircularProgressIndicator(
          strokeWidth: 3,
          color: const Color(0xFF95A5A6),
        ),
      );
    }
    return Icon(_getIcon(), color: _getColor(), size: 32);
  }

  IconData _getIcon() {
    switch (widget.data.type) {
      case AppDialogType.success:
        return Icons.check_circle;
      case AppDialogType.error:
        return Icons.error;
      case AppDialogType.warning:
        return Icons.warning_amber_rounded;
      case AppDialogType.info:
        return Icons.info;
      case AppDialogType.loading:
        return Icons.hourglass_empty;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor();
    return PopScope(
      canPop: true,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: _getIconWidget(),
              ),
              const SizedBox(height: 16),
              Text(
                widget.data.message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontFamily: 'Cairo',
                  color: Color(0xFF2C3E50),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
