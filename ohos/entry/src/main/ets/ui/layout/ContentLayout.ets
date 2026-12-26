// Sizes in vp. Use the measured content area, including split-screen windows.
export class ContentLayout {
  static columns(width: number, scale: number): number {
    const normal: number = width < 330 ? 2 : width < 600 ? 3 : width < 840 ? 4 : 6;
    return Math.max(2, Math.floor(normal / Math.min(1.75, Math.max(1, scale))));
  }

  static template(width: number, scale: number): string {
    return '1fr '.repeat(ContentLayout.columns(width, scale)).trim();
  }

  static tileWidth(width: number, scale: number): number {
    const columns: number = ContentLayout.columns(width, scale);
    return Math.floor((width - 12 * columns) / columns);
  }
}
