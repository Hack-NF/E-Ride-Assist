import 'package:material_ui/material_ui.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 72, this.showText = true});

  final double size;
  final bool showText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF4FC3F7), Color(0xFF0288D1)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(size * 0.28),
            boxShadow: const [
              BoxShadow(
                color: Color(0x334FC3F7),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Icon(Icons.electric_bike, color: Colors.white, size: size * 0.52),
        ),
        if (showText) ...[
          const SizedBox(height: 12),
          Text(
            'E-Ride Assist',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0D47A1),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Ride Smart • Charge Easy • Travel Green',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: const Color(0xFF4F7A99),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}
