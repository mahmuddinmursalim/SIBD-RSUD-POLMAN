import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import 'common.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 34),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: MaxContent(
        maxWidth: 1280,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 760;
            final identity = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppLogo(size: 30),
                const SizedBox(width: 14),
                Container(width: 1, height: 28, color: AppColors.border),
                const SizedBox(width: 14),
                Flexible(
                  child: Text(
                    'Sistem Informasi Bank Darah RSUD Polewali Mandar',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.muted,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            );

            const credit = Text(
              '© 2026 SIBD RSUD-POLMAN · Data demo',
              style: TextStyle(fontSize: 11, color: AppColors.muted),
            );

            if (compact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  identity,
                  const SizedBox(height: 12),
                  credit,
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: identity),
                credit,
              ],
            );
          },
        ),
      ),
    );
  }
}
