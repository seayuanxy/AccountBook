import { router } from '@kit.ArkUI';
import { Account } from '../model/Account';
import { Transfer } from '../model/Transfer';
import { BillRepository } from '../database/BillRepository';
import { DateUtil } from '../utils/DateUtil';
import { Validator } from '../utils/Validator';
import { AppColors, StoreKey } from '../common/Constants';
import { AppBar } from '../components/AppBar';

@Entry
@Component
struct TransferPage {
  @StorageLink(StoreKey.accounts) accounts: Account[] = [];
  @StorageLink(StoreKey.transfers) transfers: Transfer[] = [];
  @State fromIndex: number = 0;
  @State toIndex: number = 1;
  @State amountText: string = '100';
  @State remarkText: string = '';

  private accountOptions(): SelectOption[] {
    return this.accounts.map(a => {
      let opt: SelectOption = { value: a.name };
      return opt;
    });
  }

  private showToast(msg: string): void {
    this.getUIContext().getPromptAction().showToast({ message: msg });
  }

  private async save(): Promise<void> {
    if (this.accounts.length < 2) {
      this.showToast('至少需要两个账户');
      return;
    }
    if (this.fromIndex === this.toIndex) {
      this.showToast('转出和转入不能是同一个账户');
      return;
    }
    if (!Validator.isPositiveAmount(this.amountText)) {
      this.showToast('请输入正确的金额');
      return;
    }
    if (!Validator.isValidRemark(this.remarkText)) {
      this.showToast('备注最多 30 个字');
      return;
    }
    let from = this.accounts[this.fromIndex];
    let to = this.accounts[this.toIndex];
    let item = new Transfer(Date.now().toString(), from.id, to.id, Number(this.amountText),
      DateUtil.getToday(), this.remarkText.trim(), Date.now());
    this.transfers = [...this.transfers, item];
    await BillRepository.saveTransfers(this.transfers);
    this.showToast('转账成功');
    router.back();
  }

  build() {
    Column() {
      AppBar({ title: '账户转账', onBack: () => { router.back(); } })

      Scroll() {
        Column() {
          Text('转出账户')
            .fontSize(13)
            .fontColor(AppColors.textSub)
            .width('100%')
            .margin({ top: 12 })
          Select(this.accountOptions())
            .selected(this.fromIndex)
            .value(this.accountOptions()[this.fromIndex]?.value ?? '')
            .width('100%')
            .height(46)
            .onSelect((index: number) => {
              this.fromIndex = index;
            })

          Text('转入账户')
            .fontSize(13)
            .fontColor(AppColors.textSub)
            .width('100%')
            .margin({ top: 18 })
          Select(this.accountOptions())
            .selected(this.toIndex)
            .value(this.accountOptions()[this.toIndex]?.value ?? '')
            .width('100%')
            .height(46)
            .onSelect((index: number) => {
              this.toIndex = index;
            })

          Text('金额（元）')
            .fontSize(13)
            .fontColor(AppColors.textSub)
            .width('100%')
            .margin({ top: 18 })
          TextInput({ text: $$this.amountText, placeholder: '0.00' })
            .type(InputType.NUMBER_DECIMAL)
            .height(48)
            .fontSize(18)
            .onFocus(() => {
              if (this.amountText === '100') {
                this.amountText = '';
              }
            })

          Text('备注')
            .fontSize(13)
            .fontColor(AppColors.textSub)
            .width('100%')
            .margin({ top: 18 })
          TextInput({ text: $$this.remarkText, placeholder: '选填' })
            .height(46)
            .fontSize(15)

          Button('确认转账')
            .width('100%')
            .height(46)
            .fontSize(16)
            .backgroundColor(AppColors.primary)
            .fontColor(Color.White)
            .margin({ top: 26 })
            .onClick(() => {
              this.save();
            })
        }
        .padding({ left: 16, right: 16, top: 8, bottom: 24 })
      }
      .scrollBar(BarState.Auto)
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.bg)
  }
}
