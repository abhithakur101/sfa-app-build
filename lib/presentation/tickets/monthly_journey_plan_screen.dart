import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'create_plan_screen.dart';
import 'create_plan_viewmodel.dart';

class MonthlyJourneyPlanScreen extends StatelessWidget {
  const MonthlyJourneyPlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<CreatePlanViewModel>()) {
      Get.lazyPut(() => CreatePlanViewModel());
    }
    return const CreatePlanScreen(title: 'Monthly Journey Plan');
  }
}
