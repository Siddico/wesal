import 'package:flutter_test/flutter_test.dart';
import 'package:wassal/config/routes/app_routes.dart';
import 'package:wassal/features/notifications/data/services/notification_handler.dart';

void main() {
  group('NotificationHandler.resolveRouteFromData', () {
    test('routes explicit safe internal route', () {
      expect(
        NotificationHandler.resolveRouteFromData({'route': '/mosque/abc123'}),
        '/mosque/abc123',
      );
    });

    test('blocks unsafe external/open-redirect routes', () {
      expect(
        NotificationHandler.resolveRouteFromData({
          'route': 'https://evil.com',
          'mosqueId': 'm42',
        }),
        '/mosque/m42',
      );
      expect(
        NotificationHandler.resolveRouteFromData({'route': '//evil.com'}),
        AppRoutes.home,
      );
    });

    test('routes admin/report/pending_mosque payloads to admin panel', () {
      expect(
        NotificationHandler.resolveRouteFromData({'type': 'report'}),
        AppRoutes.adminPanel,
      );
      expect(
        NotificationHandler.resolveRouteFromData({'type': 'pending_mosque'}),
        AppRoutes.adminPanel,
      );
    });

    test('routes mosqueId payload to mosque details page', () {
      expect(
        NotificationHandler.resolveRouteFromData({'mosqueId': 'mosque_7'}),
        '/mosque/mosque_7',
      );
    });
  });
}
