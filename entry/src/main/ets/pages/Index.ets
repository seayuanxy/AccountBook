import { router } from '@kit.ArkUI';
import { Bill } from '../model/Bill';
import { Category } from '../model/Category';
import { AppColors, PageUrl, StoreKey } from '../common/Constants';
import { DateUtil } from '../utils/DateUtil';
import { FormatUtil } from '../utils/FormatUtil';
import { SummaryCard } from '../components/SummaryCard';
import { EmptyView } from '../components/EmptyView';
import { BillItemView } from '../components/BillItemView';

@Entry
@Component
struct Index {
  @StorageLink(StoreKey.bills) bills: Bill[] = [];
  @StorageLink(StoreKey.categories) categories: Category[] = [];
  @State currentMonth: string = DateUtil.getThisMonth();

  private monthBills(): Bill[] {
    return this.bills.filter(b => b.date.startsWith(this.currentMonth));
  }

  private monthIncome(): number {
    return this.monthBills().filter(b => b.type === 1).reduce((sum, b) => sum + b.amount, 0);
  }

  private monthExpense(): number {
    return this.monthBills().filter(b => b.type === 0).reduce((sum, b) => sum + b.amount, 0);
  }

  private categoryName(b: Bill): string {
    let cat = this.categories.find(c => c.id === b.categoryId);
    return cat === undefined ? '其他' : cat.name;
  }

  build() {
    Column() {
      Row() {
        Text('记账本')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.textMain)
        Blank()
        Text(DateUtil.monthTitle(this.currentMonth))
          .fontSize(13)
          .fontColor(AppColors.textSub)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 10 })

      Scroll() {
        Column() {
          SummaryCard({ title: `${DateUtil.monthTitle(this.currentMonth)}收支概览` }) {
            Row() {
              Column() {
                Text('收入')
                  .fontSize(11)
                  .fontColor(AppColors.textSub)
                Text(FormatUtil.money(this.monthIncome()))
                  .fontSize(17)
                  .fontColor(AppColors.income)
                  .margin({ top: 4 })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)

              Column() {
                Text('支出')
                  .fontSize(11)
                  .fontColor(AppColors.textSub)
                Text(FormatUtil.money(this.monthExpense()))
                  .fontSize(17)
                  .fontColor(AppColors.expense)
                  .margin({ top: 4 })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)

              Column() {
                Text('结余')
                  .fontSize(11)
                  .fontColor(AppColors.textSub)
                Text(FormatUtil.money(this.monthIncome() - this.monthExpense()))
                  .fontSize(17)
                  .fontColor(AppColors.primary)
                  .margin({ top: 4 })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%')
            .margin({ top: 10 })
          }

          Row() {
            Text('本月账单')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.textMain)
            Blank()
            Text(`${this.monthBills().length} 笔`)
              .fontSize(12)
              .fontColor(AppColors.textSub)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 16, bottom: 10 })

          if (this.monthBills().length === 0) {
            EmptyView({ text: '这个月还是空的' })
          } else {
            Column() {
              ForEach(this.monthBills(), (b: Bill) => {
                BillItemView({ bill: b, categoryName: this.categoryName(b) })
                  .margin({ bottom: 8 })
              }, (b: Bill) => b.id)
            }
            .width('100%')
            .padding({ left: 16, right: 16 })
          }
        }
        .width('100%')
        .padding({ bottom: 90 })
      }
      .scrollBar(BarState.Off)
      .width('100%')
      .layoutWeight(1)

      Stack({ alignContent: Alignment.BottomEnd }) {
        Button('+ 记一笔')
          .height(48)
          .backgroundColor(AppColors.primary)
          .fontColor(Color.White)
          .borderRadius(24)
          .margin({ right: 18, bottom: 24 })
          .onClick(() => {
            router.pushUrl({ url: PageUrl.addBill });
          })
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.bg)
  }
}
