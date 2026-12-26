import { DEFAULT_THEME_COLOR } from './Constants';

// 颜色字符串只作为兼容旧版本的存储键。系统蓝不使用该字符串绘制。
export class ThemePreset {
  readonly id: string;
  readonly key: string;
  readonly darkInk: boolean;

  constructor(id: string, key: string, darkInk: boolean) {
    this.id = id;
    this.key = key;
    this.darkInk = darkInk;
  }
}

export const THEME_PRESETS: ThemePreset[] = [
  new ThemePreset('system', DEFAULT_THEME_COLOR, false),
  new ThemePreset('green', '#16A34A', true),
  new ThemePreset('orange', '#EA580C', true),
  new ThemePreset('red', '#DC2626', false),
  new ThemePreset('purple', '#9333EA', false),
  new ThemePreset('indigo', '#4F46E5', false),
  new ThemePreset('pink', '#DB2777', false),
  new ThemePreset('teal', '#0D9488', true),
  new ThemePreset('amber', '#D97706', true)
];

export function resolvePreset(value: string): ThemePreset {
  const normalized: string = value.trim().toUpperCase();
  return THEME_PRESETS.find((preset: ThemePreset) => preset.key === normalized) ?? THEME_PRESETS[0];
}
