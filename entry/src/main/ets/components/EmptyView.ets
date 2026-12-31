import { AppColors } from '../common/Constants';

@Component
export struct EmptyView {
  text: string = '暂无数据';

  build() {
    Column() {
      Column() {
        Image($r('app.media.ic_file_list_2_line'))
          .width(26)
          .height(26)
      }
      .width(56)
      .height(56)
      .borderRadius(28)
      .backgroundColor(AppColors.bg)
      .justifyContent(FlexAlign.Center)
      Text(this.text)
        .fontSize(13)
        .fontColor(AppColors.textSub)
        .margin({ top: 12 })
    }
    .width('100%')
    .padding({ top: 52, bottom: 52 })
    .alignItems(HorizontalAlign.Center)
  }
}
