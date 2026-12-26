import { Translations } from '../../common/Translations';
import { JmActionButton } from '../../ui/controls/JmActionButton';
import { JmSurface, SurfaceRole } from '../../ui/material/JmSurface';

@Component
export struct DetailActionBar {
  @Prop isLiked: boolean = false
  @Prop isDownloaded: boolean = false
  onComments: () => void = () => {}
  onShare: () => void = () => {}
  onLike: () => void = () => {}
  onDownload: () => void = () => {}

  build() {
    JmSurface({ surfaceRole: SurfaceRole.MediaActions, cornerSize: 22 }) {
      Row({ space: 4 }) {
        JmActionButton({
          icon: $r('sys.symbol.message'), label: Translations.t('comments'),
          onTap: () => { this.onComments(); }
        }).layoutWeight(1)
        JmActionButton({
          icon: $r('sys.symbol.share'), label: Translations.t('share'),
          onTap: () => { this.onShare(); }
        }).layoutWeight(1)
        JmActionButton({
          icon: this.isLiked ? $r('sys.symbol.heart_fill') : $r('sys.symbol.heart'),
          label: Translations.t('likes'),
          iconTint: this.isLiked ? $r('app.color.danger') : undefined,
          onTap: () => { this.onLike(); }
        }).layoutWeight(1)
        JmActionButton({
          icon: this.isDownloaded ? $r('sys.symbol.checkmark_circle_fill') : $r('sys.symbol.arrow_down_circle'),
          label: Translations.t(this.isDownloaded ? 'dl_done' : 'download'),
          onTap: () => { this.onDownload(); }
        }).layoutWeight(1)
      }
      .width('100%')
      .id('heroActionRow')
    }
  }
}
