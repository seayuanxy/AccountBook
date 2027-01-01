import { Bill } from '../model/Bill';
import { MonthTrend, Statistics } from '../model/Statistics';
import { AppColors, StoreKey } from '../common/Constants';

@Component
export struct ChartBarView {
  @StorageLink(StoreKey.bills) @Watch('onBillsChange') bills: Bill[] = [];
  @State list: MonthTrend[] = [];
  @State max: number = 1;

  aboutToAppear(): void {
    this.refresh();
  }

  private onBillsChange(): void {
    this.refresh();
  }

  private refresh(): void {
    let list = Statistics.getMonthlyTrend(this.bills, 6);
    let max = 1;
    list.forEach(t => {
      if (t.income > max) {
        max = t.income;
      }
      if (t.expense > max) {
        max = t.expense;
      }
    });
    this.list = list;
    this.max = max;
  }

  private barHeight(value: number): number {
    if (value <= 0) {
      return 6;
    }
    return Math.max(24, value / this.max * 140);
  }

  build() {
    Column() {
      if (this.list.every(t => t.income === 0 && t.expense === 0)) {
        Text('还没有账单，记一笔后就能看到趋势')
          .fontSize(12)
          .fontColor(AppColors.textSub)
          .width('100%')
          .textAlign(TextAlign.Center)
          .padding({ top: 56, bottom: 56 })
      } else {
        Row() {
          ForEach(this.list, (t: MonthTrend) => {
            Column() {
              Row() {
                Column() {
                  Column()
                    .width(18)
                    .height(this.barHeight(t.income))
                    .borderRadius({ topLeft: 3, topRight: 3 })
                    .backgroundColor(AppColors.income)
                }
                .width(22)
                .height(160)
                .justifyContent(FlexAlign.End)

                Column() {
                  Column()
                    .width(18)
                    .height(this.barHeight(t.expense))
                    .borderRadius({ topLeft: 3, topRight: 3 })
                    .backgroundColor(AppColors.expense)
                }
                .width(22)
                .height(160)
                .justifyContent(FlexAlign.End)
                .margin({ left: 6 })
              }
              .height(160)
              .alignItems(VerticalAlign.Bottom)

              Text(t.month.substring(5))
                .fontSize(11)
                .fontColor(AppColors.textSub)
                .margin({ top: 6 })
            }
            .layoutWeight(1)
          }, (t: MonthTrend) => `${t.month}_${t.income}_${t.expense}`)
        }
        .width('100%')
        .padding({ top: 12, bottom: 4 })
        .alignItems(VerticalAlign.Bottom)
      }
    }
    .width('100%')
  }
}
