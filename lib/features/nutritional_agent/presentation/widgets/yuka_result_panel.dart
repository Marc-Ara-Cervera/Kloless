import 'package:flutter/material.dart';
import '../../domain/models/nutritional_result.dart';

class YukaResultPanel extends StatelessWidget {
  final NutritionalResult result;

  const YukaResultPanel({Key? key, required this.result}) : super(key: key);

  Color _getScoreColor(int score) {
    if (score >= 80) return Colors.green;
    if (score >= 50) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Score
          Center(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _getScoreColor(result.score).withOpacity(0.1),
                border: Border.all(color: _getScoreColor(result.score), width: 4),
              ),
              child: Text(
                '\${result.score}',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: _getScoreColor(result.score),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Pros and Cons
          if (result.pros.isNotEmpty) ...[
            const Text("Puntos Positivos", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...result.pros.map((p) => ListTile(
                  leading: const Icon(Icons.check_circle, color: Colors.green),
                  title: Text(p),
                  dense: true,
                )),
            const SizedBox(height: 16),
          ],

          if (result.cons.isNotEmpty) ...[
            const Text("Puntos Negativos", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...result.cons.map((c) => ListTile(
                  leading: const Icon(Icons.warning, color: Colors.red),
                  title: Text(c),
                  dense: true,
                )),
            const SizedBox(height: 16),
          ],

          // Additives Warnings
          if (result.additivesWarnings.isNotEmpty) ...[
            const Text("Aditivos a vigilar", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...result.additivesWarnings.map((a) {
              Color riskColor = a.riskLevel == 'high' ? Colors.red : (a.riskLevel == 'medium' ? Colors.orange : Colors.yellow);
              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  leading: Icon(Icons.science, color: riskColor),
                  title: Text(a.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(a.description),
                ),
              );
            }),
            const SizedBox(height: 16),
          ],

          // Recommendations
          if (result.recommendations.isNotEmpty) ...[
            const Text("Alternativas Recomendadas", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...result.recommendations.map((r) => Card(
                  color: Colors.green.shade50,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    leading: const Icon(Icons.thumb_up, color: Colors.green),
                    title: Text(r.productName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(r.reason),
                  ),
                )),
          ],
        ],
      ),
    );
  }
}
