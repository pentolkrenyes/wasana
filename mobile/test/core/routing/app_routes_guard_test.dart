import 'package:flutter_test/flutter_test.dart';
import 'package:wasana_mobile/core/routing/app_routes.dart';
import 'package:wasana_mobile/features/auth/presentation/auth_session_provider.dart';
import 'package:wasana_mobile/shared/models/user_model.dart';

void main() {
  const customerUser = UserModel(
    id: 1,
    name: 'Aulia Putri',
    phone: '6281234567890',
    role: UserRole.customer,
  );

  const adminUser = UserModel(
    id: 2,
    name: 'Admin WASANA',
    phone: '6285869757356',
    role: UserRole.admin,
  );

  group('AppRoutes role & session guard', () {
    test('redirects non-splash routes to /splash while initializing', () {
      const initializing = AuthSessionState.initializing();
      expect(
        AppRoutes.evaluateRedirect(
          location: AppRoutes.splash,
          authState: initializing,
        ),
        isNull,
      );
      expect(
        AppRoutes.evaluateRedirect(
          location: AppRoutes.adminDashboard,
          authState: initializing,
        ),
        AppRoutes.splash,
      );
    });

    test(
      'allows public routes for guest but redirects protected routes to login',
      () {
        const guest = AuthSessionState.unauthenticated();

        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.welcome,
            authState: guest,
          ),
          isNull,
        );
        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.login,
            authState: guest,
          ),
          isNull,
        );
        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.register,
            authState: guest,
          ),
          isNull,
        );
        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.home,
            authState: guest,
          ),
          isNull,
        );
        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.packages,
            authState: guest,
          ),
          isNull,
        );
        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.packageDetailPath(1),
            authState: guest,
          ),
          isNull,
        );
        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.gallery,
            authState: guest,
          ),
          isNull,
        );
        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.contact,
            authState: guest,
          ),
          isNull,
        );

        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.bookingCreate,
            authState: guest,
          ),
          AppRoutes.login,
        );
        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.myBookings,
            authState: guest,
          ),
          AppRoutes.login,
        );
        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.profile,
            authState: guest,
          ),
          AppRoutes.login,
        );
        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.adminDashboard,
            authState: guest,
          ),
          AppRoutes.login,
        );
      },
    );

    test(
      'blocks customer from admin/auth pages and keeps admin in /admin/*',
      () {
        const customer = AuthSessionState.authenticated(customerUser);
        const admin = AuthSessionState.authenticated(adminUser);

        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.home,
            authState: customer,
          ),
          isNull,
        );
        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.bookingCreate,
            authState: customer,
          ),
          isNull,
        );
        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.myBookings,
            authState: customer,
          ),
          isNull,
        );
        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.adminDashboard,
            authState: customer,
          ),
          AppRoutes.home,
        );
        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.login,
            authState: customer,
          ),
          AppRoutes.home,
        );
        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.welcome,
            authState: customer,
          ),
          AppRoutes.home,
        );

        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.adminDashboard,
            authState: admin,
          ),
          isNull,
        );
        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.adminClients,
            authState: admin,
          ),
          isNull,
        );
        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.home,
            authState: admin,
          ),
          AppRoutes.adminDashboard,
        );
        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.login,
            authState: admin,
          ),
          AppRoutes.adminDashboard,
        );
        expect(
          AppRoutes.evaluateRedirect(
            location: AppRoutes.myBookings,
            authState: admin,
          ),
          AppRoutes.adminDashboard,
        );
      },
    );
  });
}
