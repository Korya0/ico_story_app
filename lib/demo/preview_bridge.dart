// ignore_for_file: avoid_positional_boolean_parameters, cast_nullable_to_non_nullable, strict_raw_type, always_put_required_named_parameters_first
// Demo-only. Copy to lib/demo/preview_bridge.dart. Imported only by lib/main_demo.dart and demo fakes.
// Needs `web` in pubspec (flutter pub add web).
import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

class PreviewBridge {
  PreviewBridge._();
  static final instance = PreviewBridge._();

  final brightness = ValueNotifier<Brightness>(Brightness.light);
  final insets = ValueNotifier<EdgeInsets>(const EdgeInsets.only(top: 44, bottom: 24));

  /// Forced state of the current screen: null, loading, empty, error, offline.
  /// Demo fakes read this, so the app renders its own real state widgets.
  final screenState = ValueNotifier<String?>(null);

  // Wire these in main_demo.dart, only for features the app really has.
  void Function(String route)? onGo;
  void Function(String code)? onLocale;
  void Function(bool dark)? onTheme;
  void Function(String role)? onRole;
  void Function(String id)? onNotification;
  void Function()? onQuickLogin;

  final _pending = <int, Completer<bool>>{};
  var _nextId = 0;

  void start() {
    web.window.addEventListener(
      'message',
      ((web.Event event) {
        final message = event as web.MessageEvent;
        if (message.origin != web.window.location.origin) return;
        final data = message.data.dartify();
        if (data is Map && data['source'] == 'preview-shell') _handle(data);
      }).toJS,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _send('ready'));
  }

  /// Tell the page which screen is showing (id must match app-preview.json).
  void screen(String id) => _send('screen', {'id': id});

  /// Show the permission or biometric prompt defined in app-preview.json.
  Future<bool> ask(String kind) {
    final id = ++_nextId;
    final completer = _pending[id] = Completer<bool>();
    _send('ask', {'id': id, 'kind': kind});
    return completer.future;
  }

  void _send(String type, [Map<String, Object?> extra = const {}]) {
    web.window.parent?.postMessage(
      {'source': 'preview-app', 'type': type, ...extra}.jsify(),
      web.window.location.origin.toJS,
    );
  }

  void _handle(Map<Object?, Object?> data) {
    switch (data['type']) {
      case 'go':
        onGo?.call(data['route'] as String);
      case 'theme':
        final dark = data['dark'] == true;
        brightness.value = dark ? Brightness.dark : Brightness.light;
        onTheme?.call(dark);
      case 'lang':
        onLocale?.call(data['code'] as String);
      case 'role':
        onRole?.call(data['id'] as String);
      case 'state':
        screenState.value = data['value'] as String?;
      case 'notification':
        onNotification?.call(data['id'] as String);
      case 'quickLogin':
        onQuickLogin?.call();
      case 'insets':
        insets.value = EdgeInsets.only(
          top: (data['top'] as num).toDouble(),
          bottom: (data['bottom'] as num).toDouble(),
        );
      case 'answer':
        _pending.remove((data['id'] as num).toInt())?.complete(data['ok'] == true);
    }
  }
}

/// Reports named routes. For routers without route names, call screen() yourself.
class PreviewRouteObserver extends NavigatorObserver {
  void _report(Route<dynamic>? route) {
    final name = route?.settings.name;
    if (name != null) PreviewBridge.instance.screen(name);
  }

  @override
  void didPush(Route route, Route? previousRoute) => _report(route);
  @override
  void didPop(Route route, Route? previousRoute) => _report(previousRoute);
  @override
  void didReplace({Route? newRoute, Route? oldRoute}) => _report(newRoute);
}

/// Wrap the real root widget: safe areas, system brightness and on-screen keyboard.
class DemoShell extends StatelessWidget {
  const DemoShell({super.key, required this.child, this.arabicKeyboard = false});

  final Widget child;
  final bool arabicKeyboard;

  @override
  Widget build(BuildContext context) {
    final bridge = PreviewBridge.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([bridge.brightness, bridge.insets, FocusManager.instance]),
      builder: (context, _) {
        final media = MediaQuery.of(context);
        final field = _focusedField();
        final keyboard = field == null ? 0.0 : (media.size.height < 500 ? 170.0 : 270.0);
        final insets = bridge.insets.value;
        return MediaQuery(
          data: media.copyWith(
            padding: insets.copyWith(bottom: keyboard > 0 ? 0 : insets.bottom),
            viewPadding: insets,
            viewInsets: EdgeInsets.only(bottom: keyboard),
            platformBrightness: bridge.brightness.value,
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Stack(children: [
              Positioned.fill(child: child),
              if (field != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: keyboard,
                  child: _Keyboard(
                    arabic: arabicKeyboard,
                    numeric: field.widget.keyboardType == TextInputType.number ||
                        field.widget.keyboardType == TextInputType.phone,
                  ),
                ),
            ]),
          ),
        );
      },
    );
  }
}

EditableTextState? _focusedField() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null || !context.mounted) return null;
  final field = context.findAncestorStateOfType<EditableTextState>();
  return (field == null || field.widget.readOnly) ? null : field;
}

class _Keyboard extends StatelessWidget {
  const _Keyboard({required this.arabic, required this.numeric});

  final bool arabic;
  final bool numeric;

  void _type(String key) {
    final field = _focusedField();
    if (field == null) return;
    if (key == 'done') {
      field.performAction(field.widget.textInputAction ?? TextInputAction.done);
      return;
    }
    final value = field.textEditingValue;
    var selection = value.selection.isValid
        ? value.selection
        : TextSelection.collapsed(offset: value.text.length);
    var insert = key;
    if (key == '⌫') {
      insert = '';
      if (selection.isCollapsed && selection.start > 0) {
        final before = value.text.substring(0, selection.start).characters.skipLast(1).toString();
        selection = TextSelection(baseOffset: before.length, extentOffset: selection.start);
      }
    }
    field.userUpdateTextEditingValue(
      TextEditingValue(
        text: value.text.replaceRange(selection.start, selection.end, insert),
        selection: TextSelection.collapsed(offset: selection.start + insert.length),
      ),
      SelectionChangedCause.keyboard,
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = numeric
        ? ['123', '456', '789', '0']
        : arabic
            ? ['ضصثقفغعهخحج', 'شسيبلاتنمكط', 'ئءؤرىةوزظد']
            : ['qwertyuiop', 'asdfghjkl', 'zxcvbnm@.'];
    Widget key(String label, [String? value, int flex = 1]) => Expanded(
          flex: flex,
          child: GestureDetector(
            onTap: () => _type(value ?? label),
            child: Container(
              margin: const EdgeInsets.all(2),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFFFFFFF),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(label, style: const TextStyle(color: Color(0xFF111111), fontSize: 17)),
            ),
          ),
        );
    return TextFieldTapRegion(
      child: ExcludeFocus(
        child: Container(
          color: const Color(0xFFD4D7DD),
          padding: const EdgeInsets.fromLTRB(3, 6, 3, 24),
          child: Column(children: [
            for (final row in rows) Expanded(child: Row(children: [for (final c in row.characters) key(c)])),
            Expanded(child: Row(children: [key('␣', ' ', 5), key('⌫', '⌫', 2), key('✓', 'done', 2)])),
          ]),
        ),
      ),
    );
  }
}
