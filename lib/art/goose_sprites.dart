import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:goose/art/pixel_palette.dart';
import 'package:goose/art/pixel_sprite_builder.dart';
import 'package:goose/game/constants.dart';

class GooseSpriteSheet {
  final Map<GooseSkin, List<Sprite>> gooseSkinsFlying;
  final Map<GooseSkin, Sprite> gooseSkinsStunned;
  final List<Sprite> winterClassicFlying;
  final Sprite winterClassicStunned;
  final Sprite pipeBody;
  final Sprite pipeCap;
  final Sprite groundTile;
  final Sprite winterPipeBody;
  final Sprite winterPipeCap;
  final Sprite winterGroundTile;
  final Sprite cloudLarge;
  final Sprite cloudSmall;
  final Sprite sun;
  final Sprite moon;
  final Sprite goldenCorn;
  final Sprite shieldOrb;
  final List<Sprite> hazardWaspFrames;
  final Sprite warningIcon;
  final Map<MedalTier, Sprite> medals;

  GooseSpriteSheet._({
    required this.gooseSkinsFlying,
    required this.gooseSkinsStunned,
    required this.winterClassicFlying,
    required this.winterClassicStunned,
    required this.pipeBody,
    required this.pipeCap,
    required this.groundTile,
    required this.winterPipeBody,
    required this.winterPipeCap,
    required this.winterGroundTile,
    required this.cloudLarge,
    required this.cloudSmall,
    required this.sun,
    required this.moon,
    required this.goldenCorn,
    required this.shieldOrb,
    required this.hazardWaspFrames,
    required this.warningIcon,
    required this.medals,
  });

  List<Sprite> get gooseFlyingFrames => gooseSkinsFlying[GooseSkin.classic]!;
  Sprite get gooseStunned => gooseSkinsStunned[GooseSkin.classic]!;

  static Future<GooseSpriteSheet> load() async {
    final gooseSkinsFlying = <GooseSkin, List<Sprite>>{};
    final gooseSkinsStunned = <GooseSkin, Sprite>{};

    for (final skin in GooseSkin.values) {
      final palette = _paletteForSkin(skin);
      final frameUp = await PixelSpriteBuilder.fromGrid(_gooseUp, palette);
      final frameMid = await PixelSpriteBuilder.fromGrid(_gooseMid, palette);
      final frameDown = await PixelSpriteBuilder.fromGrid(_gooseDown, palette);
      final frameStun = await PixelSpriteBuilder.fromGrid(_gooseStunned, palette);
      gooseSkinsFlying[skin] = [
        Sprite(frameUp),
        Sprite(frameMid),
        Sprite(frameDown),
        Sprite(frameMid),
      ];
      gooseSkinsStunned[skin] = Sprite(frameStun);
    }

    final winterPalette = {
      ..._paletteForSkin(GooseSkin.classic),
      'C': PixelPalette.iceLight,
      'S': PixelPalette.iceMid,
      'R': const ui.Color(0xFFE03030),
      'H': const ui.Color(0xFFA81818),
      'F': PixelPalette.snowTop,
    };
    final wUp = await PixelSpriteBuilder.fromGrid(
        _withWinterOutfit(_gooseUp), winterPalette);
    final wMid = await PixelSpriteBuilder.fromGrid(
        _withWinterOutfit(_gooseMid), winterPalette);
    final wDown = await PixelSpriteBuilder.fromGrid(
        _withWinterOutfit(_gooseDown), winterPalette);
    final wStun = await PixelSpriteBuilder.fromGrid(
        _withWinterOutfit(_gooseStunned), winterPalette);
    final winterClassicFlying = [
      Sprite(wUp),
      Sprite(wMid),
      Sprite(wDown),
      Sprite(wMid),
    ];
    final winterClassicStunned = Sprite(wStun);

    final pipePalette = <String, ui.Color>{
      'K': PixelPalette.pipeOutline,
      'H': PixelPalette.pipeHighlight,
      'L': PixelPalette.pipeLight,
      'M': PixelPalette.pipeMid,
      'D': PixelPalette.pipeDark,
      'S': PixelPalette.pipeShadow,
    };

    final pipeBodyImg =
        await PixelSpriteBuilder.fromGrid(_pipeBodyGrid(), pipePalette);
    final pipeCapImg =
        await PixelSpriteBuilder.fromGrid(_pipeCapGrid(), pipePalette);

    final winterPipePalette = <String, ui.Color>{
      'K': PixelPalette.iceOutline,
      'H': PixelPalette.iceHighlight,
      'L': PixelPalette.iceLight,
      'M': PixelPalette.iceMid,
      'D': PixelPalette.iceDark,
      'S': PixelPalette.iceShadow,
    };

    final winterPipeBodyImg =
        await PixelSpriteBuilder.fromGrid(_pipeBodyGrid(), winterPipePalette);
    final winterPipeCapImg =
        await PixelSpriteBuilder.fromGrid(_pipeCapGrid(), winterPipePalette);

    final groundPalette = <String, ui.Color>{
      'K': PixelPalette.outline,
      'T': PixelPalette.grassTop,
      'G': PixelPalette.grassMid,
      'D': PixelPalette.grassDark,
      'L': PixelPalette.dirtLight,
      'M': PixelPalette.dirtMid,
      'S': PixelPalette.dirtDark,
      'P': PixelPalette.dirtPebble,
    };
    final groundImg =
        await PixelSpriteBuilder.fromGrid(_groundGrid(), groundPalette);

    final winterGroundPalette = <String, ui.Color>{
      'K': PixelPalette.iceOutline,
      'T': PixelPalette.snowTop,
      'G': PixelPalette.snowMid,
      'D': PixelPalette.snowDark,
      'L': PixelPalette.frostDirtLight,
      'M': PixelPalette.frostDirtMid,
      'S': PixelPalette.frostDirtDark,
      'P': PixelPalette.frostDirtPebble,
    };
    final winterGroundImg =
        await PixelSpriteBuilder.fromGrid(_groundGrid(), winterGroundPalette);

    final cloudPalette = <String, ui.Color>{
      'W': PixelPalette.cloudLight,
      'S': PixelPalette.cloudShadow,
    };
    final cloudLargeImg =
        await PixelSpriteBuilder.fromGrid(_cloudLarge, cloudPalette);
    final cloudSmallImg =
        await PixelSpriteBuilder.fromGrid(_cloudSmall, cloudPalette);

    final sunImg = await PixelSpriteBuilder.fromGrid(_sunGrid, {
      'Y': PixelPalette.sunCore,
      'O': PixelPalette.sunGlow,
    });

    final moonImg = await PixelSpriteBuilder.fromGrid(_moonGrid, {
      'W': PixelPalette.moonLight,
      'S': PixelPalette.moonShadow,
    });

    final cornImg = await PixelSpriteBuilder.fromGrid(_cornGrid, {
      'K': PixelPalette.outline,
      'Y': PixelPalette.goldLight,
      'O': PixelPalette.goldDark,
      'W': PixelPalette.white,
      'G': PixelPalette.pipeLight,
      'D': PixelPalette.pipeDark,
    });

    final shieldImg = await PixelSpriteBuilder.fromGrid(_shieldGrid, {
      'K': PixelPalette.iceOutline,
      'H': PixelPalette.iceHighlight,
      'L': PixelPalette.iceLight,
      'M': PixelPalette.iceMid,
      'W': PixelPalette.white,
    });

    final waspPalette = <String, ui.Color>{
      'K': PixelPalette.outline,
      'Y': PixelPalette.goldLight,
      'O': PixelPalette.uiAccentOrange,
      'W': PixelPalette.white,
      'R': PixelPalette.uiNewBadge,
    };
    final wasp1 = await PixelSpriteBuilder.fromGrid(_waspUp, waspPalette);
    final wasp2 = await PixelSpriteBuilder.fromGrid(_waspDown, waspPalette);

    final warnImg = await PixelSpriteBuilder.fromGrid(_warningGrid, {
      'K': PixelPalette.outline,
      'R': PixelPalette.uiNewBadge,
      'Y': PixelPalette.goldLight,
      'W': PixelPalette.white,
    });

    final medals = <MedalTier, Sprite>{
      MedalTier.bronze: Sprite(
        await PixelSpriteBuilder.fromGrid(_medalGrid, {
          'K': PixelPalette.outline,
          'L': PixelPalette.bronzeLight,
          'D': PixelPalette.bronzeDark,
          'W': PixelPalette.white,
          'R': PixelPalette.uiAccentOrange,
        }),
      ),
      MedalTier.silver: Sprite(
        await PixelSpriteBuilder.fromGrid(_medalGrid, {
          'K': PixelPalette.outline,
          'L': PixelPalette.silverLight,
          'D': PixelPalette.silverDark,
          'W': PixelPalette.white,
          'R': PixelPalette.skyTop,
        }),
      ),
      MedalTier.gold: Sprite(
        await PixelSpriteBuilder.fromGrid(_medalGrid, {
          'K': PixelPalette.outline,
          'L': PixelPalette.goldLight,
          'D': PixelPalette.goldDark,
          'W': PixelPalette.white,
          'R': PixelPalette.uiNewBadge,
        }),
      ),
      MedalTier.platinum: Sprite(
        await PixelSpriteBuilder.fromGrid(_medalGrid, {
          'K': PixelPalette.outline,
          'L': PixelPalette.platinumLight,
          'D': PixelPalette.platinumDark,
          'W': PixelPalette.white,
          'R': PixelPalette.pipeLight,
        }),
      ),
    };

    return GooseSpriteSheet._(
      gooseSkinsFlying: gooseSkinsFlying,
      gooseSkinsStunned: gooseSkinsStunned,
      winterClassicFlying: winterClassicFlying,
      winterClassicStunned: winterClassicStunned,
      pipeBody: Sprite(pipeBodyImg),
      pipeCap: Sprite(pipeCapImg),
      groundTile: Sprite(groundImg),
      winterPipeBody: Sprite(winterPipeBodyImg),
      winterPipeCap: Sprite(winterPipeCapImg),
      winterGroundTile: Sprite(winterGroundImg),
      cloudLarge: Sprite(cloudLargeImg),
      cloudSmall: Sprite(cloudSmallImg),
      sun: Sprite(sunImg),
      moon: Sprite(moonImg),
      goldenCorn: Sprite(cornImg),
      shieldOrb: Sprite(shieldImg),
      hazardWaspFrames: [Sprite(wasp1), Sprite(wasp2)],
      warningIcon: Sprite(warnImg),
      medals: medals,
    );
  }

  static Map<String, ui.Color> _paletteForSkin(GooseSkin skin) {
    switch (skin) {
      case GooseSkin.classic:
        return {
          'K': PixelPalette.outline,
          'W': PixelPalette.white,
          'C': PixelPalette.cream,
          'S': PixelPalette.featherShadow,
          'B': PixelPalette.beakLight,
          'D': PixelPalette.beakDark,
          'E': PixelPalette.outline,
          'G': PixelPalette.eyeGlint,
          'X': PixelPalette.stunnedEye,
        };
      case GooseSkin.mallard:
        return {
          'K': PixelPalette.outline,
          'W': const ui.Color(0xFF3CA45C),
          'C': const ui.Color(0xFF9C7048),
          'S': const ui.Color(0xFF68482C),
          'B': PixelPalette.goldLight,
          'D': PixelPalette.goldDark,
          'E': PixelPalette.outline,
          'G': PixelPalette.eyeGlint,
          'X': PixelPalette.stunnedEye,
        };
      case GooseSkin.phoenix:
        return {
          'K': const ui.Color(0xFF341018),
          'W': const ui.Color(0xFFFF6828),
          'C': const ui.Color(0xFFFFB830),
          'S': const ui.Color(0xFFC82820),
          'B': const ui.Color(0xFFFFF070),
          'D': const ui.Color(0xFFE08018),
          'E': const ui.Color(0xFF341018),
          'G': PixelPalette.eyeGlint,
          'X': PixelPalette.white,
        };
      case GooseSkin.golden:
        return {
          'K': const ui.Color(0xFF4A2E08),
          'W': const ui.Color(0xFFFFF078),
          'C': PixelPalette.goldLight,
          'S': PixelPalette.goldDark,
          'B': PixelPalette.beakLight,
          'D': PixelPalette.beakDark,
          'E': const ui.Color(0xFF4A2E08),
          'G': PixelPalette.eyeGlint,
          'X': PixelPalette.stunnedEye,
        };
      case GooseSkin.cyber:
        return {
          'K': const ui.Color(0xFF101828),
          'W': const ui.Color(0xFF48F0FC),
          'C': const ui.Color(0xFF2888D8),
          'S': const ui.Color(0xFF1C4888),
          'B': const ui.Color(0xFFFF40C0),
          'D': const ui.Color(0xFFA81888),
          'E': const ui.Color(0xFF101828),
          'G': const ui.Color(0xFFFF40C0),
          'X': PixelPalette.stunnedEye,
        };
      case GooseSkin.royal:
        return {
          'K': const ui.Color(0xFF180C2C),
          'W': const ui.Color(0xFFB870FC),
          'C': const ui.Color(0xFF7838C8),
          'S': const ui.Color(0xFF482088),
          'B': PixelPalette.goldLight,
          'D': PixelPalette.goldDark,
          'E': const ui.Color(0xFF180C2C),
          'G': const ui.Color(0xFFFFEC70),
          'X': PixelPalette.stunnedEye,
        };
    }
  }

  static List<String> _withWinterOutfit(List<String> grid) {
    final out = List<String>.from(grid);
    out[0] = '${out[0].substring(0, 11)}FFKRRRK${out[0].substring(18)}';
    out[1] = '${out[1].substring(0, 12)}KFFFFK${out[1].substring(18)}';
    out[7] = '${out[7].substring(0, 12)}RRRR${out[7].substring(16)}';
    out[8] = '${out[8].substring(0, 11)}HRHH${out[8].substring(15)}';
    return out;
  }

  static const List<String> _gooseUp = [
    '.............KKKK.......',
    '............KWWWWK......',
    '...........KWWWWWGK.....',
    '...........KWWWWWWEK....',
    '.....KKK...KWWWWWWKBBK..',
    '....KWWWK..KWWWWWKDBBBK.',
    '...KWWWWWK.KWWCCK.KKKK..',
    '...KWWWWWCKKWWCCK.......',
    '.KKKWWWWWWCWWWCCK.......',
    'KWWCWWWWWWWWWWCCK.......',
    'KSSCCCCCCCCCCCCK........',
    '.KKSSSSSSSSSSSCK........',
    '...KKKKKKKKKKKK.........',
    '.......KBBK.KBBK........',
    '......KDBK..KDBK........',
    '......KKK...KKK.........',
    '........................',
    '........................',
  ];

  static const List<String> _gooseMid = [
    '........................',
    '.............KKKK.......',
    '............KWWWWK......',
    '...........KWWWWWGK.....',
    '...........KWWWWWWEK....',
    '...........KWWWWWWKBBK..',
    '...........KWWWWWKDBBBK.',
    '..KKKKK....KWWCCK.KKKK..',
    '.KWWWWWK..KKWWCCK.......',
    'KWWCWWWWWWWWWWCCK.......',
    'KSSCCCCCCCCCCCCK........',
    '.KKSSSSSSSSSSSCK........',
    '...KKKKKKKKKKKK.........',
    '.......KBBK.KBBK........',
    '......KDBK..KDBK........',
    '......KKK...KKK.........',
    '........................',
    '........................',
  ];

  static const List<String> _gooseDown = [
    '........................',
    '.............KKKK.......',
    '............KWWWWK......',
    '...........KWWWWWGK.....',
    '...........KWWWWWWEK....',
    '...........KWWWWWWKBBK..',
    '...........KWWWWWKDBBBK.',
    '.KKKKKK....KWWCCK.KKKK..',
    'KWWCWWWWKKKKWWCCK.......',
    'KSSCCCCCCCCWWWCCK.......',
    '.KKSSSSSSCCSSSCK........',
    '...KKKKKWWWWCKK.........',
    '.......KSSSSK...........',
    '.......KBBKKK...........',
    '......KDBK..KBBK........',
    '......KKK...KDBK........',
    '............KKK.........',
    '........................',
  ];

  static const List<String> _gooseStunned = [
    '........................',
    '.............KKKK.......',
    '............KWWWWK......',
    '...........KWWWWXWK.....',
    '...........KWWWWXXWK....',
    '...........KWWWWWWKBBK..',
    '...........KWWWWWKDBBBK.',
    '..KKKKK....KWWCCK.KKKK..',
    '.KWWWWWK..KKWWCCK.......',
    'KWWCWWWWWWWWWWCCK.......',
    'KSSCCCCCCCCCCCCK........',
    '.KKSSSSSSSSSSSCK........',
    '...KKKKKKKKKKKK.........',
    '.......KBBK.KBBK........',
    '......KDBK..KDBK........',
    '......KKK...KKK.........',
    '........................',
    '........................',
  ];

  static List<String> _pipeBodyGrid() {
    const row = 'KKHHLLLLMMMMMMDDDDDDSSSSKK';
    return List.filled(16, 'K${row}K');
  }

  static List<String> _pipeCapGrid() {
    const top = 'KKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKK';
    const highlight = 'KKHHHHLLLLLLLLMMMMMMMMDDDDSSSSKK';
    const body = 'KKHHLLLLLLMMMMMMMMMMDDDDDDSSSSKK';
    const shade = 'KKLLMMMMMMMMMMMMDDDDDDDDDDSSSSKK';
    return [
      top,
      highlight,
      body,
      body,
      body,
      body,
      body,
      body,
      body,
      shade,
      shade,
      top,
    ];
  }

  static List<String> _groundGrid() {
    final rows = <String>[
      'KKKKKKKKKKKKKKKKKKKKKKKK',
      'TTTTTTTTTTTTTTTTTTTTTTTT',
      'TTTGGGGTTTTTTTTGGGGTTTTT',
      'GGGGGGGGGGGGGGGGGGGGGGGG',
      'GGDDDDGGGGGGGGDDDDGGGGGG',
      'DDDDDDDDDDDDDDDDDDDDDDDD',
      'KKKKKKKKKKKKKKKKKKKKKKKK',
    ];
    const dirtA = 'LLMMLLMMLLMMLLMMLLMMLLMM';
    const dirtB = 'MMLLMMLLMMPLMMLLMMPLMMLL';
    const dirtC = 'MMSMMMSSMMSMMMSSMMSMMMSS';
    const dirtD = 'SSMMSSPMSSMMSSMMSSPMSSMM';
    for (var i = 7; i < 44; i++) {
      if (i % 4 == 0) {
        rows.add(dirtA);
      } else if (i % 4 == 1) {
        rows.add(dirtB);
      } else if (i % 4 == 2) {
        rows.add(dirtC);
      } else {
        rows.add(dirtD);
      }
    }
    return rows;
  }

  static const List<String> _cloudLarge = [
    '..........WWWWWW....................',
    '........WWWWWWWWWW..................',
    '.......WWWWWWWWWWWW....WWWWWW.......',
    '.....WWWWWWWWWWWWWWWWWWWWWWWWWW.....',
    '....WWWWWWWWWWWWWWWWWWWWWWWWWWWW....',
    '..WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW..',
    '.WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW.',
    'WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW',
    'WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW',
    'SWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWS',
    'SSWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWSS',
    '.SSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSS.',
    '....................................',
    '....................................',
    '....................................',
    '....................................',
  ];

  static const List<String> _cloudSmall = [
    '......WWWWWW............',
    '....WWWWWWWWWW..........',
    '...WWWWWWWWWWWW..WWWW...',
    '.WWWWWWWWWWWWWWWWWWWWWW.',
    'WWWWWWWWWWWWWWWWWWWWWWWW',
    'WWWWWWWWWWWWWWWWWWWWWWWW',
    'SWWWWWWWWWWWWWWWWWWWWWWS',
    'SSWWWWWWWWWWWWWWWWWWWWSS',
    '.SSSSSSSSSSSSSSSSSSSSSS.',
    '........................',
    '........................',
    '........................',
  ];

  static const List<String> _sunGrid = [
    '......OOOOOOOO......',
    '....OOYYYYYYYYOO....',
    '...OYYYYYYYYYYYYO...',
    '..OYYYYYYYYYYYYYYO..',
    '.OYYYYYYYYYYYYYYYYO.',
    '.OYYYYYYYYYYYYYYYYO.',
    'OYYYYYYYYYYYYYYYYYYO',
    'OYYYYYYYYYYYYYYYYYYO',
    'OYYYYYYYYYYYYYYYYYYO',
    'OYYYYYYYYYYYYYYYYYYO',
    'OYYYYYYYYYYYYYYYYYYO',
    'OYYYYYYYYYYYYYYYYYYO',
    '.OYYYYYYYYYYYYYYYYO.',
    '.OYYYYYYYYYYYYYYYYO.',
    '..OYYYYYYYYYYYYYYO..',
    '...OYYYYYYYYYYYYO...',
    '....OOYYYYYYYYOO....',
    '......OOOOOOOO......',
    '....................',
    '....................',
  ];

  static const List<String> _moonGrid = [
    '.....WWWWWW.....',
    '...WWWWWWWWSS...',
    '..WWWWWWSSSS....',
    '.WWWWWWSSS......',
    '.WWWWWSS........',
    'WWWWWWSS........',
    'WWWWWWSS........',
    'WWWWWWSS........',
    'WWWWWWSS........',
    '.WWWWWSS........',
    '.WWWWWWSSS......',
    '..WWWWWWSSSS....',
    '...WWWWWWWWSS...',
    '.....WWWWWW.....',
    '................',
    '................',
  ];

  static const List<String> _shieldGrid = [
    '...KKKKKK...',
    '..KHHHHHHK..',
    '.KHHWWWWLLK.',
    '.KHWWHLLLLK.',
    '.KHHLLLLMMK.',
    '.KLLLLMMMMK.',
    '.KLLLMMMMMK.',
    '..KLLMMMMK..',
    '..KLMMMMMK..',
    '...KMMMMK...',
    '....KMMK....',
    '.....KK.....',
  ];

  static const List<String> _cornGrid = [
    '....KKKK....',
    '...KWYYOK...',
    '..KWYYYYOK..',
    '..KYYOYOYK..',
    '..KYYOYOYK..',
    '..KYYOYOYK..',
    '..KGYYYYGK..',
    '.KGGYYYYGGK.',
    '.KDGGGGGGDK.',
    '..KDDDDDDK..',
    '...KKKKKK...',
    '............',
  ];

  static const List<String> _waspUp = [
    '......WWWW......',
    '.....KWWWWK.....',
    '......KKKK......',
    '..KKKKKKKKKK....',
    '.KRKYYKKYYKOO...',
    'KKRKYYKKYYKOOOK.',
    '.KKKYYKKYYKOO...',
    '..KKKKKKKKKK....',
    '................',
    '................',
    '................',
    '................',
  ];

  static const List<String> _waspDown = [
    '................',
    '................',
    '..KKKKKKKKKK....',
    '.KRKYYKKYYKOO...',
    'KKRKYYKKYYKOOOK.',
    '.KKKYYKKYYKOO...',
    '..KKKKKKKKKK....',
    '.....KWWWWK.....',
    '......WWWW......',
    '................',
    '................',
    '................',
  ];

  static const List<String> _warningGrid = [
    '..KKKKKK..',
    '.KRRRRRRK.',
    'KRRWWWWWRK',
    'KRRWWWWWKR',
    'KRRRWWWRRK',
    'KRRRWWWRRK',
    'KRRRRRRRRK',
    'KRRRWWWRRK',
    '.KRRRRRRK.',
    '..KKKKKK..',
  ];

  static const List<String> _medalGrid = [
    '....KKKKK..KKKKK....',
    '...KRRRRK..KRRRRK...',
    '...KRRRRKKKKRRRRK...',
    '....KRRRRRRRRRRK....',
    '.....KKKKKKKKKK.....',
    '....KKLLLLLLLLKK....',
    '...KLLWWWWWWWWLLK...',
    '..KLWWLLLLLLLLLLDK..',
    '..KLWLLDDDDDDLLDDK..',
    '..KLWLDDLLLLDDLDKK..',
    '..KLWLDLLWWLLDLDDK..',
    '..KLWLDDLLLLDDLDKK..',
    '..KLWLLDDDDDDLLDDK..',
    '..KLLLLLLLLLLLLDDK..',
    '...KLLDDDDDDDDDDK...',
    '....KKDDDDDDDDKK....',
    '......KKKKKKKK......',
    '....................',
    '....................',
    '....................',
  ];
}
