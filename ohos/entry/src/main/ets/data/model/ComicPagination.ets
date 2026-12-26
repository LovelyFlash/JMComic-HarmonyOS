import { Comic } from './Comic';

// 输入草稿不参与后续翻页。请求始终绑定到最近一次提交的关键词和排序。
export class SearchQuery {
  readonly keyword: string;
  readonly sort: string;

  constructor(keyword: string, sort: string) {
    this.keyword = keyword.trim();
    this.sort = sort;
  }
}

// 每个列表独立持有。仅在调用方通过请求世代校验后推进，失败重试不会跳页。
export class ComicPagination {
  private received: number = 0;
  private ids: Set<string> = new Set<string>();
  hasMore: boolean = false;

  accept(items: Comic[], total: number, replace: boolean): Comic[] {
    if (replace) {
      this.ids.clear();
      this.received = 0;
    }
    this.received += items.length;
    const fresh: Comic[] = [];
    for (const comic of items) {
      if (!this.ids.has(comic.id)) {
        this.ids.add(comic.id);
        fresh.push(comic);
      }
    }
    // 无进展的重复页也必须终止，避免服务器反复返回同一页。
    this.hasMore = fresh.length > 0 && this.received < total;
    return fresh;
  }
}
