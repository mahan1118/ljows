import 'package:shamsi_date/shamsi_date.dart';
import 'package:intl/intl.dart';

class AppUtils {
  static String formatMoney(double v) {
    if (v == 0) return '۰';
    final f = NumberFormat('#,###', 'en');
    return toPersian(f.format(v.abs()));
  }

  static String toPersian(String s) {
    const e = ['0','1','2','3','4','5','6','7','8','9',','];
    const p = ['۰','۱','۲','۳','۴','۵','۶','۷','۸','۹','،'];
    for (int i = 0; i < e.length; i++) s = s.replaceAll(e[i], p[i]);
    return s;
  }

  static String toEnglish(String s) {
    const p = ['۰','۱','۲','۳','۴','۵','۶','۷','۸','۹'];
    const e = ['0','1','2','3','4','5','6','7','8','9'];
    for (int i = 0; i < p.length; i++) s = s.replaceAll(p[i], e[i]);
    return s.replaceAll('،', ',').replaceAll(',', '');
  }

  static double parseAmount(String s) =>
      double.tryParse(toEnglish(s.replaceAll(',', ''))) ?? 0;

  static String todayJalali() => dateToJalali(DateTime.now());

  static String dateToJalali(DateTime d) {
    final j = Jalali.fromDateTime(d);
    return '${j.year}/${j.month.toString().padLeft(2,'0')}/${j.day.toString().padLeft(2,'0')}';
  }

  static String firstDayOfYear() {
    final j = Jalali.fromDateTime(DateTime.now());
    return '${j.year}/01/01';
  }
}
