import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_theme.dart';
import 'quiz_controller.dart';

class InwardRightNotchClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final notch = 12.0;
    final halfH = size.height / 2;

    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width - notch, 0)
      ..lineTo(size.width, halfH)
      ..lineTo(size.width - notch, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> old) => false;
}

class QuizView extends GetView<QuizController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, size: 28),
          onPressed: () => Get.back(),
        ),
        title: Text(controller.title),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 24),
                  Obx(() => Text(
                        controller.loadingMessage.value,
                        style: const TextStyle(
                            fontSize: 14, color: Colors.grey),
                        textAlign: TextAlign.center,
                      )),
                  const SizedBox(height: 8),
                  const Text(
                    'AI is crafting fresh questions just for you',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          children: [
            Container(
              color: Colors.grey.shade100,
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _InfoItem(
                    icon: Icons.help_outline,
                    text: '${controller.questions.length} Questions',
                  ),
                  Obx(() => _InfoItem(
                        icon: Icons.watch_later_outlined,
                        text: controller.timerString,
                      )),
                  _InfoItem(
                    icon: Icons.star_outline,
                    text: '${controller.totalMarks} Marks',
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller.questions.length,
                itemBuilder: (_, qIdx) {
                  final q = controller.questions[qIdx];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        widthFactor: 1.0,
                        child: ClipPath(
                          clipper: InwardRightNotchClipper(),
                          child: Container(
                            color: Colors.black,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            child: Text(
                              'Question ${qIdx + 1}.',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          q.text,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...List.generate(q.options.length, (oIdx) {
                        return Obx(() {
                          final selected = controller
                              .selectedOptions[qIdx]
                              .contains(oIdx);
                          return GestureDetector(
                            onTap: () =>
                                controller.toggleOption(qIdx, oIdx),
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppTheme.primaryColor.withOpacity(0.1)
                                    : Colors.white,
                                border: Border.all(
                                  color: selected
                                      ? AppTheme.primaryColor
                                      : Colors.grey.shade300,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    '${String.fromCharCode(65 + oIdx)}.',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: selected
                                          ? AppTheme.primaryColor
                                          : Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Checkbox(
                                    value: selected,
                                    onChanged: (_) =>
                                        controller.toggleOption(qIdx, oIdx),
                                    activeColor: AppTheme.primaryColor,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      q.options[oIdx],
                                      style: TextStyle(
                                        color: selected
                                            ? AppTheme.primaryColor
                                            : Colors.black87,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        });
                      }),
                      const SizedBox(height: 24),
                    ],
                  );
                },
              ),
            ),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: controller.submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                ),
                child: const Text('Submit'),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppTheme.primaryColor),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 14)),
      ],
    );
  }
}
