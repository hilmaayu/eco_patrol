// lib/core/utils/time_utils.dart
String formatDateTime(DateTime date) {
  const months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}, '
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}

String formatTimeAgo(DateTime date) {
  final now = DateTime.now();
  final difference = now.difference(date);

  if (difference.inDays > 30) {
    return '${difference.inDays ~/ 30} bln lalu';
  } else if (difference.inDays > 0) {
    return '${difference.inDays} hari lalu';
  } else if (difference.inHours > 0) {
    return '${difference.inHours} jam lalu';
  } else if (difference.inMinutes > 0) {
    return '${difference.inMinutes} mnt lalu';
  } else {
    return 'Baru saja';
  }
}
