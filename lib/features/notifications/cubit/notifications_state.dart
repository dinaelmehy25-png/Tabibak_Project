part of 'notifications_cubit.dart';

enum NotificationsStatus { initial, loading, ready, failure }

class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.items = const [],
    this.tab,
    this.message,
    this.messageId = 0,
  });

  final NotificationsStatus status;

  /// Newest first.
  final List<NotificationModel> items;

  /// Selected tab (null = الكل).
  final NotificationGroup? tab;

  /// One-shot text for a toast. [messageId] makes equal texts fire again.
  final String? message;
  final int messageId;

  /// Unread count of a tab (null = all notifications).
  int unreadCount([NotificationGroup? group]) => items
      .where((n) => !n.isRead && (group == null || n.kind.group == group))
      .length;

  /// The notifications of the selected tab.
  List<NotificationModel> get visible =>
      tab == null ? items : items.where((n) => n.kind.group == tab).toList();

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<NotificationModel>? items,
    NotificationGroup? tab,
    bool clearTab = false,
    String? message,
    int? messageId,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      items: items ?? this.items,
      tab: clearTab ? null : (tab ?? this.tab),
      message: message ?? this.message,
      messageId: messageId ?? this.messageId,
    );
  }

  @override
  List<Object?> get props => [status, items, tab, message, messageId];
}
