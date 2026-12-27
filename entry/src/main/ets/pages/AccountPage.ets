import { router } from '@kit.ArkUI';
import { Account } from '../model/Account';
import { Bill } from '../model/Bill';
import { BillRepository } from '../database/BillRepository';
import { Validator } from '../utils/Validator';
import { FormatUtil } from '../utils/FormatUtil';
import { AppColors, StoreKey } from '../common/Constants';

@Entry
@Component
struct AccountPage {
  @StorageLink(StoreKey.accounts) accounts: Account[] = [];
  @StorageLink(StoreKey.bills) bills: Bill[] = [];
  @State newName: string = '';

  private showToast(msg: string): void {
    this.getUIContext().getPromptAction().showToast({ message: msg });
  }

  private balance(id: string): number {
    let income = 0;
    let expense = 0;
    this.bills.forEach(b => {
      if (b.accountId === id) {
        if (b.type === 1) {
          income += b.amount;
        } else {
          expense += b.amount;
        }
      }
    });
    return income - expense;
  }

  private add(): void {
    if (!Validator.isValidName(this.newName)) {
      this.showToast('账户名要 1-10 个字');
      return;
    }
    if (this.accounts.some(a => a.name === this.newName.trim())) {
      this.showToast('这个账户已存在');
      return;
    }
    let list = [...this.accounts, new Account(`ua${Date.now()}`, this.newName.trim(), '账户')];
    BillRepository.saveAccounts(list);
    this.newName = '';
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
        Text('账户管理')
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
          ForEach(this.accounts, (a: Account) => {
            Row() {
              Text(a.name)
                .fontSize(14)
                .fontColor(AppColors.textMain)
              Blank()
              Text(FormatUtil.money(this.balance(a.id)))
                .fontSize(14)
                .fontColor(AppColors.primary)
            }
            .width('100%')
            .padding(14)
            .backgroundColor(AppColors.card)
            .borderRadius(10)
            .margin({ bottom: 8 })
          }, (a: Account) => a.id)

          Row() {
            TextInput({ text: this.newName, placeholder: '新账户名称' })
              .height(44)
              .layoutWeight(1)
            Button('添加')
              .height(44)
              .margin({ left: 8 })
              .backgroundColor(AppColors.primary)
              .onClick(() => {
                this.add();
              })
          }
          .width('100%')
          .margin({ top: 16 })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12 })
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
