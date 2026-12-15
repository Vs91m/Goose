import 'dart:ui';

class SkyTheme {
  final List<Color> bands;
  final Color hillFar;
  final Color hillNear;
  final bool showStars;
  final bool showMoon;

  const SkyTheme({
    required this.bands,
    required this.hillFar,
    required this.hillNear,
    this.showStars = false,
    this.showMoon = false,
  });
}

class PixelPalette {
  static const Color backdrop = Color(0xFF141020);

  static const Color skyTop = Color(0xFF3878C8);
  static const Color skyMidTop = Color(0xFF4C94DC);
  static const Color skyMidBottom = Color(0xFF68B4EC);
  static const Color skyBottom = Color(0xFF94D4F8);
  static const Color skyHorizon = Color(0xFFC8ECFC);

  static const Color hillFar = Color(0xFF4E8C7C);
  static const Color hillNear = Color(0xFF3A7258);

  static const List<SkyTheme> skyThemes = [
    SkyTheme(
      bands: [skyTop, skyMidTop, skyMidBottom, skyBottom, skyHorizon],
      hillFar: hillFar,
      hillNear: hillNear,
    ),
    SkyTheme(
      bands: [
        Color(0xFF4A2868),
        Color(0xFF883870),
        Color(0xFFC85458),
        Color(0xFFEC8444),
        Color(0xFFFCC868),
      ],
      hillFar: Color(0xFF5A3854),
      hillNear: Color(0xFF3A243C),
    ),
    SkyTheme(
      bands: [
        Color(0xFF10142C),
        Color(0xFF182044),
        Color(0xFF222E5C),
        Color(0xFF2C4074),
        Color(0xFF3C588C),
      ],
      hillFar: Color(0xFF22384C),
      hillNear: Color(0xFF162434),
      showStars: true,
      showMoon: true,
    ),
    SkyTheme(
      bands: [
        Color(0xFF3C4484),
        Color(0xFF685C9C),
        Color(0xFFA878A8),
        Color(0xFFE8A498),
        Color(0xFFFCE0B4),
      ],
      hillFar: Color(0xFF545878),
      hillNear: Color(0xFF3C445C),
    ),
  ];

  static const Color outline = Color(0xFF1A1C2C);
  static const Color white = Color(0xFFF8F8F8);
  static const Color cream = Color(0xFFE4DEC8);
  static const Color featherShadow = Color(0xFF9EB4C4);
  static const Color beakLight = Color(0xFFFF9C2A);
  static const Color beakDark = Color(0xFFD05818);
  static const Color eyeGlint = Color(0xFFFFFFFF);
  static const Color stunnedEye = Color(0xFFFF4040);

  static const Color pipeOutline = Color(0xFF182C18);
  static const Color pipeHighlight = Color(0xFF98E848);
  static const Color pipeLight = Color(0xFF64C434);
  static const Color pipeMid = Color(0xFF3C9C24);
  static const Color pipeDark = Color(0xFF286C18);
  static const Color pipeShadow = Color(0xFF1E4E14);

  static const Color grassTop = Color(0xFF98E848);
  static const Color grassMid = Color(0xFF64C434);
  static const Color grassDark = Color(0xFF3C8C24);
  static const Color dirtLight = Color(0xFFD8A458);
  static const Color dirtMid = Color(0xFFB87C38);
  static const Color dirtDark = Color(0xFF8C5824);
  static const Color dirtPebble = Color(0xFF6C4018);

  static const Color cloudLight = Color(0xFFF8FCFF);
  static const Color cloudShadow = Color(0xFFC4DCF0);
  static const Color sunCore = Color(0xFFFFEC70);
  static const Color sunGlow = Color(0xFFFFB830);
  static const Color moonLight = Color(0xFFF4F8FF);
  static const Color moonShadow = Color(0xFFC4D4EC);

  static const Color uiPanelBg = Color(0xFFECD8A8);
  static const Color uiPanelBorder = Color(0xFF3A2818);
  static const Color uiPanelHighlight = Color(0xFFFFF4D4);
  static const Color uiPanelShadow = Color(0xFFC4A468);
  static const Color uiAccentOrange = Color(0xFFE86820);
  static const Color uiAccentGreen = Color(0xFF54B830);
  static const Color uiNewBadge = Color(0xFFE03838);

  static const Color bronzeLight = Color(0xFFE09450);
  static const Color bronzeDark = Color(0xFF9C5424);
  static const Color silverLight = Color(0xFFE8ECF4);
  static const Color silverDark = Color(0xFF8C98AC);
  static const Color goldLight = Color(0xFFFFE048);
  static const Color goldDark = Color(0xFFD09418);
  static const Color platinumLight = Color(0xFFA8F0FC);
  static const Color platinumDark = Color(0xFF48A4C8);

  static const SkyTheme winterSkyTheme = SkyTheme(
    bands: [
      Color(0xFF284878),
      Color(0xFF40689C),
      Color(0xFF608EC0),
      Color(0xFF8CB4DC),
      Color(0xFFC4DCF0),
    ],
    hillFar: Color(0xFF9CB8D4),
    hillNear: Color(0xFFDAE8F4),
  );

  static const Color iceOutline = Color(0xFF182C48);
  static const Color iceHighlight = Color(0xFFE8FAFF);
  static const Color iceLight = Color(0xFFA8E4FC);
  static const Color iceMid = Color(0xFF64B8E8);
  static const Color iceDark = Color(0xFF3C84B8);
  static const Color iceShadow = Color(0xFF285C88);

  static const Color snowTop = Color(0xFFF8FCFF);
  static const Color snowMid = Color(0xFFD8ECF8);
  static const Color snowDark = Color(0xFFA4C4DC);
  static const Color frostDirtLight = Color(0xFF98A8BC);
  static const Color frostDirtMid = Color(0xFF74849C);
  static const Color frostDirtDark = Color(0xFF54647C);
  static const Color frostDirtPebble = Color(0xFF3C485C);
}
