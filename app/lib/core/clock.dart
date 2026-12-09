import 'package:uuid/uuid.dart';

/// Time source, injected so tests use a fake clock («الوقت والنت fake»).
abstract interface class Clock {
  DateTime now();
}

class SystemClock implements Clock {
  const new();

  @override
  DateTime now() => DateTime.now();
}

/// Event ids are made on the device («UUID لكل حدث»).
abstract interface class IdGenerator {
  String newId();
}

class UuidGenerator implements IdGenerator {
  const new();

  static const Uuid _uuid = Uuid();

  @override
  String newId() => _uuid.v4();
}
