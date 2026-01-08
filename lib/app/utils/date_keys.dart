import 'package:intl/intl.dart';

final _dateKeyFmt = DateFormat('yyyy-MM-dd');

String dateKeyOf(DateTime dtLocal) => _dateKeyFmt.format(dtLocal);

DateTime startOfDay(DateTime dtLocal) =>
    DateTime(dtLocal.year, dtLocal.month, dtLocal.day);

DateTime startOfNextDay(DateTime dtLocal) => DateTime(
  dtLocal.year,
  dtLocal.month,
  dtLocal.day,
).add(const Duration(days: 1));
