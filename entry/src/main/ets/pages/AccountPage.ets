import { router } from '@kit.ArkUI';
import { Account } from '../model/Account';
import { Bill } from '../model/Bill';
import { BillRepository } from '../database/BillRepository';
import { FormatUtil } from '../utils/FormatUtil';
import { Validator } from '../utils/Validator';
import { AppColors, PageUrl, StoreKey } from '../common/Constants';
import { Transfer } from '../model/Transfer';
import { AppIcons } from '../common/AppIcons';
import { AppBar } from '../components/AppBar';
import { CategoryIconView } from '../components/CategoryIconView';

@Entry
@Component
struct AccountPage {
  @StorageLink(StoreKey.accounts) accounts: Account[] = [];
  @StorageLink(StoreKey.bills) bills: Bill[] = [];
  @StorageLink(StoreKey.transfers) transfers: Transfer[] = [];
  @State newName: string = '';

  private showToast(msg: string): void {
    this.getUIContext().getPromptAction().showToast({ message: msg });
  }

  private balanceOf(account: Account): number {
    let income = 0;
    let expense = 0;
    this.bills.forEach(b => {
      if (b.accountId === account.id) {
        if (b.type === 1) {
          income += b.amount;
        } else {
          expense += b.amount;
        }
      }
    });
    let delta = 0;
    this.transfers.forEach(t => {
      if (t.fromAccountId === account.id) {
        delta -= t.amount;
      }
      if (t.toAccountId === account.id) {
        delta += t.amount;
      }
    });
    return income - expense + delta;
  }

  private netWorth(): number {
    let total = 0;
    this.accounts.forEach(a => {
      total += this.balanceOf(a);
    });
    return total;
  }

  private accountName(id: string): string {
    let found = this.accounts.find(a => a.id === id);
    return found === undefined ? '未知账户' : found.name;
  }

  private addAccount(): void {
    if (!Validator.isValidName(this.newName)) {
      this.showToast('账户名要 1-10 个字');
      return;
    }
    let exists = this.accounts.find(a => a.name === this.newName.trim());
    if (exists !== undefined) {
      this.showToast('该账户已存在');
      return;
    }
    let a = new Account(`ua${Date.now()}`, this.newName.trim(), 'wallet');
    this.accounts = [...this.accounts, a];
    BillRepository.saveAccounts(this.accounts);
    this.newName = '';
    this.showToast('添加成功');
  }

  build() {
    Column() {
      AppBar({ title: '账户管理', onBack: () => { router.back(); } })

      Scroll() {
        Column() {
          Row() {
            Column() {
              Text('总净资产')
                .fontSize(12)
                .fontColor(AppColors.heroText)
              Text(FormatUtil.money(this.netWorth()))
                .fontSize(28)
                .fontWeight(FontWeight.Bold)
                .fontColor(Color.White)
                .margin({ top: 6 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            Button('转账')
              .height(36)
              .fontSize(13)
              .padding({ left: 16, right: 16 })
              .backgroundColor(AppColors.primaryLight)
              .fontColor(AppColors.primary)
              .onClick(() => {
                router.pushUrl({ url: PageUrl.transfer });
              })
          }
          .width('100%')
          .padding(18)
          .borderRadius(14)
          .linearGradient({ angle: 135, colors: [[AppColors.primary, 0], ['#2A6154', 1]] })
          .margin({ bottom: 16 })

          Text('账户余额')
            .fontSize(13)
            .fontColor(AppColors.textSub)
            .width('100%')
            .margin({ bottom: 8 })
          Column() {
            ForEach(this.accounts, (a: Account, idx: number) => {
              Row() {
                CategoryIconView({
                  icon: AppIcons.account(a.id),
                  bgColor: AppIcons.categoryBg(idx),
                  iconSize: 42
                })
                Text(a.name)
                  .fontSize(15)
                  .fontColor(AppColors.textMain)
                  .margin({ left: 12 })
                  .layoutWeight(1)
                Text(FormatUtil.money(this.balanceOf(a)))
                  .fontSize(15)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.balanceOf(a) >= 0 ? AppColors.textMain : AppColors.expense)
              }
              .width('100%')
              .padding({ top: 12, bottom: 12 })
              if (idx < this.accounts.length - 1) {
                Divider().color(AppColors.divider)
              }
            }, (a: Account) => a.id)
          }
          .width('100%')
          .padding({ left: 12, right: 12 })
          .borderRadius(16)
          .backgroundColor(AppColors.card)

          Text('余额按该账户收支计算')
            .fontSize(12)
            .fontColor(AppColors.textSub)
            .margin({ top: 8 })
            .width('100%')

          Row() {
            TextInput({ text: $$this.newName, placeholder: '账户名（1-10字）' })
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
                this.addAccount();
              })
          }
          .width('100%')
          .margin({ top: 16 })

          if (this.transfers.length > 0) {
            Text('转账记录')
              .fontSize(13)
              .fontColor(AppColors.textSub)
              .width('100%')
              .margin({ top: 22, bottom: 8 })
            Column() {
              ForEach([...this.transfers].reverse(), (t: Transfer) => {
                Row() {
                  Column() {
                    Text(`${this.accountName(t.fromAccountId)} → ${this.accountName(t.toAccountId)}`)
                      .fontSize(14)
                      .fontColor(AppColors.textMain)
                    Text(t.date + (t.remark === '' ? '' : ` · ${t.remark}`))
                      .fontSize(11)
                      .fontColor(AppColors.textSub)
                      .margin({ top: 3 })
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Start)
                  Text(FormatUtil.money(t.amount))
                    .fontSize(14)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(AppColors.textSub)
                }
                .width('100%')
                .padding({ top: 10, bottom: 10 })
                Divider().color(AppColors.divider)
              }, (t: Transfer) => t.id)
            }
            .width('100%')
            .padding({ left: 12, right: 12 })
            .borderRadius(12)
            .backgroundColor(AppColors.card)
          }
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
