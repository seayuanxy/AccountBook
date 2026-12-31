import { AppColors } from '../common/Constants';

@Component
export struct MenuRowView {
  icon: Resource = $r('app.media.ic_more_2_line');
  label: string = '';
  sub: string = '';
  onTap: () => void = () => {};
  @State pressScale: number = 1;

  build() {
    Row() {
      Image(this.icon)
        .width(20)
        .height(20)
        .margin({ right: 8 })
      Column() {
        Text(this.label)
          .fontSize(15)
          .fontColor(AppColors.textMain)
        if (this.sub !== '') {
          Text(this.sub)
            .fontSize(11)
            .fontColor(AppColors.textSub)
            .margin({ top: 3 })
        }
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 10 })
      .layoutWeight(1)
      Image($r('app.media.ic_arrow_right_s_line'))
        .width(16)
        .height(16)
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 12, bottom: 12 })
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
      this.onTap();
    })
  }
}
