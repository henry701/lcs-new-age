import 'package:lcs_new_age/i18n/i18n.dart';

const _monthNames = [
  "January",
  "February",
  "March",
  "April",
  "May",
  "June",
  "July",
  "August",
  "September",
  "October",
  "November",
  "December",
];

const _monthShortNames = [
  "Jan",
  "Feb",
  "Mar",
  "Apr",
  "May",
  "Jun",
  "Jul",
  "Aug",
  "Sep",
  "Oct",
  "Nov",
  "Dec",
];

String getMonth(int month) => LcsI18n.tr(_monthNames[month - 1]);

String _lowercaseMonthInPortuguese(String month) =>
    LcsI18n.currentLocale.startsWith('pt') ? month.toLowerCase() : month;

String getMonthInSentence(int month) =>
    _lowercaseMonthInPortuguese(getMonth(month));

String getMonthShort(int month) => LcsI18n.tr(_monthShortNames[month - 1]);

String getMonthShortInSentence(int month) =>
    _lowercaseMonthInPortuguese(getMonthShort(month));
