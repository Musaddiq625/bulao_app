# Named Routing Workflow

This document explains how named routing is structured and used in this Flutter project.

The routing mechanism is divided into three main components:
1. **Route Constants** ([route_constants.dart](file:///Users/musaddiq/Documents/GitHub/sisa_flutter/lib/src/routes/route_constants.dart))
2. **Route Generator** ([generated_routes.dart](file:///Users/musaddiq/Documents/GitHub/sisa_flutter/lib/src/routes/generated_routes.dart))
3. **Navigation Utility** ([navigation_util.dart](file:///Users/musaddiq/Documents/GitHub/sisa_flutter/lib/src/utils/navigation_util.dart))

## 1. Route Constants (`RouteConstants`)
All route names are defined as static constant strings in the `RouteConstants` class. This prevents typos and centralizes all route names in one place.

**Example:**
```dart
abstract class RouteConstants {
  static const String splash = '/';
  static const String login = '/login';
  // ... other routes
}
```

## 2. Route Generator (`onGenerateRoute`)
The `onGenerateRoute` function acts as a factory that returns a `MaterialPageRoute` based on the requested route name. It switches over `settings.name`, matches it with `RouteConstants`, and handles passing any necessary arguments to the target screens.

**Example:**
```dart
Route<dynamic> onGenerateRoute(RouteSettings settings) {
  MaterialPageRoute<dynamic> materialRoute(Widget widget) {
    return MaterialPageRoute(builder: (context) => widget);
  }

  switch (settings.name) {
    case RouteConstants.splash:
      return materialRoute(const SplashScreen());
    case RouteConstants.verifyEmail:
      // Passing arguments to the screen
      return materialRoute(
        VerifyYourEmailScreen(
          params: settings.arguments! as VerifyYourEmailParams,
        ),
      );
    // ... other cases
    default:
      return materialRoute(const SplashScreen());
  }
}
```
*Note: This function is typically assigned to the `onGenerateRoute` property of your `MaterialApp`.*

## 3. Navigation Utility (`NavigationUtil`)
Instead of calling Flutter's built-in `Navigator` directly from UI components, this project uses a wrapper class called `NavigationUtil`. This class provides static methods for common navigation actions (`push`, `pushReplace`, `pop`, `popAllAndPush`, etc.).

Using this utility class offers several architectural benefits:
- **Logging:** Automatically logs navigation events, including the route name and the previous screen.
- **Keyboard Management:** Ensures the keyboard is dismissed (`FocusManager.instance.primaryFocus?.unfocus()`) before any navigation occurs, preventing UI glitches during transitions.
- **Consistency:** Enforces passing the `previousScreen` parameter for better tracking and debugging.

**Example:**
```dart
abstract class NavigationUtil {
  static Future<dynamic> push<T>(
    BuildContext context,
    String routeName, {
    required String previousScreen,
    dynamic args,
  }) {
    LoggerUtil.logs('push to $routeName');
    FocusManager.instance.primaryFocus?.unfocus();
    
    return Navigator.pushNamed(context, routeName, arguments: args);
  }
}
```

## Complete Workflow Example
When a user taps a button to go to the Login screen, the following sequence occurs:

1. **Trigger Navigation:** The UI layer calls the utility method and passes the route constant.
   ```dart
   NavigationUtil.push(
     context, 
     RouteConstants.login, 
     previousScreen: 'Splash',
   );
   ```
2. **Utility Processing:** `NavigationUtil.push` logs the event, unfocuses the keyboard, and delegates to Flutter's `Navigator.pushNamed(context, '/login')`.
3. **Route Generation:** Flutter's Navigator triggers the `onGenerateRoute` callback with `settings.name == '/login'`.
4. **Screen Rendering:** `onGenerateRoute` matches `RouteConstants.login` in the switch statement and returns `MaterialPageRoute(builder: (context) => const LoginScreen())`.
5. **Completion:** The `LoginScreen` is successfully pushed onto the navigation stack.
