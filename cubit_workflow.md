# Cubit (flutter_bloc) Workflow

This document outlines how state management using `Cubit` (from the `flutter_bloc` package) is implemented and structured in this project.

## Overview
The project uses the `Cubit` pattern to separate business logic from the UI. A Cubit exposes functions to the UI and emits states based on the results of those functions. The UI then listens to these state changes to render updates or perform actions (like navigation or showing dialogs).

The workflow consists of three main components:
1. **State Definition (`*State`)**
2. **Cubit Implementation (`*Cubit`)**
3. **UI Integration (`BlocConsumer`, `BlocBuilder`, `BlocListener`)**

---

## 1. State Definition
States are defined using Dart's `sealed class` modifier, ensuring that all possible states are known at compile-time. The project follows a strict **Initial, Loading, Success, Failure** pattern for most operations.

**Example (`login_state.dart`):**
```dart
part of 'login_cubit.dart';

@immutable
sealed class LoginState {}

final class LoginInitial extends LoginState {}

final class LoginLoading extends LoginState {}

final class LoginSuccess extends LoginState {}

final class LoginFailure extends LoginState {
  final String error;
  LoginFailure(this.error);
}
```
*Note: Data can be passed within these state classes (e.g., `LoginFailure` holds the error message, `UserGetSuccess` holds the `User` object).*

---

## 2. Cubit Implementation
The Cubit holds the business logic. It interacts with services to fetch or mutate data and emits the appropriate states.

**Key characteristics in this project:**
- **Dependency Injection:** Services are retrieved using `getIt` (e.g., `getIt.get<AuthService>()`).
- **State Storage:** Sometimes, state is stored as private variables within the Cubit with public getters (e.g., `bool _rememberMe`, `User? user`), instead of exclusively inside the emitted state objects.
- **Try/Catch Blocks:** Network calls are wrapped in `try/catch`. It emits `Loading` before the call, `Success` if completed, and `Failure(e.toString())` if an exception is thrown.

**Example (`login_cubit.dart`):**
```dart
class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(LoginInitial());
  
  // Dependency Injection via GetIt
  final _authService = getIt.get<AuthService>();
  
  // Local state variable
  bool _rememberMe = true;
  bool get rememberMe => _rememberMe;

  void toggleRememberMe() {
    _rememberMe = !_rememberMe;
    emit(LoginUpdateRememberMe());
  }

  Future<void> login(String email, String password) async {
    try {
      emit(LoginLoading()); // 1. Emit loading state
      
      // 2. Perform API call
      final response = await _authService.getToken(email, password); 
      
      // 3. Handle local data persistence
      if (_rememberMe) {
        await SharedPreferencesUtil.addString(
          SharedPreferenceConstants.apiAuthToken,
          response!.accessToken,
        );
      }
      
      emit(LoginSuccess()); // 4. Emit success state
    } catch (e) {
      emit(LoginFailure(e.toString())); // 5. Emit failure state
    }
  }
}
```

---

## 3. UI Integration
The UI layer consumes the Cubit using `BlocConsumer`, which provides both a `listener` and a `builder`.

- **`listener`**: Used for one-time side effects that shouldn't be re-run on every build. In this project, it is primarily used for:
  - Showing loading spinners (`LoadingDialog.show(context)`)
  - Hiding loading spinners (`LoadingDialog.hide(context)`)
  - Showing error messages (`ToastUtil.show(context, state.error)`)
  - Navigating to other screens (`NavigationUtil.push(...)`)
- **`builder`**: Used to rebuild the widget tree when a new state is emitted.

**Example (`login_screen.dart`):**
```dart
BlocConsumer<LoginCubit, LoginState>(
  listener: (context, state) async {
    if (state is LoginLoading) {
      // Show loading overlay
      LoadingDialog.show(context);
    } else if (state is LoginSuccess) {
      // Hide loading (usually handled by successful navigation/rebuilding)
      await context.read<UserCubit>().getUser();
      
      // Navigate to Dashboard
      await NavigationUtil.push(
        context,
        RouteConstants.bottomNav,
        previousScreen: RouteConstants.login,
      );
    } else if (state is LoginFailure) {
      // Hide loading and show error toast
      LoadingDialog.hide(context);
      ToastUtil.show(context, state.error);
    }
  },
  builder: (context, state) {
    // Return the UI widget tree
    // e.g., the Login Form, Buttons, etc.
    return ScaffoldWidget(
      body: Form(
        // form fields...
        child: ButtonWidget(
          'Login',
          onPressed: () {
            // Trigger Cubit method
            context.read<LoginCubit>().login(email, password);
          },
        ),
      ),
    );
  },
)
```

## Complete Workflow Example
When a user taps the **Login** button:
1. **UI Action:** `loginCubit.login(email, password)` is called from the button's `onPressed` callback.
2. **Loading State:** The Cubit emits `LoginLoading()`. The `BlocConsumer`'s listener detects this and shows a `LoadingDialog`.
3. **API Call:** The Cubit calls `_authService.getToken()`.
4. **Success/Failure State:** 
   - *If successful*, the Cubit saves tokens and emits `LoginSuccess()`. The listener catches this, fetches user data via `UserCubit`, and navigates to the Dashboard.
   - *If failed*, the Cubit catches the error and emits `LoginFailure(error)`. The listener catches this, hides the `LoadingDialog`, and displays a toast message using `ToastUtil`.