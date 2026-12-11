import 'package:material_ui/material_ui.dart';

import '../core/auth_service.dart';
import '../core/data_store.dart';
import '../core/formatters.dart';
import '../core/navigation.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/hero_carousel.dart';
import '../widgets/info_dialog.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.onNavigate});

  final ValueChanged<AppPage> onNavigate;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DataStore.instance,
      builder: (context, _) {
        final data = DataStore.instance;
        final user = AuthService.instance.currentUser;
        final displayName = user == null ? 'Petugas' : firstNameOf(user.name);

        return Padding(
          padding: const EdgeInsets.only(top: 28, bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DashboardHeader(
                name: displayName,
                onNavigate: onNavigate,
              ),
              const SizedBox(height: 22),
              _StatsGrid(data: data),
              const SizedBox(height: 18),
              HeroCarousel(
                onAction: (action) {
                  onNavigate(
                    switch (action) {
                      HeroAction.donors => AppPage.donors,
                      HeroAction.stock => AppPage.stock,
                      HeroAction.request => AppPage.requests,
                    },
                  );
                },
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 980;
                  final stockCard = _StockOverviewCard(
                    data: data,
                    onOpen: () => onNavigate(AppPage.stock),
                  );
                  final requestCard = _RecentRequestsCard(
                    data: data,
                    onOpen: () => onNavigate(AppPage.requests),
                  );
                  if (!wide) {
                    return Column(
                      children: [
                        stockCard,
                        const SizedBox(height: 16),
                        requestCard,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: stockCard),
                      const SizedBox(width: 16),
                      Expanded(flex: 2, child: requestCard),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 980;
                  final donorCard = _ReadyDonorsCard(
                    data: data,
                    onOpen: () => onNavigate(AppPage.donors),
                  );
                  final infoCard = _InfoCard(data: data);
                  if (!wide) {
                    return Column(
                      children: [
                        donorCard,
                        const SizedBox(height: 16),
                        infoCard,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: donorCard),
                      const SizedBox(width: 16),
                      Expanded(child: infoCard),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.name, required this.onNavigate});

  final String name;
  final ValueChanged<AppPage> onNavigate;

  @override
  Widget build(BuildContext context) {
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Halo, $name',
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: AppColors.ink,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 13,
              color: AppColors.muted,
            ),
            const SizedBox(width: 6),
            Text(
              formatFullDate(DateTime.now()),
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          ],
        ),
      ],
    );

    final actions = Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        OutlinedButton.icon(
          onPressed: () => onNavigate(AppPage.stock),
          icon: const Icon(Icons.bloodtype_outlined, size: 17),
          label: const Text('Lihat Stok'),
        ),
        FilledButton.icon(
          onPressed: () => onNavigate(AppPage.requests),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Buat Permintaan'),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 720) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [heading, const SizedBox(height: 16), actions],
          );
        }
        return Row(
          children: [
            Expanded(child: heading),
            const SizedBox(width: 20),
            actions,
          ],
        );
      },
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.data});

  final DataStore data;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cardWidth = width >= 1020
            ? (width - 3 * 14) / 4
            : width >= 620
                ? (width - 14) / 2
                : width;

        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            SizedBox(
              width: cardWidth,
              child: StatCard(
                label: 'Total kantong darah',
                value: formatNumber(data.totalBags),
                icon: Icons.water_drop_rounded,
                color: AppColors.primary,
                background: AppColors.primarySoft,
                footer: 'Tersebar di ${DataStore.bloodTypes.length} golongan',
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: StatCard(
                label: 'Stok perlu perhatian',
                value: '${data.attentionTypes}',
                icon: Icons.error_outline_rounded,
                color: AppColors.amber,
                background: AppColors.amberSoft,
                footer: '${data.criticalTypes} kritis Â· ${data.lowTypes} menipis',
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: StatCard(
                label: 'Pendonor siap donor',
                value: '${data.eligibleDonors}',
                icon: Icons.groups_rounded,
                color: AppColors.green,
                background: AppColors.greenSoft,
                footer: 'Dari ${data.donors.length} pendonor terdaftar',
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: StatCard(
                label: 'Permintaan aktif',
                value: '${data.activeRequests}',
                icon: Icons.assignment_rounded,
                color: AppColors.blue,
                background: AppColors.blueSoft,
                footer: '${data.pendingRequests} menunggu Â· '
                    '${data.citoRequests} cito',
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StockOverviewCard extends StatelessWidget {
  const _StockOverviewCard({required this.data, required this.onOpen});

  final DataStore data;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Stok Darah',
            subtitle: 'Ringkasan kantong per golongan',
            trailing: TextButton(
              onPressed: onOpen,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Kelola'),
                  SizedBox(width: 2),
                  Icon(Icons.arrow_forward_rounded, size: 14),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _ComponentLegend(color: AppColors.primary, label: 'PRC'),
              _ComponentLegend(color: AppColors.amber, label: 'WB'),
              _ComponentLegend(color: AppColors.blue, label: 'TC'),
              _ComponentLegend(color: AppColors.green, label: 'FFP'),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 440 ? 4 : 2;
              final tileWidth =
                  (constraints.maxWidth - (columns - 1) * 10) / columns;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final item in data.stock)
                    SizedBox(
                      width: tileWidth,
                      child: _StockTile(item: item, onTap: onOpen),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ComponentLegend extends StatelessWidget {
  const _ComponentLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.muted),
        ),
      ],
    );
  }
}

class _StockTile extends StatelessWidget {
  const _StockTile({required this.item, required this.onTap});

  final StockItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (statusColor, _) = switch (item.status) {
      StockStatus.aman => (AppColors.green, AppColors.greenSoft),
      StockStatus.menipis => (AppColors.amber, AppColors.amberSoft),
      StockStatus.kritis => (AppColors.red, AppColors.redSoft),
    };

    return Material(
      color: AppColors.field,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        hoverColor: AppColors.primarySoft.withValues(alpha: 0.5),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    item.bloodType,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                      height: 1,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: statusColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                '${item.total} kantong',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 8),
              _ComponentBar(item: item),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComponentBar extends StatelessWidget {
  const _ComponentBar({required this.item});

  final StockItem item;

  @override
  Widget build(BuildContext context) {
    final segments = <(int, Color)>[
      (item.prc, AppColors.primary),
      (item.wb, AppColors.amber),
      (item.tc, AppColors.blue),
      (item.ffp, AppColors.green),
    ].where((segment) => segment.$1 > 0).toList();

    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: 6,
        child: Row(
          children: [
            if (segments.isEmpty)
              Expanded(child: Container(color: AppColors.border)),
            for (final segment in segments)
              Expanded(
                flex: segment.$1,
                child: Container(color: segment.$2),
              ),
          ],
        ),
      ),
    );
  }
}

class _RecentRequestsCard extends StatelessWidget {
  const _RecentRequestsCard({required this.data, required this.onOpen});

  final DataStore data;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final requests = data.requests.take(4).toList();

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Permintaan Terbaru',
            subtitle: '${data.activeRequests} permintaan aktif',
            trailing: TextButton(
              onPressed: onOpen,
              child: const Text('Lihat semua'),
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < requests.length; i++) ...[
            _RecentRequestRow(
              request: requests[i],
              onTap: onOpen,
            ),
            if (i != requests.length - 1)
              const Divider(height: 1, color: AppColors.borderSoft),
          ],
        ],
      ),
    );
  }
}

class _RecentRequestRow extends StatelessWidget {
  const _RecentRequestRow({required this.request, required this.onTap});

  final BloodRequest request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = switch (request.priority) {
      RequestPriority.cito => AppColors.red,
      RequestPriority.urgent => AppColors.amber,
      RequestPriority.normal => AppColors.blue,
    };

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        hoverColor: AppColors.field,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  request.priority == RequestPriority.cito
                      ? Icons.bolt_rounded
                      : Icons.assignment_outlined,
                  size: 17,
                  color: accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${request.component} ${request.bloodType} Â· '
                      '${request.bags} kantong',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${request.patient} Â· ${request.room}',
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
              const SizedBox(width: 8),
              RequestStatusPill(status: request.status),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReadyDonorsCard extends StatelessWidget {
  const _ReadyDonorsCard({required this.data, required this.onOpen});

  final DataStore data;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final donors =
        data.donors.where((donor) => donor.isEligible).take(4).toList();

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Pendonor Siap Donor',
            subtitle: '${data.eligibleDonors} pendonor memenuhi masa tunggu',
            trailing: TextButton(
              onPressed: onOpen,
              child: const Text('Lihat semua'),
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < donors.length; i++) ...[
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onOpen,
                borderRadius: BorderRadius.circular(10),
                hoverColor: AppColors.field,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                  child: Row(
                    children: [
                      InitialsAvatar(
                        name: donors[i].name,
                        size: 34,
                        color: AppColors.green,
                        background: AppColors.greenSoft,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              donors[i].name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${donors[i].city} Â· Donor ke-'
                              '${donors[i].totalDonations}',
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
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          donors[i].bloodType,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (i != donors.length - 1)
              const Divider(height: 1, color: AppColors.borderSoft),
          ],
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.data});

  final DataStore data;

  @override
  Widget build(BuildContext context) {
    final infos = data.infos.take(3).toList();

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Informasi & Pengumuman',
            subtitle: 'Kabar terbaru dari Bank Darah',
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < infos.length; i++) ...[
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => showInfoDialog(context, infos[i]),
                borderRadius: BorderRadius.circular(10),
                hoverColor: AppColors.field,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 9, horizontal: 2),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppColors.blueSoft,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Icon(
                          Icons.campaign_outlined,
                          size: 17,
                          color: AppColors.blue,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              infos[i].title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.4,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${infos[i].tag} Â· ${formatDate(infos[i].date)}',
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 17,
                        color: AppColors.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (i != infos.length - 1)
              const Divider(height: 1, color: AppColors.borderSoft),
          ],
        ],
      ),
    );
  }
}
