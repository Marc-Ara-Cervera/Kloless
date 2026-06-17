import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../services/ai_scanner_service.dart';
import '../../../providers/user_profile_provider.dart';
import '../data/nutritional_agent_service.dart';
import '../domain/models/agent_state.dart';
import 'widgets/thinking_stepper.dart';
import 'widgets/yuka_result_panel.dart';

class AnalysisScreen extends StatefulWidget {
  final NutritionalData nutritionalData;

  const AnalysisScreen({Key? key, required this.nutritionalData}) : super(key: key);

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  late final NutritionalAgentService _agentService;
  late final Stream<AgentState> _agentStream;

  @override
  void initState() {
    super.initState();
    _agentService = NutritionalAgentService();
    // We start the analysis as soon as the screen is loaded.
    final userProfile = Provider.of<UserProfileProvider>(context, listen: false);
    _agentStream = _agentService.analyzeProduct(widget.nutritionalData, userProfile);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.nutritionalData.productName),
      ),
      body: StreamBuilder<AgentState>(
        stream: _agentStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Error: \${snapshot.error}", style: const TextStyle(color: Colors.red)));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final state = snapshot.data!;

          return switch (state) {
            AgentInitial() => const Center(child: CircularProgressIndicator()),
            AgentThinking(:final currentStep) => ThinkingStepper(currentStep: currentStep),
            AgentSuccess(:final result) => YukaResultPanel(result: result),
            AgentError(:final error) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(error, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red, fontSize: 16)),
                ),
              ),
          };
        },
      ),
    );
  }
}
