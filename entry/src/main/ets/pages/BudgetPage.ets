import { router } from '@kit.ArkUI';
import { Bill } from '../model/Bill';
import { Category } from '../model/Category';
import { CategoryBudget } from '../model/CategoryBudget';
import { Statistics } from '../model/Statistics';
import { BillRepository } from '../database/BillRepository';
import { DateUtil } from '../utils/DateUtil';
import { FormatUtil } from '../utils/FormatUtil';
import { Validator } from '../utils/Validator';
import { EventBus } from '../common/EventBus';
import { AppColors, StoreKey } from '../common/Constants';
import { AppBar } from '../components/AppBar';
import { AppIcons } from '../common/AppIcons';

@Entry
@Component
struct BudgetPage {
  @StorageLink(StoreKey.bills) bills: Bill[] = [];
  @StorageLink(StoreKey.categories) categories: Category[] = [];
  @StorageLink(StoreKey.monthBudget) monthBudget: number = 0;
  @StorageLink(StoreKey.categoryBudgets) categoryBudgets: CategoryBudget[] = [];
  @State inputText: string = '1000';
  @State limitTexts: string[] = [];

  aboutToAppear(): void {
    if (this.monthBudget > 0) {
      this.inputText = this.monthBudget.toString();
    }
    this.limitTexts = this.expenseCategories().map(c => {
      let rule = this.categoryBudgets.find(r => r.categoryId === c.id);
      return rule === undefined ? '500' : rule.limit.toString();
    });
  }

  private expenseCategories(): Category[] {
    return this.categories.filter(c => c.type === 0);
  }

  private categoryExpense(categoryId: string): number {
    let monthBills = Statistics.getMonthBills(this.bills, DateUtil.getThisMonth());
    return monthBills.filter(b => b.type === 0 && b.categoryId === categoryId)
      .reduce((sum: number, b: Bill) => sum + b.amount, 0);
  }

  private categoryLimit(categoryId: string): number {
    let rule = this.categoryBudgets.find(r => r.categoryId === categoryId);
    return rule === undefined ? 0 : rule.limit;
  }

  private monthExpense(): number {
    return Statistics.sumByType(Statistics.getMonthBills(this.bills, DateUtil.getThisMonth()), 0);
  }

  private budgetRatio(): number {
    return this.monthBudget > 0 ? this.monthExpense() / this.monthBudget : 0;
  }

  private healthColor(): string {
    if (this.budgetRatio() > 1) {
      return AppColors.expense;
    }
    if (this.budgetRatio() >= 0.8) {
      return AppColors.warn;
    }
    return AppColors.primary;
  }

  private saveCategoryBudgets(): void {
    let list: CategoryBudget[] = [];
    let cats = this.expenseCategories();
    for (let i = 0; i < cats.length; i++) {
      let text = this.limitTexts[i] ?? '';
      if (text.trim() === '') {
        continue;
      }
      if (!Validator.isPositiveAmount(text)) {
        this.showToast('分类预算金额不合法');
        return;
      }
      list.push(new CategoryBudget(cats[i].id, Number(text)));
    }
    this.categoryBudgets = list;
    BillRepository.saveCategoryBudgets(list);
    this.showToast('分类预算保存成功');
  }

  private showToast(msg: string): void {
    this.getUIContext().getPromptAction().showToast({ message: msg });
  }

  private save(): void {
    if (!Validator.isPositiveAmount(this.inputText)) {
      this.showToast('请输入正确的预算金额');
      return;
    }
    this.monthBudget = Number(this.inputText);
    BillRepository.saveBudget(this.monthBudget);
    if (this.monthExpense() > this.monthBudget) {
      EventBus.emitBudgetExceed('本月已超预算');
    }
    this.showToast('预算保存成功');
    router.back();
  }

  build() {
    Column() {
      AppBar({ title: '预算管理', onBack: () => { router.back(); } })

      Scroll() {
        Column() {
          Column() {
            Text(DateUtil.monthTitle(DateUtil.getThisMonth()))
              .fontSize(14)
              .fontColor(AppColors.textSub)

            Text(this.monthBudget > 0 ? FormatUtil.money(this.monthBudget) : '未设置')
              .fontSize(32)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.primary)
              .margin({ top: 8 })

            Row() {
              Text(`本月已支出 ${FormatUtil.money(this.monthExpense())}`)
                .fontSize(13)
                .fontColor(this.monthExpense() > this.monthBudget && this.monthBudget > 0 ?
                AppColors.expense : AppColors.textSub)
            }
            .margin({ top: 8 })

            if (this.monthBudget > 0) {
              Progress({ value: this.monthExpense(), total: this.monthBudget, type: ProgressType.Linear })
                .width('80%')
                .margin({ top: 16 })
                .color(this.healthColor())
              Text(this.budgetRatio() > 1 ? '已超支' : (this.budgetRatio() >= 0.8 ? '接近上限' : '预算内'))
                .fontSize(11)
                .fontColor(this.healthColor())
                .margin({ top: 8 })
            }
          }
          .width('100%')
          .padding(20)
          .borderRadius(16)
          .backgroundColor(AppColors.card)
          .alignItems(HorizontalAlign.Center)

          Text('月度预算（元）')
            .fontSize(14)
            .fontColor(AppColors.textSub)
            .margin({ top: 20 })
            .width('100%')
          TextInput({ text: $$this.inputText, placeholder: '例如 1500' })
            .type(InputType.NUMBER_DECIMAL)
            .height(46)
            .fontSize(16)
            .margin({ top: 8 })
            .onFocus(() => {
              if (this.inputText === '1000') {
                this.inputText = '';
              }
            })
            .onChange((v: string) => {
              this.inputText = v;
            })

          Button('保存预算')
            .width('100%')
            .height(46)
            .fontSize(16)
            .backgroundColor(AppColors.primary)
            .fontColor(Color.White)
            .margin({ top: 24 })
            .onClick(() => {
              this.save();
            })

          Text('分类支出上限')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textMain)
            .width('100%')
            .margin({ top: 26 })
          Text('按类限额，超了会标红')
            .fontSize(12)
            .fontColor(AppColors.textSub)
            .width('100%')
            .margin({ top: 4 })

          ForEach(this.expenseCategories(), (cat: Category, index: number) => {
            Column() {
              Row() {
                Image(AppIcons.category(cat.id))
                  .width(20)
                  .height(20)
                Text(cat.name)
                  .fontSize(14)
                  .fontColor(AppColors.textMain)
                  .margin({ left: 8 })
                  .layoutWeight(1)
                Text(`${FormatUtil.money(this.categoryExpense(cat.id))} / ${this.categoryLimit(cat.id) > 0 ? FormatUtil.money(this.categoryLimit(cat.id)) : '未设'}`)
                  .fontSize(12)
                  .fontColor(this.categoryLimit(cat.id) > 0 && this.categoryExpense(cat.id) > this.categoryLimit(cat.id) ?
                    AppColors.expense : AppColors.textSub)
              }
              .width('100%')

              if (this.categoryLimit(cat.id) > 0) {
                Progress({ value: this.categoryExpense(cat.id), total: this.categoryLimit(cat.id), type: ProgressType.Linear })
                  .width('100%')
                  .margin({ top: 8 })
                  .color(this.categoryExpense(cat.id) > this.categoryLimit(cat.id) ? AppColors.expense :
                    (this.categoryExpense(cat.id) >= this.categoryLimit(cat.id) * 0.8 ? AppColors.warn : AppColors.primary))
              }

              Row() {
                Text('上限（元）')
                  .fontSize(12)
                  .fontColor(AppColors.textSub)
                TextInput({ text: this.limitTexts[index] ?? '', placeholder: '不限制' })
                  .type(InputType.NUMBER_DECIMAL)
                  .height(36)
                  .fontSize(14)
                  .layoutWeight(1)
                  .margin({ left: 8 })
                  .onFocus(() => {
                    if (this.limitTexts[index] === '500') {
                      let next = [...this.limitTexts];
                      next[index] = '';
                      this.limitTexts = next;
                    }
                  })
                  .onChange((v: string) => {
                    let next = [...this.limitTexts];
                    next[index] = v;
                    this.limitTexts = next;
                  })
              }
              .width('100%')
              .margin({ top: 8 })
            }
            .width('100%')
            .padding(12)
            .borderRadius(12)
            .backgroundColor(AppColors.card)
            .margin({ top: 10 })
          }, (cat: Category) => cat.id)

          Button('保存分类预算')
            .width('100%')
            .height(44)
            .fontSize(15)
            .backgroundColor(AppColors.primaryLight)
            .fontColor(AppColors.primary)
            .margin({ top: 16, bottom: 20 })
            .onClick(() => {
              this.saveCategoryBudgets();
            })
        }
        .padding({ left: 16, right: 16, top: 12 })
      }
      .scrollBar(BarState.Auto)
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.bg)
  }
}
