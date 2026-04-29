import 'dart:async';
import 'package:get/get.dart';
import '../../routes/app_routes.dart';
import '../../services/gemini_service.dart';
import 'widgets/time_over_dialog.dart';

class Question {
  final String text;
  final List<String> options;
  Question(this.text, this.options);
}

class QuizController extends GetxController {
  late String title;
  late String iconPath;

  final isLoading = true.obs;
  final loadingMessage = 'Generating AI questions...'.obs;

  final questions = <Question>[].obs;
  var selectedOptions = <RxList<int>>[];
  var correctAnswers = <Set<int>>[];

  var secondsLeft = 300.obs;
  Timer? _timer;

  // Stores last 5 scores for adaptive difficulty
  static final List<int> _recentScores = [];

  late String _difficulty;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    title = args['title'] as String? ?? 'Quiz';
    iconPath = args['iconPath'] as String? ?? '';
    // Use user-selected difficulty if provided, otherwise fall back to adaptive
    _difficulty = args['difficulty'] as String? ??
        Get.find<GeminiService>().getDifficulty(_recentScores);
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    isLoading.value = true;
    loadingMessage.value =
        'Generating $_difficulty level questions for $title...';

    final gemini = Get.find<GeminiService>();
    final aiQuestions = await gemini.generateQuestions(title, _difficulty);

    questions.value =
        aiQuestions.map((q) => Question(q.text, q.options)).toList();
    correctAnswers = aiQuestions.map((q) => q.correctAnswers).toList();
    selectedOptions = List.generate(questions.length, (_) => <int>[].obs);

    isLoading.value = false;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (secondsLeft.value == 0) {
        t.cancel();
        Get.dialog(const TimeOverDialog(), barrierDismissible: false);
      } else {
        secondsLeft.value--;
      }
    });
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  void toggleOption(int qIndex, int oIndex) {
    final list = selectedOptions[qIndex];
    if (list.contains(oIndex)) {
      list.remove(oIndex);
    } else {
      list.add(oIndex);
    }
  }

  void submit() {
    _timer?.cancel();

    final total = questions.length;
    int skipped = 0;
    int correct = 0;
    final wrongList = <Map<String, String>>[];

    for (var i = 0; i < total; i++) {
      final userSet = selectedOptions[i].toSet();
      if (userSet.isEmpty) {
        skipped++;
      } else {
        final keySet = correctAnswers[i];
        if (userSet.length == keySet.length && userSet.containsAll(keySet)) {
          correct++;
        } else {
          wrongList.add({
            'question': questions[i].text,
            'correct':
                keySet.map((idx) => questions[i].options[idx]).join(', '),
            'user': userSet.map((idx) => questions[i].options[idx]).join(', '),
          });
        }
      }
    }

    final incorrect = total - skipped - correct;
    final percent = total > 0 ? ((correct / total) * 100).round() : 0;

    // Track score for adaptive difficulty
    _recentScores.add(percent);
    if (_recentScores.length > 5) _recentScores.removeAt(0);

    Get.toNamed(
      AppRoutes.RESULT,
      arguments: {
        'title': title,
        'iconPath': iconPath,
        'total': total,
        'correct': correct,
        'skipped': skipped,
        'incorrect': incorrect,
        'percent': percent,
        'wrongAnswers': wrongList,
      },
    );
  }

  String get timerString {
    final m = secondsLeft.value ~/ 60;
    final s = secondsLeft.value % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  int get totalMarks => questions.length * 5;
}
