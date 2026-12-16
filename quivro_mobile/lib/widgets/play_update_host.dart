import 'dart:async';
import 'update_visuals.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../core/avatars.dart';
import '../core/local_writes.dart';

/// Consent and restart wait for the home screen, outside tours and quiz rooms.
class PlayUpdateNavigation extends NavigatorObserver {
  TransitionRoute<dynamic>? _top;
  VoidCallback? onChanged;

  Route<dynamic>? get route => _top;
  bool get eligible => _top?.animation?.isCompleted ?? false;

  void _changed() => WidgetsBinding.instance.addPostFrameCallback((_) {
    onChanged?.call();
  });

  void _status(AnimationStatus status) => _changed();

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    _top?.animation?.removeStatusListener(_status);
    _top = topRoute is TransitionRoute ? topRoute : null;
    _top?.animation?.addStatusListener(_status);
    _changed();
  }

  void close() {
    _top?.animation?.removeStatusListener(_status);
    onChanged = null;
  }
}

class PlayUpdateHost extends StatefulWidget {
  const PlayUpdateHost({
    super.key,
    required this.navigation,
    required this.child,
  });

  static void homeStatus(BuildContext context, {required bool ready}) {
    final host = context.findAncestorStateOfType<_PlayUpdateHostState>();
    if (host == null) return;
    final route = ModalRoute.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) host._setHomeStatus(route, ready);
    });
  }

  static void pauseHome(BuildContext context) {
    context.findAncestorStateOfType<_PlayUpdateHostState>()?._setHomeStatus(
      ModalRoute.of(context),
      false,
    );
  }

  final PlayUpdateNavigation navigation;
  final Widget child;

  @override
  State<PlayUpdateHost> createState() => _PlayUpdateHostState();
}

enum _Stage {
  downloading,
  ready,
  installing,
  downloadFailed,
  installFailed,
  saveFailed,
}

class _PlayUpdateHostState extends State<PlayUpdateHost>
    with WidgetsBindingObserver {
  static const _channel = MethodChannel('quivro/updates');
  Route<dynamic>? _homeRoute;
  bool _homeReady = false;
  bool _wasEligible = false;
  bool _checking = false;
  bool _checkPending = false;
  bool _pendingUserInitiated = false;
  bool _completing = false;
  bool _hidden = false;
  int _revision = 0;
  int? _versionCode;
  _Stage? _stage;
  double? _progress;

  bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  bool get _eligible =>
      mounted &&
      _supported &&
      _homeReady &&
      _homeRoute != null &&
      widget.navigation.route == _homeRoute &&
      widget.navigation.eligible;
  bool get _visible =>
      _eligible &&
      (WidgetsBinding.instance.lifecycleState == null ||
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.navigation.onChanged = _refresh;
    if (_supported) {
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'state' && mounted) {
          _revision++;
          _receive(call.arguments as Map<Object?, Object?>?);
        }
      });
    }
  }

  void _setHomeStatus(Route<dynamic>? route, bool ready) {
    if (!mounted || (_homeRoute == route && _homeReady == ready)) return;
    _homeRoute = route;
    _homeReady = ready;
    _refresh();
  }

  void _refresh() {
    if (!mounted) return;
    final eligible = _eligible;
    final becameEligible = eligible && !_wasEligible;
    if (!eligible && _wasEligible) _revision++;
    _wasEligible = eligible;
    setState(() {});
    if (becameEligible) unawaited(_check());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_check());
  }

  Future<void> _check({bool userInitiated = false}) async {
    if (!_visible || _completing) return;
    if (_checking) {
      _checkPending = true;
      _pendingUserInitiated |= userInitiated;
      return;
    }
    userInitiated |= _pendingUserInitiated;
    _pendingUserInitiated = false;
    _checking = true;
    _checkPending = false;
    var starting = userInitiated;
    try {
      final revision = _revision;
      final state = await _channel
          .invokeMapMethod<String, Object?>('check')
          .timeout(const Duration(seconds: 15));
      if (!_visible || revision != _revision) return;
      _receive(state);
      final status = state?['status'];
      if (status == 'available' &&
          _stage != null &&
          _stage != _Stage.downloadFailed) {
        return;
      }
      if (status != 'available' &&
          !(userInitiated && (status == 'failed' || status == 'canceled'))) {
        return;
      }
      final code = state?['versionCode'] as int?;
      if (code == null || code <= 0) return;
      final prefs = await SharedPreferences.getInstance();
      final key = 'playUpdatePromptAt.$code';
      final now = DateTime.now().millisecondsSinceEpoch;
      final previous = prefs.getInt(key);
      if (!userInitiated &&
          previous != null &&
          now - previous < const Duration(days: 1).inMilliseconds) {
        return;
      }
      if (!_visible || revision != _revision) return;
      // Save before consent so dismissal and process death keep the cooldown.
      if (!await prefs.setInt(key, now)) return;
      if (!_visible || revision != _revision) return;
      starting = true;
      final accepted = await _channel.invokeMethod<bool>('start');
      if (!mounted) return;
      if (accepted != true) {
        _receive({'status': 'canceled'});
      } else if (_stage == null || _stage == _Stage.downloadFailed) {
        _receive({'status': 'pending'});
      }
    } catch (error) {
      debugPrint('Could not check Google Play updates: $error');
      if (starting && mounted) _receive({'status': 'failed'});
    } finally {
      _checking = false;
      if (_checkPending && _visible) {
        unawaited(_check(userInitiated: _pendingUserInitiated));
      }
    }
  }

  void _receive(Map<Object?, Object?>? state) {
    if (!mounted) return;
    final code = state?['versionCode'] as int?;
    if (code != null &&
        code > 0 &&
        _versionCode != null &&
        code < _versionCode!) {
      return;
    }
    final newer = code != null && code > 0 && code != _versionCode;
    if (code != null && code > 0) _versionCode = code;
    final status = state?['status'];
    final next = switch (status) {
      'pending' || 'downloading' => _Stage.downloading,
      'downloaded' => _Stage.ready,
      'installing' => _Stage.installing,
      'failed' =>
        _completing || _stage == _Stage.installFailed
            ? _Stage.installFailed
            : _Stage.downloadFailed,
      _ => null,
    };
    if (!newer) {
      // Play can briefly report available before its download status catches up.
      if (status == 'available' && _stage == _Stage.downloading) return;
      final downloaded =
          _stage == _Stage.ready ||
          _stage == _Stage.installFailed ||
          _stage == _Stage.saveFailed ||
          _stage == _Stage.installing;
      if (downloaded && (next == _Stage.downloading || status == 'available')) {
        return;
      }
      if (_completing && _stage == _Stage.installing && next == _Stage.ready) {
        return;
      }
    }
    final total = state?['total'] as num? ?? 0;
    final downloaded = state?['downloaded'] as num? ?? 0;
    setState(() {
      if (status == 'failed' ||
          status == 'canceled' ||
          status == 'unavailable') {
        _completing = false;
      }
      if (newer || next != _stage) _hidden = false;
      _stage = next;
      _progress = total > 0 ? (downloaded / total).clamp(0.0, 1.0) : null;
    });
  }

  Future<void> _install() async {
    if (!_visible || _completing) return;
    setState(() {
      _completing = true;
      _stage = _Stage.installing;
    });
    var saved = false;
    try {
      await LocalWrites.flush().timeout(const Duration(seconds: 8));
      saved = true;
      if (!mounted || !_completing || _stage != _Stage.installing) return;
      if (!_visible) {
        if (mounted) {
          setState(() {
            _completing = false;
            _stage = _Stage.ready;
          });
        }
        return;
      }
      await _channel.invokeMethod<void>('complete');
    } catch (error) {
      debugPrint('Could not finish Google Play update: $error');
      if (mounted) {
        setState(() {
          _completing = false;
          _stage = saved ? _Stage.installFailed : _Stage.saveFailed;
        });
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.navigation.close();
    if (_supported) _channel.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final show = _eligible && _stage != null && !_hidden;
    return Overlay.wrap(
      child: UpdateLayout(
        enabled:
            _supported &&
            _homeRoute != null &&
            widget.navigation.route == _homeRoute,
        panel: show ? _card(context) : null,
        child: ExcludeFocus(
          excluding: _completing,
          child: AbsorbPointer(absorbing: _completing, child: widget.child),
        ),
      ),
    );
  }

  Widget _card(BuildContext context) {
    final strings = context.strings;
    final palette = context.palette;
    final ink = showInk(context);
    final downloading = _stage == _Stage.downloading;
    final installing = _stage == _Stage.installing;
    final failed =
        _stage == _Stage.downloadFailed ||
        _stage == _Stage.installFailed ||
        _stage == _Stage.saveFailed;
    final title = switch (_stage!) {
      _Stage.downloading => strings.updateDownloading,
      _Stage.ready => strings.updateReady,
      _Stage.installing => strings.updateInstalling,
      _Stage.downloadFailed => strings.updateDownloadFailed,
      _Stage.installFailed => strings.updateInstallFailed,
      _Stage.saveFailed => strings.updateSaveFailed,
    };
    final detail = switch (_stage!) {
      _Stage.downloading => strings.updateDownloadingBody,
      _Stage.ready => strings.updateReadyBody,
      _Stage.installing => strings.updateInstallingBody,
      _Stage.downloadFailed => strings.updateDownloadFailedBody,
      _Stage.installFailed => strings.updateInstallFailedBody,
      _Stage.saveFailed => strings.updateSaveFailedBody,
    };
    final actionTextStyle = showDisplay(
      context,
      fontSize: 17,
    ).copyWith(decoration: TextDecoration.none);
    return Material(
      textStyle: Theme.of(
        context,
      ).textTheme.bodyMedium!.copyWith(decoration: TextDecoration.none),
      color: Colors.transparent,
      child: Container(
        key: const ValueKey('play-update-card'),
        margin: const EdgeInsets.only(right: 4, bottom: 4),
        padding: const EdgeInsets.all(12),
        decoration: showPanel(
          ink: ink,
          fill: palette.card,
          radius: 22,
          shadow: const Offset(4, 4),
        ),
        child: Builder(
          builder: (context) {
            final content = Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      failed
                          ? Icons.refresh_rounded
                          : Icons.system_update_rounded,
                      color: failed ? Colors.redAccent : QuivroColors.purple,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Semantics(
                        header: true,
                        liveRegion: true,
                        child: Text(
                          title,
                          style: showDisplay(context, fontSize: 21).copyWith(
                            inherit: false,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                    ),
                    if (downloading)
                      IconButton(
                        tooltip: strings.updateHide,
                        onPressed: () => setState(() => _hidden = true),
                        icon: Icon(Icons.close_rounded, color: palette.muted),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                if (!downloading && !(_stage == _Stage.ready))
                  Text(
                    detail,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: palette.muted,
                      decoration: TextDecoration.none,
                      height: 1.2,
                    ),
                  ),
                if (downloading || installing || _stage == _Stage.ready) ...[
                  const SizedBox(height: 6),
                  UpdateProgress(
                    key: const ValueKey('play-update-progress'),
                    value: _stage == _Stage.ready
                        ? 1
                        : installing
                        ? null
                        : _progress,
                    color: showBulb,
                    backgroundColor: palette.border,
                    label: title,
                    pixel: false,
                  ),
                ],
                if (!downloading && !installing) ...[
                  const SizedBox(height: 6),
                  TweenAnimationBuilder<double>(
                    key: const ValueKey('play-update-actions'),
                    tween: Tween(begin: 0, end: 1),
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) => IgnorePointer(
                      ignoring: value < 1,
                      child: Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, 8 * (1 - value)),
                          child: child,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      spacing: 8,
                      children: [
                        Flexible(
                          child: TextButton(
                            onPressed: () => setState(() => _hidden = true),
                            style: TextButton.styleFrom(
                              foregroundColor: palette.muted,
                              minimumSize: const Size(48, 48),
                              textStyle: actionTextStyle,
                            ),
                            child: Text(strings.updateLater),
                          ),
                        ),
                        Flexible(
                          flex: 2,
                          child: FilledButton.icon(
                            onPressed: () => unawaited(
                              _stage == _Stage.downloadFailed
                                  ? _check(userInitiated: true)
                                  : _install(),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: showBulb,
                              foregroundColor: showInkDay,
                              minimumSize: const Size(48, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(color: ink, width: 3),
                              ),
                              textStyle: actionTextStyle,
                            ),
                            icon: Icon(
                              _stage == _Stage.downloadFailed
                                  ? Icons.refresh
                                  : Icons.restart_alt,
                            ),
                            label: Text(
                              _stage == _Stage.downloadFailed ||
                                      _stage == _Stage.saveFailed
                                  ? strings.tryAgain
                                  : strings.updateRestart,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            );
            return MediaQuery.disableAnimationsOf(context)
                ? content
                : AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.bottomCenter,
                    child: content,
                  );
          },
        ),
      ),
    );
  }
}
