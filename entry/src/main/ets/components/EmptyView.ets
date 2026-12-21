import { AppColors } from '../common/Constants';

@Component
export struct EmptyView {
  text: string = '';

  build() {
    Text(this.text)
      .fontSize(13)
      .fontColor(AppColors.textSub)
      .width('100%')
      .textAlign(TextAlign.Center)
      .padding(28)
  }
}
