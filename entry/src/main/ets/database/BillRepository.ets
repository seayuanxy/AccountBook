import { PreferencesUtil } from './PreferencesUtil';
import { Bill } from '../model/Bill';
import { Category } from '../model/Category';
import { Account } from '../model/Account';
import { CategoryBudget } from '../model/CategoryBudget';
import { RegularBill } from '../model/RegularBill';
import { Transfer } from '../model/Transfer';
import { StoreKey } from '../common/Constants';

export class BillRepository {
  static async init(): Promise<void> {
    let bills = await BillRepository.loadBills();
    AppStorage.setOrCreate(StoreKey.bills, bills);
    let categories = await BillRepository.loadCategories();
    AppStorage.setOrCreate(StoreKey.categories, categories);
    let accounts = await BillRepository.loadAccounts();
    AppStorage.setOrCreate(StoreKey.accounts, accounts);
    let budget = await BillRepository.loadBudget();
    AppStorage.setOrCreate(StoreKey.monthBudget, budget);
    let categoryBudgets = await BillRepository.loadCategoryBudgets();
    AppStorage.setOrCreate(StoreKey.categoryBudgets, categoryBudgets);
    let regularBills = await BillRepository.loadRegularBills();
    AppStorage.setOrCreate(StoreKey.regularBills, regularBills);
    let transfers = await BillRepository.loadTransfers();
    AppStorage.setOrCreate(StoreKey.transfers, transfers);
  }

  static async loadBills(): Promise<Bill[]> {
    let s = await PreferencesUtil.getString(StoreKey.bills);
    if (s === '') {
      return [];
    }
    return JSON.parse(s) as Bill[];
  }

  static async saveBills(bills: Bill[]): Promise<void> {
    await PreferencesUtil.putString(StoreKey.bills, JSON.stringify(bills));
  }

  static async loadCategories(): Promise<Category[]> {
    let s = await PreferencesUtil.getString(StoreKey.categories);
    if (s === '') {
      return BillRepository.defaultCategories();
    }
    return JSON.parse(s) as Category[];
  }

  static async saveCategories(categories: Category[]): Promise<void> {
    await PreferencesUtil.putString(StoreKey.categories, JSON.stringify(categories));
  }

  static async loadAccounts(): Promise<Account[]> {
    let s = await PreferencesUtil.getString(StoreKey.accounts);
    if (s === '') {
      return BillRepository.defaultAccounts();
    }
    return JSON.parse(s) as Account[];
  }

  static async saveAccounts(accounts: Account[]): Promise<void> {
    await PreferencesUtil.putString(StoreKey.accounts, JSON.stringify(accounts));
  }

  static async loadBudget(): Promise<number> {
    let s = await PreferencesUtil.getString(StoreKey.monthBudget);
    if (s === '') {
      return 0;
    }
    return Number(s);
  }

  static async saveBudget(amount: number): Promise<void> {
    await PreferencesUtil.putString(StoreKey.monthBudget, amount.toString());
  }

  static async loadCategoryBudgets(): Promise<CategoryBudget[]> {
    let s = await PreferencesUtil.getString(StoreKey.categoryBudgets);
    if (s === '') {
      return [];
    }
    return JSON.parse(s) as CategoryBudget[];
  }

  static async saveCategoryBudgets(list: CategoryBudget[]): Promise<void> {
    await PreferencesUtil.putString(StoreKey.categoryBudgets, JSON.stringify(list));
  }

  static async loadRegularBills(): Promise<RegularBill[]> {
    let s = await PreferencesUtil.getString(StoreKey.regularBills);
    if (s === '') {
      return [];
    }
    return JSON.parse(s) as RegularBill[];
  }

  static async saveRegularBills(list: RegularBill[]): Promise<void> {
    await PreferencesUtil.putString(StoreKey.regularBills, JSON.stringify(list));
  }

  static async loadTransfers(): Promise<Transfer[]> {
    let s = await PreferencesUtil.getString(StoreKey.transfers);
    if (s === '') {
      return [];
    }
    return JSON.parse(s) as Transfer[];
  }

  static async saveTransfers(list: Transfer[]): Promise<void> {
    await PreferencesUtil.putString(StoreKey.transfers, JSON.stringify(list));
  }

  static defaultCategories(): Category[] {
    let list: Category[] = [
      new Category('c01', '餐饮', 'restaurant', 0, false),
      new Category('c02', '交通', 'bus', 0, false),
      new Category('c03', '购物', 'shopping', 0, false),
      new Category('c04', '娱乐', 'gamepad', 0, false),
      new Category('c05', '学习', 'book', 0, false),
      new Category('c06', '医疗', 'medicine', 0, false),
      new Category('c07', '居住', 'home', 0, false),
      new Category('c08', '其他支出', 'more', 0, false),
      new Category('i01', '工资', 'briefcase', 1, false),
      new Category('i02', '奖金', 'gift', 1, false),
      new Category('i03', '理财', 'funds', 1, false),
      new Category('i04', '兼职', 'computer', 1, false),
      new Category('i05', '其他收入', 'coins', 1, false)
    ];
    return list;
  }

  static defaultAccounts(): Account[] {
    let list: Account[] = [
      new Account('a1', '现金', 'cash'),
      new Account('a2', '银行卡', 'bank'),
      new Account('a3', '微信', 'chat'),
      new Account('a4', '支付宝', 'smartphone')
    ];
    return list;
  }

  static getCategory(categories: Category[], id: string): Category {
    let found = categories.find(c => c.id === id);
    if (found !== undefined) {
      return found;
    }
    return new Category('unknown', '其他', 'more', 0, false);
  }
}
