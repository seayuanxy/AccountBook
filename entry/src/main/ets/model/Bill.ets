export class Bill {
  id: string;
  type: number;
  categoryId: string;
  amount: number;
  remark: string;
  accountId: string;
  date: string;
  createTime: number;

  constructor(id: string, type: number, categoryId: string, amount: number,
    remark: string, accountId: string, date: string, createTime: number) {
    this.id = id;
    this.type = type;
    this.categoryId = categoryId;
    this.amount = amount;
    this.remark = remark;
    this.accountId = accountId;
    this.date = date;
    this.createTime = createTime;
  }
}
