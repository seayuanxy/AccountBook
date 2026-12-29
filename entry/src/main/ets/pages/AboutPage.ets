import { router } from '@kit.ArkUI';
import { webview } from '@kit.ArkWeb';
import { AppColors } from '../common/Constants';
import { AppBar } from '../components/AppBar';

@Entry
@Component
struct AboutPage {
  controller: webview.WebviewController = new webview.WebviewController();

  build() {
    Column() {
      AppBar({ title: '关于', onBack: () => { router.back(); } })

      Scroll() {
        Column() {
          Text('应用介绍')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textMain)
            .width('100%')
            .padding({ left: 16, right: 16, top: 14, bottom: 8 })

          Web({ src: $rawfile('about.html'), controller: this.controller })
            .width('100%')
            .height(560)
            .borderRadius(12)
        }
        .padding({ left: 16, right: 16, bottom: 20 })
      }
      .scrollBar(BarState.Auto)
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.bg)
  }
}
