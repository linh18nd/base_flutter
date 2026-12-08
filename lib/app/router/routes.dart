/// Route paths.
///
/// GoRouter needs a relative path on nested routes, so a child route has a
/// segment constant (used in `app_router.dart`) and a full path built from
/// it (used to navigate). Both come from here, so they can't drift apart.
abstract final class Routes {
  static const root = '/';
  static const home = '/home';
  static const searchSegment = 'search';
  static const search = '$home/$searchSegment';
  static const notifications = '/notifications';
  static const settings = '/settings';
}
