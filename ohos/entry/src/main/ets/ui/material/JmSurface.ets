import { uiMaterial } from '@kit.ArkUI';
import { NativeMaterial } from './NativeMaterial';

export enum SurfaceRole {
  Card,
  Search,
  MediaActions,
  ReaderProgress
}

// 正文只使用自定义背板。固定深色的阅读面板始终保持遮罩，动态模糊仅用于高算力设备。
@Component
export struct JmSurface {
  @Prop surfaceRole: SurfaceRole = SurfaceRole.Card
  @Prop cornerSize: number = 16
  @BuilderParam panelContent: () => void = this.emptyPanel
  private blurReader: boolean = false;

  aboutToAppear(): void {
    this.blurReader = this.surfaceRole === SurfaceRole.ReaderProgress && NativeMaterial.supported() &&
      uiMaterial.getGlobalMaterialLevel() === uiMaterial.MaterialLevel.EXQUISITE;
  }

  private fillColor(): Resource {
    switch (this.surfaceRole) {
      case SurfaceRole.ReaderProgress:
        return $r('app.color.reader_panel');
      case SurfaceRole.MediaActions:
        return $r('app.color.action_surface_tint');
      case SurfaceRole.Search:
        return $r('app.color.search_surface');
      default:
        return $r('app.color.bg_surface');
    }
  }

  private edgeColor(): Resource {
    if (this.surfaceRole === SurfaceRole.ReaderProgress) {
      return $r('app.color.reader_panel_edge');
    }
    return this.surfaceRole === SurfaceRole.MediaActions ?
      $r('app.color.action_surface_edge') : $r('app.color.divider');
  }

  @Builder
  emptyPanel() {}

  build() {
    Column() {
      this.panelContent()
    }
    .width('100%')
    .borderRadius(this.cornerSize)
    .backgroundBlurStyle(this.blurReader && this.surfaceRole === SurfaceRole.ReaderProgress ?
      BlurStyle.COMPONENT_THIN : undefined)
    .backgroundColor(this.fillColor())
    .outline({ width: 0.5, color: this.edgeColor(), radius: this.cornerSize })
    .shadow({ radius: 8, color: $r('app.color.surface_shadow'), offsetY: 2 })
  }
}
