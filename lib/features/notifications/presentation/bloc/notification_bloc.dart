import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wassal/core/utils/error_handler.dart';
import 'package:wassal/features/notifications/data/datasources/notification_remote_datasource.dart';

part 'notification_event.dart';
part 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final NotificationRemoteDataSource remoteDataSource;

  NotificationBloc({required this.remoteDataSource})
      : super(const NotificationInitial()) {
    on<EnableNotificationsEvent>(_onEnableNotifications);
    on<DisableNotificationsEvent>(_onDisableNotifications);
    on<SubscribeToTopicEvent>(_onSubscribeTopic);
    on<UnsubscribeFromTopicEvent>(_onUnsubscribeTopic);
  }

  Future<void> _onEnableNotifications(
    EnableNotificationsEvent event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      final granted = await remoteDataSource.requestPermission();
      if (!granted) {
        emit(const NotificationsDisabled());
        return;
      }
      final token = await remoteDataSource.getDeviceToken();
      emit(NotificationsEnabled(token: token));
    } catch (e) {
      emit(NotificationError(ErrorHandler.getErrorMessage(e)));
    }
  }

  Future<void> _onDisableNotifications(
    DisableNotificationsEvent event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await remoteDataSource.deleteToken();
      emit(const NotificationsDisabled());
    } catch (e) {
      emit(NotificationError(ErrorHandler.getErrorMessage(e)));
    }
  }

  Future<void> _onSubscribeTopic(
    SubscribeToTopicEvent event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await remoteDataSource.subscribeToTopic(event.topic);
      emit(SubscribedToTopic(event.topic));
    } catch (e) {
      emit(NotificationError(ErrorHandler.getErrorMessage(e)));
    }
  }

  Future<void> _onUnsubscribeTopic(
    UnsubscribeFromTopicEvent event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await remoteDataSource.unsubscribeFromTopic(event.topic);
      emit(UnsubscribedFromTopic(event.topic));
    } catch (e) {
      emit(NotificationError(ErrorHandler.getErrorMessage(e)));
    }
  }
}
