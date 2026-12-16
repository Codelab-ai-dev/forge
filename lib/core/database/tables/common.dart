import 'package:drift/drift.dart';

import '../../utils/ids.dart';

DateTime nowUtc() => DateTime.now().toUtc();

mixin IdColumn on Table {
  TextColumn get id => text().clientDefault(newId)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

mixin Timestamps on Table {
  DateTimeColumn get createdAt => dateTime().clientDefault(nowUtc)();
  DateTimeColumn get updatedAt => dateTime().clientDefault(nowUtc)();
}

/// Historical records keep the moment of the last explicit user correction.
mixin Editable on Table {
  DateTimeColumn get editedAt => dateTime().nullable()();
}
