import 'package:cricket_scorer/player_details.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─────────────────────────────────────────────────────────────
//  Design tokens
// ─────────────────────────────────────────────────────────────
const Color _red = Color(0xFFD32F2F);
const Color _redLight = Color(0xFFFFEBEE);
const Color _green = Color(0xFF2E7D32);
const Color _greenLight = Color(0xFFE8F5E9);
const Color _blue = Color(0xFF1565C0);
const Color _blueLight = Color(0xFFE3F2FD);
const Color _amber = Color(0xFFFF8F00);
const Color _surface = Color(0xFFF4F5F7);
const Color _dark = Color(0xFF1A1A2E);
const Color _textSecondary = Color(0xFF6B7280);
const Color _divider = Color(0xFFE5E7EB);

// ─────────────────────────────────────────────────────────────
//  ScoreCard widget — business logic UNCHANGED
// ─────────────────────────────────────────────────────────────
class ScoreCard extends StatefulWidget {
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

  const ScoreCard({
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
  State<ScoreCard> createState() => _ScoreCardState();
}

class _ScoreCardState extends State<ScoreCard> {
  // ── State (identical to original) ───────────────────────────
  late String battingTeam;
  late String currentStrikerId;
  late String strikerId;
  late String nonStrikerId;

  bool isWide = false;
  bool isNoBall = false;
  bool isLegByes = false;
  bool isByes = false;
  bool isWicket = false;

  int totalRuns = 0;
  int totalWickets = 0;
  int ballsBowled = 0;
  int extraRuns = 0;

  List<String> currentOverBalls = [];
  late String currentBowlerId;
  List<Map<String, dynamic>> _history = [];
  Map<String, Bowler> bowlerStats = {};

  late Batsman strikerStats;
  late Batsman nonStrikerStats;
  Map<String, Batsman> batsmanStats = {};

  late int _firstInningsScore;
  late int _firstInningsWickets;
  late String _firstInningsOvers;

  // ── initState (identical to original) ───────────────────────
  @override
  void initState() {
    super.initState();
    _firstInningsScore = widget.firstInningsScore;
    _firstInningsWickets = widget.firstInningsWickets;
    _firstInningsOvers = widget.firstInningsOvers;

    _loadFirstInningsScore();

    battingTeam = widget.tossWinner == "Host"
        ? (widget.tossDecision == "Bat" ? widget.hostTeam : widget.visitorTeam)
        : (widget.tossDecision == "Bat" ? widget.visitorTeam : widget.hostTeam);

    strikerId = "${widget.striker}_${DateTime.now().millisecondsSinceEpoch}";
    nonStrikerId =
        "${widget.nonstriker}_${DateTime.now().millisecondsSinceEpoch + 1}";
    currentStrikerId = strikerId;

    strikerStats = Batsman(name: widget.striker, id: strikerId);
    nonStrikerStats = Batsman(name: widget.nonstriker, id: nonStrikerId);
    batsmanStats[strikerId] = strikerStats;
    batsmanStats[nonStrikerId] = nonStrikerStats;

    currentBowlerId =
        "${widget.bowler}_${DateTime.now().millisecondsSinceEpoch}";
    bowlerStats[currentBowlerId] = Bowler(
      name: widget.bowler,
      id: currentBowlerId,
    );
  }

  // ── All business-logic methods (identical to original) ──────
  Future<void> _loadFirstInningsScore() async {
    if (widget.isSecondInnings) {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _firstInningsScore = prefs.getInt('firstInningsScore') ?? 0;
        _firstInningsWickets = prefs.getInt('firstInningsWickets') ?? 0;
        _firstInningsOvers = prefs.getString('firstInningsOvers') ?? '0.0';
      });
    }
  }

  Future<void> _saveFirstInningsScore() async {
    if (!widget.isSecondInnings) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('firstInningsScore', totalRuns);
      await prefs.setInt('firstInningsWickets', totalWickets);
      await prefs.setString('firstInningsOvers', getOverNotation());
    }
  }

  String getOverNotation() {
    int completedOvers = ballsBowled ~/ 6;
    int remainingBalls = ballsBowled % 6;
    return "$completedOvers.$remainingBalls";
  }

  void _updateScore(int runs) {
    _saveState();

    if (ballsBowled >= widget.totalOvers * 6) {
      _handleInningsCompletion();
      return;
    }

    setState(() {
      Bowler currentBowlerStats = bowlerStats[currentBowlerId]!;
      Batsman scoringBatsman = batsmanStats[currentStrikerId]!;

      if (isWide || isNoBall) {
        int extraRun = 1 + (runs > 0 ? runs : 0);
        extraRuns += extraRun;
        totalRuns += extraRun;

        if (isWide) {
          currentOverBalls.add("Wd${runs > 0 ? runs : ''}");
          currentBowlerStats.wides++;
        } else {
          currentOverBalls.add("Nb${runs > 0 ? runs : ''}");
          currentBowlerStats.noBalls++;
        }

        currentBowlerStats.runsConceded += extraRun;

        if (isWide) isWide = false;
        if (isNoBall) isNoBall = false;
        return;
      }

      if (isByes || isLegByes) {
        extraRuns += runs;
        totalRuns += runs;
        currentOverBalls.add("${isByes ? 'B' : 'Lb'}${runs > 0 ? runs : ''}");
        ballsBowled++;

        if (isByes) isByes = false;
        if (isLegByes) isLegByes = false;
      } else {
        currentOverBalls.add(runs.toString());
        ballsBowled++;
        totalRuns += runs;

        scoringBatsman.ballsFaced++;
        scoringBatsman.runs += runs;

        if (runs == 4) scoringBatsman.fours++;
        if (runs == 6) scoringBatsman.sixes++;
      }

      if (!isWide && !isNoBall) {
        currentBowlerStats.ballsBowled++;
        currentBowlerStats.runsConceded += runs;

        if (runs == 0) currentBowlerStats.dots++;

        if (currentBowlerStats.ballsBowled % 6 == 0) {
          bool isMaiden =
              currentOverBalls.length >= 6 &&
              currentOverBalls
                  .sublist(currentOverBalls.length - 6)
                  .every(
                    (ball) => ball == "0" || ball == "B0" || ball == "Lb0",
                  );
          if (isMaiden) currentBowlerStats.maidens++;
          _handleOverCompletion();
        }
      }

      if (isWicket) {
        totalWickets++;
        currentOverBalls.add("W");
        currentBowlerStats.wickets++;

        scoringBatsman.isOut = true;
        scoringBatsman.dismissal = "b ${currentBowlerStats.name}";

        isWicket = false;
        _handleWicket();
      }

      if (runs % 2 == 1) _swapStriker();

      if (widget.isSecondInnings && totalRuns >= widget.target) {
        _showMatchResult();
      }
    });
  }

  void _handleWicket() async {
    String? outBatsmanId = await _chooseOutBatsman();
    if (outBatsmanId == null) return;

    String? newBatsmanName = await _showNewBatsmanDialog();
    if (newBatsmanName == null || newBatsmanName.isEmpty) return;

    setState(() {
      String newBatsmanId =
          "${newBatsmanName}_${DateTime.now().millisecondsSinceEpoch}";
      Batsman newBatsman = Batsman(name: newBatsmanName, id: newBatsmanId);

      if (outBatsmanId == strikerId) {
        strikerId = newBatsmanId;
        strikerStats = newBatsman;
        batsmanStats[newBatsmanId] = newBatsman;
      } else {
        nonStrikerId = newBatsmanId;
        nonStrikerStats = newBatsman;
        batsmanStats[newBatsmanId] = newBatsman;
      }
      currentStrikerId = strikerId;
    });
  }

  void _handleOverCompletion() async {
    setState(() {
      currentOverBalls.clear();
      _swapStriker();
    });
  }

  void _handleInningsCompletion() {
    if (widget.isSecondInnings) {
      String result;
      String winningTeam;

      if (totalRuns > widget.target) {
        winningTeam = battingTeam;
        int runsWonBy = totalRuns - widget.target;
        result = "$winningTeam won by $runsWonBy runs";
      } else if (totalRuns < widget.target) {
        winningTeam = battingTeam == widget.hostTeam
            ? widget.visitorTeam
            : widget.hostTeam;
        int wicketsLeft = 10 - totalWickets;
        result = "$winningTeam won by $wicketsLeft wickets";
      } else {
        result = "Match Tied";
      }

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => _buildResultDialog(result),
      );
      return;
    }

    int target = totalRuns + 1;
    _saveFirstInningsScore();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("1st Innings Complete",
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "$battingTeam scored $totalRuns/$totalWickets\nin ${getOverNotation()} overs",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _redLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "Target: $target",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: _red,
                ),
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => PlayersDetails(
                    hostTeam: widget.hostTeam,
                    visitorTeam: widget.visitorTeam,
                    tossWinner: widget.tossWinner,
                    tossDecision: widget.tossDecision,
                    totalOvers: widget.totalOvers,
                    striker: "",
                    nonstriker: "",
                    bowler: "",
                    isSecondInnings: true,
                    target: target,
                    firstInningsScore: totalRuns,
                    firstInningsWickets: totalWickets,
                    firstInningsOvers: getOverNotation(),
                  ),
                ),
              );
            },
            child: const Text("Start 2nd Innings"),
          ),
        ],
      ),
    );
  }

  void _showMatchResult() {
    String result;
    if (totalRuns > widget.target) {
      result = "$battingTeam won by ${totalRuns - widget.target} runs";
    } else if (totalRuns < widget.target) {
      final winner = battingTeam == widget.hostTeam
          ? widget.visitorTeam
          : widget.hostTeam;
      result = "$winner won by ${10 - totalWickets} wickets";
    } else {
      result = "Match Tied";
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _buildResultDialog(result),
    );
  }

  Widget _buildResultDialog(String result) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text("Match Result",
          style: TextStyle(fontWeight: FontWeight.w800)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            result,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: _green),
          ),
          const SizedBox(height: 16),
          _matchSummaryCard(),
        ],
      ),
      actions: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _red,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: () {
            Navigator.pop(context);
            Navigator.pop(context);
          },
          child: const Text("Done"),
        ),
      ],
    );
  }

  Widget _matchSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _summaryRow("1st Innings",
              "${widget.hostTeam}: $_firstInningsScore/$_firstInningsWickets ($_firstInningsOvers)"),
          const Divider(height: 16),
          _summaryRow("2nd Innings",
              "${widget.visitorTeam}: $totalRuns/$totalWickets (${getOverNotation()})"),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.w600, color: _textSecondary,
                fontSize: 12)),
        Flexible(
          child: Text(value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 12)),
        ),
      ],
    );
  }

  void _saveState() {
    _history.add({
      'totalRuns': totalRuns,
      'ballsBowled': ballsBowled,
      'totalWickets': totalWickets,
      'striker': strikerId,
      'nonStriker': nonStrikerId,
      'currentStriker': currentStrikerId,
      'currentOverBalls': List<String>.from(currentOverBalls),
    });
  }

  void _undoLastAction() {
    if (_history.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Nothing to undo"),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() {
      Map<String, dynamic> lastState = _history.removeLast();
      totalRuns = lastState['totalRuns'];
      ballsBowled = lastState['ballsBowled'];
      totalWickets = lastState['totalWickets'];
      strikerId = lastState['striker'];
      nonStrikerId = lastState['nonStriker'];
      currentStrikerId = lastState['currentStriker'];
      currentOverBalls = List<String>.from(lastState['currentOverBalls']);
    });
    HapticFeedback.lightImpact();
  }

  void _swapStriker() {
    setState(() {
      final temp = strikerId;
      strikerId = nonStrikerId;
      nonStrikerId = temp;
      currentStrikerId = strikerId;
    });
  }

  Future<String?> _chooseOutBatsman() async {
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Who is out?",
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _dialogPlayerTile(batsmanStats[strikerId]!.name, strikerId),
            _dialogPlayerTile(batsmanStats[nonStrikerId]!.name, nonStrikerId),
          ],
        ),
      ),
    );
  }

  Widget _dialogPlayerTile(String name, String id) {
    return ListTile(
      leading: const CircleAvatar(
        backgroundColor: _redLight,
        child: Icon(Icons.person, color: _red, size: 18),
      ),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.chevron_right, color: _textSecondary),
      onTap: () => Navigator.pop(context, id),
    );
  }

  Future<String?> _showNewBatsmanDialog() {
    TextEditingController controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (_) => _buildInputDialog(
        title: "New Batsman",
        hint: "Enter batsman name",
        controller: controller,
        actionLabel: "Confirm",
      ),
    );
  }

  Future<String?> _showNewBowlerDialog() {
    TextEditingController controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (_) => _buildInputDialog(
        title: "New Bowler",
        hint: "Enter bowler name",
        controller: controller,
        actionLabel: "Confirm",
      ),
    );
  }

  Widget _buildInputDialog({
    required String title,
    required String hint,
    required TextEditingController controller,
    required String actionLabel,
  }) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.w800)),
      content: TextField(
        controller: controller,
        autofocus: true,
        style: const TextStyle(fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: _surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _red, width: 1.5),
          ),
          prefixIcon: const Icon(Icons.person_outline, color: _red),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel",
              style: TextStyle(color: _textSecondary)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _red,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: () => Navigator.pop(context, controller.text),
          child: Text(actionLabel),
        ),
      ],
    );
  }

  // ── Computed helpers ─────────────────────────────────────────
  double get _crr {
    if (ballsBowled == 0) return 0;
    return (totalRuns / ballsBowled) * 6;
  }

  int get _currentOverNumber => (ballsBowled ~/ 6) + 1;

  String get _inningsLabel =>
      widget.isSecondInnings ? '2ND INNINGS' : '1ST INNINGS';

  // ─────────────────────────────────────────────────────────────
  //  BUILD — premium UI
  // ─────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      body: Column(
        children: [
          _buildAppBar(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 100),
              child: Column(
                children: [
                  _buildScoreSummaryCard(),
                  const SizedBox(height: 12),
                  _buildBattingTable(),
                  const SizedBox(height: 12),
                  _buildBowlingTable(),
                  const SizedBox(height: 12),
                  _buildCurrentOverCard(),
                  const SizedBox(height: 12),
                  _buildScoringPad(),
                  const SizedBox(height: 12),
                  _buildActionRow(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── App Bar ──────────────────────────────────────────────────
  Widget _buildAppBar() {
    return Container(
      color: Colors.white,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        size: 18, color: _dark),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${widget.hostTeam} vs ${widget.visitorTeam}",
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: _red,
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: _green,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              "LIVE",
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: _green,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings_outlined,
                        size: 20, color: _dark),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
          ],
        ),
      ),
    );
  }

  // ── Score Summary Card ───────────────────────────────────────
  Widget _buildScoreSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      battingTeam,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _dark,
                      ),
                    ),
                    Text(
                      _inningsLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _textSecondary,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: _greenLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  "In Progress",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _green,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                "$totalRuns/$totalWickets",
                style: const TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  color: _red,
                  height: 1,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                "${getOverNotation()} Overs",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: _dark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(color: _divider, height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  extraRuns > 0 ? "Extras: $extraRuns" : "No extras",
                  style: const TextStyle(
                      fontSize: 13, color: _textSecondary),
                ),
              ),
              RichText(
                text: TextSpan(
                  text: "CRR: ",
                  style: const TextStyle(
                      fontSize: 13, color: _textSecondary),
                  children: [
                    TextSpan(
                      text: _crr.toStringAsFixed(2),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: _green,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (widget.isSecondInnings) ...[
            const SizedBox(height: 6),
            Text(
              "Need ${widget.target - totalRuns} off "
              "${widget.totalOvers * 6 - ballsBowled} balls",
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _amber,
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            "${widget.tossWinner == 'Host' ? widget.hostTeam : widget.visitorTeam}"
            " won toss & elected to ${widget.tossDecision.toLowerCase()}",
            style: const TextStyle(
              fontSize: 12,
              fontStyle: FontStyle.italic,
              color: _textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // ── Batting Table ────────────────────────────────────────────
  Widget _buildBattingTable() {
    final Batsman s = batsmanStats[strikerId]!;
    final Batsman ns = batsmanStats[nonStrikerId]!;

    return Container(
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _tableSectionHeader("BATTING"),
          _battingHeaderRow(),
          const Divider(height: 1, color: _divider),
          _battingDataRow(s, isStriker: currentStrikerId == strikerId),
          const Divider(height: 1, color: _divider),
          _battingDataRow(ns, isStriker: currentStrikerId == nonStrikerId),
        ],
      ),
    );
  }

  Widget _tableSectionHeader(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: _textSecondary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _battingHeaderRow() {
    return Container(
      color: _surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Expanded(
              flex: 3,
              child: Text("BATSMAN",
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _textSecondary))),
          ..._statHeaders(["R", "B", "4S", "6S", "SR"]),
        ],
      ),
    );
  }

  Widget _battingDataRow(Batsman b, {required bool isStriker}) {
    return Container(
      color: isStriker ? _redLight.withOpacity(0.4) : Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                if (isStriker)
                  const Icon(Icons.sports_cricket_rounded,
                      size: 14, color: _red),
                if (isStriker) const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    isStriker ? "${b.name}*" : b.name,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: isStriker ? _red : _dark,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          ..._statCells([
            b.runs.toString(),
            b.ballsFaced.toString(),
            b.fours.toString(),
            b.sixes.toString(),
            b.strikeRate.toStringAsFixed(2),
          ], highlight: isStriker),
        ],
      ),
    );
  }

  // ── Bowling Table ────────────────────────────────────────────
  Widget _buildBowlingTable() {
    final Bowler cb = bowlerStats[currentBowlerId]!;

    return Container(
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _tableSectionHeader("BOWLING"),
          Container(
            color: _surface,
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Expanded(
                    flex: 3,
                    child: Text("BOWLER",
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _textSecondary))),
                ..._statHeaders(["O", "M", "R", "W", "ER"]),
              ],
            ),
          ),
          const Divider(height: 1, color: _divider),
          Container(
            color: Colors.white,
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    cb.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: _dark),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ..._statCells([
                  cb.oversNotation,
                  cb.maidens.toString(),
                  cb.runsConceded.toString(),
                  cb.wickets.toString(),
                  cb.economyRate.toStringAsFixed(2),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _statHeaders(List<String> labels) {
    return labels
        .map((l) => SizedBox(
              width: 42,
              child: Text(l,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _textSecondary)),
            ))
        .toList();
  }

  List<Widget> _statCells(List<String> values, {bool highlight = false}) {
    return values
        .map((v) => SizedBox(
              width: 42,
              child: Text(v,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          highlight ? FontWeight.w800 : FontWeight.w500,
                      color: highlight ? _dark : _textSecondary)),
            ))
        .toList();
  }

  // ── Current Over Card ────────────────────────────────────────
  Widget _buildCurrentOverCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "CURRENT OVER",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: _textSecondary,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                "Over $_currentOverNumber",
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _dark,
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: currentOverBalls
                  .map((ball) => _ballChip(ball))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ballChip(String ball) {
    Color bg;
    Color fg = Colors.white;

    if (ball == "W") {
      bg = _red;
    } else if (ball.startsWith("Wd")) {
      bg = _blue;
    } else if (ball.startsWith("Nb")) {
      bg = _amber;
      fg = Colors.white;
    } else if (ball == "4") {
      bg = _green;
    } else if (ball == "6") {
      bg = const Color(0xFF6A0DAD);
    } else {
      bg = const Color(0xFF4A5568);
    }

    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Center(
        child: Text(
          ball,
          style: TextStyle(
            color: fg,
            fontWeight: FontWeight.w800,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  // ── Scoring Pad ──────────────────────────────────────────────
  Widget _buildScoringPad() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          // Run buttons row 1: 0 1 2 3 4
          Row(
            children: [0, 1, 2, 3, 4].map((s) => Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: _runButton(s),
              ),
            )).toList(),
          ),
          const SizedBox(height: 8),
          // Run buttons row 2: 6  W  Wd  Nb  ...
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: _runButton(6),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: _extraToggleButton("W", isWicket, _red,
                      () => setState(() => isWicket = !isWicket)),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: _extraToggleButton("Wd", isWide, _blue,
                      () => setState(() => isWide = !isWide)),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: _extraToggleButton("Nb", isNoBall, _amber,
                      () => setState(() => isNoBall = !isNoBall)),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: _moreExtrasButton(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _runButton(int score) {
    Color bg;
    Color fg = Colors.white;

    if (score == 4) {
      bg = _green;
    } else if (score == 6) {
      bg = const Color(0xFF6A0DAD);
    } else {
      bg = _dark;
    }

    return GestureDetector(
      onTap: () async {
        HapticFeedback.lightImpact();
        _saveState();
        int totalBalls = widget.totalOvers * 6;

        if (ballsBowled >= totalBalls) {
          _handleInningsCompletion();
          return;
        }

        bool isNewOver = ballsBowled % 6 == 0 && ballsBowled > 0;

        if (isNewOver) {
          String? newBowlerName = await _showNewBowlerDialog();
          if (newBowlerName == null || newBowlerName.isEmpty) return;
          setState(() {
            String newBowlerId =
                "${newBowlerName}_${DateTime.now().millisecondsSinceEpoch}";
            if (!bowlerStats.containsKey(newBowlerId)) {
              bowlerStats[newBowlerId] =
                  Bowler(name: newBowlerName, id: newBowlerId);
            }
            currentBowlerId = newBowlerId;
          });
        }

        _updateScore(score);
      },
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: bg.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Center(
          child: Text(
            "$score",
            style: TextStyle(
              color: fg,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }

  Widget _extraToggleButton(
      String label, bool active, Color activeColor, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 52,
        decoration: BoxDecoration(
          color: active ? activeColor : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? activeColor : _divider,
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: active ? Colors.white : _textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _moreExtrasButton() {
    return GestureDetector(
      onTap: () => _showExtrasSheet(),
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _divider, width: 1.5),
        ),
        child: const Center(
          child: Icon(Icons.more_horiz_rounded,
              color: _textSecondary, size: 22),
        ),
      ),
    );
  }

  void _showExtrasSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Extra Options",
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _sheetToggle("Byes", isByes, () {
                      setState(() => isByes = !isByes);
                      setModalState(() {});
                    }),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _sheetToggle("Leg Byes", isLegByes, () {
                      setState(() => isLegByes = !isLegByes);
                      setModalState(() {});
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Done",
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sheetToggle(String label, bool value, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 52,
        decoration: BoxDecoration(
          color: value ? _redLight : _surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: value ? _red : _divider,
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: value ? _red : _textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  // ── Action Row ───────────────────────────────────────────────
  Widget _buildActionRow() {
    return Row(
      children: [
        Expanded(child: _actionButton("Swap", Icons.swap_horiz_rounded, _swapStriker)),
        const SizedBox(width: 8),
        Expanded(child: _actionButton("Retire", Icons.person_off_outlined, () {})),
        const SizedBox(width: 8),
        Expanded(
          child: _actionButton("Undo", Icons.undo_rounded, _undoLastAction,
              color: _red),
        ),
      ],
    );
  }

  Widget _actionButton(String label, IconData icon, VoidCallback onTap,
      {Color color = _dark}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _divider, width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Shared decoration ────────────────────────────────────────
  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Model classes (identical to original)
// ─────────────────────────────────────────────────────────────
class Batsman {
  String name;
  String id;
  int runs;
  int ballsFaced;
  int fours;
  int sixes;
  bool isOut;
  String? dismissal;

  Batsman({
    required this.name,
    required this.id,
    this.runs = 0,
    this.ballsFaced = 0,
    this.fours = 0,
    this.sixes = 0,
    this.isOut = false,
    this.dismissal,
  });

  double get strikeRate =>
      ballsFaced == 0 ? 0 : (runs / ballsFaced) * 100;
}

class Bowler {
  String name;
  String id;
  int ballsBowled;
  int runsConceded;
  int wickets;
  int maidens;
  int wides;
  int noBalls;
  int dots;

  Bowler({
    required this.name,
    required this.id,
    this.ballsBowled = 0,
    this.runsConceded = 0,
    this.wickets = 0,
    this.maidens = 0,
    this.wides = 0,
    this.noBalls = 0,
    this.dots = 0,
  });

  double get economyRate {
    int overs = ballsBowled ~/ 6;
    int balls = ballsBowled % 6;
    double totalOvers = overs + (balls / 6);
    return totalOvers == 0 ? 0 : runsConceded / totalOvers;
  }

  String get oversNotation {
    int overs = ballsBowled ~/ 6;
    int balls = ballsBowled % 6;
    return "$overs.$balls";
  }

  double get average =>
      wickets == 0 ? 0 : runsConceded / wickets;
}