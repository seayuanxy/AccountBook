export class RegularBill {
  id: string;
  name: string;
  amount: number;
  categoryId: string;
  accountId: string;
  day: number;

  constructor(id: string, name: string, amount: number, categoryId: string, accountId: string, day: number) {
    this.id = id;
    this.name = name;
    this.amount = amount;
    this.categoryId = categoryId;
    this.accountId = accountId;
    this.day = day;
  }
}
