import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/agency.dart';
import '../../services/db_service.dart';
import '../../state/session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/ui.dart';
import 'agency_detail_screen.dart';

const serviceIcons = <String, IconData>{
  'vip_squad': Icons.star_border_rounded,
  'bouncers': Icons.door_front_door_outlined,
  'gun_squad': Icons.gpp_good_outlined,
  'personal_security': Icons.person_pin_outlined,
  'home_security': Icons.home_outlined,
  'bodyguards': Icons.shield_outlined,
  'corporate_security': Icons.business_outlined,
  'gate_security': Icons.fence_outlined,
};

/// Pick a service, then browse approved agencies that offer it.
class ExploreScreen extends StatefulWidget {
  /// Service to preselect, e.g. when looking for another agency.
  final String? initialService;
  const ExploreScreen({super.key, this.initialService});
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late final Stream<List<Agency>> _stream = DbService.instance
      .approvedAgencies();
  late String _service = serviceLabels.containsKey(widget.initialService)
      ? widget.initialService!
      : serviceLabels.keys.first;
  String _query = '';
  final _serviceScroll = ScrollController();

  /// Sized so that 3.4 cards fit: the cut-off card shows there are more.
  double get _chipWidth =>
      ((MediaQuery.sizeOf(context).width - 50) / 3.4).clamp(88.0, 130.0);

  @override
  void initState() {
    super.initState();
    // Bring a preselected service into view.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_serviceScroll.hasClients) return;
      final index = serviceLabels.keys.toList().indexOf(_service);
      _serviceScroll.jumpTo(
        math.min(
          index * (_chipWidth + 10),
          _serviceScroll.position.maxScrollExtent,
        ),
      );
    });
  }

  @override
  void dispose() {
    _serviceScroll.dispose();
    super.dispose();
  }

  /// Scrolls on by one card, and back to the start from the end.
  void _showMoreServices() {
    if (!_serviceScroll.hasClients) return;
    final p = _serviceScroll.position;
    final target = p.pixels >= p.maxScrollExtent - 4
        ? 0.0
        : math.min(p.pixels + _chipWidth + 10, p.maxScrollExtent);
    _serviceScroll.animateTo(
      target,
      duration: Motion.medium,
      curve: Motion.curve,
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final first = session.user?.name.split(' ').first ?? '';
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: FadeSlideIn(
                  child: PageTitle(
                    brand: true,
                    eyebrow: first.isEmpty ? 'Welcome' : 'Hi, $first',
                    title: 'What do you need covered?',
                    subtitle:
                        'Choose a service and we\'ll show trusted agencies ready to help.',
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 12, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Services',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    TextButton(
                      onPressed: _showMoreServices,
                      style: TextButton.styleFrom(
                        foregroundColor: HavenColors.muted,
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Swipe for more'),
                          SizedBox(width: 8),
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: HavenColors.ink,
                            child: Icon(
                              Icons.chevron_right_rounded,
                              size: 20,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 96,
                child: ListView.separated(
                  controller: _serviceScroll,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: serviceLabels.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (_, i) {
                    final key = serviceLabels.keys.elementAt(i);
                    return FadeSlideIn(
                      index: i,
                      child: _ServiceChip(
                        width: _chipWidth,
                        icon: serviceIcons[key]!,
                        label: serviceLabels[key]!,
                        selected: key == _service,
                        onTap: () => setState(() => _service = key),
                      ),
                    );
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    hintText: 'Search by agency name or city',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
              ),
            ),
            StreamBuilder<List<Agency>>(
              stream: _stream,
              builder: (context, snap) {
                if (snap.hasError) {
                  debugPrint('Explore: failed to load agencies: ${snap.error}');
                  return const SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      icon: Icons.cloud_off_outlined,
                      title: 'We couldn\'t load agencies',
                      message:
                          'Please check your connection and try again in a moment.',
                    ),
                  );
                }
                if (!snap.hasData) {
                  return const SliverToBoxAdapter(
                    child: SkeletonList(count: 3, height: 130),
                  );
                }
                final list = snap.data!
                    .where((a) => a.offers(_service) && a.matches(_query))
                    .toList();
                if (list.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      icon: serviceIcons[_service]!,
                      title: _query.isEmpty
                          ? 'No agencies for ${serviceLabel(_service)} yet'
                          : 'No matches for "$_query"',
                      message: _query.isEmpty
                          ? 'New agencies join GuardLink regularly. Try another service in the meantime.'
                          : 'Try a different name or city.',
                    ),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  sliver: SliverList.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => FadeSlideIn(
                      key: ValueKey('${_service}_${list[i].id}'),
                      index: i,
                      child: AgencyCard(agency: list[i], service: _service),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final double width;
  const _ServiceChip({
    required this.width,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      child: AnimatedContainer(
        duration: Motion.medium,
        curve: Motion.curve,
        width: width,
        decoration: BoxDecoration(
          color: selected ? HavenColors.sage : HavenColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? HavenColors.sage : HavenColors.border,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(8),
              // Fades the icon and name to orange along with the card.
              child: TweenAnimationBuilder<Color?>(
                tween: ColorTween(
                  end: selected ? HavenColors.amber : HavenColors.ink,
                ),
                duration: Motion.medium,
                curve: Motion.curve,
                builder: (_, color, _) => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: color, size: 24),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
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

class AgencyCard extends StatelessWidget {
  final Agency agency;
  final String service;
  const AgencyCard({super.key, required this.agency, required this.service});

  @override
  Widget build(BuildContext context) {
    final session = context.read<Session>();
    final a = agency;
    final s = a.services[service];
    return Pressable(
      child: Surface(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                AgencyDetailScreen(agencyId: a.id, initialService: service),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Avatar(
              url: a.logoUrl.isEmpty ? null : a.logoUrl,
              name: a.name,
              radius: 28,
              square: true,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          a.name,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      if (a.verified) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.verified_rounded,
                          size: 16,
                          color: HavenColors.sage,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (a.city.isNotEmpty) a.city,
                      if (a.yearsExperience > 0) '${a.yearsExperience} yrs',
                    ].join(' · '),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      RatingStars(a.rating, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        a.reviewCount == 0
                            ? 'New'
                            : '${a.rating.toStringAsFixed(1)} (${a.reviewCount})',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const Spacer(),
                      if (s != null && s.hourlyRate > 0)
                        Text(
                          'from ${session.money(s.hourlyRate)}/h',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
