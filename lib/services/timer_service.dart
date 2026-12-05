import 'dart:async';
import 'package:flutter/foundation.dart';

class TimerService {
  TimerService._() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      currentTime.value = DateTime.now().toUtc();
    });
  }

  static final TimerService instance = TimerService._();

  Timer? _timer;

  final ValueNotifier<DateTime> currentTime = ValueNotifier(DateTime.now().toUtc());
}

final timerService = TimerService.instance;
