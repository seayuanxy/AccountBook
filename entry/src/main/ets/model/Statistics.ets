import { Bill } from './Bill';
import { DateUtil } from '../utils/DateUtil';

export interface MonthTrend {
  month: string;
  income: number;
  expense: number;
}

export class Statistics {
  static getMonthBills(bills: Bill[], month: string): Bill[] {
    return bills.filter(b => b.date.substring(0, 7) === month);
  }

  static sumByType(bills: Bill[], type: number): number {
    let sum = 0;
    bills.forEach(b => {
      if (b.type === type) {
        sum += b.amount;
      }
    });
    return sum;
  }

  static getMonthlyTrend(bills: Bill[], count: number): MonthTrend[] {
    let trend: MonthTrend[] = [];
    let now = new Date();
    for (let i = count - 1; i >= 0; i--) {
      let d = new Date(now.getFullYear(), now.getMonth() - i, 1);
      let month = `${d.getFullYear()}-${(d.getMonth() + 1).toString().padStart(2, '0')}`;
      let list = Statistics.getMonthBills(bills, month);
      if (list.length > 0) {
        trend.push({
          month: month,
          income: Statistics.sumByType(list, 1),
          expense: Statistics.sumByType(list, 0)
        });
      }
    }
    return trend;
  }
}
