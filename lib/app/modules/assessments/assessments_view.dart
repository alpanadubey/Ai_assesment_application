// lib/app/modules/assessments/assessments_view.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_theme.dart';
import 'assessments_controller.dart';

class AssessmentsView extends GetView<AssessmentsController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assessments'),
        centerTitle: true,
        backgroundColor: AppTheme.primaryColor,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left,size:28),
          onPressed: () => Get.back(),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: ListView.builder(
          itemCount: controller.assessments.length,
          itemBuilder: (_, idx) {
            // Wrap each tile in its own Obx
            return Obx(() {
              final item     = controller.assessments[idx];
              final selected = controller.selectedIndex.value == idx;

              return GestureDetector(
                onTap: () => controller.select(idx),
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: selected ? AppTheme.primaryColor : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    children: [
                      Image.asset(item.iconPath, width: 32, height: 32),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          item.title,
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge!
                              .copyWith(
                            color: selected ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                      if (selected)
                        const CircleAvatar(
                          radius: 12,
                          backgroundColor: Colors.white,
                          child: Icon(
                            Icons.check,
                            size: 16,
                            color: Colors.blue,
                          ),
                        )
                    ],
                  ),
                ),
              );
            });
          },
        ),
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 50,
          width: double.infinity,
          child: ElevatedButton(
            onPressed: controller.proceed,
            child: const Text('Proceed'),
          ),
        ),
      ),
    );
  }
}
