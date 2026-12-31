import { Bill } from '../model/Bill';
import { FormatUtil } from '../utils/FormatUtil';
import { AppColors } from '../common/Constants';
import { CategoryIconView } from './CategoryIconView';

@Component
export struct BillItemView {
  @Prop bill: Bill = new Bill('', 0, '', 0, '', '', '', 0);
  @Prop categoryName: string = '';
  @Prop categoryIcon: Resource = $r('app.media.ic_more_2_line');
  @Prop iconBg: string = '#F2F1ED';
  onDelete: () => void = () => {};
  onEdit: () => void = () => {};
  @State pressScale: number = 1;

  build() {
    Row() {
      CategoryIconView({ icon: this.categoryIcon, bgColor: this.iconBg, iconSize: 40 })

      Column() {
        Text(this.categoryName)
          .fontSize(15)
          .fontColor(AppColors.textMain)
          .fontWeight(FontWeight.Medium)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(this.bill.remark === '' ? this.bill.date.slice(5) : `${this.bill.date.slice(5)} · ${this.bill.remark}`)
          .fontSize(12)
          .fontColor(AppColors.textSub)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .margin({ left: 12 })
      .alignItems(HorizontalAlign.Start)

      Text(`${this.bill.type === 1 ? '+' : '-'}${FormatUtil.money(this.bill.amount)}`)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.bill.type === 1 ? AppColors.income : AppColors.textMain)
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 10, bottom: 10 })
    .borderRadius(12)
    .backgroundColor(AppColors.card)
    .scale({ x: this.pressScale, y: this.pressScale })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        animateTo({ duration: 120, curve: Curve.EaseOut }, () => {
          this.pressScale = 0.97;
        });
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        animateTo({ duration: 140, curve: Curve.EaseOut }, () => {
          this.pressScale = 1;
        });
      }
    })
    .onClick(() => {
      this.onEdit();
    })
    .gesture(LongPressGesture().onAction(() => {
      this.onDelete();
    }))
  }
}
