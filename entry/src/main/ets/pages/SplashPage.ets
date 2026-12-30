import { router } from '@kit.ArkUI';
import { AppColors, PageUrl } from '../common/Constants';

@Entry
@Component
struct SplashPage {
  @State logoScale: number = 0.72;
  @State logoOpacity: number = 0;
  @State titleOpacity: number = 0;
  @State pageOpacity: number = 1;

  aboutToAppear(): void {
    animateTo({ duration: 620, curve: Curve.EaseOut }, () => {
      this.logoScale = 1;
      this.logoOpacity = 1;
    });
    animateTo({ duration: 520, delay: 220, curve: Curve.EaseOut }, () => {
      this.titleOpacity = 1;
    });
    setTimeout(() => {
      animateTo({ duration: 380, curve: Curve.EaseIn }, () => {
        this.pageOpacity = 0;
      });
      setTimeout(() => {
        router.replaceUrl({ url: PageUrl.index });
      }, 380);
    }, 1150);
  }

  onBackPress(): boolean {
    return true;
  }

  build() {
    Column() {
      Column() {
        Image($r('app.media.ic_wallet_line'))
          .width(56)
          .height(56)
          .scale({ x: this.logoScale, y: this.logoScale })
          .opacity(this.logoOpacity)
      }
      .width(108)
      .height(108)
      .borderRadius(28)
      .backgroundColor(AppColors.primaryLight)
      .justifyContent(FlexAlign.Center)

      Text('记账本')
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .margin({ top: 24 })
        .opacity(this.titleOpacity)

      Text('本地收支记录')
        .fontSize(13)
        .fontColor(AppColors.heroText)
        .margin({ top: 8 })
        .opacity(this.titleOpacity)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor(AppColors.primary)
    .opacity(this.pageOpacity)
  }
}
