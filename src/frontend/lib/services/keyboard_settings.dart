import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 输入法设置服务 — 通过 SharedPreferences 持久化。
///
/// 设置项：
/// - 默认输入模式（拼音/手写）
/// - 手写识别灵敏度（快/中/慢 → strokeTimeout）
/// - 按键振动反馈开关
/// - 使用自定义键盘开关（关闭时使用系统/电脑键盘）
class KeyboardSettings {
  KeyboardSettings._();

  static final KeyboardSettings I = KeyboardSettings._();

  static const _kDefaultMode = 'keyboard_default_mode';
  static const _kSensitivity = 'keyboard_sensitivity';
  static const _kVibration = 'keyboard_vibration';
  static const _kWordInput = 'keyboard_word_input';
  static const _kUseCustomKeyboard = 'keyboard_use_custom';

  /// 页面级键盘作用域监听此 notifier，切换设置后立即刷新输入框。
  static final ValueNotifier<bool> customKeyboardNotifier =
      ValueNotifier<bool>(false);

  SharedPreferences? _prefs;

  // 内存缓存 — setter 立即更新，避免 SharedPreferences 异步写入导致 getter 读到旧值
  InputMode _defaultModeValue = InputMode.pinyin;
  Sensitivity _sensitivityValue = Sensitivity.medium;
  bool _vibrationValue = false;
  bool _wordInputValue = true;
  bool _useCustomKeyboardValue = false;

  /// 默认输入模式。
  InputMode get defaultMode => _defaultModeValue;

  set defaultMode(InputMode mode) {
    _defaultModeValue = mode;
    _prefs?.setString(_kDefaultMode, mode.name);
  }

  /// 手写识别灵敏度。
  Sensitivity get sensitivity => _sensitivityValue;

  set sensitivity(Sensitivity s) {
    _sensitivityValue = s;
    _prefs?.setString(_kSensitivity, s.name);
  }

  /// 手写笔画超时（毫秒），根据灵敏度计算。
  int get strokeTimeout => sensitivity.timeoutMs;

  /// 按键振动反馈。
  bool get vibration => _vibrationValue;

  set vibration(bool v) {
    _vibrationValue = v;
    _prefs?.setBool(_kVibration, v);
  }

  /// 是否允许词组输入（默认开启）。
  bool get wordInput => _wordInputValue;

  set wordInput(bool v) {
    _wordInputValue = v;
    _prefs?.setBool(_kWordInput, v);
  }

  /// 是否使用项目自定义键盘；关闭后使用 Android/电脑直接输入键盘。
  bool get useCustomKeyboard => _useCustomKeyboardValue;

  set useCustomKeyboard(bool v) {
    _useCustomKeyboardValue = v;
    customKeyboardNotifier.value = v;
    _prefs?.setBool(_kUseCustomKeyboard, v);
  }

  /// 是否为单字模式（wordInput 的反向）。
  bool get singleCharOnly => !wordInput;

  /// 初始化（App 启动时调用一次）。
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    // 从 SharedPreferences 加载缓存值（_prefs 刚赋值，不为 null）
    final p = _prefs!;
    final modeStr = p.getString(_kDefaultMode);
    _defaultModeValue = switch (modeStr) {
      't9' => InputMode.t9,
      'handwriting' => InputMode.handwriting,
      _ => InputMode.pinyin,
    };
    final sensStr = p.getString(_kSensitivity);
    _sensitivityValue = switch (sensStr) {
      'fast' => Sensitivity.fast,
      'slow' => Sensitivity.slow,
      _ => Sensitivity.medium,
    };
    _vibrationValue = p.getBool(_kVibration) ?? false;
    _wordInputValue = p.getBool(_kWordInput) ?? true;
    _useCustomKeyboardValue = p.getBool(_kUseCustomKeyboard) ?? false;
    customKeyboardNotifier.value = _useCustomKeyboardValue;
  }
}

/// 输入模式枚举。
enum InputMode {
  pinyin, // 26键拼音
  t9, // 9键拼音
  handwriting, // 手写
  english, // 英文
  numeric, // 数字
  math; // 数学符号

  /// 中文标签（用于模式切换栏和设置页）。
  String get label => switch (this) {
        InputMode.pinyin => '26键',
        InputMode.t9 => '9键',
        InputMode.handwriting => '手写',
        InputMode.english => '英文',
        InputMode.numeric => '数字',
        InputMode.math => '数学',
      };

  /// 设置页显示的默认模式选项（仅拼音/9键/手写）。
  static List<InputMode> get defaultOptions => [
        InputMode.pinyin,
        InputMode.t9,
        InputMode.handwriting,
      ];

  /// 设置页标签。
  String get settingsLabel => switch (this) {
        InputMode.pinyin => '拼音',
        InputMode.t9 => '9键拼音',
        InputMode.handwriting => '手写',
        InputMode.english => '英文',
        InputMode.numeric => '数字',
        InputMode.math => '数学符号',
      };
}

/// 手写灵敏度枚举。
enum Sensitivity {
  fast, // 快：800ms
  medium, // 中：1200ms
  slow; // 慢：1800ms

  /// 对应的笔画超时毫秒数。
  int get timeoutMs => switch (this) {
        Sensitivity.fast => 800,
        Sensitivity.medium => 1200,
        Sensitivity.slow => 1800,
      };

  /// 中文标签。
  String get label => switch (this) {
        Sensitivity.fast => '快',
        Sensitivity.medium => '中',
        Sensitivity.slow => '慢',
      };
}
