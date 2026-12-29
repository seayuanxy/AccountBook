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
}

export class StoreKey {
  static readonly bills: string = 'bills';
  static readonly categories: string = 'categories';
  static readonly accounts: string = 'accounts';
  static readonly monthBudget: string = 'monthBudget';
  static readonly regularBills: string = 'regularBills';
  static readonly transfers: string = 'transfers';
}

export class PageUrl {
  static readonly index: string = 'pages/Index';
  static readonly addBill: string = 'pages/AddBillPage';
  static readonly calendar: string = 'pages/CalendarPage';
  static readonly regular: string = 'pages/RegularPage';
  static readonly category: string = 'pages/CategoryPage';
  static readonly account: string = 'pages/AccountPage';
  static readonly transfer: string = 'pages/TransferPage';
  static readonly about: string = 'pages/AboutPage';
}
