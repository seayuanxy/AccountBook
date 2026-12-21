import { AppColors } from '../common/Constants';

@Component
export struct SummaryCard {
  title: string = '';
  @BuilderParam content: () => void;

  build() {
    Column() {
      Text(this.title)
        .fontSize(13)
        .fontColor(AppColors.textSub)
        .width('100%')
      this.content()
    }
    .width('100%')
    .padding(14)
    .borderRadius(12)
    .backgroundColor(AppColors.card)
    .border({ width: 1, color: AppColors.divider })
    .margin({ left: 16, right: 16 })
  }
}
