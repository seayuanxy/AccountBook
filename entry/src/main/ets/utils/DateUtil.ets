export class DateUtil {
  static getToday(): string {
    let d = new Date();
    return DateUtil.formatDate(d);
  }

  static formatDate(d: Date): string {
    let month = (d.getMonth() + 1).toString().padStart(2, '0');
    let day = d.getDate().toString().padStart(2, '0');
    return `${d.getFullYear()}-${month}-${day}`;
  }

  static getThisMonth(): string {
    let d = new Date();
    return `${d.getFullYear()}-${(d.getMonth() + 1).toString().padStart(2, '0')}`;
  }

  static monthTitle(month: string): string {
    let parts = month.split('-');
    return `${parts[0]}年${parts[1]}月`;
  }
}
