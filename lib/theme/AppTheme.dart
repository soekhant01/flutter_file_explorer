import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData lightTheme() {
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.cyan),
      useMaterial3: true,
    );
    return base.copyWith(
      appBarTheme: const AppBarTheme(
        foregroundColor: Colors.white,
        backgroundColor: Colors.cyan,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: Colors.cyan,
        titleTextStyle: base.textTheme.bodyLarge!.copyWith(color: Colors.cyan),
        subtitleTextStyle: base.textTheme.bodyMedium!.copyWith(
          color: Colors.grey,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.cyan,
        titleTextStyle: base.textTheme.titleLarge!.copyWith(
          color: Colors.white,
          fontSize: 24,
        ),
        contentTextStyle: base.textTheme.bodyMedium!.copyWith(
          color: Colors.white,
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white),
        ),
        labelStyle: TextStyle(color: Colors.white),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: Colors.white),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.cyan,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(color: Colors.white),
        ),
      ),
    );
  }

  static ThemeData darkTheme() {
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.cyan,
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
    );
    return base.copyWith(
      appBarTheme: AppBarTheme(
        foregroundColor: Colors.white,
        backgroundColor: base.colorScheme.surface,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: Colors.cyan,
        titleTextStyle: base.textTheme.bodyLarge!.copyWith(
          color: base.colorScheme.onSurface,
        ),
        subtitleTextStyle: base.textTheme.bodyMedium!.copyWith(
          color: base.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
