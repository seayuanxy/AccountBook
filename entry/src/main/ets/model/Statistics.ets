import { Bill } from './Bill';
import { Category } from './Category';
import { DateUtil } from '../utils/DateUtil';

export interface MonthTrend {
  month: string;
  income: number;
  expense: number;
}

export interface CategorySummary {
  categoryId: string;
  name: string;
  icon: string;
  amount: number;
  ratio: number;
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

  static getCategorySummary(bills: Bill[], month: string, categories: Category[]): CategorySummary[] {
    let monthBills = Statistics.getMonthBills(bills, month);
    let total = 0;
    let sums: CategorySummary[] = [];
    categories.forEach(c => {
      if (c.type === 0) {
        let sum = 0;
        monthBills.forEach(b => {
          if (b.type === 0 && b.categoryId === c.id) {
            sum += b.amount;
          }
        });
        if (sum > 0) {
          total += sum;
          sums.push({ categoryId: c.id, name: c.name, icon: c.icon, amount: sum, ratio: 0 });
        }
      }
    });
    sums.forEach(s => {
      s.ratio = total > 0 ? s.amount / total : 0;
    });
    sums.sort((a, b) => b.amount - a.amount);
    return sums;
  }

  static getMonthlyTrend(bills: Bill[], count: number): MonthTrend[] {
    let trend: MonthTrend[] = [];
    let now = new Date();
    for (let i = count - 1; i >= 0; i--) {
      let d = new Date(now.getFullYear(), now.getMonth() - i, 1);
      let month = `${d.getFullYear()}-${(d.getMonth() + 1).toString().padStart(2, '0')}`;
      let income = 0;
      let expense = 0;
      bills.forEach(b => {
        if (b.date.substring(0, 7) === month) {
          if (b.type === 1) {
            income += b.amount;
          } else {
            expense += b.amount;
          }
        }
      });
      trend.push({ month: month, income: income, expense: expense });
    }
    return trend;
  }

  static getDayBills(bills: Bill[], date: string): Bill[] {
    return bills.filter(b => b.date === date);
  }

  static getMonthTotal(bills: Bill[], month: string, type: number): number {
    return Statistics.sumByType(Statistics.getMonthBills(bills, month), type);
  }

  static getSavingsRate(income: number, expense: number): number {
    if (income <= 0) {
      return 0;
    }
    return Math.round((income - expense) / income * 100);
  }

  static getMonthDelta(bills: Bill[], month: string, type: number): number {
    let prev = DateUtil.shiftMonth(month, -1);
    let current = Statistics.getMonthTotal(bills, month, type);
    let last = Statistics.getMonthTotal(bills, prev, type);
    if (last <= 0) {
      return 0;
    }
    return Math.round((current - last) / last * 100);
  }
}
