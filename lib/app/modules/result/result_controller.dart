import 'package:get/get.dart';
import '../../routes/app_routes.dart';
import '../../services/gemini_service.dart';

class ResultController extends GetxController {
  late final String title;
  late final String iconPath;
  late final int total;
  late final int correct;
  late final int skipped;
  late final int incorrect;
  late final int percent;
  late final List<Map<String, String>> wrongAnswers;

  final performanceInsight = ''.obs;
  final isLoadingInsight = true.obs;

  final explanations = <String>[].obs;
  final isLoadingExplanations = false.obs;
  final showExplanations = false.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    title = args['title'] as String? ?? 'Result';
    iconPath = args['iconPath'] as String? ?? '';
    total = args['total'] as int? ?? 0;
    correct = args['correct'] as int? ?? 0;
    skipped = args['skipped'] as int? ?? 0;
    incorrect = args['incorrect'] as int? ?? 0;
    percent = args['percent'] as int? ?? 0;

    wrongAnswers = [];
    final rawWrong = args['wrongAnswers'];
    if (rawWrong is List) {
      for (final item in rawWrong) {
        if (item is Map) {
          wrongAnswers.add(
            Map<String, String>.from(
              item.map((k, v) => MapEntry(k.toString(), v.toString())),
            ),
          );
        }
      }
    }

    _loadInsight();
  }

  Future<void> _loadInsight() async {
    isLoadingInsight.value = true;
    final gemini = Get.find<GeminiService>();
    performanceInsight.value = await gemini.getPerformanceInsight(
      topic: title,
      percent: percent,
      correct: correct,
      incorrect: incorrect,
      skipped: skipped,
    );
    isLoadingInsight.value = false;
  }

  Future<void> checkAnswers() async {
    if (wrongAnswers.isEmpty) {
      Get.snackbar(
        'Perfect Score!',
        'You answered all questions correctly!',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    showExplanations.value = true;
    if (explanations.isNotEmpty) return;

    isLoadingExplanations.value = true;
    final gemini = Get.find<GeminiService>();

    final results = <String>[];
    for (final wrong in wrongAnswers) {
      final explanation = await gemini.explainWrongAnswer(
        question: wrong['question'] ?? '',
        correctAnswer: wrong['correct'] ?? '',
        userAnswer: wrong['user'] ?? '',
        topic: title,
      );
      results.add(explanation);
    }

    explanations.value = results;
    isLoadingExplanations.value = false;
  }

  void done() {
    Get.offAllNamed(AppRoutes.HOME);
  }
}
