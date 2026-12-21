export class FormatUtil {
  static money(n: number): string {
    return `¥${n.toFixed(2)}`;
  }

  static percent(ratio: number): string {
    return `${Math.round(ratio * 100)}%`;
  }
}
