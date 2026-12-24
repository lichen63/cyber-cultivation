import 'package:flutter/material.dart';

/// Theme mode for the application
enum AppThemeMode { light, dark }

/// Theme colors for different modes
class AppThemeColors {
  final Color primaryText;
  final Color secondaryText;
  final Color background;
  final Color dialogBackground;
  final Color overlay;
  final Color overlayLight;
  final Color border;
  final Color accent;
  final Color accentSecondary;
  final Color inactive;
  final Color error;
  final Color expBarBackground;
  final Color expBarText;
  final Color expBarTextShadow;
  final Color levelTextShadow;
  final Color progressBarFill;
  final Color chartAccent;
  final Color networkUpload;
  final Color networkDownload;
  final Brightness brightness;
  final Color expGainBackground;
  final Color expGainText;
  final Color expGainBorder;
  final Color expGainShadow;

  const AppThemeColors({
    required this.primaryText,
    required this.secondaryText,
    required this.background,
    required this.dialogBackground,
    required this.overlay,
    required this.overlayLight,
    required this.border,
    required this.accent,
    required this.accentSecondary,
    required this.inactive,
    required this.error,
    required this.expBarBackground,
    required this.expBarText,
    required this.expBarTextShadow,
    required this.levelTextShadow,
    required this.progressBarFill,
    required this.chartAccent,
    required this.networkUpload,
    required this.networkDownload,
    required this.brightness,
    required this.expGainBackground,
    required this.expGainText,
    required this.expGainBorder,
    required this.expGainShadow,
  });

  /// Dark theme colors (default)
  static final dark = AppThemeColors(
    primaryText: Colors.white,
    secondaryText: Colors.white54,
    background: Colors.transparent,
    dialogBackground: Colors.black.withValues(alpha: 0.9),
    overlay: Colors.black.withValues(alpha: 0.7),
    overlayLight: Colors.black.withValues(alpha: 0.3),
    border: const Color(0xFF3A3A5C),
    accent: Colors.cyanAccent,
    accentSecondary: Colors.purpleAccent,
    inactive: Colors.grey,
    error: Colors.red,
    expBarBackground: Colors.black.withValues(alpha: 0.7),
    expBarText: Colors.white,
    expBarTextShadow: Colors.black,
    levelTextShadow: Colors.black,
    progressBarFill: Colors.deepPurple,
    chartAccent: const Color(0xFF66BB6A),
    networkUpload: Colors.red,
    networkDownload: Colors.blue,
    brightness: Brightness.dark,
    expGainBackground: const Color(0xFF2E7D32).withValues(alpha: 0.9),
    expGainText: const Color(0xFFFFD700),
    expGainBorder: const Color(0xFF66BB6A),
    expGainShadow: Colors.black.withValues(alpha: 0.5),
  );

  /// Light theme colors
  static final light = AppThemeColors(
    primaryText: const Color(0xFF1A1A2E),
    secondaryText: const Color(0xFF4A4A6A),
    background: Colors.transparent,
    dialogBackground: const Color(0xFFF5F5F7).withValues(alpha: 0.95),
    overlay: const Color(0xFFE8E8EC).withValues(alpha: 0.85),
    overlayLight: const Color(0xFFE8E8EC).withValues(alpha: 0.5),
    border: Colors.white,
    accent: const Color(0xFF0097A7),
    accentSecondary: const Color(0xFF7B1FA2),
    inactive: const Color(0xFF9E9E9E),
    error: const Color(0xFFD32F2F),
    expBarBackground: const Color(0xFFE8E8EC).withValues(alpha: 0.85),
    expBarText: const Color(0xFF1A1A2E),
    expBarTextShadow: Colors.transparent,
    levelTextShadow: Colors.black45,
    progressBarFill: const Color(0xFF673AB7),
    chartAccent: const Color(0xFF43A047),
    networkUpload: const Color(0xFFD32F2F),
    networkDownload: const Color(0xFF1976D2),
    brightness: Brightness.light,
    expGainBackground: const Color(0xFF43A047).withValues(alpha: 0.95),
    expGainText: const Color(0xFFFF8F00),
    expGainBorder: const Color(0xFF2E7D32),
    expGainShadow: Colors.black.withValues(alpha: 0.3),
  );

  /// Get theme colors by mode
  static AppThemeColors fromMode(AppThemeMode mode) {
    return mode == AppThemeMode.light ? light : dark;
  }
}

class AppConstants {
  // App Info
  static const String appTitle = 'Cyber Cultivation';

  /// Optional environment variable specifying the save directory in debug mode
  /// (used when launching via LaunchServices where `Directory.current` is `/`).
  static const String debugSaveDirEnvVar = 'CYBER_CULTIVATION_SAVE_DIR';

  // Window Configuration
  static const double defaultWindowWidth = 600.0;
  static const double defaultWindowHeight = 600.0;
  static const double minWindowWidth = 400.0;
  static const double minWindowHeight = 400.0;
  static const double maxWindowWidth = 1600.0;
  static const double maxWindowHeight = 1600.0;
  static const double windowAspectRatio = 1.0;

  // Compact Mode Configuration
  static const double compactModeSize = 120.0;
  static const Duration compactModeAnimationDuration = Duration(
    milliseconds: 300,
  );

  // System Stats
  static const int defaultSystemStatsRefreshSeconds = 2;
  static const int minSystemStatsRefreshSeconds = 1;
  static const int maxSystemStatsRefreshSeconds = 10;

  // Event Channels
  static const String keyEventsChannel =
      'com.lichen63.cyber_cultivation/key_events';
  static const String mouseEventsChannel =
      'com.lichen63.cyber_cultivation/mouse_events';
  static const String mouseControlChannel =
      'com.lichen63.cyber_cultivation/mouse_control';
  static const String accessibilityChannel =
      'com.lichen63.cyber_cultivation/accessibility';
  static const String systemInfoChannel =
      'com.lichen63.cyber_cultivation/system_info';

  // UI Strings
  static const String defaultKeyText = 'Key';
  static const String forceForegroundText = 'Force Foreground';
  static const String toggleAlwaysOnTopValue = 'toggleAlwaysOnTop';
  static const String antiSleepText = 'Anti-Sleep';
  static const String toggleAntiSleepValue = 'toggle_anti_sleep';

  /// Idle duration (seconds) without any real keyboard/mouse activity after
  /// which the anti-sleep feature performs a synthetic mouse nudge. Kept just
  /// below the common 60s display-sleep threshold.
  static const int antiSleepIdleIntervalSeconds = 55;

  /// Pixel offset used by each anti-sleep mouse nudge. The direction toggles
  /// every nudge so the cursor oscillates in place instead of drifting away.
  static const double antiSleepNudgeOffset = 1.0;

  static const String hideWindowValue = 'hide_window';
  static const String exitGameText = 'Exit Game';
  static const String exitGameValue = 'exit_game';

  // Debug Menu
  static const String debugMenuValue = 'debug_menu';
  static const String debugSetLevelExpValue = 'debug_set_level_exp';

  // Compact Mode Menu
  static const String toggleCompactModeValue = 'toggle_compact_mode';

  // Pomodoro Strings
  static const String pomodoroDialogTitle = 'Pomodoro Clock';
  static const String pomodoroDurationLabel = 'Focus (min):';
  static const String pomodoroRelaxLabel = 'Relax (min):';
  static const String pomodoroLoopsLabel = 'Loops:';
  static const String pomodoroExpectedExpLabel = 'Expected Exp: ';
  static const String pomodoroStartButtonText = 'Start';
  static const String cancelButtonText = 'Cancel';
  static const String confirmStopTitle = 'Stop Cultivation?';
  static const String confirmStopContent =
      'Current cultivation progress will be lost.';
  static const String stopButtonText = 'Stop';
  static const String invalidInputErrorText = 'Invalid';

  // UI Dimensions
  static const double borderWidth = 6.0;
  static const double thinBorderWidth = 2.0;
  static const double borderRadius = 20.0;
  static const double smallBorderRadius = 10.0;
  static const double defaultPadding = 30.0;
  static const double buttonPaddingHorizontal = 24.0;
  static const double buttonPaddingVertical = 0.0;
  static const double monitorWidgetSize = 120.0;
  static const double mouseDotSize = 16.0;
  static const double systemStatBoxSize = 130.0;
  static const double systemStatSpacing = 10.0;
  static const double settingsVersionTopSpacing = 16.0;

  // EXP Bar Dimensions
  static const double expBarHeight = 40.0;
  static const double expBarWidth = 320.0;
  static const double expBarBorderRadius = 16.0;
  static const double expBarPaddingHorizontal = 16.0;
  static const double expBarSpacing = 14.0;

  // Animation Durations
  static const int mouseClickBlinkDurationMs = 100;

  // Font Sizes for main window (base values before scaling)
  static const double fontSizeSmall = 24.0;
  static const double fontSizeMedium = 28.0;
  static const double fontSizeLarge = 32.0;
  static const double fontSizeXLarge = 38.0;
  static const double fontSizeLevel = 30.0;
  static const double fontSizeExpProgress = 28.0;
  static const double fontSizeNetworkStat = 24.0;
  static const double fontSizeButton = 28.0;
  static const double fontSizeStatLabel = 26.0;
  static const double fontSizeStatValue = 28.0;

  // Font Sizes for sub-windows/dialogs (smaller)
  static const double fontSizeDialogTitle = 16.0;
  static const double fontSizeDialogContent = 12.0;
  static const double fontSizeDialogHint = 10.0;
  static const double fontSizeDialogButton = 12.0;
  static const double fontSizeDialogStatLabel = 10.0;
  static const double fontSizeDialogStatValue = 14.0;

  // Colors (non-themed)
  static const Color transparentColor = Colors.transparent;
  static const Color pomodoroFocusColor = Colors.redAccent;
  static const Color pomodoroRelaxColor = Colors.greenAccent;
  static const double pomodoroTimeFontSizeRatio = 0.22;

  // Assets
  static const String characterImagePath = 'assets/images/character_2.png';

  // EXP System
  static const int initialLevel = 1;
  static const double initialMaxExp = 100.0;
  static const int maxLevel = 100;
  static const double expGainPerKey = 1.0;
  static const double expGainPerMouse = 1.0;

  /// Mouse distance (in pixels) required to gain 1 exp point
  static const double mouseDistancePerExp = 1000.0;
  static const double expGrowthFactor = 1.5;
  static const double expGainPerMinute = 20.0;

  static const int defaultPomodoroDuration = 25;
  static const int defaultRelaxDuration = 5;
  static const int defaultPomodoroLoops = 1;

  // Floating Exp Indicator
  static const Duration floatingExpDuration = Duration(milliseconds: 1500);
  static const double floatingExpDistance = 100.0;
  static const double floatingExpStartOffset = 30.0;
  static const Duration floatingExpQueueInterval = Duration(milliseconds: 500);
  static const int floatingExpMaxQueueSize = 10;
  static const double floatingExpPaddingHorizontal = 16.0;
  static const double floatingExpPaddingVertical = 8.0;
  static const double floatingExpBorderWidth = 1.5;
  static const double floatingExpShadowBlur = 8.0;
  static const double fontSizeFloatingExp = 18.0;

  // Clock Display
  /// `intl` pattern for the always-on clock, e.g. `2026-06-17 Wed 14:58:22`.
  static const String clockDateTimeFormat = 'yyyy-MM-dd EEE HH:mm:ss';
  static const Duration clockUpdateInterval = Duration(seconds: 1);
  static const double fontSizeClock = 24.0;

  /// Padding inside the clock's background box (button-style pill).
  static const double clockPaddingHorizontal = 16.0;
  static const double clockPaddingVertical = 6.0;

  /// Distance (logical px, scaled by window size) from the window bottom to the
  /// clock baseline. Sits just above the bottom action buttons (bottom: 10).
  static const double clockBottomOffset = 60.0;
}

/// Constants for games list dialog
class GameConstants {
  // Dialog dimensions
  static const double gamesDialogMaxWidth = 800.0;
  static const double gamesDialogMaxHeight = 700.0;
  static const double gamesDialogWidthRatio = 0.98;
  static const double gamesDialogHeightRatio = 0.9;
  static const double gamesDialogInsetPadding = 8.0;
  static const double gamesDialogBorderRadius = 16.0;
  static const double gamesDialogShadowBlur = 20.0;
  static const double gamesDialogShadowSpread = 5.0;

  // Header
  static const double gamesDialogHeaderPaddingH = 12.0;
  static const double gamesDialogHeaderPaddingV = 8.0;
  static const double gamesHeaderIconSize = 16.0;
  static const double gamesHeaderIconSpacing = 6.0;
  static const double gamesHeaderFontSize = 16.0;

  // Games list
  static const double gamesListPadding = 12.0;
  static const double gameCardBorderRadius = 8.0;
  static const double gameCardPadding = 12.0;
  static const double gameIconContainerSize = 36.0;
  static const double gameIconContainerRadius = 8.0;
  static const double gameIconSize = 20.0;
  static const double gameCardContentSpacing = 10.0;
  static const double gameTitleFontSize = 14.0;
  static const double gameTitleSpacing = 2.0;
  static const double gameDescFontSize = 11.0;
}

/// Constants for snake game
class SnakeGameConstants {
  // Grid
  static const int gridSize = 15;
  static const double gridBorderRadius = 8.0;
  static const double gridBorderWidth = 2.0;

  // Game mechanics
  static const int gameTickMs = 200;
  static const int scorePerFood = 10;
  static const int expPerFood = 5;
  static const double swipeThreshold = 20.0;

  // Dialog dimensions
  static const double gameDialogMaxWidth = 800.0;
  static const double gameDialogMaxHeight = 900.0;
  static const double gameDialogWidthRatio = 0.98;
  static const double gameDialogHeightRatio = 0.98;
  static const double gameDialogInsetPadding = 8.0;
  static const double gameDialogBorderRadius = 16.0;
  static const double gameDialogShadowBlur = 20.0;
  static const double gameDialogShadowSpread = 5.0;

  // Header
  static const double gameHeaderPaddingH = 12.0;
  static const double gameHeaderPaddingV = 8.0;
  static const double gameHeaderIconSize = 16.0;
  static const double gameHeaderIconSpacing = 6.0;
  static const double gameHeaderFontSize = 16.0;
  static const double headerButtonSpacing = 6.0;

  // Score display
  static const double scorePaddingH = 8.0;
  static const double scorePaddingV = 4.0;
  static const double scoreBorderRadius = 10.0;
  static const double scoreIconSize = 12.0;
  static const double scoreIconSpacing = 4.0;
  static const double scoreFontSize = 12.0;

  // Game area
  static const double gameAreaPadding = 16.0;
  static const double gameAreaMargin = 32.0;
  static const double cellPadding = 2.0;

  // Cell rendering
  static const double snakeHeadBorderRadius = 6.0;
  static const double snakeBodyBorderRadius = 4.0;
  static const double foodBorderRadius = 50.0;

  // Colors
  static const Color snakeColor = Color(0xFF4CAF50);
  static const Color snakeHeadColor = Color(0xFF2E7D32);
  static const Color foodColor = Color(0xFFFF5722);

  // Overlay UI
  static const double overlayIconSize = 40.0;
  static const double overlaySpacing = 12.0;
  static const double overlaySmallSpacing = 6.0;
  static const double overlayLargeSpacing = 16.0;
  static const double overlayTitleFontSize = 22.0;
  static const double overlaySubtitleFontSize = 12.0;
  static const double overlayHintFontSize = 10.0;

  // Game over
  static const double gameOverTitleFontSize = 24.0;
  static const double gameOverScoreFontSize = 14.0;
  static const double gameOverExpFontSize = 12.0;

  // Button
  static const double buttonPaddingH = 16.0;
  static const double buttonPaddingV = 8.0;
  static const double buttonBorderRadius = 12.0;
}

/// Constants for Flappy Bird game
class FlappyBirdConstants {
  // Game area (square)
  static const double gameWidth = 700.0;
  static const double gameHeight = 700.0;

  // Bird
  static const double birdSize = 30.0;
  static const double birdX = 120.0;
  static const double birdStartY = 350.0;
  static const double birdJumpVelocity = -7.0;
  static const double gravity = 0.35;
  static const double maxFallVelocity = 10.0;

  // Pipes
  static const double pipeWidth = 50.0;
  static const double pipeGap = 180.0;
  static const double pipeSpeed = 2.5;
  static const double pipeSpawnInterval = 2000.0; // ms
  static const double minPipeHeight = 60.0;

  // Game mechanics
  static const int gameTickMs = 16; // ~60 FPS
  static const int scorePerPipe = 1;
  static const int expPerScore = 2;

  // Dialog dimensions (square)
  static const double gameDialogMaxWidth = 750.0;
  static const double gameDialogMaxHeight = 800.0;
  static const double gameDialogWidthRatio = 0.95;
  static const double gameDialogHeightRatio = 0.95;
  static const double gameDialogInsetPadding = 8.0;
  static const double gameDialogBorderRadius = 16.0;
  static const double gameDialogShadowBlur = 20.0;
  static const double gameDialogShadowSpread = 5.0;

  // Header
  static const double gameHeaderPaddingH = 12.0;
  static const double gameHeaderPaddingV = 8.0;
  static const double gameHeaderIconSize = 16.0;
  static const double gameHeaderIconSpacing = 6.0;
  static const double gameHeaderFontSize = 16.0;
  static const double headerButtonSpacing = 6.0;

  // Score display
  static const double scorePaddingH = 8.0;
  static const double scorePaddingV = 4.0;
  static const double scoreBorderRadius = 10.0;
  static const double scoreIconSize = 12.0;
  static const double scoreIconSpacing = 4.0;
  static const double scoreFontSize = 12.0;

  // Game area styling
  static const double gameAreaPadding = 16.0;
  static const double gameBorderRadius = 8.0;
  static const double gameBorderWidth = 2.0;

  // Colors
  static const Color skyColorTop = Color(0xFF87CEEB);
  static const Color skyColorBottom = Color(0xFF4CA6E8);
  static const Color birdColor = Color(0xFFFFD700);
  static const Color birdOutlineColor = Color(0xFFE6A800);
  static const Color pipeColor = Color(0xFF228B22);
  static const Color pipeOutlineColor = Color(0xFF006400);
  static const Color groundColor = Color(0xFF8B4513);

  // Overlay UI
  static const double overlayIconSize = 40.0;
  static const double overlaySpacing = 12.0;
  static const double overlaySmallSpacing = 6.0;
  static const double overlayLargeSpacing = 16.0;
  static const double overlayTitleFontSize = 22.0;
  static const double overlaySubtitleFontSize = 12.0;
  static const double overlayHintFontSize = 10.0;

  // Game over
  static const double gameOverTitleFontSize = 24.0;
  static const double gameOverScoreFontSize = 14.0;
  static const double gameOverExpFontSize = 12.0;

  // Button
  static const double buttonPaddingH = 16.0;
  static const double buttonPaddingV = 8.0;
  static const double buttonBorderRadius = 12.0;
}

/// Constants for Sudoku game
class SudokuConstants {
  // Grid
  static const int gridSize = 9;
  static const int boxSize = 3;

  // Game mechanics
  static const int maxMistakes = 3;
  static const int expPerCompletion = 50;
  static const int expBonusEasy = 0;
  static const int expBonusMedium = 25;
  static const int expBonusHard = 50;

  // Difficulty (cells to remove)
  static const int easyCellsToRemove = 35;
  static const int mediumCellsToRemove = 45;
  static const int hardCellsToRemove = 55;

  // Dialog dimensions
  static const double gameDialogMaxWidth = 600.0;
  static const double gameDialogMaxHeight = 800.0;
  static const double gameDialogWidthRatio = 0.95;
  static const double gameDialogHeightRatio = 0.95;
  static const double gameDialogInsetPadding = 8.0;
  static const double gameDialogBorderRadius = 16.0;
  static const double gameDialogShadowBlur = 20.0;
  static const double gameDialogShadowSpread = 5.0;

  // Header
  static const double gameHeaderPaddingH = 12.0;
  static const double gameHeaderPaddingV = 8.0;
  static const double gameHeaderIconSize = 16.0;
  static const double gameHeaderIconSpacing = 6.0;
  static const double gameHeaderFontSize = 16.0;
  static const double headerButtonSpacing = 6.0;

  // Grid styling
  static const double cellSize = 40.0;
  static const double gridPadding = 8.0;
  static const double gridBorderWidth = 2.0;
  static const double cellBorderWidth = 0.5;
  static const double boxBorderWidth = 2.0;

  // Number pad
  static const double numberPadPadding = 12.0;
  static const double numberButtonSize = 40.0;
  static const double numberButtonSpacing = 8.0;
  static const double numberFontSize = 20.0;

  // Info display
  static const double infoPaddingH = 8.0;
  static const double infoPaddingV = 4.0;
  static const double infoBorderRadius = 10.0;
  static const double infoFontSize = 12.0;

  // Colors
  static const Color gridLineColor = Color(0xFF9E9E9E);
  static const Color boxLineColor = Color(0xFF424242);
  static const Color selectedCellColor = Color(0x4081D4FA);
  static const Color sameNumberColor = Color(0x2081D4FA);
  static const Color fixedNumberColor = Color(0xFF212121);
  static const Color userNumberColor = Color(0xFF1976D2);
  static const Color errorNumberColor = Color(0xFFD32F2F);
  static const Color highlightColor = Color(0x20FFD700);
}

/// Constants for menu bar info display
class MenuBarConstants {
  // Dialog dimensions
  static const double settingsDialogWidth = 300.0;

  // Cooldown duration for toggling menu bar items (prevents rapid switching issues)
  static const int toggleCooldownMs = 1000;

  // Menu bar item dimensions
  static const double itemSpacing = 8.0;
  static const double itemPaddingH = 4.0;
  static const double itemPaddingV = 2.0;
  static const double itemBorderRadius = 4.0;

  // Font sizes
  static const double upperLineFontSize = 10.0;
  static const double lowerLineFontSize = 9.0;

  // Menu bar popup - top processes count
  static const int topProcessesCount = 5;

  // Colors (used in tray title)
  static const String focusColorHex = '#FF5252'; // Red for focus
  static const String relaxColorHex = '#69F0AE'; // Green for relax
  static const String uploadColorHex = '#FF5252'; // Red for upload
  static const String downloadColorHex = '#448AFF'; // Blue for download
}

/// Constants for system tray icon
class TrayConstants {
  /// Asset path for the tray icon (used on macOS where tray_manager loads from assets)
  static const String trayIconAssetPath = 'assets/images/tray_icon.png';

  /// Icon size for macOS menu bar (standard size is 18-22 pixels)
  static const int macOSIconSize = 22;
}

/// Constants for tray popup window preview
class TrayPopupConstants {
  /// Popup window dimensions
  static const double popupWidth = 360.0;
  static const double popupHeight = 280.0;

  /// Title bar height
  static const double titleBarHeight = 28.0;

  /// Content area dimensions (popup size minus title bar)
  static const double contentWidth = 360.0;
  static const double contentHeight = 252.0;

  /// Capture settings
  /// Pixel ratio for capturing (lower = smaller images, better performance)
  static const double capturePixelRatio = 0.5;

  /// Target FPS for streaming (10-15 FPS is good for preview)
  static const int targetFps = 12;

  /// Capture interval derived from FPS
  static const Duration captureInterval = Duration(
    milliseconds: 1000 ~/ targetFps,
  );

  /// JPEG compression quality (0-100)
  static const int jpegQuality = 75;
}

/// Constants for level-up effect animation
class LevelUpEffectConstants {
  // Animation duration
  static const Duration totalDuration = Duration(milliseconds: 2500);

  // Glow effect - large spread for impressive effect
  static const double glowSpread = 80.0;
  static const double glowLayerCount = 6;
  static const double glowLayerSpacing = 12.0;
  static const double borderGlowWidth = 4.0;
  static const double borderBlurRadius = 15.0;
  static const double innerBorderWidth = 3.0;

  // Particle burst settings
  static const int particleCount = 32;
  static const double particleMinSize = 3.0;
  static const double particleMaxSize = 8.0;
  static const double particleSpeed = 250.0;
}

/// Constants for Explore map window
class ExploreConstants {
  // Window configuration
  static const double defaultWindowWidth = 1000.0;
  static const double defaultWindowHeight = 1000.0;
  static const double minWindowWidth = 650.0; // Enough for header content
  static const double minWindowHeight = 400.0;
  static const double maxWindowWidth = 2000.0;
  static const double maxWindowHeight = 2000.0;
  static const double windowAspectRatio = 1.0;

  // Grid configuration
  static const int gridSize = 150;
  static const int totalCells = gridSize * gridSize; // 22500 cells

  // Cell rendering
  static const double cellSize = 18.0; // Each cell is 18x18 pixels
  static const double gridLineWidth = 0.5;
  static const double playerCellScale = 1.2; // Player slightly larger than cell

  // Field of View (FOV) - only cells within this Manhattan distance are visible
  static const int defaultFovRadius = 5;
  static const Color fogColorDark = Color(0xFF3A3A4A); // Dark grey
  static const Color fogColorLight = Color(0xFF9E9EAE); // Medium grey

  // Map generation - target percentages (of total cells)
  static const double mountainTargetPercent = 0.25; // 20% mountains
  static const double riverTargetPercent = 0.10; // 5% rivers
  static const double monsterTargetPercent = 0.10; // 10% monsters
  static const double bossTargetPercent = 0.01; // 1% bosses

  // Fixed actor counts (spread across different areas)
  static const int npcFixedCount = 20; // Exactly 20 NPCs
  static const int houseFixedCount = 5; // Exactly 5 houses

  // Cellular automata settings for terrain generation
  static const int mountainSeedCount = 20; // Initial mountain cluster seeds
  static const int riverSeedCount = 30; // Number of river sources
  static const int cellularAutomataIterations = 4;
  static const int mountainGrowthThreshold =
      3; // Neighbors needed to become mountain
  static const int riverMinLength = 10; // Minimum river length
  static const int riverMaxLength = 25; // Maximum river length

  // InteractiveViewer settings
  static const double minScale = 0.5;
  static const double maxScale = 3.0;
  static const double initialScale = 1.0;

  // Dialog styling
  static const double dialogBorderRadius = 16.0;
  static const double dialogBorderWidth = 2.0;
  static const double headerHeight = 48.0;
  static const double headerPaddingH = 16.0;
  static const double headerFontSize = 16.0;

  // Cell colors (dark mode)
  static const Color blankColorDark = Color(0xFFC0C0C0); // Light grey (silver)
  static const Color gridLineColorDark = Color(0xFF3A3A4A);

  // Cell colors (light mode)
  static const Color blankColorLight = Color(0xFFFFFFFF);
  static const Color gridLineColorLight = Color(0xFFE0E0E0);

  // Shared cell colors
  static const Color mountainColor = Color(0xFF1A1A1A); // Black
  static const Color riverColor = Color(0xFF4A90D9);
  static const Color houseColor = Color(0xFFFFD700); // Yellow
  static const Color houseUsedColor = Color(0xFF8B8970); // Dimmed yellow-grey
  static const Color monsterColor = Color(0xFF2E7D32); // Forest green
  static const Color bossColor = Color(0xFFD94A4A); // Red
  static const Color npcColor = Color(0xFFD94AD9);
  static const Color npcUsedColor = Color(0xFF7A6A7A); // Dimmed purple-grey
  static const Color playerColor = Color(0xFF00FFFF); // Cyan for player
  static const Color playerBorderColor = Color(0xFFFFD700);

  // Bottom panel
  static const double bottomPanelHeight = 48.0;
  static const double bottomPanelPaddingH = 16.0;
  static const double bottomPanelFontSize = 14.0;

  // Floating toast
  static const Duration toastFadeInDuration = Duration(milliseconds: 300);
  static const Duration toastDisplayDuration = Duration(milliseconds: 1200);
  static const Duration toastFadeOutDuration = Duration(milliseconds: 500);
  static const double toastFontSize = 16.0;
  static const double toastPaddingH = 24.0;
  static const double toastPaddingV = 12.0;
  static const double toastBorderRadius = 12.0;

  // Fighting Capacity calculation
  static const double initialBasePower = 10.0;
  static const double levelGrowthFactor = 1.15;
  static const double expProgressMultiplier = 0.3;
  static const double realmBaseBonus = 50.0;
  static const double realmGrowthFactor = 2.0;

  // Battle system - Monster FC ratios (relative to enemy base FC)
  static const double monsterMinFCRatio = 0.5;
  static const double monsterMaxFCRatio = 1.2;
  static const double monsterFCVariance = 0.2;

  // Battle system - Boss FC ratios (relative to enemy base FC)
  static const double bossMinFCRatio = 1.5;
  static const double bossMaxFCRatio = 3.0;
  static const double bossFCVariance = 0.3;

  // Battle judgment thresholds
  static const double battleAutoWinRatio = 1.1;
  static const double battleAutoLoseRatio = 0.9;

  // Battle rewards & penalties
  static const double monsterExpRewardRatio = 0.1; // 10% of maxExp
  static const double bossExpRewardRatio = 0.5; // 50% of maxExp
  static const double expLossOnDefeatRatio = 0.05; // Lose 5% of current exp

  // Flee mechanic
  static const double fleeBaseSuccessRate = 0.7; // 70% base flee chance

  // Action Points (AP) system
  static const int apBase = 100;
  static const int apPerLevel = 2;
  static const int apPerRealm = 20;
  static const int apCostMove = 1;
  static const int apCostFightMonster = 3;
  static const int apCostFightBoss = 5;
  static const int apCostFleeSuccess = 1;
  static const int apCostNpc = 1;
  static const int apCostHouse = 0;
  static const int apHouseRestore = 10;

  // AP display colors
  static const Color apColorHigh = Color(0xFF4CAF50); // Green (>50%)
  static const Color apColorMedium = Color(0xFFFFC107); // Yellow (25-50%)
  static const Color apColorLow = Color(0xFFF44336); // Red (<25%)

  // Battle dialog styling
  static const double battleDialogWidth = 320.0;
  static const double battleDialogPadding = 24.0;
  static const double battleDialogBorderRadius = 16.0;
  static const double battleDialogIconSize = 48.0;
  static const double battleDialogTitleFontSize = 20.0;
  static const double battleDialogSubtitleFontSize = 14.0;
  static const double battleDialogFCFontSize = 24.0;
  static const double battleDialogButtonSpacing = 12.0;
}

/// Utility class for formatting numbers with K/M/B/T/Q/Qi suffixes
class NumberFormatter {
  /// Formats a large number with K/M/B/T/Q/Qi suffixes for readability.
  ///
  /// - Numbers >= 1e18 display as "Qi" (Quintillion)
  /// - Numbers >= 1e15 display as "Q" (Quadrillion)
  /// - Numbers >= 1e12 display as "T" (Trillion)
  /// - Numbers >= 1e9 display as "B" (Billion)
  /// - Numbers >= 1e6 display as "M" (Million)
  /// - Numbers >= 1e3 display as "K" (Thousand)
  /// - Smaller numbers display as integers or with decimals as needed
  static String format(num value) {
    // Round to avoid floating point precision issues (e.g., 495.00000001)
    final roundedValue = (value * 100).round() / 100;

    if (roundedValue >= 1e18) {
      return '${(roundedValue / 1e18).toStringAsFixed(1)}Qi';
    } else if (roundedValue >= 1e15) {
      return '${(roundedValue / 1e15).toStringAsFixed(1)}Q';
    } else if (roundedValue >= 1e12) {
      return '${(roundedValue / 1e12).toStringAsFixed(1)}T';
    } else if (roundedValue >= 1e9) {
      return '${(roundedValue / 1e9).toStringAsFixed(1)}B';
    } else if (roundedValue >= 1e6) {
      return '${(roundedValue / 1e6).toStringAsFixed(1)}M';
    } else if (roundedValue >= 1e3) {
      return '${(roundedValue / 1e3).toStringAsFixed(1)}K';
    } else if (roundedValue % 1 == 0) {
      // Integer value - show without decimal
      return roundedValue.toInt().toString();
    } else {
      return roundedValue.toStringAsFixed(1);
    }
  }
}

/// Constants for NPC effect system
class NpcEffectConstants {
  // EXP gift/steal: percentage range of maxExp
  static const double giftStealMinPercent = 0.05; // 5%
  static const double giftStealMaxPercent = 0.10; // 10%

  // EXP multiplier
  static const double positiveMultiplier = 2.0; // 2x EXP
  static const double negativeMultiplier = 0.5; // 0.5x EXP
  static const int multiplierDurationBattles = 3;

  // EXP insurance
  static const int insuranceDurationBattles = 1;

  // EXP floor/ceiling
  static const int floorDurationBattles = 3;

  // EXP gamble
  static const double gambleHalveFraction = 0.5;

  // ── FC / Battle Effects ────────────────────────────────────────────

  // FC buff/debuff: ±20% FC for next battles
  static const double fcBuffMultiplier = 1.20; // +20% FC
  static const double fcDebuffMultiplier = 0.80; // -20% FC
  static const int fcBuffDurationBattles = 5;

  // Guaranteed outcome: next battle guaranteed win/loss
  static const int guaranteedOutcomeDurationBattles = 1;

  // Flee mastery: next N flee attempts always succeed/fail
  static const int fleeMasteryDurationBattles = 3;

  // First strike: enemy/player FC counted at 50%
  static const double firstStrikeFCMultiplier = 0.50;
  static const int firstStrikeDurationBattles = 1;

  // Glass cannon: ±50% FC for next 1 battle
  static const double glassCannonPositiveMultiplier = 1.50; // +50% FC
  static const double glassCannonNegativeMultiplier = 0.50; // -50% FC
  static const int glassCannonDurationBattles = 1;

  // ── Map / Terrain Manipulation ─────────────────────────────────────

  // Path clearing / Terrain obstacle
  static const int pathClearingMinCells = 3;
  static const int pathClearingMaxCells = 5;

  // River bridge / River spawn
  static const int riverBridgeMinCells = 3;
  static const int riverBridgeMaxCells = 5;

  // Monster cleanse / spawn
  static const int monsterCleanseCount = 3;
  static const int monsterSpawnCount = 3;

  // Boss shift
  static const int bossRemoveCount = 1;
  static const int bossSpawnCount = 1;

  // Safe zone / Danger zone: 5x5 area around player
  static const int safeZoneRadius = 2; // 5x5 = radius of 2

  // Terrain swap
  static const int terrainSwapCount = 5;

  // ── Vision / Revelation ────────────────────────────────────────────

  // FOV modification amounts (randomly chosen from this list)
  static const List<int> fovModifyAmounts = [2, 3, 4, 5, 8, 10];

  // Boss/NPC/Monster/House radar - reveals nearest location
  static const int radarHideDurationMoves =
      20; // How long hidden cells stay hidden

  // Full map reveal
  static const double mapRevealPercent = 0.20; // 20%
  static const int fovShrinkMovesDuration = 10;
  static const int fovShrinkMinRadius = 1;

  // Monster radar range
  static const int monsterRadarRange = 10;

  // ── Movement Effects ───────────────────────────────────────────────

  // Teleport: min distance for "far away"
  static const int teleportMinDistance = 15;

  // Speed boost: move 2 cells per step / need 2 presses per move
  static const int speedBoostDurationMoves = 10;

  // ── Monster / Enemy Manipulation ───────────────────────────────────

  // Weaken/strengthen enemies in radius
  static const int weakenEnemiesRadius = 10;
  static const double weakenEnemiesFCMultiplier = 0.70; // -30% FC
  static const double strengthenEnemiesFCMultiplier = 1.30; // +30% FC

  // Monster conversion count
  static const int monsterConversionCount = 2;

  // Monster freeze FC boost
  static const double monsterFreezeFCBoost = 1.50; // +50% FC
  static const int monsterFreezeDurationBattles = 1;

  // Clear wave radius
  static const int clearWaveRadius = 3;

  // Monster magnet radius and move distance
  static const int monsterMagnetRadius = 5;
  static const int monsterMagnetMoveDistance = 2;

  // ── NPC Chain Effects ──────────────────────────────────────────────

  // NPC spawn count
  static const int npcSpawnCount = 2;
  static const int npcRemoveCount = 2;

  // ── Combo / Conditional Effects ────────────────────────────────────

  // Risk/reward
  static const double riskRewardExpMultiplier = 1.50; // +50% EXP
  static const double riskRewardFCMultiplier = 0.80; // -20% FC
  static const double riskRewardExpNegativeMultiplier = 0.50; // -50% EXP
  static const double riskRewardFCNegativeMultiplier = 1.20; // +20% FC
  static const int riskRewardDurationBattles = 3;

  // Sacrifice
  static const double sacrificeExpLossPercent = 0.05; // 5%
  static const double sacrificeFCBoost = 1.30; // +30% FC
  static const double sacrificeFCPenalty = 0.70; // -30% FC
  static const int sacrificeDurationBattles = 5;

  // All-in radius and EXP amount
  static const int allInClearRadius = 5;
  static const double allInExpGainPercent = 0.05; // 5% of maxExp
  static const double allInExpLossPercent = 0.05; // 5% of maxExp

  // Mirror FC multiplier
  static const double mirrorFCMultiplier = 2.0; // 2x FC
  static const int mirrorDurationBattles = 1;

  // Counter stack
  static const int counterStackMaxSteps = 20;
  static const double counterStackPerStepPercent = 0.01; // +1% per step

  // ── Meta / Map-Level Effects ───────────────────────────────────────

  // Progress boost
  static const int progressBoostCellCount = 10;

  // Effect dialog styling
  static const double effectDialogMaxWidth = 400.0;
  static const double effectDialogMaxHeight = 500.0;
  static const double effectDialogPadding = 20.0;
  static const double effectDialogBorderRadius = 16.0;
  static const double effectDialogIconSize = 40.0;
  static const double effectDialogTitleFontSize = 18.0;
  static const double effectDialogDescFontSize = 13.0;
  static const double effectItemPaddingH = 12.0;
  static const double effectItemPaddingV = 10.0;
  static const double effectItemBorderRadius = 10.0;
  static const double effectItemIconSize = 20.0;
  static const double effectItemTitleFontSize = 13.0;
  static const double effectItemDetailFontSize = 11.0;

  // NPC encounter dialog styling
  static const double npcDialogWidth = 320.0;
  static const double npcDialogPadding = 24.0;
  static const double npcDialogBorderRadius = 16.0;
  static const double npcDialogIconSize = 48.0;
  static const double npcDialogTitleFontSize = 20.0;
  static const double npcDialogDescFontSize = 14.0;

  // Colors
  static const Color positiveEffectColor = Color(0xFF4CAF50);
  static const Color negativeEffectColor = Color(0xFFF44336);
}

/// Constants for Key Shield feature
class KeyShieldConstants {
  // Method channel
  static const String keyShieldChannel =
      'com.lichen63.cyber_cultivation/key_shield';

  // Modifier display names (for UI chips)
  static const Map<String, String> modifierSymbols = {
    'command': '⌘',
    'option': '⌥',
    'control': '⌃',
  };

  // Feedback modes
  static const String feedbackNone = 'none';
  static const String feedbackVisual = 'visual';

  // Key Shield dialog dimensions
  static const double dialogMaxWidth = 500.0;
  static const double dialogMaxHeight = 600.0;
  static const double dialogPadding = 20.0;
  static const double dialogBorderRadius = 16.0;

  // App picker dialog dimensions
  static const double appPickerMaxWidth = 400.0;
  static const double appPickerMaxHeight = 500.0;

  // UI dimensions
  static const double chipPaddingH = 12.0;
  static const double chipPaddingV = 6.0;
  static const double chipBorderRadius = 16.0;
  static const double chipSpacing = 8.0;
  static const double sectionSpacing = 16.0;
  static const double itemBorderRadius = 8.0;
  static const double itemPadding = 12.0;

  // Menu bar icon when active
  static const String keyboardIconNormal = '⌨️';
  static const String keyboardIconShielded = '🛡️⌨️';
}
