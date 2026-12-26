import { describe, it, expect } from '@ohos/hypium';
import { ComicPagination, SearchQuery } from '../main/ets/data/model/ComicPagination';
import { Comic } from '../main/ets/data/model/Comic';

function comics(start: number, count: number): Comic[] {
  const items: Comic[] = [];
  for (let i = 0; i < count; i++) {
    const comic: Comic = new Comic();
    comic.id = String(start + i);
    items.push(comic);
  }
  return items;
}

export default function comicPaginationTest() {
  describe('ComicPagination', () => {
    it('empty_page_stops_even_if_total_is_stale', 0, () => {
      const pages: ComicPagination = new ComicPagination();
      pages.accept([], 0, true);
      expect(pages.hasMore).assertFalse();
      pages.accept(comics(0, 20), 40, true);
      expect(pages.hasMore).assertTrue();
      pages.accept([], 40, false);
      expect(pages.hasMore).assertFalse();
    });

    it('full_last_page_stops', 0, () => {
      const pages: ComicPagination = new ComicPagination();
      pages.accept(comics(0, 20), 20, true);
      expect(pages.hasMore).assertFalse();
      pages.accept(comics(0, 20), 40, true);
      expect(pages.hasMore).assertTrue();
      pages.accept(comics(20, 20), 40, false);
      expect(pages.hasMore).assertFalse();
    });

    it('short_last_page_does_not_extend_total', 0, () => {
      const pages: ComicPagination = new ComicPagination();
      pages.accept(comics(0, 20), 45, true);
      pages.accept(comics(20, 20), 45, false);
      expect(pages.hasMore).assertTrue();
      expect(pages.accept(comics(40, 5), 45, false).length).assertEqual(5);
      expect(pages.hasMore).assertFalse();
    });

    it('overlap_is_deduplicated_and_new_query_resets_ids', 0, () => {
      const pages: ComicPagination = new ComicPagination();
      pages.accept(comics(0, 20), 100, true);
      expect(pages.accept(comics(19, 20), 100, false).length).assertEqual(19);
      expect(pages.accept(comics(19, 20), 100, false).length).assertEqual(0);
      expect(pages.hasMore).assertFalse();
      expect(pages.accept(comics(0, 20), 100, true).length).assertEqual(20);
      expect(pages.hasMore).assertTrue();
    });

    it('submitted_query_ignores_draft_edits', 0, () => {
      let draft: string = ' A ';
      const submitted: SearchQuery = new SearchQuery(draft, 'mr');
      draft = 'B';
      expect(submitted.keyword).assertEqual('A');
      expect(submitted.sort).assertEqual('mr');
      expect(new SearchQuery(draft, 'mv').keyword).assertEqual('B');
    });
  });
}
