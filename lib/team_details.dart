import 'package:cricket_scorer/player_details.dart';
import 'package:flutter/material.dart';

class TeamDetails extends StatefulWidget {
  const TeamDetails({super.key});

  @override
  State<TeamDetails> createState() => _TeamDetailsState();
}

class _TeamDetailsState extends State<TeamDetails> {
  final _formKey = GlobalKey<FormState>();
  final _focusNode = FocusNode();

  String tossWinner = 'Host';
  String tossDecision = 'Bat';

  TextEditingController hostTeamController = TextEditingController();
  TextEditingController visitorTeamController = TextEditingController();
  TextEditingController oversController = TextEditingController();

  @override
  void dispose() {
    hostTeamController.dispose();
    visitorTeamController.dispose();
    oversController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startMatch() {
    if (_formKey.currentState!.validate()) {
      int totalOvers = int.parse(oversController.text);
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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.red.shade100,
                Colors.white,
              ],
            ),
          ),
          child: SafeArea(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(
                      child: Text(
                        'Cricket Scorer',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.redAccent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    // Teams Section
                    _buildSectionCard(
                      title: 'Teams',
                      child: Column(
                        children: [
                          _buildTeamInput(
                            controller: hostTeamController,
                            label: 'Host Team',
                            icon: Icons.home,
                          ),
                          const SizedBox(height: 10),
                          _buildTeamInput(
                            controller: visitorTeamController,
                            label: 'Visitor Team',
                            icon: Icons.flight_land,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 15),

                    // Toss Section
                    _buildSectionCard(
                      title: 'Toss Details',
                      child: Column(
                        children: [
                          _buildDropdownSection(
                            title: 'Toss won By?',
                            value: tossWinner,
                            items: ["Host", "Visitor"],
                            onChanged: (value) => setState(() => tossWinner = value!),
                          ),
                          const SizedBox(height: 15),
                          _buildDropdownSection(
                            title: 'Opted to?',
                            value: tossDecision,
                            items: ["Bat", "Bowl"],
                            onChanged: (value) => setState(() => tossDecision = value!),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 15),

                    // Overs Section
                    _buildSectionCard(
                      title: 'Match Details',
                      child: Column(
                        children: [
                          const Text(
                            'Total Overs',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: oversController,
                            keyboardType: TextInputType.number,
                            focusNode: _focusNode,
                            decoration: InputDecoration(
                              hintText: "Enter Overs",
                              filled: true,
                              fillColor: Colors.grey.shade50,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                              prefixIcon: const Icon(Icons.timer, color: Colors.redAccent),
                            ),
                            validator: (value) {
                              if (value!.isEmpty) return "Enter total overs";
                              if (int.tryParse(value) == null || int.parse(value) <= 0) {
                                return "Enter a valid number of overs";
                              }
                              if (int.parse(value) > 50) {
                                return "Maximum 50 overs allowed";
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Start Match Button
                    Center(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 15,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 5,
                        ),
                        onPressed: _startMatch,
                        child: const Text(
                          'Start Match',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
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

  Widget _buildSectionCard({
    required String title,
    required Widget child,
  }) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.redAccent,
              ),
            ),
            const SizedBox(height: 15),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildTeamInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        prefixIcon: Icon(icon, color: Colors.redAccent),
      ),
      validator: (value) => value!.trim().isEmpty ? "Enter $label Name" : null,
    );
  }

  Widget _buildDropdownSection({
    required String title,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(10),
          ),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: const SizedBox(),
            items: items.map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
