part of 'notification_bloc.dart';

abstract class NotificationState extends Equatable {
  const NotificationState();
}

class NotificationInitial extends NotificationState {
  const NotificationInitial();

  @override
  List<Object?> get props => [];
}

class NotificationsEnabled extends NotificationState {
  final String? token;

  const NotificationsEnabled({this.token});

  @override
  List<Object?> get props => [token];
}

class NotificationsDisabled extends NotificationState {
  const NotificationsDisabled();

  @override
  List<Object?> get props => [];
}

class SubscribedToTopic extends NotificationState {
  final String topic;

  const SubscribedToTopic(this.topic);

  @override
  List<Object?> get props => [topic];
}

class UnsubscribedFromTopic extends NotificationState {
  final String topic;

  const UnsubscribedFromTopic(this.topic);

  @override
  List<Object?> get props => [topic];
}

class NotificationError extends NotificationState {
  final String message;

  const NotificationError(this.message);

  @override
  List<Object?> get props => [message];
}
