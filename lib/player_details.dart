import 'package:cricket_scorer/score_card.dart';
import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────
//  Design tokens
// ─────────────────────────────────────────────────────────────
const Color _primaryRed   = Color(0xFFD71920);
const Color _redDark      = Color(0xFFB00020);
const Color _redLight     = Color(0xFFE53935);
const Color _cardGrey     = Color(0xFFF1F1F1);
const Color _background   = Color(0xFFFAFAFA);
const Color _textPrimary  = Color(0xFF111111);
const Color _textSecondary= Color(0xFF888888);
const Color _green        = Color(0xFF2E7D32);
const Color _greenLight   = Color(0xFFE8F5E9);
const Color _darkCard     = Color(0xFF1E2025);
const Color _dividerColor = Color(0xFFDDDDDD);

// ─────────────────────────────────────────────────────────────
//  PlayersDetails widget
// ─────────────────────────────────────────────────────────────
class PlayersDetails extends StatefulWidget {
  final String hostTeam;
  final String visitorTeam;
  final String tossWinner;
  final String tossDecision;
  final int totalOvers;
  final String striker;
  final String nonstriker;
  final String bowler;
  final bool isSecondInnings;
  final int target;
  final int firstInningsScore;
  final int firstInningsWickets;
  final String firstInningsOvers;

  const PlayersDetails({
    super.key,
    required this.hostTeam,
    required this.visitorTeam,
    required this.tossWinner,
    required this.tossDecision,
    required this.totalOvers,
    required this.striker,
    required this.nonstriker,
    required this.bowler,
    this.isSecondInnings = false,
    this.target = 0,
    this.firstInningsScore = 0,
    this.firstInningsWickets = 0,
    this.firstInningsOvers = '0.0',
  });

  @override
  State<PlayersDetails> createState() => _PlayersDetailsState();
}

class _PlayersDetailsState extends State<PlayersDetails> {
  // ── Controllers & form key (identical to original) ───────────
  final _formKey       = GlobalKey<FormState>();
  final _strikerCtrl   = TextEditingController();
  final _nonStrikerCtrl= TextEditingController();
  final _bowlerCtrl    = TextEditingController();

  @override
  void dispose() {
    _strikerCtrl.dispose();
    _nonStrikerCtrl.dispose();
    _bowlerCtrl.dispose();
    super.dispose();
  }

  // ── Navigation (identical to original) ───────────────────────
  void _startMatch() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ScoreCard(
            hostTeam        : widget.hostTeam,
            visitorTeam     : widget.visitorTeam,
            tossWinner      : widget.tossWinner,
            tossDecision    : widget.tossDecision,
            totalOvers      : widget.totalOvers,
            striker         : _strikerCtrl.text.trim(),
            nonstriker      : _nonStrikerCtrl.text.trim(),
            bowler          : _bowlerCtrl.text.trim(),
            isSecondInnings : widget.isSecondInnings,
            target          : widget.target,
            firstInningsScore  : widget.firstInningsScore,
            firstInningsWickets: widget.firstInningsWickets,
            firstInningsOvers  : widget.firstInningsOvers,
          ),
        ),
      );
    }
  }

  // ── Helpers ──────────────────────────────────────────────────
  String get _tossWinnerName =>
      widget.tossWinner == 'Host' ? widget.hostTeam : widget.visitorTeam;

  String get _tossMessage =>
      '$_tossWinnerName won the toss & elected to ${widget.tossDecision}';

  String get _matchFormat {
    if (widget.totalOvers == 10) return 'T10';
    if (widget.totalOvers == 20) return 'T20';
    if (widget.totalOvers >= 50) return 'ODI';
    return '${widget.totalOvers} OV';
  }

  // ─────────────────────────────────────────────────────────────
  //  BUILD
  // ─────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final sw = mq.size.width;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: _background,
        body: Column(
          children: [
            _buildAppBar(mq),
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    sw * 0.05, 20, sw * 0.05, 110),
                  child: Column(
                    children: [
                      _buildMatchInfoCard(sw),
                      const SizedBox(height: 20),
                      _buildLineupCard(sw),
                      const SizedBox(height: 20),
                      _buildSummaryCard(sw),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomSheet: _buildStartButton(sw, mq),
      ),
    );
  }

  // ── App Bar ──────────────────────────────────────────────────
  Widget _buildAppBar(MediaQueryData mq) {
    return Container(
      height: 100 + mq.padding.top,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_redDark, _redLight],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            IconButton(
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(Icons.arrow_back,
                  color: Colors.white, size: 24),
            ),
            const Expanded(
              child: Text(
                'Select Opening Players',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            // Spacer to balance the back arrow
            const SizedBox(width: 48),
          ],
        ),
      ),
    );
  }

  // ── Match Info Card ──────────────────────────────────────────
  Widget _buildMatchInfoCard(double sw) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _cardGrey,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: championship label + overs badge
          Row(
            children: [
              const Icon(Icons.stadium_outlined,
                  size: 18, color: _primaryRed),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'MAIN CHAMPIONSHIP',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _textSecondary,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _greenLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _green.withOpacity(0.3)),
                ),
                child: Text(
                  '${widget.totalOvers} OVERS',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: _green,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Row 2: team names
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Host
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.hostTeam,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: _textPrimary,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Host Team',
                      style: TextStyle(
                        fontSize: 11,
                        color: _textSecondary,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
              // VS
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  'VS',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: _primaryRed,
                    letterSpacing: 1,
                  ),
                ),
              ),
              // Visitor
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      widget.visitorTeam,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: _textPrimary,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Visitor Team',
                      style: TextStyle(
                        fontSize: 11,
                        color: _textSecondary,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: _dividerColor, height: 1),
          const SizedBox(height: 12),
          // Toss line
          Text(
            _tossMessage,
            style: const TextStyle(
              fontSize: 13,
              fontStyle: FontStyle.italic,
              color: _textPrimary,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  // ── Opening Lineup Card ──────────────────────────────────────
  Widget _buildLineupCard(double sw) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Opening Lineup',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: _textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          _buildPlayerField(
            label: 'STRIKER',
            controller: _strikerCtrl,
            icon: Icons.person_outline_rounded,
            isBowler: false,
            validator: (v) =>
                v!.trim().isEmpty ? 'Enter striker name' : null,
          ),
          const SizedBox(height: 18),
          _buildPlayerField(
            label: 'NON-STRIKER',
            controller: _nonStrikerCtrl,
            icon: Icons.person_outline_rounded,
            isBowler: false,
            validator: (v) =>
                v!.trim().isEmpty ? 'Enter non-striker name' : null,
          ),
          const SizedBox(height: 18),
          _buildPlayerField(
            label: 'OPENING BOWLER',
            controller: _bowlerCtrl,
            icon: Icons.sports_cricket_rounded,
            isBowler: true,
            validator: (v) =>
                v!.trim().isEmpty ? 'Enter bowler name' : null,
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required bool isBowler,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: _primaryRed,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        // Input
        TextFormField(
          controller: controller,
          onChanged: (_) => setState(() {}),
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: _textPrimary,
          ),
          decoration: InputDecoration(
            hintText: 'Select player name',
            hintStyle: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
            filled: true,
            fillColor: _cardGrey,
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 18),
            prefixIcon: Padding(
              padding: const EdgeInsets.all(12),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon,
                    size: 18,
                    color: Colors.grey.shade600),
              ),
            ),
            suffixIcon: Icon(Icons.search_rounded,
                size: 20, color: Colors.grey.shade400),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide:
                  BorderSide(color: _primaryRed.withOpacity(0.35), width: 1.2),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide:
                  BorderSide(color: _primaryRed.withOpacity(0.3), width: 1.2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide:
                  const BorderSide(color: _primaryRed, width: 1.6),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: Colors.red, width: 1.2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: Colors.red, width: 1.6),
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }

  // ── Summary Preview Card ─────────────────────────────────────
  Widget _buildSummaryCard(double sw) {
    final striker    = _strikerCtrl.text.trim();
    final nonStriker = _nonStrikerCtrl.text.trim();
    final bowler     = _bowlerCtrl.text.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _darkCard,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.22),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(Icons.remove_red_eye_outlined,
                  size: 16,
                  color: Colors.grey.shade400),
              const SizedBox(width: 8),
              Text(
                'SUMMARY PREVIEW',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade400,
                  letterSpacing: 1.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Batting pair
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BATTING PAIR',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade500,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _summaryPlayerRow(
                      name: striker.isEmpty ? '—' : striker,
                      dotColor: _primaryRed,
                    ),
                    const SizedBox(height: 6),
                    _summaryPlayerRow(
                      name: nonStriker.isEmpty ? '—' : nonStriker,
                      dotColor: _primaryRed,
                    ),
                  ],
                ),
              ),
              // Opening over
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'OPENING OVER',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade500,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _summaryPlayerRow(
                      name: bowler.isEmpty ? '—' : bowler,
                      dotColor: _green,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryPlayerRow({
    required String name,
    required Color dotColor,
  }) {
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: dotColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            name,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // ── Start Match Button ───────────────────────────────────────
  Widget _buildStartButton(double sw, MediaQueryData mq) {
    return Container(
      color: _background,
      padding: EdgeInsets.fromLTRB(
        sw * 0.05, 12, sw * 0.05, 12 + mq.padding.bottom),
      child: SizedBox(
        width: double.infinity,
        height: 65,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [_redDark, _primaryRed],
            ),
            borderRadius: BorderRadius.circular(50),
            boxShadow: [
              BoxShadow(
                color: _primaryRed.withOpacity(0.4),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: _startMatch,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 28),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Icon(Icons.sports_cricket_rounded,
                    color: Colors.white, size: 22),
                const Text(
                  'START MATCH',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
                const Icon(Icons.arrow_forward_rounded,
                    color: Colors.white, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}