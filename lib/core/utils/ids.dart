import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Time-ordered UUID v7, stable across devices for future sync.
String newId() => _uuid.v7();
