import { CategorySummary } from '../model/Statistics';
import { FormatUtil } from '../utils/FormatUtil';
import { AppColors } from '../common/Constants';
import { AppIcons } from '../common/AppIcons';
import { CategoryIconView } from './CategoryIconView';

@Component
export struct CategoryShareView {
  summaries: CategorySummary[] = [];

  private colorOf(index: number): string {
    return AppColors.chartPalette[index % AppColors.chartPalette.length];
  }

  build() {
    Column() {
      Column() {
        Row() {
          Blank()
            .layoutWeight(1)
            .height(14)
            .borderRadius(7)
            .backgroundColor(AppColors.bg)
          ForEach(this.summaries, (s: CategorySummary, idx: number) => {
            Blank()
              .width(`${Math.max(2, s.ratio * 100)}%`)
              .height(14)
              .backgroundColor(this.colorOf(idx))
              .margin({ left: 1 })
          }, (s: CategorySummary) => s.categoryId)
        }
        .width('100%')
      }
      .width('100%')

      Column() {
        ForEach(this.summaries, (s: CategorySummary, idx: number) => {
          Row() {
            CategoryIconView({
              icon: AppIcons.category(s.categoryId),
              bgColor: AppIcons.categoryBgById(s.categoryId),
              iconSize: 28
            })
            Text(`${s.name}`)
              .fontSize(13)
              .fontColor(AppColors.textMain)
              .margin({ left: 8 })
            Blank()
              .layoutWeight(1)
            Text(`${FormatUtil.money(s.amount)} · ${FormatUtil.percent(s.ratio)}`)
              .fontSize(13)
              .fontColor(AppColors.textSub)
            Circle()
              .width(10)
              .height(10)
              .fill(this.colorOf(idx))
              .margin({ left: 8 })
          }
          .width('100%')
          .padding({ top: 8, bottom: 8 })
        }, (s: CategorySummary) => s.categoryId)
      }
      .width('100%')
      .margin({ top: 10 })
    }
    .width('100%')
  }
}
