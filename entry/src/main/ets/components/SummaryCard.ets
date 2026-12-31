import { AppColors } from '../common/Constants';

@Component
export struct SummaryCard {
  title: string = '';
  @Prop marginH: number = 0;
  @Prop marginT: number = 0;
  @BuilderParam content: () => void;

  build() {
    Column() {
      Text(this.title)
        .fontSize(13)
        .fontColor(AppColors.textSub)
        .margin({ bottom: 12 })
      this.content()
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .padding(16)
    .borderRadius(12)
    .backgroundColor(AppColors.card)
    .border({ width: 1, color: AppColors.divider })
    .margin({
      left: this.marginH,
      right: this.marginH,
      top: this.marginT
    })
  }
}
