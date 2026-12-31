part of 'notification_bloc.dart';

abstract class NotificationEvent extends Equatable {
  const NotificationEvent();
}

class EnableNotificationsEvent extends NotificationEvent {
  const EnableNotificationsEvent();

  @override
  List<Object?> get props => [];
}

class DisableNotificationsEvent extends NotificationEvent {
  const DisableNotificationsEvent();

  @override
  List<Object?> get props => [];
}

class SubscribeToTopicEvent extends NotificationEvent {
  final String topic;

  const SubscribeToTopicEvent(this.topic);

  @override
  List<Object?> get props => [topic];
}

class UnsubscribeFromTopicEvent extends NotificationEvent {
  final String topic;

  const UnsubscribeFromTopicEvent(this.topic);

  @override
  List<Object?> get props => [topic];
}
