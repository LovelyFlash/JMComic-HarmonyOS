import { ChapterDlStatus, ChapterTask } from '../database/Database';
import { Translations } from '../../common/Translations';

/** 单本漫画的章节任务聚合（进度条与状态展示） */
export class ComicAgg {
  chapters: number = 0;
  done: number = 0;
  pagesDone: number = 0;
  pagesTotal: number = 0;
  /** 聚合状态：优先级 RUNNING > QUEUED > FAILED > PAUSED > DONE */
  status: number = ChapterDlStatus.DONE;
  hasTasks: boolean = false;

  static buildAggregates(tasks: ChapterTask[]): Map<string, ComicAgg> {
    const map: Map<string, ComicAgg> = new Map();
    for (const task of tasks) {
      let agg: ComicAgg | undefined = map.get(task.comicId);
      if (agg === undefined) {
        agg = new ComicAgg();
        map.set(task.comicId, agg);
      }
      agg.hasTasks = true;
      agg.chapters++;
      if (task.status === ChapterDlStatus.DONE) {
        agg.done++;
      }
      if (task.pageCount > 0) {
        agg.pagesTotal += task.pageCount;
        agg.pagesDone += task.progress < task.pageCount ? task.progress : task.pageCount;
      }
      agg.status = ComicAgg.mergeStatus(agg.status, task.status);
    }
    return map;
  }

  private static mergeStatus(current: number, next: number): number {
    if (current === ChapterDlStatus.RUNNING || next === ChapterDlStatus.RUNNING) {
      return ChapterDlStatus.RUNNING;
    }
    if (current === ChapterDlStatus.QUEUED || next === ChapterDlStatus.QUEUED) {
      return ChapterDlStatus.QUEUED;
    }
    if (current === ChapterDlStatus.FAILED || next === ChapterDlStatus.FAILED) {
      return ChapterDlStatus.FAILED;
    }
    if (current === ChapterDlStatus.PAUSED || next === ChapterDlStatus.PAUSED) {
      return ChapterDlStatus.PAUSED;
    }
    return ChapterDlStatus.DONE;
  }

  static busyRank(summary: ComicAgg | undefined): number {
    if (summary === undefined) {
      return 1;
    }
    return summary.status === ChapterDlStatus.RUNNING || summary.status === ChapterDlStatus.QUEUED ? 0 : 1;
  }

  percent(): number {
    if (this.pagesTotal > 0) {
      return Math.floor(this.pagesDone * 100 / this.pagesTotal);
    }
    if (this.chapters > 0) {
      return Math.floor(this.done * 100 / this.chapters);
    }
    return 0;
  }

  static statusLabel(status: number): string {
    if (status === ChapterDlStatus.DONE) {
      return Translations.t('dl_done');
    }
    if (status === ChapterDlStatus.FAILED) {
      return Translations.t('dl_failed');
    }
    if (status === ChapterDlStatus.PAUSED) {
      return Translations.t('dl_paused');
    }
    if (status === ChapterDlStatus.RUNNING) {
      return Translations.t('dl_running');
    }
    return Translations.t('dl_queued');
  }
}
