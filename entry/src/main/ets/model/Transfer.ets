export class Transfer {
  id: string;
  fromAccountId: string;
  toAccountId: string;
  amount: number;
  date: string;
  remark: string;
  createTime: number;

  constructor(id: string, fromAccountId: string, toAccountId: string,
    amount: number, date: string, remark: string, createTime: number) {
    this.id = id;
    this.fromAccountId = fromAccountId;
    this.toAccountId = toAccountId;
    this.amount = amount;
    this.date = date;
    this.remark = remark;
    this.createTime = createTime;
  }
}
