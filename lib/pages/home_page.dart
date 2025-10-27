import 'package:flutter/material.dart';
import 'trip_details_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _blue = Color(0xFF3D64F4);
  static const _bg = Color(0xFFF6F7FB);
  static const _accent = Color(0xFF8B5CF6);
  static const double _kBarH = 60; // ارتفاع الـ bottom bar

  final _searchCtrl = TextEditingController();

  late final List<_Trip> _allTrips = [
    _Trip(
      title: 'From Port Rashid to Dubai Mall',
      subtitle:
      'Enjoy a comfortable transfer from Port Rashid to the iconic Dubai Mall...',
      price: 365,
      imagePath: 'assets/images/image1home.png',
    ),
    _Trip(
      title: 'From Dubai Mall to Port Rashid',
      subtitle:
      'Enjoy a smooth ride from Dubai Mall back to Port Rashid conveniently...',
      price: 365,
      imagePath: 'assets/images/image1home.png',
    ),
    _Trip(
      title: 'Round Trip (Dubai Mall ↔ Port Rashid)',
      subtitle:
      'Experience both ways comfortably with our round trip service...',
      price: 699,
      imagePath: 'assets/images/image1home.png',
    ),
  ];

  late List<_Trip> _visibleTrips = [];

  @override
  void initState() {
    super.initState();
    _visibleTrips = List.from(_allTrips);
  }

  String _norm(String s) {
    var x = s.toLowerCase();
    x = x.replaceAll(RegExp(r'[^a-z0-9\s]'), ' ');
    x = x.replaceAll(RegExp(r'\s+'), ' ').trim();
    return x;
  }

  void _applySearch(String raw) {
    final q = _norm(raw);
    if (q.isEmpty) {
      setState(() => _visibleTrips = List.from(_allTrips));
      return;
    }

    final has = (String token) => q.contains(token);

    final isRound = has('round');
    final isPort = has('port') || has('rash') || has('rashid');
    final isDubai = has('dubai') || has('mall');

    List<_Trip> result = [];
    if (isRound) {
      result = [_allTrips[2]];
    } else if (isPort && isDubai) {
      result = [_allTrips[0], _allTrips[1]];
    } else if (isPort) {
      result = [_allTrips[0]];
    } else if (isDubai) {
      result = [_allTrips[1]];
    } else {
      result = [];
    }

    setState(() => _visibleTrips = result);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final txt = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Location',
                              style: txt.bodyMedium!.copyWith(
                                color: const Color(0xFF9CA3AF),
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: const [
                                Icon(Icons.location_on_rounded,
                                    size: 18, color: Colors.black54),
                                SizedBox(width: 4),
                                Text('Dubai, UAE',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16)),
                                SizedBox(width: 4),
                                Icon(Icons.expand_more, size: 18),
                              ],
                            ),
                          ],
                        ),
                        const Spacer(),
                        _iconBox(
                            child:
                            const Icon(Icons.notifications_none_rounded)),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: Column(
                        children: [
                          Text('Discover the Magic of',
                              style: txt.titleLarge!.copyWith(
                                  letterSpacing: .2, color: Colors.black87)),
                          const SizedBox(height: 2),
                          ShaderMask(
                            shaderCallback: (rect) =>
                                const LinearGradient(colors: [_blue, _accent])
                                    .createShader(rect),
                            child: const Text(
                              'Dubai',
                              style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: const [
                        _InfoChip(icon: Icons.place, label: 'Dubai,UAE'),
                        SizedBox(width: 12),
                        _InfoChip(icon: Icons.tour, label: '12 Amazing Tours'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 48,
                      child: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _searchCtrl,
                        builder: (context, value, _) {
                          return TextField(
                            controller: _searchCtrl,
                            textInputAction: TextInputAction.search,
                            onChanged: _applySearch,
                            onSubmitted: _applySearch,
                            decoration: InputDecoration(
                              hintText: 'Search e.g. “port”, “dubai”, “round”',
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: value.text.isNotEmpty
                                  ? IconButton(
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  _applySearch('');
                                },
                              )
                                  : null,
                              filled: true,
                              fillColor: Colors.white,
                              enabledBorder: _border(),
                              focusedBorder:
                              _border(color: _blue, width: 1.2),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text('Available Tours',
                        style: txt.titleMedium!.copyWith(
                            fontWeight: FontWeight.w700, fontSize: 17)),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
            if (_visibleTrips.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: ShaderMask(
                    shaderCallback: (rect) => const LinearGradient(
                        colors: [Color(0xFF6D28D9), Color(0xFFFF8A00)])
                        .createShader(rect),
                    child: const Text(
                      '“No trips available”',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white),
                    ),
                  ),
                ),
              )
            else
              SliverList.builder(
                itemCount: _visibleTrips.length,
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                  child: _TripCard(trip: _visibleTrips[i]),
                ),
              ),

            // 🔹 مساحة إضافية علشان ما يتغطاش المحتوى
            SliverToBoxAdapter(
              child: SizedBox(height: _kBarH + 24 + bottomInset),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const _BottomBar(currentIndex: 0),
    );
  }

  static OutlineInputBorder _border(
      {Color color = const Color(0xFFE5E7EB), double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  static Widget _iconBox({required Widget child}) {
    return Container(
      height: 36,
      width: 36,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(.06),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Center(child: child),
    );
  }
}

class _Trip {
  final String title;
  final String subtitle;
  final String imagePath;
  final int price;
  _Trip(
      {required this.title,
        required this.subtitle,
        required this.imagePath,
        required this.price});
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip});
  final _Trip trip;

  @override
  Widget build(BuildContext context) {
    final txt = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(.05),
              blurRadius: 12,
              offset: const Offset(0, 6))
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 120,
                    height: 84,
                    child: Image.asset(trip.imagePath, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trip.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: txt.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF111827))),
                      const SizedBox(height: 4),
                      Text(trip.subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: txt.bodyMedium?.copyWith(
                              color: const Color(0xFF6B7280), height: 1.2)),
                      const SizedBox(height: 6),
                      Text('AED ${trip.price} per person',
                          style: txt.titleMedium?.copyWith(
                              color: const Color(0xFF111827),
                              fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TripDetailsPage(
                        title: trip.title, imagePath: trip.imagePath),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3D64F4),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text('View Details',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: Colors.black87),
            const SizedBox(width: 6),
            Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.currentIndex});
  final int currentIndex;
  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF3D64F4);
    final bottom = MediaQuery.of(context).padding.bottom;
    return SafeArea(
      top: false,
      minimum: EdgeInsets.fromLTRB(16, 0, 16, bottom > 0 ? 8 : 12),
      child: Container(
        height: _HomePageState._kBarH,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.06),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              _NavItem(icon: Icons.home_rounded, label: 'Home', selected: true),
              _NavItem(icon: Icons.map_rounded, label: ''),
              _NavItem(icon: Icons.info_outline_rounded, label: ''),
              _NavItem(icon: Icons.person_rounded, label: ''),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem(
      {required this.icon, required this.label, this.selected = false});
  final IconData icon;
  final String label;
  final bool selected;
  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF3D64F4);
    return Expanded(
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
              horizontal: selected ? 12 : 0, vertical: selected ? 8 : 0),
          decoration: BoxDecoration(
              color: selected ? blue : Colors.transparent,
              borderRadius: BorderRadius.circular(28)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon,
                  color: selected ? Colors.white : Colors.black54, size: 22),
              if (selected) ...[
                const SizedBox(width: 6),
                const Text('Home',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
