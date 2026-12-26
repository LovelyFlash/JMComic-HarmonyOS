import { describe, it, expect } from '@ohos/hypium';
import { resolvePreset, THEME_PRESETS } from '../main/ets/common/ThemePreset';

export default function themePresetTest() {
  describe('ThemePreset', () => {
    it('accepts_legacy_blue_and_defaults', 0, () => {
      expect(resolvePreset(' #2563eb ').id).assertEqual('system');
      expect(resolvePreset('').id).assertEqual('system');
      expect(resolvePreset('unsupported').id).assertEqual('system');
    });
    it('keeps_unique_stable_ids_and_legacy_keys', 0, () => {
      const ids: string[] = ['system', 'green', 'orange', 'red', 'purple', 'indigo', 'pink', 'teal', 'amber'];
      const keys: string[] = ['#2563EB', '#16A34A', '#EA580C', '#DC2626', '#9333EA', '#4F46E5',
        '#DB2777', '#0D9488', '#D97706'];
      expect(THEME_PRESETS.length).assertEqual(ids.length);
      for (let i: number = 0; i < ids.length; i++) {
        expect(THEME_PRESETS[i].id).assertEqual(ids[i]);
        expect(resolvePreset(keys[i].toLowerCase()).id).assertEqual(ids[i]);
        expect(THEME_PRESETS[i].darkInk).assertEqual([1, 2, 7, 8].includes(i));
      }
    });
  });
}
