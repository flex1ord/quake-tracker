/// Человеческие подписи времени без подключения локали intl.
///
/// `DateFormat` с русской локалью требует инициализации date-символов, а для
/// «два часа назад» это оверкилл: считаем руками, зато одинаково на всех
/// платформах и в тестах.
extension RelativeTimeX on DateTime {
  /// «только что», «12 мин назад», «3 ч назад», «вчера», «14 дек».
  String relativeTo(DateTime now) {
    final moment = toLocal();
    final current = now.toLocal();
    final diff = current.difference(moment);

    if (diff.isNegative) return 'только что';
    if (diff.inMinutes < 1) return 'только что';
    if (diff.inMinutes < 60) return '${diff.inMinutes} мин назад';
    if (diff.inHours < 24) return '${diff.inHours} ч назад';
    if (diff.inDays == 1) return 'вчера';
    if (diff.inDays < 7) return '${diff.inDays} дн назад';

    return '${moment.day} ${_month(moment.month)}';
  }

  /// Короткая дата для деталки: 14 дек 2025, 19:42.
  String shortStamp() {
    final moment = toLocal();
    final time =
        '${moment.hour.toString().padLeft(2, '0')}:'
        '${moment.minute.toString().padLeft(2, '0')}';
    return '${moment.day} ${_month(moment.month)} ${moment.year}, $time';
  }

  static String _month(int month) {
    const months = [
      'янв',
      'фев',
      'мар',
      'апр',
      'мая',
      'июн',
      'июл',
      'авг',
      'сен',
      'окт',
      'ноя',
      'дек',
    ];
    return months[month - 1];
  }
}
