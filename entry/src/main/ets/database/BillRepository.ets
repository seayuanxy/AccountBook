import { Bill } from '../model/Bill';
import { Category } from '../model/Category';
import { Account } from '../model/Account';
import { PreferencesUtil } from './PreferencesUtil';
import { StoreKey } from '../common/Constants';

export class BillRepository {
  static defaultCategories(): Category[] {
    return [
      new Category('c01', '餐饮', '餐饮', 0, false),
      new Category('c02', '交通', '交通', 0, false),
      new Category('c03', '购物', '购物', 0, false),
      new Category('c04', '娱乐', '娱乐', 0, false),
      new Category('c05', '学习', '学习', 0, false),
      new Category('c06', '医疗', '医疗', 0, false),
      new Category('c07', '居住', '居住', 0, false),
      new Category('c08', '其他支出', '其他', 0, false),
      new Category('i01', '工资', '工资', 1, false),
      new Category('i02', '奖金', '奖金', 1, false),
      new Category('i03', '理财', '理财', 1, false),
      new Category('i04', '兼职', '兼职', 1, false),
      new Category('i05', '其他收入', '其他', 1, false)
    ];
  }

  static defaultAccounts(): Account[] {
    return [
      new Account('a1', '现金', '现金'),
      new Account('a2', '银行卡', '银行卡'),
      new Account('a3', '微信', '微信'),
      new Account('a4', '支付宝', '支付宝')
    ];
  }

  static async init(): Promise<void> {
    let cats = await PreferencesUtil.getString(StoreKey.categories);
    if (cats === '') {
      await BillRepository.saveCategories(BillRepository.defaultCategories());
    } else {
      AppStorage.setOrCreate(StoreKey.categories, JSON.parse(cats) as Category[]);
    }
    let accs = await PreferencesUtil.getString(StoreKey.accounts);
    if (accs === '') {
      await BillRepository.saveAccounts(BillRepository.defaultAccounts());
    } else {
      AppStorage.setOrCreate(StoreKey.accounts, JSON.parse(accs) as Account[]);
    }
    let bills = await PreferencesUtil.getString(StoreKey.bills);
    if (bills !== '') {
      AppStorage.setOrCreate(StoreKey.bills, JSON.parse(bills) as Bill[]);
    }
    let budget = await PreferencesUtil.getString(StoreKey.monthBudget);
    AppStorage.setOrCreate(StoreKey.monthBudget, budget === '' ? 0 : Number(budget));
  }

  static async saveBills(list: Bill[]): Promise<void> {
    await PreferencesUtil.putString(StoreKey.bills, JSON.stringify(list));
  }

  static async saveCategories(list: Category[]): Promise<void> {
    AppStorage.setOrCreate(StoreKey.categories, list);
    await PreferencesUtil.putString(StoreKey.categories, JSON.stringify(list));
  }

  static async saveAccounts(list: Account[]): Promise<void> {
    AppStorage.setOrCreate(StoreKey.accounts, list);
    await PreferencesUtil.putString(StoreKey.accounts, JSON.stringify(list));
  }

  static async saveBudget(amount: number): Promise<void> {
    AppStorage.setOrCreate(StoreKey.monthBudget, amount);
    await PreferencesUtil.putString(StoreKey.monthBudget, amount.toString());
  }

  static getCategory(categories: Category[], id: string): Category {
    let found = categories.find(c => c.id === id);
    if (found !== undefined) {
      return found;
    }
    return new Category('unknown', '其他', '其他', 0, false);
  }
}
