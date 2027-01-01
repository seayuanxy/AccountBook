import { AppColors } from '../common/Constants';

@Component
export struct AppBar {
  title: string = '';
  showBack: boolean = true;
  onBack: () => void = () => {};
  actionIcon: Resource | null = null;
  onAction: () => void = () => {};
  @State backScale: number = 1;

  build() {
    Row() {
      if (this.showBack) {
        Column() {
          Image($r('app.media.ic_arrow_left_line'))
            .width(19)
            .height(19)
        }
        .width(36)
        .height(36)
        .borderRadius(18)
        .backgroundColor(AppColors.bg)
        .border({ width: 1, color: AppColors.divider })
        .justifyContent(FlexAlign.Center)
        .scale({ x: this.backScale, y: this.backScale })
        .margin({ left: 8 })
        .onTouch((event: TouchEvent) => {
          if (event.type === TouchType.Down) {
            animateTo({ duration: 120, curve: Curve.EaseOut }, () => {
              this.backScale = 0.92;
            });
          } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
            animateTo({ duration: 140, curve: Curve.EaseOut }, () => {
              this.backScale = 1;
            });
          }
        })
        .onClick(() => {
          this.onBack();
        })
      }
      Text(this.title)
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppColors.textMain)
        .margin({ left: 10 })
        .layoutWeight(1)
      if (this.actionIcon !== null) {
        Column() {
          Image(this.actionIcon as Resource)
            .width(20)
            .height(20)
        }
        .width(36)
        .height(36)
        .borderRadius(18)
        .backgroundColor(AppColors.bg)
        .border({ width: 1, color: AppColors.divider })
        .justifyContent(FlexAlign.Center)
        .margin({ left: 8 })
        .onClick(() => {
          this.onAction();
        })
      }
    }
    .width('100%')
    .height(56)
    .padding({ right: 12 })
    .alignItems(VerticalAlign.Center)
  }
}
