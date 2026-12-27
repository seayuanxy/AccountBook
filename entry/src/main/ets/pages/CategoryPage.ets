import { router } from '@kit.ArkUI';
import { Category } from '../model/Category';
import { BillRepository } from '../database/BillRepository';
import { Validator } from '../utils/Validator';
import { AppColors, StoreKey } from '../common/Constants';
import { AppIcons } from '../common/AppIcons';
import { AppBar } from '../components/AppBar';
import { CategoryIconView } from '../components/CategoryIconView';

@Entry
@Component
struct CategoryPage {
  @StorageLink(StoreKey.categories) categories: Category[] = [];
  @State newType: number = 0;
  @State newName: string = '';

  private showToast(msg: string): void {
    this.getUIContext().getPromptAction().showToast({ message: msg });
  }

  private addCategory(): void {
    if (!Validator.isValidName(this.newName)) {
      this.showToast('分类名要 1-10 个字');
      return;
    }
    let exists = this.categories.find(c => c.type === this.newType && c.name === this.newName.trim());
    if (exists !== undefined) {
      this.showToast('该分类已存在');
      return;
    }
    let c = new Category(`uc${Date.now()}`, this.newName.trim(), 'more', this.newType, true);
    this.categories = [...this.categories, c];
    BillRepository.saveCategories(this.categories);
    this.newName = '';
    this.showToast('添加成功');
  }

  private deleteCategory(id: string): void {
    this.categories = this.categories.filter(c => c.id !== id);
    BillRepository.saveCategories(this.categories);
    this.showToast('已删除');
  }

  @Builder
  categoryRow(c: Category) {
    Row() {
      CategoryIconView({
        icon: AppIcons.category(c.id),
        bgColor: AppIcons.categoryBgById(c.id),
        iconSize: 40
      })
      Text(c.name)
        .fontSize(15)
        .fontColor(AppColors.textMain)
        .margin({ left: 12 })
        .layoutWeight(1)
      Text(c.isCustom ? '自定义' : '内置')
        .fontSize(11)
        .fontColor(c.isCustom ? AppColors.primary : AppColors.textSub)
        .padding({ left: 8, right: 8, top: 3, bottom: 3 })
        .borderRadius(8)
        .backgroundColor(c.isCustom ? AppColors.primaryLight : AppColors.bg)
      if (c.isCustom) {
        Text('删除')
          .fontSize(13)
          .fontColor(AppColors.expense)
          .margin({ left: 12 })
          .onClick(() => {
            this.deleteCategory(c.id);
          })
      }
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
  }

  @Builder
  typeSection(title: string, type: number) {
    Text(title)
      .fontSize(14)
      .fontWeight(FontWeight.Bold)
      .fontColor(AppColors.textMain)
      .width('100%')
      .margin({ top: 16 })
    Column() {
      ForEach(this.categories.filter(c => c.type === type), (c: Category) => {
        this.categoryRow(c)
        Divider().color(AppColors.divider)
      }, (c: Category) => c.id)
    }
    .width('100%')
    .padding({ left: 12, right: 12 })
    .borderRadius(16)
    .backgroundColor(AppColors.card)
    .margin({ top: 8 })
  }

  build() {
    Column() {
      AppBar({ title: '分类管理', onBack: () => { router.back(); } })

      Scroll() {
        Column() {
          Column() {
            Row() {
              Button('支出分类')
                .height(34)
                .fontSize(13)
                .backgroundColor(this.newType === 0 ? AppColors.expense : AppColors.bg)
                .fontColor(this.newType === 0 ? Color.White : AppColors.textSub)
                .onClick(() => {
                  this.newType = 0;
                })
              Button('收入分类')
                .height(34)
                .fontSize(13)
                .margin({ left: 10 })
                .backgroundColor(this.newType === 1 ? AppColors.income : AppColors.bg)
                .fontColor(this.newType === 1 ? Color.White : AppColors.textSub)
                .onClick(() => {
                  this.newType = 1;
                })
            }
            .width('100%')

            Row() {
              TextInput({ text: $$this.newName, placeholder: '分类名（1-10字）' })
                .height(42)
                .fontSize(14)
                .layoutWeight(1)
                .onChange((v: string) => {
                  this.newName = v;
                })
              Button('添加')
                .height(38)
                .fontSize(14)
                .margin({ left: 10 })
                .backgroundColor(AppColors.primary)
                .fontColor(Color.White)
                .onClick(() => {
                  this.addCategory();
                })
            }
            .width('100%')
            .margin({ top: 12 })
          }
          .width('100%')
          .padding(12)
          .borderRadius(16)
          .backgroundColor(AppColors.card)

          this.typeSection('支出分类', 0)
          this.typeSection('收入分类', 1)
        }
        .padding({ left: 16, right: 16, top: 12, bottom: 20 })
      }
      .scrollBar(BarState.Auto)
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.bg)
  }
}
