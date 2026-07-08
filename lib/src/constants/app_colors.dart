import 'dart:ui';

class AppColors {
  static const rainBlueLight = Color(0xFF4480C6);
  static const rainBlueDark = Color(0xFF364699);
  // Dark Mode Aesthetics
  static const darkStormBgTop = Color(0xFF2C2E33);
  static const darkStormBgBottom = Color(0xFF0F1014);
  static const darkModeGradient = [darkStormBgTop, darkStormBgBottom];
  
  static const accentColor = Color(0xFF4480C6);
  static const rainGradient = [rainBlueLight, rainBlueDark];
  
  static const rainyWindowBg = Color(0xFF1E212D); // Fallback color
  
  static const glassCard = Color(0x33000000); // 20% black for card backgrounds
  static const glassDivider = Color(0x33FFFFFF); // 20% white for separators
  static const glassButton = Color(0x80FFFFFF); // 50% white for floating buttons
  
  static const textWhite = Color(0xFFFFFFFF);
  static const textGrey = Color(0xB3FFFFFF); // 70% white
}
