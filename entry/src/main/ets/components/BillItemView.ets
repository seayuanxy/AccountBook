import { Bill } from '../model/Bill';
import { AppColors } from '../common/Constants';

@Component
export struct BillItemView {
  bill: Bill = new Bill('', 0, '', 0, '', '', '', 0);
  categoryName: string = '';
  onDelete: () => void = () => {};
  onEdit: () => void = () => {};

  build() {
    Row() {
      Column() {
        Text(this.categoryName)
          .fontSize(14)
          .fontColor(AppColors.textMain)
        if (this.bill.remark !== '') {
          Text(this.bill.remark)
            .fontSize(11)
            .fontColor(AppColors.textSub)
            .margin({ top: 3 })
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text(`${this.bill.type === 0 ? '-' : '+'}¥${this.bill.amount.toFixed(2)}`)
        .fontSize(15)
        .fontColor(this.bill.type === 0 ? AppColors.expense : AppColors.income)
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 12, bottom: 12 })
    .backgroundColor(AppColors.card)
    .borderRadius(10)
    .border({ width: 1, color: AppColors.divider })
    .onClick(() => {
      this.onEdit();
    })
    .gesture(LongPressGesture().onAction(() => {
      this.onDelete();
    }))
  }
}
