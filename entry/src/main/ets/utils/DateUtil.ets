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

  static shiftMonth(month: string, delta: number): string {
    let parts = month.split('-');
    let year = Number(parts[0]);
    let mon = Number(parts[1]);
    let d = new Date(year, mon - 1 + delta, 1);
    return `${d.getFullYear()}-${(d.getMonth() + 1).toString().padStart(2, '0')}`;
  }

  static monthTitle(month: string): string {
    let parts = month.split('-');
    return `${parts[0]}年${parts[1]}月`;
  }

  static daysInMonth(month: string): number {
    let parts = month.split('-');
    return new Date(Number(parts[0]), Number(parts[1]), 0).getDate();
  }

  static firstWeekday(month: string): number {
    let parts = month.split('-');
    return new Date(Number(parts[0]), Number(parts[1]) - 1, 1).getDay();
  }

  static dateOfMonth(month: string, day: number): string {
    return `${month}-${day.toString().padStart(2, '0')}`;
  }

  static dayOfDate(date: string): number {
    return Number(date.split('-')[2]);
  }
}
