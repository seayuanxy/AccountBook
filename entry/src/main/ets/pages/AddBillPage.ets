import { router } from '@kit.ArkUI';
import { Bill } from '../model/Bill';
import { Category } from '../model/Category';
import { Account } from '../model/Account';
import { BillRepository } from '../database/BillRepository';
import { DateUtil } from '../utils/DateUtil';
import { FormatUtil } from '../utils/FormatUtil';
import { Validator } from '../utils/Validator';
import { AppColors, StoreKey } from '../common/Constants';
import { CategoryGrid } from '../components/CategoryGrid';
import { EventBus } from '../common/EventBus';
import { Statistics } from '../model/Statistics';

@Entry
@Component
struct AddBillPage {
  @StorageLink(StoreKey.bills) bills: Bill[] = [];
  @StorageLink(StoreKey.categories) categories: Category[] = [];
  @StorageLink(StoreKey.accounts) accounts: Account[] = [];
  @StorageLink(StoreKey.monthBudget) monthBudget: number = 0;
  @State billType: number = 0;
  @State selectedCategoryId: string = '';
  @State amountText: string = '';
  @State remarkText: string = '';
  @State selectedAccountIndex: number = 0;
  @State selectedDate: string = DateUtil.getToday();
  @State isEdit: boolean = false;
  @State billId: string = '';

  aboutToAppear(): void {
    let params = router.getParams() as Record<string, string>;
    if (params !== undefined && params['billId'] !== undefined) {
      this.billId = params['billId'];
      let found = this.bills.find(b => b.id === this.billId);
      if (found !== undefined) {
        this.isEdit = true;
        this.billType = found.type;
        this.selectedCategoryId = found.categoryId;
        this.amountText = found.amount.toString();
        this.remarkText = found.remark;
        this.selectedDate = found.date;
        let idx = this.accounts.findIndex(a => a.id === found.accountId);
        this.selectedAccountIndex = idx >= 0 ? idx : 0;
      }
    }
    if (!this.isEdit) {
      let list = this.categories.filter(c => c.type === 0);
      if (list.length > 0) {
        this.selectedCategoryId = list[0].id;
      }
    }
  }

  private showToast(msg: string): void {
    this.getUIContext().getPromptAction().showToast({ message: msg });
  }

  private accountOptions(): SelectOption[] {
    return this.accounts.map(a => ({ value: a.name } as SelectOption));
  }

  private currentCategories(): Category[] {
    return this.categories.filter(c => c.type === this.billType);
  }

  private switchType(type: number): void {
    this.billType = type;
    let list = this.currentCategories();
    if (list.length > 0) {
      this.selectedCategoryId = list[0].id;
    }
  }

  private save(): void {
    if (!Validator.isPositiveAmount(this.amountText)) {
      this.showToast('金额要大于0，最多两位小数');
      return;
    }
    if (!Validator.isValidRemark(this.remarkText)) {
      this.showToast('备注最多 30 个字');
      return;
    }
    if (this.selectedCategoryId === '') {
      this.showToast('请选择一个分类');
      return;
    }
    let account = this.accounts[this.selectedAccountIndex];
    if (this.isEdit) {
      this.bills = this.bills.map(b => b.id === this.billId ? new Bill(b.id, this.billType,
        this.selectedCategoryId, Number(this.amountText), this.remarkText.trim(),
        account.id, this.selectedDate, b.createTime) : b);
    } else {
      let bill = new Bill(Date.now().toString(), this.billType, this.selectedCategoryId,
        Number(this.amountText), this.remarkText.trim(), account.id, this.selectedDate, Date.now());
      this.bills = [...this.bills, bill];
    }
    BillRepository.saveBills(this.bills);
    if (this.billType === 0) {
      let expense = Statistics.sumByType(Statistics.getMonthBills(this.bills, DateUtil.getThisMonth()), 0);
      if (this.monthBudget > 0 && expense > this.monthBudget) {
        EventBus.emitBudgetExceed('本月已超预算');
      }
    }
    this.showToast('保存成功');
    router.back();
  }

  build() {
    Column() {
      Row() {
        Text('<')
          .fontSize(20)
          .fontColor(AppColors.textMain)
          .padding(8)
          .onClick(() => {
            router.back();
          })
        Text(this.isEdit ? '编辑账单' : '记一笔')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.textMain)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Text('')
          .width(36)
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 8 })

      Scroll() {
        Column() {
          Row() {
            Text(this.billType === 0 ? '支出' : '收入')
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.billType === 0 ? AppColors.expense : AppColors.income)
            Blank()
            Button('支出')
              .fontSize(12)
              .backgroundColor(this.billType === 0 ? AppColors.primary : AppColors.bg)
              .fontColor(this.billType === 0 ? Color.White : AppColors.textSub)
              .onClick(() => {
                this.switchType(0);
              })
            Button('收入')
              .fontSize(12)
              .margin({ left: 6 })
              .backgroundColor(this.billType === 1 ? AppColors.primary : AppColors.bg)
              .fontColor(this.billType === 1 ? Color.White : AppColors.textSub)
              .onClick(() => {
                this.switchType(1);
              })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 12 })

          CategoryGrid({
            categories: this.currentCategories(),
            selectedId: this.selectedCategoryId,
            onSelect: (id: string) => {
              this.selectedCategoryId = id;
            }
          })
            .margin({ left: 16, right: 16, top: 12 })

          Text('金额（元）')
            .fontSize(14)
            .fontColor(AppColors.textSub)
            .margin({ top: 16 })
            .width('100%')
          TextInput({ text: $$this.amountText, placeholder: '0.00' })
            .type(InputType.NUMBER_DECIMAL)
            .width('100%')
            .height(46)
            .margin({ top: 8 })

          Text('备注')
            .fontSize(14)
            .fontColor(AppColors.textSub)
            .margin({ top: 16 })
            .width('100%')
          TextInput({ text: $$this.remarkText, placeholder: '比如：食堂、打车' })
            .width('100%')
            .height(46)
            .margin({ top: 8 })

          Text('账户')
            .fontSize(14)
            .fontColor(AppColors.textSub)
            .margin({ top: 16 })
            .width('100%')
          Select(this.accountOptions())
            .selected(this.selectedAccountIndex)
            .width('100%')
            .height(44)
            .margin({ top: 8 })
            .onSelect((index: number) => {
              this.selectedAccountIndex = index;
            })

          Text('日期')
            .fontSize(14)
            .fontColor(AppColors.textSub)
            .margin({ top: 16 })
            .width('100%')
          Text(this.selectedDate)
            .fontSize(14)
            .fontColor(AppColors.textMain)
            .margin({ top: 8 })
            .onClick(() => {
              DatePickerDialog.show({
                start: new Date('2020-01-01'),
                end: new Date('2030-12-31'),
                selected: new Date(this.selectedDate),
                onAccept: (value: DatePickerResult) => {
                  let y = value.year.toString();
                  let m = (value.month + 1).toString().padStart(2, '0');
                  let d = value.day.toString().padStart(2, '0');
                  this.selectedDate = `${y}-${m}-${d}`;
                }
              });
            })

          Button(this.isEdit ? '保存修改' : '保存')
            .width('100%')
            .height(46)
            .fontSize(16)
            .backgroundColor(AppColors.primary)
            .fontColor(Color.White)
            .margin({ top: 24, bottom: 30 })
            .onClick(() => {
              this.save();
            })
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
      }
      .scrollBar(BarState.Off)
      .width('100%')
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.bg)
  }
}
