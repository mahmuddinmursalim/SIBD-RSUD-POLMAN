import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/data_store.dart';
import '../core/formatters.dart';

enum HeroAction { donors, stock, request }

class _HeroSlide {
  const _HeroSlide({
    required this.tag,
    required this.title,
    required this.description,
    required this.cta,
    required this.icon,
    required this.colors,
    required this.accent,
    required this.action,
    required this.metaLabel,
    required this.metaValue,
  });

  final String tag;
  final String title;
  final String description;
  final String cta;
  final IconData icon;
  final List<Color> colors;
  final Color accent;
  final HeroAction action;
  final String metaLabel;
  final String metaValue;
}

const _slides = [
  _HeroSlide(
    tag: 'Program Donor',
    title: 'Setetes darahmu, nyawa bagi mereka.',
    description:
        'Jadwalkan donor rutin di Bank Darah RSUD Polman dan bantu jaga '
        'ketersediaan stok untuk seluruh ruang perawatan.',
    cta: 'Jadwalkan Donor',
    icon: Icons.volunteer_activism_rounded,
    colors: [Color(0xFF5E0710), Color(0xFFB0121E), Color(0xFFE04A54)],
    accent: Color(0xFF6E0911),
    action: HeroAction.donors,
    metaLabel: 'Layanan donor',
    metaValue: 'Setiap hari',
  ),
  _HeroSlide(
    tag: 'Ketersediaan Stok',
    title: 'Pantau stok darah secara real-time.',
    description:
        'Data kantong darah per golongan dan komponen selalu diperbarui, '
        'lengkap dengan peringatan stok menipis dan kritis.',
    cta: 'Lihat Stok Darah',
    icon: Icons.bloodtype_rounded,
    colors: [Color(0xFF0B1220), Color(0xFF1D2939), Color(0xFF3B4A5F)],
    accent: Color(0xFF0B1220),
    action: HeroAction.stock,
    metaLabel: 'Golongan darah',
    metaValue: '8 tipe',
  ),
  _HeroSlide(
    tag: 'Layanan 24 Jam',
    title: 'Permintaan cito, respons lebih cepat.',
    description:
        'Ajukan permintaan darah mendesak dari IGD, ICU, atau kamar operasi '
        'dan pantau statusnya sampai kantong darah diterima.',
    cta: 'Buat Permintaan',
    icon: Icons.emergency_rounded,
    colors: [Color(0xFF053B2E), Color(0xFF0F766E), Color(0xFF14A38F)],
    accent: Color(0xFF065045),
    action: HeroAction.request,
    metaLabel: 'Respons cito',
    metaValue: '< 15 menit',
  ),
];

class HeroCarousel extends StatefulWidget {
  const HeroCarousel({super.key, required this.onAction});

  final ValueChanged<HeroAction> onAction;

  @override
  State<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<HeroCarousel> {
  final PageController _controller = PageController();
  Timer? _timer;
  int _index = 0;
  bool _hovering = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (!mounted || _hovering || !_controller.hasClients) return;
      _controller.animateToPage(
        (_index + 1) % _slides.length,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (!_controller.hasClients) return;
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final compact = width < 640;
        final showArt = width >= 860;
        final height = width < 520 ? 390.0 : 336.0;

        return MouseRegion(
          onEnter: (_) => _hovering = true,
          onExit: (_) => _hovering = false,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: SizedBox(
              height: height,
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _controller,
                    padEnds: false,
                    itemCount: _slides.length,
                    onPageChanged: (index) => setState(() => _index = index),
                    itemBuilder: (context, index) => _SlideView(
                      slide: _slides[index],
                      compact: compact,
                      showArt: showArt,
                      onAction: widget.onAction,
                    ),
                  ),
                  Positioned(
                    left: compact ? 20 : 30,
                    right: compact ? 20 : 30,
                    bottom: 16,
                    child: Row(
                      children: [
                        for (var i = 0; i < _slides.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: GestureDetector(
                              onTap: () => _goTo(i),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                width: i == _index ? 24 : 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: i == _index
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.35),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                            ),
                          ),
                        const Spacer(),
                        if (!compact)
                          Row(
                            children: [
                              const Icon(
                                Icons.autorenew_rounded,
                                size: 13,
                                color: Colors.white70,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'Diperbarui otomatis',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.white.withValues(alpha: 0.7),
                                ),
                              ),
                              const SizedBox(width: 14),
                              _ArrowButton(
                                icon: Icons.arrow_back_rounded,
                                onTap: () => _goTo(
                                  (_index - 1 + _slides.length) %
                                      _slides.length,
                                ),
                              ),
                              const SizedBox(width: 7),
                              _ArrowButton(
                                icon: Icons.arrow_forward_rounded,
                                onTap: () =>
                                    _goTo((_index + 1) % _slides.length),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView({
    required this.slide,
    required this.compact,
    required this.showArt,
    required this.onAction,
  });

  final _HeroSlide slide;
  final bool compact;
  final bool showArt;
  final ValueChanged<HeroAction> onAction;

  @override
  Widget build(BuildContext context) {
    final data = DataStore.instance;
    final stat = switch (slide.action) {
      HeroAction.donors => (
          'Pendonor siap',
          '${data.eligibleDonors} orang',
          Icons.groups_rounded,
        ),
      HeroAction.stock => (
          'Total kantong',
          '${formatNumber(data.totalBags)} kantong',
          Icons.water_drop_rounded,
        ),
      HeroAction.request => (
          'Permintaan cito',
          '${data.citoRequests} aktif',
          Icons.bolt_rounded,
        ),
    };

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: slide.colors,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -70,
            top: -110,
            child: _DecorativeCircle(size: 300, opacity: 0.07),
          ),
          Positioned(
            right: 170,
            bottom: -130,
            child: _DecorativeCircle(size: 280, opacity: 0.05),
          ),
          Positioned(
            right: 24,
            top: 18,
            child: Icon(
              slide.icon,
              size: 190,
              color: Colors.white.withValues(alpha: 0.055),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              compact ? 22 : 30,
              compact ? 22 : 28,
              compact ? 22 : 30,
              48,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(slide.icon, size: 12, color: Colors.white),
                            const SizedBox(width: 6),
                            Text(
                              slide.tag.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.9,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: compact ? 14 : 16),
                      Text(
                        slide.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: compact ? 24 : 31,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.7,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 540),
                        child: Text(
                          slide.description,
                          maxLines: compact ? 3 : 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: compact ? 13 : 13.5,
                            height: 1.6,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      FilledButton(
                        onPressed: () => onAction(slide.action),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: slide.accent,
                          minimumSize: const Size(0, 46),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(slide.cta),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded, size: 17),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (showArt) ...[
                  const SizedBox(width: 24),
                  SizedBox(
                    width: 250,
                    height: 190,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          right: 10,
                          top: 0,
                          child: Container(
                            width: 168,
                            height: 168,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.08),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.14),
                              ),
                            ),
                            child: Center(
                              child: Icon(
                                slide.icon,
                                size: 74,
                                color: Colors.white.withValues(alpha: 0.92),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          bottom: 0,
                          child: _GlassStat(
                            icon: stat.$3,
                            label: stat.$1,
                            value: stat.$2,
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 38,
                          child: _GlassStat(
                            icon: Icons.verified_rounded,
                            label: slide.metaLabel,
                            value: slide.metaValue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassStat extends StatelessWidget {
  const _GlassStat({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DecorativeCircle extends StatelessWidget {
  const _DecorativeCircle({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 30,
          height: 30,
          child: Icon(icon, size: 17, color: Colors.white),
        ),
      ),
    );
  }
}
