import 'package:material_ui/material_ui.dart';

// Imagine a card with a text field and a button:
// - primaryColor (dark): AppBar background, buttons, icons, focused labels
// - surfaceColor (light): card background, text on primary surfaces
// - scaffoldBackgroundColor (light): page background
// - textColor (dark): body and headline text

class ThemeCreator {
  final Color primaryColor;
  final Color surfaceColor;
  final Color textColor;

  const ThemeCreator({
    required this.primaryColor,
    this.surfaceColor = Colors.white,
    this.textColor = Colors.black87,
  });

  ThemeData create() {
    final Color secondaryTint = Color.lerp(primaryColor, Colors.white, 0.92)!;
    const Color mutedColor = Colors.grey;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'Inter',
      primaryColor: primaryColor,
      scaffoldBackgroundColor: Colors.grey[100],
      colorScheme: ColorScheme.light(
        primary: primaryColor,
        onPrimary: surfaceColor,
        secondary: secondaryTint,
        onSecondary: primaryColor,
        surface: surfaceColor,
        onSurface: textColor,
      ),

      // Text Styles
      textTheme: TextTheme(
        bodyLarge: TextStyle(fontSize: 18.0, color: textColor),
        bodyMedium: TextStyle(fontSize: 14.0, color: textColor),
        bodySmall: TextStyle(fontSize: 12.0, color: textColor),
        headlineLarge: TextStyle(
          fontSize: 24.0,
          color: textColor,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          fontSize: 18.0,
          color: textColor,
          fontWeight: FontWeight.bold,
        ),
        headlineSmall: TextStyle(
          fontSize: 14.0,
          color: textColor,
          fontWeight: FontWeight.bold,
        ),
      ),

      // AppBar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: surfaceColor,
        iconTheme: IconThemeData(color: surfaceColor, size: 28.0),
        elevation: 2.0,
        shadowColor: primaryColor.withValues(alpha: 0.4),
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: 1.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
      ),

      // ListTile Theme
      listTileTheme: ListTileThemeData(
        contentPadding: EdgeInsets.zero,
        titleTextStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: 14.0,
          color: textColor,
          fontWeight: FontWeight.bold,
        ),
        dense: true,
        minVerticalPadding: 0,
      ),

      // Input Fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        hintStyle: const TextStyle(color: mutedColor),
        floatingLabelStyle: TextStyle(
          color: primaryColor,
          fontWeight: FontWeight.bold,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: primaryColor, width: 2.0),
        ),
      ),

      // Floating Action Button
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: surfaceColor,
      ),

      // Icon Theme
      iconTheme: IconThemeData(color: primaryColor, size: 24.0),

      // Checkboxes, Radios, Switches
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected)
                  ? primaryColor
                  : Colors.transparent,
        ),
        checkColor: WidgetStateProperty.all(surfaceColor),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color:
                states.contains(WidgetState.selected)
                    ? primaryColor
                    : mutedColor,
            width: 1.5,
          ),
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? primaryColor : mutedColor,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected)
                  ? primaryColor
                  : Colors.grey.shade400,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected)
                  ? primaryColor.withValues(alpha: 0.45)
                  : Colors.grey.shade300,
        ),
      ),

      // TabBar Theme
      tabBarTheme: TabBarThemeData(
        labelColor: surfaceColor,
        unselectedLabelColor: surfaceColor.withValues(alpha: 0.7),
        indicatorColor: surfaceColor,
      ),

      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          foregroundColor: surfaceColor,
          backgroundColor: primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: primaryColor, width: 1.5),
          foregroundColor: primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          textStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }
}
