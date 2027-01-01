import { router } from '@kit.ArkUI';
import { Bill } from '../model/Bill';
import { Category } from '../model/Category';
import { Account } from '../model/Account';
import { RegularBill } from '../model/RegularBill';
import { BillRepository } from '../database/BillRepository';
import { DateUtil } from '../utils/DateUtil';
import { FormatUtil } from '../utils/FormatUtil';
import { Validator } from '../utils/Validator';
import { AppColors, StoreKey } from '../common/Constants';
import { AppIcons } from '../common/AppIcons';
import { EmptyView } from '../components/EmptyView';
import { AppBar } from '../components/AppBar';

@Entry
@Component
struct RegularBillPage {
  @StorageLink(StoreKey.regularBills) regularBills: RegularBill[] = [];
  @StorageLink(StoreKey.bills) bills: Bill[] = [];
  @StorageLink(StoreKey.categories) categories: Category[] = [];
  @StorageLink(StoreKey.accounts) accounts: Account[] = [];
  @State nameText: string = '房租';
  @State amountText: string = '1000';
  @State dayText: string = '1';
  @State categoryIndex: number = 0;
  @State accountIndex: number = 0;
  @State showForm: boolean = false;

  private expenseCategories(): Category[] {
    return this.categories.filter(c => c.type === 0);
  }

  private categoryOptions(): SelectOption[] {
    return this.expenseCategories().map(c => {
      let opt: SelectOption = { value: c.name };
      return opt;
    });
  }

  private accountOptions(): SelectOption[] {
    return this.accounts.map(a => {
      let opt: SelectOption = { value: a.name };
      return opt;
    });
  }

  private showToast(msg: string): void {
    this.getUIContext().getPromptAction().showToast({ message: msg });
  }

  private isPaidThisMonth(item: RegularBill): boolean {
    let month = DateUtil.getThisMonth();
    return this.bills.some(b => b.date.substring(0, 7) === month && b.type === 0 &&
      b.remark === item.name && Math.abs(b.amount - item.amount) < 0.001);
  }

  private addItem(): void {
    if (this.nameText.trim() === '') {
      this.showToast('请输入账单名称');
      return;
    }
    if (!Validator.isPositiveAmount(this.amountText)) {
      this.showToast('请输入正确的金额');
      return;
    }
    let day = Number(this.dayText);
    if (!Number.isInteger(day) || day < 1 || day > 28) {
      this.showToast('每月日期请填写 1 到 28');
      return;
    }
    let cat = this.expenseCategories()[this.categoryIndex];
    let account = this.accounts[this.accountIndex];
    if (cat === undefined || account === undefined) {
      this.showToast('请选择分类与账户');
      return;
    }
    let item = new RegularBill(Date.now().toString(), this.nameText.trim(), Number(this.amountText),
      cat.id, account.id, day);
    this.regularBills = [...this.regularBills, item];
    BillRepository.saveRegularBills(this.regularBills);
    this.nameText = '房租';
    this.amountText = '1000';
    this.dayText = '1';
    this.showForm = false;
    this.showToast('已添加固定账单');
  }

  private payItem(item: RegularBill): void {
    let date = DateUtil.dateOfMonth(DateUtil.getThisMonth(), item.day);
    let today = DateUtil.getToday();
    let actualDate = date > today ? today : date;
    let bill = new Bill(Date.now().toString(), 0, item.categoryId, item.amount, item.name,
      item.accountId, actualDate, Date.now());
    this.bills = [...this.bills, bill];
    BillRepository.saveBills(this.bills);
    this.showToast('已记入本月账单');
  }

  private confirmDelete(id: string): void {
    AlertDialog.show({
      message: '删除这条固定账单？',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '删除',
        fontColor: AppColors.expense,
        action: () => {
          this.regularBills = this.regularBills.filter(r => r.id !== id);
          BillRepository.saveRegularBills(this.regularBills);
        }
      }
    });
  }

  build() {
    Column() {
      AppBar({
        title: '固定账单',
        onBack: () => {
          router.back();
        },
        actionIcon: this.showForm ? $r('app.media.ic_close_line') : $r('app.media.ic_add_circle_line'),
        onAction: () => {
          this.showForm = !this.showForm;
        }
      })

      Scroll() {
        Column() {
          if (this.showForm) {
            Column() {
              Text('新增固定账单')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppColors.textMain)
                .width('100%')
              TextInput({ text: $$this.nameText, placeholder: '例如：房租、话费、会员' })
                .height(44)
                .fontSize(15)
                .margin({ top: 10 })
                .onFocus(() => {
                  if (this.nameText === '房租') {
                    this.nameText = '';
                  }
                })
                .onChange((v: string) => {
                  this.nameText = v;
                })
              TextInput({ text: $$this.amountText, placeholder: '金额（元）' })
                .type(InputType.NUMBER_DECIMAL)
                .height(44)
                .fontSize(15)
                .margin({ top: 10 })
                .onFocus(() => {
                  if (this.amountText === '1000') {
                    this.amountText = '';
                  }
                })
                .onChange((v: string) => {
                  this.amountText = v;
                })
              Row() {
                Text('每月几号')
                  .fontSize(13)
                  .fontColor(AppColors.textSub)
                TextInput({ text: $$this.dayText, placeholder: '1-28' })
                  .type(InputType.Number)
                  .height(38)
                  .fontSize(14)
                  .layoutWeight(1)
                  .margin({ left: 10 })
                  .onChange((v: string) => {
                    this.dayText = v;
                  })
              }
              .width('100%')
              .margin({ top: 10 })
              Select(this.categoryOptions())
                .selected(this.categoryIndex)
                .value(this.categoryOptions()[this.categoryIndex]?.value ?? '')
                .width('100%')
                .height(44)
                .margin({ top: 10 })
                .onSelect((index: number) => {
                  this.categoryIndex = index;
                })
              Select(this.accountOptions())
                .selected(this.accountIndex)
                .value(this.accountOptions()[this.accountIndex]?.value ?? '')
                .width('100%')
                .height(44)
                .margin({ top: 10 })
                .onSelect((index: number) => {
                  this.accountIndex = index;
                })
              Button('保存')
                .width('100%')
                .height(42)
                .fontSize(15)
                .backgroundColor(AppColors.primary)
                .fontColor(Color.White)
                .margin({ top: 14 })
                .onClick(() => {
                  this.addItem();
                })
            }
            .width('100%')
            .padding(14)
            .borderRadius(16)
            .backgroundColor(AppColors.card)
            .margin({ top: 12, left: 16, right: 16 })
          }

          if (this.regularBills.length === 0) {
            EmptyView({ text: '还没有固定账单' })
          } else {
            Column() {
              ForEach(this.regularBills, (item: RegularBill) => {
                Column() {
                  Row() {
                    Image(AppIcons.category(item.categoryId))
                      .width(20)
                      .height(20)
                    Column() {
                      Text(item.name)
                        .fontSize(15)
                        .fontWeight(FontWeight.Medium)
                        .fontColor(AppColors.textMain)
                      Text(`每月 ${item.day} 号`)
                        .fontSize(12)
                        .fontColor(AppColors.textSub)
                        .margin({ top: 3 })
                    }
                    .alignItems(HorizontalAlign.Start)
                    .margin({ left: 10 })
                    .layoutWeight(1)
                    Text(FormatUtil.money(item.amount))
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor(AppColors.expense)
                    Text('×')
                      .fontSize(18)
                      .fontColor(AppColors.textSub)
                      .margin({ left: 10 })
                      .onClick(() => {
                        this.confirmDelete(item.id);
                      })
                  }
                  .width('100%')

                  Row() {
                    Blank()
                    if (this.isPaidThisMonth(item)) {
                      Text('本月已记')
                        .fontSize(12)
                        .fontColor(AppColors.textSub)
                        .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                        .borderRadius(8)
                        .backgroundColor(AppColors.bg)
                        .margin({ top: 10 })
                    } else {
                      Button('记入本月')
                        .height(32)
                        .fontSize(12)
                        .backgroundColor(AppColors.primaryLight)
                        .fontColor(AppColors.primary)
                        .margin({ top: 10 })
                        .onClick(() => {
                          this.payItem(item);
                        })
                    }
                  }
                  .width('100%')
                }
                .width('100%')
                .padding(12)
                .borderRadius(12)
                .backgroundColor(AppColors.card)
                .margin({ bottom: 10 })
              }, (item: RegularBill) => item.id)
            }
            .padding({ left: 16, right: 16, top: 4 })
          }
        }
        .width('100%')
        .padding({ bottom: 24 })
      }
      .scrollBar(BarState.Auto)
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.bg)
  }
}
