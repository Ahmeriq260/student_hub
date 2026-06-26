import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/auth_controller.dart';
import 'controllers/course_controller.dart';
import 'repositories/course_repository.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'services/course_api_service.dart';
import 'services/course_local_data_source.dart';
import 'utils/app_theme.dart';

void main() {
  runApp(const StudentHubApp());
}

/// App root.
///
/// Composition root for the v3 layered architecture:
/// ```
///   UI (screens / widgets)
///     ↓
///   State Management (AuthController, CourseController)
///     ↓
///   Repository (CourseRepository)
///     ↓
///   API Service (CourseApiService) + Local DB (CourseLocalDataSource)
/// ```
///
/// Each layer is wired via [Provider]. The screens never see the API service
/// or the local data source — only the controller — keeping concerns
/// cleanly separated.
class StudentHubApp extends StatelessWidget {
  const StudentHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Auth layer.
        ChangeNotifierProvider(
          create: (_) => AuthController(AuthService()),
        ),

        // Courses: build the full stack from the bottom up.
        ChangeNotifierProvider<CourseController>(
          create: (_) => CourseController(
            CourseRepository(
              api: CourseApiService(),
              local: CourseLocalDataSource(),
            ),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Student Hub',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.themeData,
        home: const LoginScreen(),
      ),
    );
  }
}
