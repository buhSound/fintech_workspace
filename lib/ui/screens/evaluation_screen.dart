import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../services/device_interop_service.dart';
import '../widgets/language_toggle_button.dart';

class EvaluationScreen extends StatefulWidget {
  const EvaluationScreen({super.key});

  @override
  State<EvaluationScreen> createState() => _EvaluationScreenState();
}

class _EvaluationScreenState extends State<EvaluationScreen> {
  Map<String, dynamic>? _evaluationData;
  final Map<String, int> _ratings = {};
  String? _loadedLanguageCode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final langCode = Localizations.localeOf(context).languageCode;
    if (_loadedLanguageCode != langCode) {
      _loadedLanguageCode = langCode;
      _loadEvaluationData(langCode);
    }
  }

  Future<void> _loadEvaluationData(String langCode) async {
    final assetPath = langCode == 'en'
        ? 'assets/dataFold/evaluation_en.json'
        : 'assets/dataFold/evaluation.json';

    try {
      final String response = await rootBundle.loadString(assetPath);
      final data = json.decode(response) as Map<String, dynamic>;
      if (!mounted || _loadedLanguageCode != langCode) return;
      setState(() {
        _evaluationData = data;
      });
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.evaluationLoadError(e.toString()))),
      );
      Navigator.pop(context);
    }
  }

  void _submitFeedback() {
    final l10n = AppLocalizations.of(context)!;
    int totalQuestions = 0;
    _evaluationData?.values.forEach((category) {
      totalQuestions += (category as List).length;
    });

    if (_ratings.length < totalQuestions) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.rateAllQuestionsWarning)),
      );
      return;
    }

    final buffer = StringBuffer();
    buffer.writeln('${l10n.evaluationFeedbackHeader}\n');

    _evaluationData?.forEach((categoryName, questions) {
      buffer.writeln(
        '--- ${categoryName.toUpperCase().replaceAll('_', ' ')} ---',
      );
      for (var q in questions) {
        final id = q['id'];
        final title = q['titulo'];
        final score = _ratings[id] ?? 0;
        buffer.writeln('$title\n${l10n.evaluationScoreLine(score)}\n');
      }
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/images/greece.jpg',
                    height: 120,
                    width: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 100,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.evaluationCompletedTitle,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.evaluationCompletedBody,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(dialogContext);

                      final interop = context.read<DeviceInteropService>();
                      await interop.shareContent(
                        buffer.toString(),
                        subject: l10n.evaluationShareSubject,
                      );

                      if (!mounted) return;
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    ),
                    child: Text(
                      l10n.continueButton,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.evaluateAppTitle),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageToggleButton()),
          ),
        ],
      ),
      body: _evaluationData == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            l10n.evaluationIntro,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 24),

          ..._evaluationData!.entries.map((category) {
            final categoryName = category.key
                .toUpperCase()
                .replaceAll('_', ' ');
            final questions = category.value as List;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  categoryName,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                ...questions.map((q) => _buildQuestionCard(q)),
                const Divider(height: 32),
              ],
            );
          }),

          ElevatedButton.icon(
            onPressed: _submitFeedback,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            icon: const Icon(Icons.send),
            label: Text(
              l10n.submitEvaluationButton,
              style: const TextStyle(fontSize: 16),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(Map<String, dynamic> question) {
    final id = question['id'];
    final currentRating = _ratings[id] ?? 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              question['titulo'],
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(5, (index) {
                final starValue = index + 1;
                return IconButton(
                  icon: Icon(
                    starValue <= currentRating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 32,
                  ),
                  onPressed: () {
                    setState(() {
                      _ratings[id] = starValue;
                    });
                  },
                );
              }),
            ),

            const SizedBox(height: 8),
            Text(
              question['min'],
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            Text(
              question['max'],
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}