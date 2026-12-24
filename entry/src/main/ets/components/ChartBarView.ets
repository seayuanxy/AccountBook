import { MonthTrend } from '../model/Statistics';
import { FormatUtil } from '../utils/FormatUtil';
import { AppColors } from '../common/Constants';

@Component
export struct ChartBarView {
  trend: MonthTrend[] = [];

  private maxValue(): number {
    let max = 1;
    this.trend.forEach(t => {
      if (t.income > max) {
        max = t.income;
      }
      if (t.expense > max) {
        max = t.expense;
      }
    });
    return max;
  }

  build() {
    Row() {
      ForEach(this.trend, (t: MonthTrend) => {
        Column() {
          Row() {
            Column() {
              Blank()
                .height(this.barHeight(t.income, this.maxValue()))
              Text('')
                .width(10)
            }
            .height(150)
            .justifyContent(FlexAlign.End)

            Column() {
              Blank()
                .height(this.barHeight(t.expense, this.maxValue()))
              Text('')
                .width(10)
            }
            .height(150)
            .justifyContent(FlexAlign.End)
            .margin({ left: 4 })
          }
          .alignItems(VerticalAlign.Bottom)
          .height(150)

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

  private barHeight(value: number, max: number): number {
    if (value <= 0) {
      return 4;
    }
    return Math.max(4, value / max * 140);
  }
}
