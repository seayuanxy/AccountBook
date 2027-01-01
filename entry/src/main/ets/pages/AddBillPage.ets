import { router } from '@kit.ArkUI';
import { Bill } from '../model/Bill';
import { Category } from '../model/Category';
import { Account } from '../model/Account';
import { Statistics } from '../model/Statistics';
import { BillRepository } from '../database/BillRepository';
import { DateUtil } from '../utils/DateUtil';
import { Validator } from '../utils/Validator';
import { EventBus } from '../common/EventBus';
import { AppColors, PageUrl, StoreKey } from '../common/Constants';
import { CategoryGrid } from '../components/CategoryGrid';
import { AppBar } from '../components/AppBar';

@Entry
@Component
struct AddBillPage {
  @StorageLink(StoreKey.bills) bills: Bill[] = [];
  @StorageLink(StoreKey.categories) categories: Category[] = [];
  @StorageLink(StoreKey.accounts) accounts: Account[] = [];
  @StorageLink(StoreKey.monthBudget) monthBudget: number = 0;
  @State billType: number = 0;
  @State selectedCategoryId: string = '';
  @State amountText: string = '10';
  @State remarkText: string = '';
  @State selectedAccountIndex: number = 0;
  @State selectedDate: string = DateUtil.getToday();
  @State isEdit: boolean = false;
  private editId: string = '';

  aboutToAppear(): void {
    let params = router.getParams() as Record<string, string>;
    if (params === undefined || params === null) {
      return;
    }
    let billId = params['billId'];
    if (billId !== undefined && billId !== '') {
      let found = this.bills.find(b => b.id === billId);
      if (found !== undefined) {
        this.isEdit = true;
        this.editId = found.id;
        this.billType = found.type;
        this.selectedCategoryId = found.categoryId;
        this.amountText = found.amount.toString();
        this.remarkText = found.remark;
        this.selectedDate = found.date;
        let accountId = found.accountId;
        let idx = this.accounts.findIndex(a => a.id === accountId);
        this.selectedAccountIndex = idx >= 0 ? idx : 0;
      }
      return;
    }
    let date = params['date'];
    if (date !== undefined && date !== '') {
      this.selectedDate = date;
    }
  }

  private accountOptions(): SelectOption[] {
    return this.accounts.map(a => {
      let opt: SelectOption = { value: a.name };
      return opt;
    });
  }

  private switchType(type: number): void {
    if (this.billType === type) {
      return;
    }
    this.billType = type;
    let first = this.categories.find(c => c.type === type);
    this.selectedCategoryId = first === undefined ? '' : first.id;
  }

  private showToast(msg: string): void {
    this.getUIContext().getPromptAction().showToast({ message: msg });
  }

  private pickDate(): void {
    let parts = this.selectedDate.split('-');
    let selected = new Date(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2]));
    DatePickerDialog.show({
      start: new Date(2020, 0, 1),
      end: new Date(2030, 11, 31),
      selected: selected,
      lunar: false,
      onDateAccept: (value: Date) => {
        this.selectedDate = DateUtil.formatDate(value);
      }
    });
  }

  private async save(): Promise<void> {
    if (!Validator.isPositiveAmount(this.amountText)) {
      this.showToast('请输入正确的金额');
      return;
    }
    if (this.selectedCategoryId === '') {
      this.showToast('请选择一个分类');
      return;
    }
    if (!Validator.isValidRemark(this.remarkText)) {
      this.showToast('备注最多 30 个字');
      return;
    }
    let account = this.accounts[this.selectedAccountIndex];
    if (account === undefined) {
      this.showToast('请选择账户');
      return;
    }
    let bill = new Bill(this.isEdit ? this.editId : Date.now().toString(), this.billType, this.selectedCategoryId,
      Number(this.amountText), this.remarkText.trim(), account.id, this.selectedDate, Date.now());
    if (this.isEdit) {
      this.bills = this.bills.map(b => b.id === this.editId ? bill : b);
    } else {
      this.bills = [...this.bills, bill];
    }
    await BillRepository.saveBills(this.bills);
    if (this.billType === 0) {
      let expense = Statistics.sumByType(Statistics.getMonthBills(this.bills, DateUtil.getThisMonth()), 0);
      if (this.monthBudget > 0 && expense > this.monthBudget) {
        EventBus.emitBudgetExceed('本月已超预算');
      }
    }
    this.showToast(this.isEdit ? '修改成功' : '记一笔成功');
    router.back();
  }

  build() {
    Column() {
      AppBar({ title: this.isEdit ? '编辑账单' : '记一笔', onBack: () => { router.back(); } })

      Scroll() {
        Column() {
          Row() {
            Text(this.billType === 0 ? '支出' : '收入')
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.billType === 0 ? AppColors.expense : AppColors.income)
              .onClick(() => {
                this.switchType(this.billType === 0 ? 1 : 0);
              })
            Blank()
          }
          .width('100%')

          Row() {
            Button('支出')
              .layoutWeight(1)
              .height(40)
              .fontSize(15)
              .backgroundColor(this.billType === 0 ? AppColors.expense : AppColors.card)
              .fontColor(this.billType === 0 ? Color.White : AppColors.textSub)
              .onClick(() => {
                this.switchType(0);
              })
            Button('收入')
              .layoutWeight(1)
              .height(40)
              .fontSize(15)
              .margin({ left: 12 })
              .backgroundColor(this.billType === 1 ? AppColors.income : AppColors.card)
              .fontColor(this.billType === 1 ? Color.White : AppColors.textSub)
              .onClick(() => {
                this.switchType(1);
              })
          }
          .width('100%')
          .margin({ top: 12 })

          Text('选择分类')
            .fontSize(14)
            .fontColor(AppColors.textSub)
            .margin({ top: 16 })
            .width('100%')

          CategoryGrid({
            categories: this.categories,
            type: this.billType,
            selectedId: this.selectedCategoryId,
            onSelect: (id: string) => {
              this.selectedCategoryId = id;
            }
          })
            .margin({ top: 8 })

          Text('金额（元）')
            .fontSize(14)
            .fontColor(AppColors.textSub)
            .margin({ top: 16 })
            .width('100%')
          TextInput({ text: $$this.amountText, placeholder: '0.00' })
            .type(InputType.NUMBER_DECIMAL)
            .height(46)
            .fontSize(18)
            .margin({ top: 8 })
            .onFocus(() => {
              if (this.amountText === '10') {
                this.amountText = '';
              }
            })
            .onChange((v: string) => {
              this.amountText = v;
            })

          Text('账户')
            .fontSize(14)
            .fontColor(AppColors.textSub)
            .margin({ top: 16 })
            .width('100%')
          Select(this.accountOptions())
            .selected(this.selectedAccountIndex)
            .value(this.accountOptions()[this.selectedAccountIndex]?.value ?? '')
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
          Row() {
            Text(this.selectedDate)
              .fontSize(15)
              .fontColor(AppColors.textMain)
              .layoutWeight(1)
            Button('选择日期')
              .height(34)
              .fontSize(13)
              .backgroundColor(AppColors.primaryLight)
              .fontColor(AppColors.primary)
              .onClick(() => {
                this.pickDate();
              })
          }
          .width('100%')
          .margin({ top: 8 })

          Text('备注')
            .fontSize(14)
            .fontColor(AppColors.textSub)
            .margin({ top: 16 })
            .width('100%')
          TextInput({ text: $$this.remarkText, placeholder: '比如：食堂、打车' })
            .height(46)
            .fontSize(15)
            .margin({ top: 8 })
            .onChange((v: string) => {
              this.remarkText = v;
            })

          Button(this.isEdit ? '保存修改' : '保存')
            .width('100%')
            .height(46)
            .fontSize(16)
            .backgroundColor(AppColors.primary)
            .fontColor(Color.White)
            .margin({ top: 24, bottom: 20 })
            .onClick(() => {
              this.save();
            })
        }
        .padding({ left: 16, right: 16, top: 8 })
      }
      .scrollBar(BarState.Auto)
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.bg)
  }
}
