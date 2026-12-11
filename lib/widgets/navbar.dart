import 'package:material_ui/material_ui.dart';

import '../core/auth_service.dart';
import '../core/data_store.dart';
import '../core/formatters.dart';
import '../core/navigation.dart';
import '../core/theme.dart';
import 'common.dart';

class AppNavBar extends StatelessWidget {
  const AppNavBar({
    super.key,
    required this.currentPage,
    required this.onSelectPage,
    required this.onSearch,
    required this.onOpenHit,
    required this.onMenu,
  });

  final AppPage currentPage;
  final ValueChanged<AppPage> onSelectPage;
  final ValueChanged<String> onSearch;
  final ValueChanged<SearchHit> onOpenHit;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;

    return Container(
      height: 72,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: MaxContent(
        maxWidth: 1280,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final showSearchField = width >= 1180;
            final showLinks = width >= 900;

            return Row(
              children: [
                InkWell(
                  onTap: () => onSelectPage(AppPage.dashboard),
                  borderRadius: BorderRadius.circular(12),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                    child: AppLogo(size: 38),
                  ),
                ),
                if (showLinks) ...[
                  const SizedBox(width: 26),
                  for (final page in const [
                    AppPage.dashboard,
                    AppPage.stock,
                    AppPage.donors,
                    AppPage.requests,
                  ]) ...[
                    _NavLink(
                      label: page.label,
                      active: currentPage == page,
                      onTap: () => onSelectPage(page),
                    ),
                    const SizedBox(width: 2),
                  ],
                ],
                const Spacer(),
                if (showSearchField)
                  _NavSearchField(
                    onSearch: onSearch,
                    onOpenHit: onOpenHit,
                  )
                else
                  IconButton(
                    tooltip: 'Cari data',
                    onPressed: () => _openSearchDialog(context, onSearch),
                    icon: const Icon(
                      Icons.search_rounded,
                      size: 21,
                      color: AppColors.inkSoft,
                    ),
                  ),
                const SizedBox(width: 2),
                _NotificationButton(
                  count: DataStore.instance.attentionTypes,
                  onPressed: () => _showNotifications(context),
                ),
                const SizedBox(width: 6),
                PopupMenuButton<String>(
                  tooltip: 'Menu akun',
                  position: PopupMenuPosition.under,
                  offset: const Offset(0, 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  onSelected: (value) async {
                    if (value == 'profil') {
                      _showProfileDialog(context);
                    } else if (value == 'keluar') {
                      await _confirmLogout(context);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem<String>(
                      enabled: false,
                      height: 64,
                      child: Row(
                        children: [
                          InitialsAvatar(
                            name: user?.name ?? 'Pengguna',
                            size: 38,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user?.name ?? 'Pengguna',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ink,
                                  ),
                                ),
                                Text(
                                  user?.email ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(),
                    const PopupMenuItem<String>(
                      value: 'profil',
                      height: 44,
                      child: _MenuItem(
                        icon: Icons.person_outline_rounded,
                        label: 'Profil Saya',
                      ),
                    ),
                    const PopupMenuItem<String>(
                      value: 'keluar',
                      height: 44,
                      child: _MenuItem(
                        icon: Icons.logout_rounded,
                        label: 'Keluar',
                        color: AppColors.red,
                      ),
                    ),
                  ],
                  child: showLinks
                      ? _UserChip(
                          name: user?.name ?? 'Pengguna',
                          role: user?.role ?? 'Petugas',
                          compact: width < 1240,
                        )
                      : Padding(
                          padding: const EdgeInsets.all(4),
                          child: InitialsAvatar(
                            name: user?.name ?? 'Pengguna',
                            size: 34,
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        hoverColor: AppColors.field,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          decoration: BoxDecoration(
            color: active ? AppColors.primarySoft : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? AppColors.primary : AppColors.inkSoft,
            ),
          ),
        ),
      ),
    );
  }
}

class _UserChip extends StatelessWidget {
  const _UserChip({
    required this.name,
    required this.role,
    required this.compact,
  });

  final String name;
  final String role;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(5, 4, 9, 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InitialsAvatar(name: name, size: 32),
          if (!compact) ...[
            const SizedBox(width: 9),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  firstNameOf(name),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                    height: 1.2,
                  ),
                ),
                Text(
                  role,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.muted,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(width: 4),
          const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 16,
            color: AppColors.muted,
          ),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.icon,
    required this.label,
    this.color = AppColors.inkSoft,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton({required this.count, required this.onPressed});

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: 'Notifikasi',
          onPressed: onPressed,
          icon: const Icon(
            Icons.notifications_none_rounded,
            size: 22,
            color: AppColors.inkSoft,
          ),
        ),
        if (count > 0)
          Positioned(
            right: 10,
            top: 9,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
            ),
          ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Pencarian pada navbar
// -----------------------------------------------------------------------------

class _NavSearchField extends StatefulWidget {
  const _NavSearchField({required this.onSearch, required this.onOpenHit});

  final ValueChanged<String> onSearch;
  final ValueChanged<SearchHit> onOpenHit;

  @override
  State<_NavSearchField> createState() => _NavSearchFieldState();
}

class _NavSearchFieldState extends State<_NavSearchField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();
  final LayerLink _link = LayerLink();
  final OverlayPortalController _portal = OverlayPortalController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
    _focus.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _focus.removeListener(_onFocusChanged);
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (!mounted) return;
    setState(() {});
    _syncOverlay();
  }

  void _onFocusChanged() {
    if (!mounted) return;
    _syncOverlay();
  }

  void _syncOverlay() {
    final shouldShow =
        _focus.hasFocus && _controller.text.trim().isNotEmpty;
    if (shouldShow) {
      if (!_portal.isShowing) _portal.show();
    } else if (_portal.isShowing) {
      _portal.hide();
    }
  }

  void _submit([String? value]) {
    final query = (value ?? _controller.text).trim();
    if (query.isEmpty) return;
    _portal.hide();
    _focus.unfocus();
    widget.onSearch(query);
  }

  void _openHit(SearchHit hit) {
    _portal.hide();
    _focus.unfocus();
    _controller.clear();
    widget.onOpenHit(hit);
  }

  @override
  Widget build(BuildContext context) {
    final hits = _controller.text.trim().isEmpty
        ? const <SearchHit>[]
        : DataStore.instance.search(_controller.text).take(5).toList();

    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: (overlayContext) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () {
                  _portal.hide();
                  _focus.unfocus();
                },
              ),
            ),
            CompositedTransformFollower(
              link: _link,
              showWhenUnlinked: false,
              targetAnchor: Alignment.bottomRight,
              followerAnchor: Alignment.topRight,
              offset: const Offset(0, 8),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  width: 360,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1A101828),
                        blurRadius: 30,
                        offset: Offset(0, 12),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                          child: Row(
                            children: [
                              const Text(
                                'HASIL TERATAS',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                  color: AppColors.muted,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '${hits.length} hasil',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (hits.isEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 8, 14, 18),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.search_off_rounded,
                                  size: 18,
                                  color: AppColors.muted,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Tidak ada hasil untuk '
                                    '“${_controller.text.trim()}”.',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          for (final hit in hits) _SuggestionTile(
                            hit: hit,
                            query: _controller.text,
                            onTap: () => _openHit(hit),
                          ),
                        const Divider(height: 1),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => _submit(),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Lihat semua hasil',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    'Tekan Enter',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                  Icon(
                                    Icons.keyboard_return_rounded,
                                    size: 13,
                                    color: AppColors.muted,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
      child: CompositedTransformTarget(
        link: _link,
        child: SizedBox(
          width: 280,
          child: TextField(
            controller: _controller,
            focusNode: _focus,
            onSubmitted: _submit,
            onTap: () {
              if (_controller.text.trim().isNotEmpty) {
                if (!_portal.isShowing) _portal.show();
              }
            },
            textInputAction: TextInputAction.search,
            style: const TextStyle(fontSize: 13, color: AppColors.ink),
            decoration: InputDecoration(
              hintText: 'Cari stok, pendonor, permintaan…',
              hintStyle: const TextStyle(fontSize: 12.5),
              isDense: true,
              filled: true,
              fillColor: AppColors.field,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 11,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 18,
                color: AppColors.muted,
              ),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Bersihkan',
                      onPressed: _controller.clear,
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: AppColors.muted,
                      ),
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(999),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(999),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(999),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.4,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({
    required this.hit,
    required this.query,
    required this.onTap,
  });

  final SearchHit hit;
  final String query;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = _categoryColor(hit.category);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        hoverColor: AppColors.field,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  _categoryIcon(hit.category),
                  size: 16,
                  color: color,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildHighlightedText(
                      hit.title,
                      query,
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      hit.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                hit.badge,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Color _categoryColor(SearchCategory category) => switch (category) {
      SearchCategory.stok => AppColors.primary,
      SearchCategory.pendonor => AppColors.green,
      SearchCategory.permintaan => AppColors.amber,
      SearchCategory.informasi => AppColors.blue,
    };

IconData _categoryIcon(SearchCategory category) => switch (category) {
      SearchCategory.stok => Icons.bloodtype_rounded,
      SearchCategory.pendonor => Icons.groups_rounded,
      SearchCategory.permintaan => Icons.assignment_rounded,
      SearchCategory.informasi => Icons.campaign_rounded,
    };

// -----------------------------------------------------------------------------
// Dialog bantu
// -----------------------------------------------------------------------------

Future<void> _openSearchDialog(
  BuildContext context,
  ValueChanged<String> onSearch,
) async {
  final query = await showDialog<String>(
    context: context,
    builder: (dialogContext) => const _QuickSearchDialog(),
  );
  if (query != null && query.trim().isNotEmpty) {
    onSearch(query.trim());
  }
}

class _QuickSearchDialog extends StatefulWidget {
  const _QuickSearchDialog();

  @override
  State<_QuickSearchDialog> createState() => _QuickSearchDialogState();
}

class _QuickSearchDialogState extends State<_QuickSearchDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context).pop(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Cari di SIBD'),
      content: SizedBox(
        width: 400,
        child: TextField(
          controller: _controller,
          autofocus: true,
          onSubmitted: (_) => _submit(),
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Stok, pendonor, permintaan…',
            prefixIcon: Icon(Icons.search_rounded, size: 20),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Cari')),
      ],
    );
  }
}

Future<void> _showNotifications(BuildContext context) {
  final data = DataStore.instance;
  final pendingCito = data.requests
      .where(
        (request) =>
            request.isActive && request.priority == RequestPriority.cito,
      )
      .length;
  final critical = data.stock
      .where((item) => item.status != StockStatus.aman)
      .toList();

  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Row(
        children: [
          const IconBadge(
            icon: Icons.notifications_active_rounded,
            color: AppColors.primary,
            background: AppColors.primarySoft,
            size: 38,
          ),
          const SizedBox(width: 10),
          const Expanded(child: Text('Notifikasi')),
          IconButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
      content: SizedBox(
        width: 430,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _NotificationRow(
              icon: Icons.warning_amber_rounded,
              color: AppColors.amber,
              title: '${critical.length} golongan perlu perhatian',
              subtitle:
                  '${data.criticalTypes} kritis • ${data.lowTypes} menipis. '
                  'Segera koordinasikan penambahan stok.',
              time: 'Hari ini',
            ),
            _NotificationRow(
              icon: Icons.bolt_rounded,
              color: AppColors.red,
              title: '$pendingCito permintaan cito aktif',
              subtitle:
                  'Permintaan prioritas cito menunggu diproses di Bank Darah.',
              time: '${data.citoRequests} aktif',
            ),
            _NotificationRow(
              icon: Icons.groups_rounded,
              color: AppColors.green,
              title: '${data.eligibleDonors} pendonor siap donor',
              subtitle:
                  'Pendonor memenuhi masa tunggu 60 hari dan dapat dijadwalkan.',
              time: 'Data demo',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Tutup'),
        ),
      ],
    ),
  );
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.time,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String time;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            time,
            style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

Future<void> _showProfileDialog(BuildContext context) {
  final user = AuthService.instance.currentUser;
  if (user == null) return Future.value();

  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Row(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: const Text('Profil Saya'),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  InitialsAvatar(name: user.name, size: 52),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        StatusPill(
                          label: user.role,
                          color: AppColors.primary,
                          background: AppColors.primarySoft,
                          dot: false,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Divider(),
              const SizedBox(height: 10),
              _ProfileRow(
                label: 'Email',
                value: user.email,
                icon: Icons.mail_outline_rounded,
              ),
              _ProfileRow(
                label: 'Nomor HP',
                value: user.phone,
                icon: Icons.phone_outlined,
              ),
              _ProfileRow(
                label: 'Unit kerja',
                value: user.unit,
                icon: Icons.apartment_rounded,
              ),
              _ProfileRow(
                label: 'Bergabung',
                value: formatFullDate(user.createdAt),
                icon: Icons.calendar_today_outlined,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Tutup'),
        ),
      ],
    ),
  );
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: AppColors.muted),
          const SizedBox(width: 10),
          SizedBox(
            width: 84,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.inkSoft,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _confirmLogout(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Keluar dari SIBD?'),
      content: const Text(
        'Anda perlu masuk kembali untuk mengakses data bank darah.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Keluar'),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  if (!context.mounted) return;

  final messenger = ScaffoldMessenger.of(context);
  await AuthService.instance.logout();
  messenger.showSnackBar(
    const SnackBar(content: Text('Anda telah keluar dari SIBD. Sampai jumpa!')),
  );
}
