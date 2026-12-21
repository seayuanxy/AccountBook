import { Category } from '../model/Category';
import { AppColors } from '../common/Constants';

@Component
export struct CategoryGrid {
  categories: Category[] = [];
  selectedId: string = '';
  onSelect: (id: string) => void = () => {};

  build() {
    Grid() {
      ForEach(this.categories, (c: Category) => {
        GridItem() {
          Column() {
            Text(c.name.slice(0, 1))
              .fontSize(18)
              .fontColor(AppColors.primary)
              .width(40)
              .height(40)
              .textAlign(TextAlign.Center)
              .lineHeight(40)
              .borderRadius(20)
              .backgroundColor(AppColors.bg)
            Text(c.name)
              .fontSize(11)
              .fontColor(AppColors.textMain)
              .margin({ top: 5 })
          }
          .width('100%')
          .padding({ top: 6, bottom: 6 })
          .borderRadius(10)
          .border({ width: this.selectedId === c.id ? 1.5 : 0, color: AppColors.primary })
          .onClick(() => {
            this.onSelect(c.id);
          })
        }
      }, (c: Category) => c.id)
    }
    .columnsTemplate('1fr 1fr 1fr 1fr')
    .rowsGap(6)
    .columnsGap(6)
    .width('100%')
  }
}
