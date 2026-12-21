import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:bett_box/clash/clash.dart';
import 'package:bett_box/common/common.dart';
import 'package:bett_box/common/external_control.dart';
import 'package:bett_box/common/theme.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/l10n/l10n.dart';
import 'package:bett_box/manager/hotkey_manager.dart';
import 'package:bett_box/manager/manager.dart';
import 'package:bett_box/manager/ohos_tray_manager.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/plugins/app.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/sidebar.dart';
import 'package:bett_box/widgets/wallpaper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'pages/pages.dart';

class Application extends ConsumerStatefulWidget {
  const Application({super.key});

  @override
  ConsumerState<Application> createState() => ApplicationState();
}

class ApplicationState extends ConsumerState<Application>
    with WidgetsBindingObserver {
  Timer? _autoUpdateProfilesTaskTimer;

  final _pageTransitionsTheme = const PageTransitionsTheme(
    builders: <TargetPlatform, PageTransitionsBuilder>{
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
      TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
    },
  );

  static const _lightAppBarTheme = AppBarTheme(
    backgroundColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    surfaceTintColor: Colors.transparent,
    systemOverlayStyle: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemStatusBarContrastEnforced: false,
    ),
  );

  static const _darkAppBarTheme = AppBarTheme(
    backgroundColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    surfaceTintColor: Colors.transparent,
    systemOverlayStyle: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemStatusBarContrastEnforced: false,
    ),
  );

  final Map<Brightness, ((ColorScheme, String?), ThemeData)> _themeCache = {};

  ThemeData _themeOf(ColorScheme colorScheme, String? fontFamily) {
    final key = (colorScheme, fontFamily);
    final cached = _themeCache[colorScheme.brightness];
    if (cached != null && cached.$1 == key) {
      return cached.$2;
    }
    final theme = _buildTheme(colorScheme, fontFamily);
    _themeCache[colorScheme.brightness] = (key, theme);
    return theme;
  }

  ThemeData _buildTheme(ColorScheme colorScheme, String? fontFamily) {
    final isLight = colorScheme.brightness == Brightness.light;
    return ThemeData(
      useMaterial3: true,
      splashFactory: InkRipple.splashFactory,
      pageTransitionsTheme: _pageTransitionsTheme,
      scaffoldBackgroundColor: colorScheme.pageColor,
      appBarTheme: isLight ? _lightAppBarTheme : _darkAppBarTheme,
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      // SpaceFix 只提供 U+0020（0.28em）：鸿蒙上系统 CJK 字体族与内置 HarmonyOS_Sans
      // 都没有空格字形，不补的话空格会落到 emoji 字体（1em 宽），中英混排会出现
      // 异常大的间隔。Twemoji 仍负责 emoji。
      fontFamilyFallback: ['SpaceFix', FontFamily.twEmoji.value],
      iconButtonTheme: tvIconButtonTheme(colorScheme),
      floatingActionButtonTheme: tvFloatingActionButtonTheme(colorScheme),
      dialogTheme: DialogThemeData(
        backgroundColor: isLight
            ? colorScheme.surfaceContainerLowest
            : colorScheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        elevation: 10,
        shadowColor: Colors.black.withValues(alpha: isLight ? 0.3 : 0.6),
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(
              alpha: isLight ? 0.6 : 0.5,
            ),
          ),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      popupMenuTheme: const PopupMenuThemeData(
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant.withValues(
          alpha: isLight ? 0.45 : 0.25,
        ),
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: _inputDecorationTheme(colorScheme),
      switchTheme: _switchTheme(colorScheme),
      chipTheme: ChipThemeData(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(
            alpha: isLight ? 0.6 : 0.5,
          ),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: colorScheme.inverseSurface,
          borderRadius: const BorderRadius.all(Radius.circular(10)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        textStyle: TextStyle(color: colorScheme.onInverseSurface, fontSize: 13),
      ),
    );
  }

  SwitchThemeData _switchTheme(ColorScheme colorScheme) {
    final isLight = colorScheme.brightness == Brightness.light;
    return SwitchThemeData(
      thumbIcon: const WidgetStatePropertyAll(Icon(null)),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return null;
        if (states.contains(WidgetState.selected)) return colorScheme.onPrimary;
        return isLight ? Colors.white : colorScheme.onSurfaceVariant;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return null;
        if (states.contains(WidgetState.selected)) return colorScheme.primary;
        return isLight
            ? colorScheme.surfaceContainerHighest
            : colorScheme.surfaceContainerHighest.lighten(6);
      }),
    );
  }

  InputDecorationTheme _inputDecorationTheme(ColorScheme colorScheme) {
    final isLight = colorScheme.brightness == Brightness.light;
    final border = _FieldInputBorder(
      borderSide: BorderSide(
        color: isLight
            ? colorScheme.outlineVariant
            : colorScheme.outline.withValues(alpha: 0.45),
      ),
    );
    final focusedBorder = _FieldInputBorder(
      borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
    );
    final errorBorder = _FieldInputBorder(
      borderSide: BorderSide(color: colorScheme.error),
    );
    return InputDecorationTheme(
      filled: true,
      fillColor: colorScheme.brightness == Brightness.light
          ? Color.lerp(
              colorScheme.surface,
              colorScheme.surfaceContainerLowest,
              0.5,
            )
          : colorScheme.surfaceContainerHighest,
      border: border,
      enabledBorder: border,
      focusedBorder: focusedBorder,
      disabledBorder: _FieldInputBorder(
        borderSide: BorderSide(
          color: colorScheme.onSurface.withValues(alpha: 0.12),
        ),
      ),
      errorBorder: errorBorder,
      focusedErrorBorder: errorBorder.copyWith(
        borderSide: BorderSide(color: colorScheme.error, width: 1.6),
      ),
      contentPadding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (system.isAndroid) {
      unawaited(SystemNavigator.setFrameworkHandlesBack(true));
    }
    globalState.backgroundMode.addListener(_syncAutoUpdateTasks);
    _syncAutoUpdateTasks();
    globalState.appController = AppController(context, ref);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_initApp());
    });
  }

  bool get _isForeground {
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    return lifecycleState == null ||
        lifecycleState == AppLifecycleState.resumed ||
        (system.isAndroid && lifecycleState == AppLifecycleState.inactive);
  }

  Future<void> _initApp() async {
    unawaited(uiManager.initializeUI());
    unawaited(ensureRustLib());
    unawaited(JavaScriptRuntimeManager.preloadOptionsCache());
    unawaited(preferences.flushStartupBackup());
    final currentContext = globalState.navigatorKey.currentContext;
    if (currentContext != null && currentContext != context) {
      globalState.appController = AppController(currentContext, ref);
    }
    await globalState.appController.init();
    if (globalState.isExiting) return;
    if (!appPath.isPortable) {
      try {
        await ExternalControl.start();
      } catch (e) {
        commonPrint.warn('External control start failed: $e');
      }
    }
    globalState.appController.initLink();
    if (system.isAndroid) {
      unawaited(app.initShortcuts());
    }
  }

  @override
  Future<bool> didPopRoute() async {
    if (!system.isAndroid) return false;
    final navigator = globalState.navigatorKey.currentState;
    if (navigator == null) return false;
    try {
      if (!await navigator.maybePop()) {
        await globalState.appController.handleBackOrExit();
      }
    } catch (e) {
      commonPrint.warn('Back dispatch failed: $e');
    }
    return true;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _syncAutoUpdateTasks();
    // 上游 v1.19.5 移除了高刷设置项（enableHighRefreshRate），
    // 但鸿蒙分支保留了 flutter_displaymode 依赖：Android 从后台恢复时直接重新申请高刷
    if (state == AppLifecycleState.resumed && system.isAndroid) {
      _restoreHighRefreshRate();
    }
  }

  Future<void> _restoreHighRefreshRate() async {
    try {
      await FlutterDisplayMode.setHighRefreshRate();
    } catch (e) {
      commonPrint.log('Failed to restore high refresh rate: $e');
    }
  }

  void _syncAutoUpdateTasks() {
    final shouldRun = _isForeground && !globalState.backgroundMode.value;
    if (!shouldRun) {
      if (!system.isDesktop) {
        _autoUpdateProfilesTaskTimer?.cancel();
        _autoUpdateProfilesTaskTimer = null;
      }
      return;
    }
    if (_autoUpdateProfilesTaskTimer == null) {
      _autoUpdateProfilesTask();
    }
  }

  void _autoUpdateProfilesTask() {
    _autoUpdateProfilesTaskTimer = Timer.periodic(
      const Duration(hours: 24),
      (_) => unawaited(globalState.appController.autoUpdateProfiles()),
    );
  }

  Widget _buildPlatformState(Widget child) {
    if (system.isDesktop) {
      return WindowManager(
        child: TrayManager(
          child: HotKeyManager(
            child: ProxyManager(child: SmartAutoStopManager(child: child)),
          ),
        ),
      );
    }
    final mobile = AndroidManager(
      child: TileManager(child: SmartAutoStopManager(child: child)),
    );
    if (system.isOhos) {
      // PC/2in1 状态栏托盘菜单随 trayStateProvider 同步给原生
      return OhosTrayManager(child: mobile);
    }
    return mobile;
  }

  Widget _buildState(Widget child) {
    return AppStateManager(
      child: ClashManager(
        child: ConnectivityManager(
          onConnectivityChanged: (results) async {
            if (!results.contains(ConnectivityResult.vpn)) {
              unawaited(
                clashCore.closeConnections().then<void>(
                  (_) {},
                  onError: (Object e) =>
                      commonPrint.debug('closeConnections ignored: $e'),
                ),
              );
            }
            if (system.isLinux) {
              // Wait for DHCP and the default route to settle before moving the
              // managed DNS from the previous network to the new one.
              await Future.delayed(const Duration(seconds: 1));
              if (!mounted) return;
              await system.updateDns(!ref.read(systemDnsTakeoverProvider));
            }
            unawaited(globalState.appController.updateLocalNetwork());
            if (system.isDesktop) {
              unawaited(
                Future.delayed(
                  const Duration(seconds: 5),
                  () => globalState.appController.updateLocalNetwork(
                    silent: true,
                  ),
                ),
              );
            }
            globalState.appController.addCheckIpNumDebounce();
          },
          child: child,
        ),
      ),
    );
  }

  Widget _buildPlatformApp(Widget child) {
    if (system.isDesktop) {
      return WindowHeaderContainer(child: child);
    }
    return VpnManager(child: child);
  }

  Widget _buildApp(Widget child) {
    return MessageManager(child: ThemeManager(child: child));
  }

  @override
  Widget build(context) {
    return _buildPlatformState(
      _buildState(
        Consumer(
          builder: (_, ref, child) {
            final locale = ref.watch(
              appSettingProvider.select((state) => state.locale),
            );
            final themeProps = ref.watch(
              themeSettingProvider.select(
                (state) => state.copyWith(wallpaper: const WallpaperProps()),
              ),
            );
            // 字体族选择：
            //  · 开启上游的「字体修复」→ 用内置的 HarmonyOS_Sans 资产（可解决显示异常）；
            //  · 鸿蒙上即使没开也必须**显式**给出系统字体族：flutter_ohos 的 Typography 把
            //    TargetPlatform.ohos 映射到 blackHelsinki，而它写死 fontFamily 'Roboto'
            //    + 回退 Ubuntu/Adwaita Sans/Cantarell/DejaVu Sans/Liberation Sans/Arial，
            //    这些字体在鸿蒙上全都不存在 → 所有字形都走系统兜底，而 emoji 字体为支持
            //    键盘帽 0️⃣–9️⃣ 自带 ASCII 数字字形（1em 见方），数字就被它接走，
            //    显示成字距极宽的「emoji 数字」。补上系统真实族名（见设备
            //    /system/etc/fontconfig.json 的 generic family）即可让正字体生效。
            final fontFamily = themeProps.useHarmonyFont
                ? 'HarmonyOS_Sans'
                : (system.isOhos ? 'HarmonyOS Sans' : null);
            final lightColorScheme = ref.read(
              genColorSchemeProvider(Brightness.light),
            );
            final darkColorScheme = ref.read(
              genColorSchemeProvider(Brightness.dark),
            );

            return AppIconScope(
              usePhosphorIcons: themeProps.usePhosphorIcons,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                navigatorKey: globalState.navigatorKey,
                navigatorObservers: [routeIdleObserver],
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                ],
                builder: (_, child) {
                  return Directionality(
                    textDirection: TextDirection.ltr,
                    child: ActionIconTheme(
                      data: themeProps.usePhosphorIcons
                          ? phosphorActionIconTheme
                          : const ActionIconThemeData(),
                      child: ValueListenableBuilder<bool>(
                        valueListenable: globalState.animationEnabled,
                        builder: (_, enabled, _) {
                          return TickerMode(
                            enabled: enabled,
                            child: _buildApp(
                              WallpaperHost(
                                child: AppSidebarContainer(
                                  child: _buildPlatformApp(child!),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
                scrollBehavior: BaseScrollBehavior(),
                title: appName,
                locale:
                    utils.getLocaleForString(locale) ?? utils.getSystemLocale(),
                supportedLocales: AppLocalizations.delegate.supportedLocales,
                themeMode: themeProps.themeMode,
                theme: _themeOf(lightColorScheme, fontFamily),
                darkTheme: _themeOf(darkColorScheme, fontFamily),
                home: child!,
              ),
            );
          },
          child: const RouteSnapshot(child: HomePage()),
        ),
      ),
    );
  }

  @override
  void reassemble() {
    super.reassemble();
    _themeCache.clear();
  }

  @override
  void dispose() {
    globalState.backgroundMode.removeListener(_syncAutoUpdateTasks);
    WidgetsBinding.instance.removeObserver(this);
    linkManager.destroy();
    _autoUpdateProfilesTaskTimer?.cancel();
    ExternalControl.stop();
    if (system.isDesktop && !globalState.isExiting) {
      unawaited(globalState.appController.handleExit());
    }
    super.dispose();
  }
}

class _FieldInputBorder extends InputBorder {
  const _FieldInputBorder({super.borderSide = BorderSide.none});

  static const _borderRadius = BorderRadius.all(Radius.circular(16));

  @override
  bool get isOutline => false;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  _FieldInputBorder copyWith({BorderSide? borderSide}) {
    return _FieldInputBorder(borderSide: borderSide ?? this.borderSide);
  }

  @override
  ShapeBorder scale(double t) {
    return _FieldInputBorder(borderSide: borderSide.scale(t));
  }

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is _FieldInputBorder) {
      return _FieldInputBorder(
        borderSide: BorderSide.lerp(a.borderSide, borderSide, t),
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is _FieldInputBorder) {
      return _FieldInputBorder(
        borderSide: BorderSide.lerp(borderSide, b.borderSide, t),
      );
    }
    return super.lerpTo(b, t);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path()
      ..addRRect(_borderRadius.toRRect(rect).deflate(borderSide.width));
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRRect(_borderRadius.toRRect(rect));
  }

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) {
    if (borderSide.style == BorderStyle.none || borderSide.width == 0) {
      return;
    }
    canvas.drawRRect(
      _borderRadius.toRRect(rect).deflate(borderSide.width / 2),
      borderSide.toPaint(),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is _FieldInputBorder && other.borderSide == borderSide;
  }

  @override
  int get hashCode => borderSide.hashCode;
}
