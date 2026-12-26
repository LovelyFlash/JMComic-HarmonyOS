// data/model/Comic.ets - 漫画数据模型
import { Chapter } from './Chapter';

export class Comic {
  id: string = '';
  title: string = '';
  subTitle: string = '';
  author: string = '';
  coverUrl: string = '';
  description: string = '';
  categories: string[] = [];
  tags: string[] = [];
  likes: number = 0;
  comments: number = 0;
  isFavorite: boolean = false;
  /** 收藏状态是否已从服务端确认/本地操作同步；旧详情缓存迁移时为 false */
  favoriteSynced: boolean = false;
  isLiked: boolean = false;
  source: string = '';
  page: number = 0;
  language: string = '';
  updateTime: number = 0;
  chapterCount: number = 0;
  pagesCount: number = 0;
  uploader: string = '';
  stars: number = 0;
  type: string = '';
  time: string = '';
  enableTagsTranslation: boolean = false;
  chapters: Chapter[] = [];
  relatedComics: Comic[] = [];
}
