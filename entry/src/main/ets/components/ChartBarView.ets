import { Bill } from '../model/Bill';
import { MonthTrend, Statistics } from '../model/Statistics';
import { AppColors, StoreKey } from '../common/Constants';

@Component
export struct ChartBarView {
  @StorageLink(StoreKey.bills) bills: Bill[] = [];

  private trend(): MonthTrend[] {
    return Statistics.getMonthlyTrend(this.bills, 6);
  }

  private maxValue(list: MonthTrend[]): number {
    let max = 1;
    list.forEach(t => {
      if (t.income > max) {
        max = t.income;
      }
      if (t.expense > max) {
        max = t.expense;
      }
    });
    return max;
  }

  private barHeight(value: number, max: number): number {
    if (value <= 0) {
      return 4;
    }
    return Math.max(12, value / max * 140);
  }

  build() {
    Column() {
      if (this.trend().every(t => t.income === 0 && t.expense === 0)) {
        Text('还没有账单，记一笔后就能看到趋势')
          .fontSize(12)
          .fontColor(AppColors.textSub)
          .width('100%')
          .textAlign(TextAlign.Center)
          .padding({ top: 56, bottom: 56 })
      } else {
        Row() {
          ForEach(this.trend(), (t: MonthTrend) => {
            Column() {
              Row() {
                Column() {
                  Column()
                    .width(10)
                    .height(this.barHeight(t.income, this.maxValue(this.trend())))
                    .borderRadius({ topLeft: 3, topRight: 3 })
                    .backgroundColor(AppColors.income)
                }
                .width(14)
                .height(150)
                .justifyContent(FlexAlign.End)

                Column() {
                  Column()
                    .width(10)
                    .height(this.barHeight(t.expense, this.maxValue(this.trend())))
                    .borderRadius({ topLeft: 3, topRight: 3 })
                    .backgroundColor(AppColors.expense)
                }
                .width(14)
                .height(150)
                .justifyContent(FlexAlign.End)
                .margin({ left: 4 })
              }
              .height(150)
              .alignItems(VerticalAlign.Bottom)

              Text(t.month.substring(5))
                .fontSize(11)
                .fontColor(AppColors.textSub)
                .margin({ top: 6 })
            }
            .layoutWeight(1)
          }, (t: MonthTrend) => t.month)
        }
        .width('100%')
        .padding({ top: 12, bottom: 4 })
        .alignItems(VerticalAlign.Bottom)
      }
    }
    .width('100%')
  }
}
