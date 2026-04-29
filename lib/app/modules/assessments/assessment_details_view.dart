import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_theme.dart';
import 'assessment_details_controller.dart';

class AssessmentDetailsView extends GetView<AssessmentDetailsController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assessment Details'),
        centerTitle: true,
        backgroundColor: AppTheme.primaryColor,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left,size: 32,),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Icon and title
            Image.asset(
              controller.iconPath,
              width: 80,
              height: 80,
            ),
            const SizedBox(height: 16),
            Text(
              controller.title,
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(color: Colors.black87),
            ),
            const SizedBox(height: 24),

            // Illustration (add this asset)
            Expanded(
              child: Center(
                child: Image.asset(
                  'assets/images/assessment_illustration.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Details rows
            DetailRow(label: '${controller.questions} Questions'),
            const SizedBox(height: 16),
            DetailRow(label: '${controller.marks} Marks'),
            const SizedBox(height: 16),
            DetailRow(label: '${controller.duration} Minutes'),
            const SizedBox(height: 24),

            // Description box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                border: Border(
                  left: BorderSide(
                    color: AppTheme.primaryColor,
                    width: 4.5,
                  ),
                  right: BorderSide(
                    color: AppTheme.primaryColor,
                    width: 1.0,
                  ),

                  top: BorderSide(
                    color: AppTheme.primaryColor,
                    width: 1.0,
                  ),
                  bottom: BorderSide(
                    color: AppTheme.primaryColor,
                    width: 1.0,
                  ),


                ),

                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                controller.description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 14,
                  height: 1.4,
                  color: Colors.black87,
                ),

              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Difficulty Level',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black54),
            ),
            const SizedBox(height: 10),
            Obx(() => Row(
              children: controller.difficulties.map((level) {
                final isSelected = controller.selectedDifficulty.value == level;
                final color = level == 'easy'
                    ? Colors.green
                    : level == 'medium'
                        ? Colors.orange
                        : Colors.red;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: GestureDetector(
                      onTap: () => controller.setDifficulty(level),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? color : color.withOpacity(0.08),
                          border: Border.all(color: color, width: 1.5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          level[0].toUpperCase() + level.substring(1),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : color,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            )),
            const SizedBox(height: 14),
            SizedBox(
              height: 50,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: controller.startTest,
                child: const Text('Start'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DetailRow extends StatelessWidget {
  final String label;
  const DetailRow({Key? key, required this.label}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.bodyLarge,
    );
  }
}
