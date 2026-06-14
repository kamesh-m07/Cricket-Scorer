import 'package:cricket_scorer/player_details.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  ScoreCard({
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
  // List<List<String>> oversHistory = [];

  late String currentBowlerId;
  List<Map<String, dynamic>> _history = [];
  Map<String, Bowler> bowlerStats = {};

  late Batsman strikerStats;
  late Batsman nonStrikerStats;
  Map<String, Batsman> batsmanStats = {};

  // Add state variables for first innings data
  late int _firstInningsScore;
  late int _firstInningsWickets;
  late String _firstInningsOvers;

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
    nonStrikerId = "${widget.nonstriker}_${DateTime.now().millisecondsSinceEpoch + 1}";
    currentStrikerId = strikerId;

    strikerStats = Batsman(name: widget.striker, id: strikerId);
    nonStrikerStats = Batsman(name: widget.nonstriker, id: nonStrikerId);
    batsmanStats[strikerId] = strikerStats;
    batsmanStats[nonStrikerId] = nonStrikerStats;

    currentBowlerId = "${widget.bowler}_${DateTime.now().millisecondsSinceEpoch}";
    bowlerStats[currentBowlerId] = Bowler(name: widget.bowler, id: currentBowlerId);
  }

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
        
        // Check for over completion
        if (currentBowlerStats.ballsBowled % 6 == 0) {
          bool isMaiden = currentOverBalls.length >= 6 && 
                         currentOverBalls.sublist(currentOverBalls.length - 6).every((ball) => 
                         ball == "0" || ball == "B0" || ball == "Lb0");
          if (isMaiden) {
            currentBowlerStats.maidens++;
          }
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

      if (runs % 2 == 1) {
        _swapStriker();
      }

      // Check if target is reached in second innings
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
      String newBatsmanId = "${newBatsmanName}_${DateTime.now().millisecondsSinceEpoch}";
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
   // String? newBowlerName = await _showNewBowlerDialog();
    // if (newBowlerName == null || newBowlerName.isEmpty) return;

    setState(() {
        // String newBowlerId = "${newBowlerName}_${DateTime.now().millisecondsSinceEpoch}";
        // if (!bowlerStats.containsKey(newBowlerId)) {
        //   bowlerStats[newBowlerId] = Bowler(name: newBowlerName, id: newBowlerId);
        // }
      // currentBowlerId = newBowlerId;
      currentOverBalls.clear();
      _swapStriker();
    });
  }

  void _handleInningsCompletion() {
    if (widget.isSecondInnings) {
      // Match completed - show result
      String result;
      String winningTeam;
      String margin;
      
      if (totalRuns > widget.target) {
        // Batting team won
        winningTeam = battingTeam;
        int runsWonBy = totalRuns - widget.target;
        result = "$winningTeam won by $runsWonBy runs";
        margin = "$runsWonBy runs";
      } else if (totalRuns < widget.target) {
        // Bowling team won
        winningTeam = battingTeam == widget.hostTeam ? widget.visitorTeam : widget.hostTeam;
        int wicketsLeft = 10 - totalWickets;
        result = "$winningTeam won by $wicketsLeft wickets";
        margin = "$wicketsLeft wickets";
      } else {
        // Match tied
        result = "";
        margin = "";
      }

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text("Match Result"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(result, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              _matchSummaryCard(),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context); // Go back to previous screen
              },
              child: const Text("OK"),
            ),
          ],
        ),
      );
      return;
    }

    // First innings completed, show target and start second innings
    int target = totalRuns + 1;
    _saveFirstInningsScore(); // Save first innings data before starting second innings
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("First Innings Completed"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("$battingTeam scored $totalRuns/$totalWickets in ${getOverNotation()} overs"),
            const SizedBox(height: 10),
            Text("Target for ${widget.visitorTeam}: $target"),
          ],
        ),
        actions: [
          TextButton(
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
            child: const Text("Start Second Innings"),
          ),
        ],
      ),
    );
  }

  void _showMatchResult() {
    String result;
    String winningTeam;
    String margin;
    
    if (totalRuns > widget.target) {
      // Batting team won
      winningTeam = battingTeam;
      int runsWonBy = totalRuns - widget.target;
      result = "$winningTeam won by $runsWonBy runs";
      margin = "$runsWonBy runs";
    } else if (totalRuns < widget.target) {
      // Bowling team won
      winningTeam = battingTeam == widget.hostTeam ? widget.visitorTeam : widget.hostTeam;
      int wicketsLeft = 10 - totalWickets;
      result = "$winningTeam won by $wicketsLeft wickets";
      margin = "$wicketsLeft wickets";
    } else {
      // Match tied
      result = "Match Tied";
      margin = "Tied";
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Match Result"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(result, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _matchSummaryCard(),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context); // Go back to previous screen
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  Widget _matchSummaryCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _summaryRow("First Innings", "${widget.hostTeam}: $_firstInningsScore/$_firstInningsWickets ($_firstInningsOvers)"),
            _summaryRow("Second Innings", "${widget.visitorTeam}: $totalRuns/$totalWickets (${getOverNotation()})"),
            const Divider(),
            _summaryRow("Result", widget.isSecondInnings ? 
              (totalRuns > widget.target ? 
                "${battingTeam} won by ${totalRuns - widget.target} runs" : 
                "${battingTeam == widget.hostTeam ? widget.visitorTeam : widget.hostTeam} won by ${10 - totalWickets} wickets") : 
              "Match in Progress"),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.redAccent,
        title: Text("${widget.hostTeam} v/s ${widget.visitorTeam}"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _matchSummary(),
            _batsmanBowlerStats(),
            const SizedBox(height: 20),
            _currentOver(),
            _extraOptions(),
            const SizedBox(height: 20),
            _bottomControls(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(child: _bottomButton()),
                const SizedBox(width: 10),
                _scoreSelection(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _matchSummary() {
    return _cardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("$battingTeam, ${widget.isSecondInnings ? '2nd' : '1st'} innings"),
          const SizedBox(height: 5),
          Row(
            children: [
              Text(
                "$totalRuns/$totalWickets",
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 10),
              Text("(${getOverNotation()})"),
              if (extraRuns > 0) Text(" Extras: $extraRuns"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _batsmanBowlerStats() {
    Bowler currentBowler = bowlerStats[currentBowlerId]!;
    return _cardContainer(
      child: Column(
        children: [
          _statsRow(["Batsman", "R", "B", "4s", "6s", "SR"]),
          const Divider(),
          _statsRow([
            currentStrikerId == strikerId ? "${batsmanStats[strikerId]!.name}*" : batsmanStats[strikerId]!.name,
            batsmanStats[strikerId]!.runs.toString(),
            batsmanStats[strikerId]!.ballsFaced.toString(),
            batsmanStats[strikerId]!.fours.toString(),
            batsmanStats[strikerId]!.sixes.toString(),
            batsmanStats[strikerId]!.strikeRate.toStringAsFixed(2),
          ]),
          _statsRow([
            batsmanStats[nonStrikerId]!.name,
            batsmanStats[nonStrikerId]!.runs.toString(),
            batsmanStats[nonStrikerId]!.ballsFaced.toString(),
            batsmanStats[nonStrikerId]!.fours.toString(),
            batsmanStats[nonStrikerId]!.sixes.toString(),
            batsmanStats[nonStrikerId]!.strikeRate.toStringAsFixed(2),
          ]),
          const Divider(),
          _statsRow(["Bowler", "O", "M", "R", "W", "ER"]),
          _statsRow([
            currentBowler.name,
            currentBowler.oversNotation,
            currentBowler.maidens.toString(),
            currentBowler.runsConceded.toString(),
            currentBowler.wickets.toString(),
            currentBowler.economyRate.toStringAsFixed(2),
          ]),
          const Divider(),
          _statsRow(["Extras", "Wd", "Nb", "B", "Lb", "Total"]),
          _statsRow([
            "Extras",
            currentBowler.wides.toString(),
            currentBowler.noBalls.toString(),
            "0", // Byes
            "0", // Leg byes
            extraRuns.toString(),
          ]),
        ],
      ),
    );
  }

  Widget _currentOver() {
    return _cardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text("This over:", style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(width: 8),
              Expanded(
                child: Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: currentOverBalls.map((ball) => _ballIndicator(ball)).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _extraOptions() {
    return _cardContainer(
      child: Wrap(
        spacing: 10,
        children: [
          _checkboxOption(
              "Wide", isWide, (val) => setState(() => isWide = val!)),
          _checkboxOption(
              "No Ball", isNoBall, (val) => setState(() => isNoBall = val!)),
          _checkboxOption(
              "Byes", isByes, (val) => setState(() => isByes = val!)),
          _checkboxOption(
              "Leg Byes", isLegByes, (val) => setState(() => isLegByes = val!)),
          _checkboxOption(
              "Wicket", isWicket, (val) => setState(() => isWicket = val!)),
        ],
      ),
    );
  }

  Widget _bottomControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
          child: Text("Retire", style: TextStyle(color: Colors.white)),
        ),
        ElevatedButton(
          onPressed: _swapStriker,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
          child: Text(
            "Swap Batsman",
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _bottomButton() {
    return _cardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElevatedButton(
            onPressed: _undoLastAction,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: Text(
              "Undo",
              style: TextStyle(color: Colors.white),
            ),
          ),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: Text("Partnerships", style: TextStyle(color: Colors.white)),
          ),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: Text("Extra", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _scoreSelection() {
    return _cardContainer(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [0, 1, 2, 3].map((score) => _scoreCircle(score)).toList(),
          ),
          SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [4, 5, 6].map((score) => _scoreCircle(score)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _scoreCircle(int score) {
    return GestureDetector(
      onTap: () async {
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
            String newBowlerId = "${newBowlerName}_${DateTime.now().millisecondsSinceEpoch}";
            if (!bowlerStats.containsKey(newBowlerId)) {
              bowlerStats[newBowlerId] = Bowler(name: newBowlerName, id: newBowlerId);
            }
            currentBowlerId = newBowlerId;
          });
        }

        _updateScore(score);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: Colors.redAccent,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            "$score",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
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
        SnackBar(content: Text("No actions to undo")),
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
  }

  Widget _cardContainer({required Widget child}) {
    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 5,
            spreadRadius: 1,
          )
        ],
      ),
      child: child,
    );
  }

  Widget _statsRow(List<String> data) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: data.map((text) => Expanded(child: Text(text))).toList(),
    );
  }

  Widget _ballIndicator(String number) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: Colors.green,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Center(
        child: Text(
          number,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _checkboxOption(
      String label, bool value, void Function(bool?)? onChanged) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Checkbox(value: value, onChanged: onChanged),
        Text(label),
      ],
    );
  }

  Future<String?> _showNewBatsmanDialog() {
    TextEditingController controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("New Batsman"),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(hintText: "Enter batsman name"),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: Text("OK")),
        ],
      ),
    );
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
        title: const Text("Who is out?"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(batsmanStats[strikerId]!.name),
              onTap: () => Navigator.pop(context, strikerId),
            ),
            ListTile(
              title: Text(batsmanStats[nonStrikerId]!.name),
              onTap: () => Navigator.pop(context, nonStrikerId),
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> _showNewBowlerDialog() {
    TextEditingController controller = TextEditingController();
    return showDialog<String>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text("New Bowler"),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(hintText: "Enter new Bowler name"),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, controller.text),
                child: Text("OK"))
          ],
        ));
  }
}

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

  double get strikeRate => ballsFaced == 0 ? 0 : (runs / ballsFaced) * 100;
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

  double get average => wickets == 0 ? 0 : runsConceded / wickets;
}
