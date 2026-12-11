import 'package:material_ui/material_ui.dart';

enum AppPage { dashboard, stock, donors, requests, search }

extension AppPageInfo on AppPage {
  String get label => switch (this) {
        AppPage.dashboard => 'Dashboard',
        AppPage.stock => 'Stok Darah',
        AppPage.donors => 'Pendonor',
        AppPage.requests => 'Permintaan',
        AppPage.search => 'Pencarian',
      };

  IconData get icon => switch (this) {
        AppPage.dashboard => Icons.space_dashboard_rounded,
        AppPage.stock => Icons.bloodtype_rounded,
        AppPage.donors => Icons.groups_rounded,
        AppPage.requests => Icons.assignment_rounded,
        AppPage.search => Icons.search_rounded,
      };
}
