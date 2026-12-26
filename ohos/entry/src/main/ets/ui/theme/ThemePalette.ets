import { CustomColors, CustomTheme, SymbolGlyphModifier } from '@kit.ArkUI';
import { resolvePreset } from '../../common/ThemePreset';

export class ThemePalette {
  static action(value: string): Resource {
    switch (resolvePreset(value).id) {
      case 'green': return $r('app.color.action_green');
      case 'orange': return $r('app.color.action_orange');
      case 'red': return $r('app.color.action_red');
      case 'purple': return $r('app.color.action_purple');
      case 'indigo': return $r('app.color.action_indigo');
      case 'pink': return $r('app.color.action_pink');
      case 'teal': return $r('app.color.action_teal');
      case 'amber': return $r('app.color.action_amber');
      default: return $r('sys.color.background_emphasize');
    }
  }

  static link(value: string): Resource {
    switch (resolvePreset(value).id) {
      case 'green': return $r('app.color.accent_text_green');
      case 'orange': return $r('app.color.accent_text_orange');
      case 'red': return $r('app.color.accent_text_red');
      case 'purple': return $r('app.color.accent_text_purple');
      case 'indigo': return $r('app.color.accent_text_indigo');
      case 'pink': return $r('app.color.accent_text_pink');
      case 'teal': return $r('app.color.accent_text_teal');
      case 'amber': return $r('app.color.accent_text_amber');
      default: return $r('app.color.accent_text_blue');
    }
  }

  static reader(value: string): Resource {
    switch (resolvePreset(value).id) {
      case 'green': return $r('app.color.reader_action_green');
      case 'orange': return $r('app.color.reader_action_orange');
      case 'red': return $r('app.color.reader_action_red');
      case 'purple': return $r('app.color.reader_action_purple');
      case 'indigo': return $r('app.color.reader_action_indigo');
      case 'pink': return $r('app.color.reader_action_pink');
      case 'teal': return $r('app.color.reader_action_teal');
      case 'amber': return $r('app.color.reader_action_amber');
      default: return $r('app.color.reader_action_system');
    }
  }

  static track(value: string): Resource {
    return resolvePreset(value).id === 'system' ? $r('app.color.reader_active_track') : ThemePalette.action(value);
  }

  // 线条图标使用同色相的前景色，单独适配浅色与深色表面。
  static icon(value: string): Resource {
    switch (resolvePreset(value).id) {
      case 'green': return $r('app.color.icon_green');
      case 'orange': return $r('app.color.icon_orange');
      case 'red': return $r('app.color.icon_red');
      case 'purple': return $r('app.color.icon_purple');
      case 'indigo': return $r('app.color.icon_indigo');
      case 'pink': return $r('app.color.icon_pink');
      case 'teal': return $r('app.color.icon_teal');
      case 'amber': return $r('app.color.icon_amber');
      default: return $r('sys.color.icon_emphasize');
    }
  }

  static tabIcon(value: string, selected: boolean): Resource {
    return selected ? ThemePalette.icon(value) : $r('app.color.tab_icon_idle');
  }

  static foreground(value: string): Resource {
    const preset = resolvePreset(value);
    if (preset.id === 'system') {
      return $r('app.color.system_ink');
    }
    return preset.darkInk ? $r('app.color.text_on_bright') : $r('app.color.text_on_brand');
  }

  static dialog(value: string): Resource | undefined {
    return resolvePreset(value).id === 'system' ? undefined : ThemePalette.link(value);
  }

  static theme(value: string): CustomTheme {
    if (resolvePreset(value).id === 'system') {
      return {};
    }
    const action: Resource = ThemePalette.action(value);
    const colors: CustomColors = {
      brand: action,
      backgroundEmphasize: action,
      compBackgroundEmphasize: action,
      fontEmphasize: ThemePalette.link(value),
      iconEmphasize: ThemePalette.icon(value),
      fontOnPrimary: ThemePalette.foreground(value)
    };
    const theme: CustomTheme = { colors: colors };
    return theme;
  }
}
