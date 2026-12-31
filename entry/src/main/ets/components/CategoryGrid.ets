import { Category } from '../model/Category';
import { AppColors } from '../common/Constants';
import { AppIcons } from '../common/AppIcons';
import { CategoryIconView } from './CategoryIconView';

@Component
export struct CategoryGrid {
  @Prop categories: Category[] = [];
  @Prop type: number = 0;
  @Prop selectedId: string = '';
  onSelect: (id: string) => void = (id: string) => {};

  build() {
    Grid() {
      ForEach(this.categories.filter(c => c.type === this.type), (c: Category, index: number) => {
        GridItem() {
          Column() {
            CategoryIconView({
              icon: AppIcons.category(c.id),
              bgColor: this.selectedId === c.id ? AppColors.primaryLight : AppIcons.categoryBg(index),
              iconSize: 46
            })
            Text(c.name)
              .fontSize(12)
              .fontColor(this.selectedId === c.id ? AppColors.primary : AppColors.textMain)
              .margin({ top: 6 })
              .maxLines(1)
          }
          .width('100%')
          .padding({ top: 8, bottom: 8 })
          .borderRadius(10)
          .border({ width: this.selectedId === c.id ? 1.5 : 0, color: AppColors.primary })
        }
        .onClick(() => {
          this.onSelect(c.id);
        })
      }, (c: Category) => c.id)
    }
    .columnsTemplate('1fr 1fr 1fr 1fr')
    .columnsGap(6)
    .rowsGap(6)
    .height(175)
  }
}
