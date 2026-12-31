export class AppColors {
  static readonly primary: string = '#1D4E43';
  static readonly primaryLight: string = '#E6EFEA';
  static readonly heroText: string = '#B9D4C9';
  static readonly expense: string = '#C4553D';
  static readonly income: string = '#2E7D5B';
  static readonly bg: string = '#F7F5F0';
  static readonly card: string = '#FFFFFF';
  static readonly textMain: string = '#24332F';
  static readonly textSub: string = '#7D8984';
  static readonly divider: string = '#E6E3DC';
  static readonly warn: string = '#B5761F';
  static readonly warnLight: string = '#FFF4E0';
  static readonly chartPalette: string[] = [
    '#1D4E43', '#C4553D', '#3B6E8C', '#B5761F',
    '#7B5E9E', '#5C8A6B', '#9C5A5A', '#4A7C7E'
  ];
  static readonly categoryBg: string[] = [
    '#FBEAE5', '#E5F0F6', '#F3EBE0', '#F0E8F5',
    '#E8F2EB', '#FBE9EC', '#ECEAE3', '#F2F1ED'
  ];
}

export class StoreKey {
  static readonly bills: string = 'bills';
  static readonly categories: string = 'categories';
  static readonly accounts: string = 'accounts';
  static readonly monthBudget: string = 'monthBudget';
  static readonly categoryBudgets: string = 'categoryBudgets';
  static readonly regularBills: string = 'regularBills';
  static readonly transfers: string = 'transfers';
}

export class PageUrl {
  static readonly index: string = 'pages/Index';
  static readonly addBill: string = 'pages/AddBillPage';
  static readonly budget: string = 'pages/BudgetPage';
  static readonly category: string = 'pages/CategoryPage';
  static readonly account: string = 'pages/AccountPage';
  static readonly about: string = 'pages/AboutPage';
  static readonly calendar: string = 'pages/CalendarPage';
  static readonly regular: string = 'pages/RegularBillPage';
  static readonly transfer: string = 'pages/TransferPage';
}
