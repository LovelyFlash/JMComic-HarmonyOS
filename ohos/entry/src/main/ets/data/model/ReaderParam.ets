// data/model/ReaderParam.ets - 阅读器参数（对象引用传递，避免路由参数超长）
import { Chapter } from './Chapter';

export class ReaderParam {
  comicId: string = '';
  source: string = '';
  title: string = '';
  images: string[] = [];
  chapters: Chapter[] = [];
  currentChapterOrder: number = 0;
  /** 首页继续阅读直达页码（0 起）；-1 表示使用默认续读弹窗流程 */
  startPage: number = -1;

  constructor(comicId: string, source: string, title: string, images: string[],
    chapters: Chapter[], currentChapterOrder: number, startPage: number = -1) {
    this.comicId = comicId;
    this.source = source;
    this.title = title;
    this.images = images;
    this.chapters = chapters;
    this.currentChapterOrder = currentChapterOrder;
    this.startPage = startPage;
  }
}
