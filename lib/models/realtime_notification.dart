class RealtimeNotification {
  const RealtimeNotification({
    required this.orderId,
    required this.title,
    required this.message,
    required this.createdAt,
    this.status,
  });

  final String orderId;
  final String title;
  final String message;
  final DateTime createdAt;
  final String? status;
}
