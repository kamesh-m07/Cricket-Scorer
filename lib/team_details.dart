import 'package:cricket_scorer/player_details.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TeamDetails extends StatefulWidget {
  const TeamDetails({super.key});

  @override
  State<TeamDetails> createState() => _TeamDetailsState();
}

class _TeamDetailsState extends State<TeamDetails> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _focusNode = FocusNode();

  // Exact same state as original
  String tossWinner = 'Host';
  String tossDecision = 'Bat';
  int _overs = 20;

  TextEditingController hostTeamController = TextEditingController();
  TextEditingController visitorTeamController = TextEditingController();
  TextEditingController oversController = TextEditingController(text: '20');

  // Design tokens
  static const Color _red = Color(0xFFD32F2F);
  static const Color _redLight = Color(0xFFFFEBEE);
  static const Color _redMid = Color(0xFFEF5350);
  static const Color _surface = Color(0xFFF8F9FA);
  static const Color _cardBg = Colors.white;
  static const Color _textPrimary = Color(0xFF1A1A2E);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _blueAccent = Color(0xFF1565C0);
  static const Color _blueLight = Color(0xFFE3F2FD);

  late AnimationController _heroAnimController;
  late Animation<double> _heroFadeAnim;

  @override
  void initState() {
    super.initState();
    _heroAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _heroFadeAnim = CurvedAnimation(
      parent: _heroAnimController,
      curve: Curves.easeOut,
    );
    _heroAnimController.forward();
  }

  @override
  void dispose() {
    hostTeamController.dispose();
    visitorTeamController.dispose();
    oversController.dispose();
    _focusNode.dispose();
    _heroAnimController.dispose();
    super.dispose();
  }

  // Exact same navigation logic as original
  void _startMatch() {
    if (_formKey.currentState!.validate()) {
      int totalOvers = _overs;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => PlayersDetails(
            hostTeam: hostTeamController.text.trim(),
            visitorTeam: visitorTeamController.text.trim(),
            tossWinner: tossWinner,
            tossDecision: tossDecision,
            totalOvers: totalOvers,
            striker: "",
            nonstriker: "",
            bowler: "",
          ),
        ),
      );
    }
  }

  String get _matchFormat {
    if (_overs == 10) return 'T10';
    if (_overs == 20) return 'T20';
    if (_overs >= 50) return 'ODI';
    return '${_overs}OV';
  }

  Color get _formatBadgeColor {
    if (_overs == 10) return const Color(0xFF7B1FA2);
    if (_overs == 20) return const Color(0xFF00796B);
    if (_overs >= 50) return const Color(0xFF1565C0);
    return _red;
  }

  String get _hostDisplay =>
      hostTeamController.text.trim().isEmpty ? 'Host Team' : hostTeamController.text.trim();

  String get _visitorDisplay =>
      visitorTeamController.text.trim().isEmpty ? 'Visitor Team' : visitorTeamController.text.trim();

  String get _tossWinnerDisplay =>
      tossWinner == 'Host' ? _hostDisplay : _visitorDisplay;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: _surface,
        body: Column(
          children: [
            _buildTopAppBar(),
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      FadeTransition(
                        opacity: _heroFadeAnim,
                        child: _buildHeroCard(),
                      ),
                      const SizedBox(height: 16),
                      _buildTeamsCard(),
                      const SizedBox(height: 16),
                      _buildTossCard(),
                      const SizedBox(height: 16),
                      _buildMatchDetailsCard(),
                      const SizedBox(height: 16),
                      _buildPreviewCard(),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomSheet: _buildStartMatchButton(),
      ),
    );
  }

  Widget _buildTopAppBar() {
    return Container(
      color: Colors.white,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: Color(0xFFEEEEEE), width: 1),
            ),
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                color: _textPrimary,
                onPressed: () => Navigator.maybePop(context),
              ),
              const Expanded(
                child: Text(
                  'Cricket Scorer Pro',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _red,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.settings_outlined, size: 22),
                color: _textPrimary,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: _redLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.sports_cricket_rounded,
              color: _red,
              size: 32,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'New Match Setup',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: _red,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Configure your local or professional match',
            style: TextStyle(
              fontSize: 13,
              color: _textSecondary,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamsCard() {
    return _PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardHeader(
            icon: Icons.people_alt_rounded,
            label: 'Competing Teams',
          ),
          const SizedBox(height: 16),
          _buildTeamTextField(
            controller: hostTeamController,
            hint: 'Host Team Name',
            iconColor: _red,
            iconBg: _redLight,
            icon: Icons.home_rounded,
            validator: (v) => v!.trim().isEmpty ? 'Enter Host Team Name' : null,
          ),
          const SizedBox(height: 12),
          _buildTeamTextField(
            controller: visitorTeamController,
            hint: 'Visitor Team Name',
            iconColor: _blueAccent,
            iconBg: _blueLight,
            icon: Icons.flight_land_rounded,
            validator: (v) => v!.trim().isEmpty ? 'Enter Visitor Team Name' : null,
          ),
        ],
      ),
    );
  }

  Widget _buildTeamTextField({
    required TextEditingController controller,
    required String hint,
    required Color iconColor,
    required Color iconBg,
    required IconData icon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      onChanged: (_) => setState(() {}),
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: _textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: _textSecondary,
          fontWeight: FontWeight.w400,
          fontSize: 14,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.all(10),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 18),
          ),
        ),
        filled: true,
        fillColor: _surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _red, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildTossCard() {
    return _PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _CardHeader(icon: Icons.motion_photos_on_rounded, label: 'Toss Details'),
          const SizedBox(height: 16),
          // Toss winner label
          const Text(
            'TOSS WON BY?',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: _textSecondary,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          // Toss winner dropdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: tossWinner,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: _red),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                ),
                items: ['Host', 'Visitor'].map((v) {
                  return DropdownMenuItem(
                    value: v,
                    child: Text(v == 'Host' ? _hostDisplay : _visitorDisplay),
                  );
                }).toList(),
                onChanged: (v) => setState(() => tossWinner = v!),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'OPTED TO?',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: _textSecondary,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          // Bat / Bowl segmented buttons
          Row(
            children: [
              Expanded(
                child: _SegmentButton(
                  label: 'Bat',
                  icon: Icons.sports_cricket_rounded,
                  selected: tossDecision == 'Bat',
                  onTap: () => setState(() => tossDecision = 'Bat'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SegmentButton(
                  label: 'Bowl',
                  icon: Icons.sports_baseball_rounded,
                  selected: tossDecision == 'Bowl',
                  onTap: () => setState(() => tossDecision = 'Bowl'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMatchDetailsCard() {
    return _PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _CardHeader(icon: Icons.calendar_month_rounded, label: 'Match Details'),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _formatBadgeColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _matchFormat,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: _formatBadgeColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Center(
            child: Text(
              'TOTAL OVERS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: _textSecondary,
                letterSpacing: 1.1,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _OversButton(
                icon: Icons.remove_rounded,
                onTap: () {
                  if (_overs > 1) {
                    setState(() {
                      _overs--;
                      oversController.text = _overs.toString();
                    });
                    HapticFeedback.lightImpact();
                  }
                },
              ),
              const SizedBox(width: 28),
              Text(
                '$_overs',
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  color: _textPrimary,
                  height: 1,
                ),
              ),
              const SizedBox(width: 28),
              _OversButton(
                icon: Icons.add_rounded,
                filled: true,
                onTap: () {
                  if (_overs < 50) {
                    setState(() {
                      _overs++;
                      oversController.text = _overs.toString();
                    });
                    HapticFeedback.lightImpact();
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Hidden validator field
          TextFormField(
            controller: oversController,
            style: const TextStyle(fontSize: 16, height: 0),
            decoration: const InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
            validator: (value) {
              if (value!.isEmpty) return "Enter total overs";
              final n = int.tryParse(value);
              if (n == null || n <= 0) return "Enter a valid number of overs";
              if (n > 50) return "Maximum 50 overs allowed";
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _textPrimary,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _textPrimary.withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(color: _red, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              const Text(
                'SETUP PREVIEW',
                style: TextStyle(
                  color: Color(0xFF9CA3AF),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _hostDisplay,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'HOME',
                      style: TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'VS',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _visitorDisplay,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'AWAY',
                      style: TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: Color(0xFF374151), height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.access_time_rounded, size: 14, color: Color(0xFF9CA3AF)),
              const SizedBox(width: 6),
              Text(
                '$_overs Overs',
                style: const TextStyle(
                  color: Color(0xFFD1D5DB),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              const Icon(Icons.sports_cricket_rounded, size: 14, color: Color(0xFF9CA3AF)),
              const SizedBox(width: 6),
              Text(
                '$_tossWinnerDisplay elected to $tossDecision',
                style: const TextStyle(
                  color: Color(0xFFD1D5DB),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStartMatchButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: _red,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: _startMatch,
            icon: const Icon(Icons.sports_cricket_rounded, size: 20),
            label: const Text(
              'START MATCH',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Reusable widgets ──────────────────────────────────────────────────────────

class _PremiumCard extends StatelessWidget {
  final Widget child;
  const _PremiumCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _CardHeader extends StatelessWidget {
  final IconData icon;
  final String label;

  const _CardHeader({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFFD32F2F)),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A2E),
          ),
        ),
      ],
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  static const Color _red = Color(0xFFD32F2F);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 48,
        decoration: BoxDecoration(
          color: selected ? _red : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? _red : const Color(0xFFE5E7EB),
            width: 1.5,
          ),
          boxShadow: selected
              ? [BoxShadow(color: _red.withOpacity(0.25), blurRadius: 8, offset: const Offset(0, 3))]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? Colors.white : const Color(0xFF6B7280),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : const Color(0xFF6B7280),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OversButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  const _OversButton({
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  static const Color _red = Color(0xFFD32F2F);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: filled ? _red : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: filled ? _red : const Color(0xFFE5E7EB),
            width: 1.5,
          ),
          boxShadow: filled
              ? [BoxShadow(color: _red.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))]
              : [],
        ),
        child: Icon(
          icon,
          size: 22,
          color: filled ? Colors.white : _red,
        ),
      ),
    );
  }
}