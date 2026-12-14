import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../api/home/partner_api.dart';
import '../../../models/Partner/partner.dart';
import '../../../providers/language_provider.dart';

class PartnersSection extends StatefulWidget {
  const PartnersSection({super.key});

  @override
  State<PartnersSection> createState() => _PartnersSectionState();
}

class _PartnersSectionState extends State<PartnersSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  int _currentPartnerIndex = 0;
  int? _hoveredPartnerId;
  Timer? _autoRotateTimer;
  late PageController _pageController;

  final PartnerApi _api = PartnerApi();
  List<Partner> _partners = const [];
  bool _isLoading = true;
  String? _error;
  String? _lastFetchedLanguage;

  @override
  void initState() {
    super.initState();

    _pageController = PageController(viewportFraction: 0.85);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = Provider.of<LanguageProvider>(context).language;
    if (_lastFetchedLanguage != lang) {
      _lastFetchedLanguage = lang;
      _loadPartners(lang);
    }
  }

  Future<void> _loadPartners(String language) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final partners = await _api.fetchPartners(language: language);
      if (!mounted) return;
      setState(() {
        _partners = partners;
        _isLoading = false;
        _currentPartnerIndex = 0;
      });
      _startAutoRotate();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _retry() {
    final lang = _lastFetchedLanguage ?? 'en';
    _loadPartners(lang);
  }

  void _startAutoRotate() {
    _autoRotateTimer?.cancel();
    if (_partners.length <= 1) return;
    _autoRotateTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final next = (_currentPartnerIndex + 1) % _partners.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  Future<void> _openWebsite(String rawUrl) async {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return;

    final normalised = trimmed.contains('://') ? trimmed : 'https://$trimmed';

    Uri uri;
    try {
      uri = Uri.parse(normalised);
    } catch (_) {
      _showSnack('Invalid website URL');
      return;
    }

    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) _showSnack('Could not open website');
    } catch (e) {
      _showSnack('Could not open website: $e');
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _autoRotateTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Provider.of<LanguageProvider>(context).t;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF0F9F9), Color(0xFFE8F4F4)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 4,
              child: AnimatedContainer(
                duration: const Duration(seconds: 3),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF008080),
                      Color(0xFF70D3D3),
                      Color(0xFF008080),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeader(t),
                  const SizedBox(height: 30),
                  SizedBox(height: 420, child: _buildBody(t)),
                  if (!_isLoading && _error == null && _partners.isNotEmpty)
                    _buildDotIndicators(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(Map<String, String> t) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, size: 42, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              t['partnersLoadError'] ?? 'Could not load partners',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 6),
            Text(
              _error!,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _retry,
              icon: const Icon(Icons.refresh, size: 16),
              label: Text(t['retry'] ?? 'Retry'),
            ),
          ],
        ),
      );
    }
    if (_partners.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.handshake_outlined,
              size: 42,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 10),
            Text(
              t['partnersEmpty'] ?? 'No partners yet',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }
    return _buildPartnersCarousel(t);
  }

  Widget _buildHeader(Map<String, String> t) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ScaleTransition(
          scale: _pulseAnimation,
          child: Container(
            width: 70,
            height: 70,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF008080), Color(0xFF70D3D3)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x4D008080),
                  blurRadius: 30,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(Icons.handshake, color: Colors.white, size: 32),
          ),
        ),
        const SizedBox(height: 20),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF008080), Color(0xFF004D4D)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: Text(
            t['ourPartners'] ?? 'Our Partners',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          t['partnersSubtitle'] ??
              'Collaborating with leading organizations worldwide',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildPartnersCarousel(Map<String, String> t) {
    return PageView.builder(
      controller: _pageController,
      onPageChanged: (index) {
        setState(() => _currentPartnerIndex = index);
      },
      itemCount: _partners.length,
      physics: const BouncingScrollPhysics(),
      pageSnapping: true,
      itemBuilder: (context, index) {
        return _buildPartnerCard(_partners[index], t);
      },
    );
  }

  Widget _buildPartnerCard(Partner partner, Map<String, String> t) {
    final isHovered = _hoveredPartnerId == partner.id;

    final transform = Matrix4.identity()
      ..translateByDouble(0.0, isHovered ? -10.0 : 0.0, 0.0, 1.0)
      ..scaleByDouble(isHovered ? 1.02 : 1.0, isHovered ? 1.02 : 1.0, 1.0, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        transform: transform,
        child: MouseRegion(
          onEnter: (_) => setState(() => _hoveredPartnerId = partner.id),
          onExit: (_) => setState(() => _hoveredPartnerId = null),
          child: GestureDetector(
            onTap: () {},
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: isHovered
                        ? const Color(0x26008080)
                        : Colors.black.withValues(alpha: 0.08),
                    blurRadius: isHovered ? 50 : 25,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 180,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFF8F9FA), Colors.white],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border(
                          bottom: BorderSide(
                            color: Color(0x1A008080),
                            width: 1,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: _buildLogo(partner),
                      ),
                    ),
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              partner.name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF2C3E50),
                                height: 1.3,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if ((partner.type ?? '').isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0x1A008080),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  partner.type!,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF008080),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ],
                            if ((partner.description ?? '').isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Flexible(
                                child: Text(
                                  partner.description!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                    height: 1.5,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 3,
                                ),
                              ),
                            ],
                            if ((partner.website ?? '').isNotEmpty) ...[
                              const SizedBox(height: 15),
                              TextButton.icon(
                                onPressed: () => _openWebsite(partner.website!),
                                icon: const Icon(
                                  Icons.open_in_new,
                                  size: 14,
                                  color: Color(0xFF008080),
                                ),
                                label: Text(
                                  t['website'] ?? 'Visit Website',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF008080),
                                  ),
                                ),
                                style: TextButton.styleFrom(
                                  backgroundColor: const Color(0x0D008080),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                              ),
                            ],
                          ],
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
    );
  }

  Widget _buildLogo(Partner partner) {
    final url = partner.logo;
    if (url == null || url.isEmpty) {
      return Icon(Icons.business, size: 48, color: Colors.grey.shade400);
    }
    return Image.network(
      url,
      fit: BoxFit.contain,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const Center(
          child: SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) =>
          Icon(Icons.business, size: 48, color: Colors.grey.shade400),
    );
  }

  Widget _buildDotIndicators() {
    return Padding(
      padding: const EdgeInsets.only(top: 25),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          _partners.length,
          (index) => GestureDetector(
            onTap: () {
              _pageController.animateToPage(
                index,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: index == _currentPartnerIndex ? 28 : 10,
              height: 10,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: index == _currentPartnerIndex
                    ? const LinearGradient(
                        colors: [Color(0xFF008080), Color(0xFF70D3D3)],
                      )
                    : null,
                color: index == _currentPartnerIndex
                    ? null
                    : Colors.grey.shade300,
                boxShadow: index == _currentPartnerIndex
                    ? [
                        BoxShadow(
                          color: const Color(0xFF008080).withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
