class DateHelper {
  static String timeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 365) {
      return '${(difference.inDays / 365).floor()} year${(difference.inDays / 365).floor() == 1 ? '' : 's'} ago';
    } else if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()} month${(difference.inDays / 30).floor() == 1 ? '' : 's'} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
    } else {
      return 'Just now';
    }
  }

  static String daysUntil(DateTime targetDate) {
    final now = DateTime.now();
    final difference = targetDate.difference(now);

    if (difference.inDays < 0) {
      return 'Overdue by ${difference.inDays.abs()} day${difference.inDays.abs() == 1 ? '' : 's'}';
    } else if (difference.inDays == 0) {
      return 'Due today';
    } else if (difference.inDays == 1) {
      return 'Due tomorrow';
    } else if (difference.inDays <= 7) {
      return 'Due in ${difference.inDays} days';
    } else if (difference.inDays <= 30) {
      return 'Due in ${(difference.inDays / 7).ceil()} week${(difference.inDays / 7).ceil() == 1 ? '' : 's'}';
    } else {
      return 'Due in ${(difference.inDays / 30).ceil()} month${(difference.inDays / 30).ceil() == 1 ? '' : 's'}';
    }
  }

  static bool isOverdue(DateTime targetDate) {
    return DateTime.now().isAfter(targetDate);
  }

  static bool isDueSoon(DateTime targetDate, {int days = 3}) {
    final difference = targetDate.difference(DateTime.now()).inDays;
    return difference >= 0 && difference <= days;
  }
}
