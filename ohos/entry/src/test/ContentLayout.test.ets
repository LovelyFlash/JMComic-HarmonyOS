import { describe, it, expect } from '@ohos/hypium';
import { ContentLayout } from '../main/ets/ui/layout/ContentLayout';

export default function contentLayoutTest() {
  describe('ContentLayout', () => {
    it('keeps_tiles_inside_the_available_width', 0, () => {
      const windows: number[] = [320, 360, 390, 600, 840, 960];
      const scales: number[] = [1, 1.3, 1.75];
      for (const windowWidth of windows) {
        const width: number = windowWidth - 32;
        for (const scale of scales) {
          const count: number = ContentLayout.columns(width, scale);
          const size: number = ContentLayout.tileWidth(width, scale);
          expect(size >= 92).assertTrue();
          expect(count * (size + 12) <= width).assertTrue();
          expect(ContentLayout.template(width, scale).split(' ').length).assertEqual(count);
        }
      }
    });
    it('uses_more_columns_on_wide_windows_and_fewer_for_large_text', 0, () => {
      expect(ContentLayout.columns(328, 1)).assertEqual(2);
      expect(ContentLayout.columns(358, 1)).assertEqual(3);
      expect(ContentLayout.columns(600, 1)).assertEqual(4);
      expect(ContentLayout.columns(840, 1)).assertEqual(6);
      expect(ContentLayout.columns(840, 1.75)).assertEqual(3);
    });
  });
}
