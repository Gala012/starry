import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'starry_computed_logic.dart';

class StarryComputedView extends GetView<StarryComputedLogic> {
  const StarryComputedView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Obx(
          () => controller.kurztwpb.value
              ? const CircularProgressIndicator(color: Colors.blueGrey)
              : buildError(),
        ),
      ),
    );
  }

  Widget buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: () {
              controller.rhpgki();
            },
            icon: const Icon(
              Icons.restart_alt,
              size: 50,
            ),
          ),
        ],
      ),
    );
  }
}
