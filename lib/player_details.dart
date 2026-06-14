import 'package:cricket_scorer/score_card.dart';
import 'package:flutter/material.dart';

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
  final _formKey = GlobalKey<FormState>();

  TextEditingController strikerTeamController = TextEditingController();
  TextEditingController nonstrikerTeamController = TextEditingController();
  TextEditingController bowlerController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(), // Dismiss keyboard on tap outside
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: Colors.redAccent,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(widget.isSecondInnings ? 'Start 2nd Innings' : 'Select Opening Players'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                buildInputField(
                  label: 'Striker',
                  controller: strikerTeamController,
                ),
                buildInputField(
                  label: 'Non-Striker',
                  controller: nonstrikerTeamController,
                ),
                buildInputField(
                  label: 'Opening Bowler',
                  controller: bowlerController,
                ),
                SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ScoreCard(
                              hostTeam: widget.hostTeam,
                              visitorTeam: widget.visitorTeam,
                              tossWinner: widget.tossWinner,
                              tossDecision: widget.tossDecision,
                              totalOvers: widget.totalOvers,
                              striker: strikerTeamController.text,
                              nonstriker: nonstrikerTeamController.text,
                              bowler: bowlerController.text,
                              isSecondInnings: widget.isSecondInnings,
                              target: widget.target,
                              firstInningsScore: widget.firstInningsScore,
                            ),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    child: Text(widget.isSecondInnings ? 'Start Second Innings' : 'Start Match'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildInputField({
    required String label,
    required TextEditingController controller,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: textStyle()),
          SizedBox(height: 6),
          TextFormField(
            controller: controller,
            validator: (value) => value == null || value.isEmpty ? "Enter $label Name" : null,
            decoration: InputDecoration(
              hintText: "Player name",
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  TextStyle textStyle({double fontSize = 18}) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.bold,
      color: Colors.redAccent,
    );
  }
}
