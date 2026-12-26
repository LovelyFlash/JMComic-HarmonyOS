import { uiMaterial } from '@kit.ArkUI';
import { hdsMaterial, SystemMaterialParams } from '@kit.UIDesignKit';

// 原生标题栏与自定义标题节点共用材质。Sheet 和 HDS 使用各自的专用参数。
export class NativeMaterial {
  static supported(): boolean {
    return uiMaterial.isImmersiveMaterialSupported() &&
      uiMaterial.getMaterialInfo().state !== uiMaterial.MaterialState.DISABLE;
  }

  static title(interactive: boolean = false): uiMaterial.Material | undefined {
    if (!NativeMaterial.supported()) {
      return undefined;
    }
    return new uiMaterial.ImmersiveMaterial({
      style: interactive ? uiMaterial.ImmersiveStyle.ULTRA_THIN : uiMaterial.ImmersiveStyle.THIN,
      colorInvert: interactive,
      applyShadow: true,
      interactive: interactive,
      lightEffect: interactive ? { color: undefined } : undefined
    });
  }

  static tabs(): SystemMaterialParams {
    return {
      materialType: hdsMaterial.MaterialType.ADAPTIVE,
      materialLevel: hdsMaterial.MaterialLevel.ADAPTIVE
    };
  }

  static sheet(): uiMaterial.Material | undefined {
    if (!NativeMaterial.supported()) {
      return undefined;
    }
    return new uiMaterial.ImmersiveMaterial({ style: uiMaterial.ImmersiveStyle.REGULAR });
  }
}
