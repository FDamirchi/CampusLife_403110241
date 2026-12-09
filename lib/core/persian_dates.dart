import 'locale.dart';
import 'package:flutter/material.dart';

const persianMonths = ['فروردین','اردیبهشت','خرداد','تیر','مرداد','شهریور','مهر','آبان','آذر','دی','بهمن','اسفند'];
class PersianDate {
  const PersianDate(this.year, this.month, this.day);
  final int year, month, day;
  static const _breaks = [-61,9,38,199,426,686,756,818,1111,1181,1210,1635,2060,2097,2192,2262,2324,2394,2456,3178];
  static DateTime _newYear(int jy) {
    final gy = jy + 621;
    int leapJ = -14, jp = _breaks.first, jump = 0;
    for (final jm in _breaks.skip(1)) {
      jump = jm - jp;
      if (jy < jm) break;
      leapJ += (jump ~/ 33) * 8 + ((jump % 33) ~/ 4);
      jp = jm;
    }
    final n = jy - jp;
    leapJ += (n ~/ 33) * 8 + (((n % 33) + 3) ~/ 4);
    if (jump % 33 == 4 && jump - n == 4) leapJ++;
    final leapG = gy ~/ 4 - (((gy ~/ 100 + 1) * 3) ~/ 4) - 150;
    return DateTime.utc(gy, 3, 20 + leapJ - leapG);
  }
  factory PersianDate.fromDate(DateTime date) {
    final utc = DateTime.utc(date.year, date.month, date.day);
    int y = date.year - 621;
    if (utc.isBefore(_newYear(y))) y--;
    final days = utc.difference(_newYear(y)).inDays;
    return days < 186 ? PersianDate(y, days ~/ 31 + 1, days % 31 + 1) : PersianDate(y, (days - 186) ~/ 30 + 7, (days - 186) % 30 + 1);
  }
  int get daysInMonth => month <= 6 ? 31 : month < 12 ? 30 : _newYear(year + 1).difference(_newYear(year)).inDays - 336;
  DateTime toDate() {
    final days = month <= 6 ? (month - 1) * 31 : 186 + (month - 7) * 30;
    final d = _newYear(year).add(Duration(days: days + day - 1));
    return DateTime(d.year, d.month, d.day);
  }
  PersianDate shiftMonth(int offset) {
    final i = year * 12 + month - 1 + offset;
    return PersianDate(i ~/ 12, i % 12 + 1, 1);
  }
  @override String toString() => '$year/${month.toString().padLeft(2, '0')}/${day.toString().padLeft(2, '0')}';
}
Future<DateTime?> pickPersianDate(BuildContext context, DateTime initial) async {
  if (AppLocale.english) {
    return showDatePicker(context: context, initialDate: initial, firstDate: DateTime(1900), lastDate: DateTime(2200));
  }
  var selected = PersianDate.fromDate(initial);
  var month = PersianDate(selected.year, selected.month, 1);
  return showDialog<DateTime>(context: context, builder: (dialog) => StatefulBuilder(builder: (context, setState) => AlertDialog(
    title: const Text('انتخاب تاریخ شمسی'),
    content: SizedBox(width: 350, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Row(children: [IconButton(onPressed: () => setState(() => month = month.shiftMonth(-1)), icon: const Icon(Icons.chevron_right)), Expanded(child: Text('${persianMonths[month.month-1]} ${month.year}', textAlign: TextAlign.center)), IconButton(onPressed: () => setState(() => month = month.shiftMonth(1)), icon: const Icon(Icons.chevron_left))]),
      Row(children: [for (int i=0;i<7;i++) Expanded(child: Center(child: Text(const ['ش','ی','د','س','چ','پ','ج'][(i+AppLocale.weekStart)%7])))]),
      GridView.count(crossAxisCount: 7, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), children: [
        for (int i=0; i<((month.toDate().weekday+1)-AppLocale.weekStart)%7; i++) const SizedBox.shrink(),
        for (int d=1; d<=month.daysInMonth; d++) InkWell(onTap: () => setState(() => selected=PersianDate(month.year,month.month,d)), child: Center(child: Text('$d', style: TextStyle(fontWeight: selected.year==month.year && selected.month==month.month && selected.day==d ? FontWeight.bold : FontWeight.normal, color: selected.year==month.year && selected.month==month.month && selected.day==d ? Theme.of(context).colorScheme.primary : null)))),
      ]), Text(tr('انتخاب: $selected', "Selected: $selected")),
    ]))),
    actions: [TextButton(onPressed: () => Navigator.pop(dialog), child: Text(tr('انصراف', "Cancel"))), FilledButton(onPressed: () => Navigator.pop(dialog,selected.toDate()), child: Text(tr('تأیید', "Confirm")))],
  )));
}
