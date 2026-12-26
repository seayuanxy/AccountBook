import { router } from '@kit.ArkUI';
import { Bill } from '../model/Bill';
import { Category } from '../model/Category';
import { BillRepository } from '../database/BillRepository';
import { DateUtil } from '../utils/DateUtil';
import { AppColors, PageUrl, StoreKey } from '../common/Constants';
import { EmptyView } from '../components/EmptyView';
import { BillItemView } from '../components/BillItemView';

interface DayCell {
  day: number;
  date: string;
  expense: number;
  income: number;
}

@Entry
@Component
struct CalendarPage {
  @StorageLink(StoreKey.bills) bills: Bill[] = [];
  @StorageLink(StoreKey.categories) categories: Category[] = [];
  @State month: string = DateUtil.getThisMonth();
  @State selectedDate: string = DateUtil.getToday();

  private cells(): DayCell[] {
    let list: DayCell[] = [];
    let blanks = (DateUtil.firstWeekday(this.month) + 6) % 7;
    for (let i = 0; i < blanks; i++) {
      list.push({ day: 0, date: '', expense: 0, income: 0 });
    }
    let days = DateUtil.daysInMonth(this.month);
    for (let d = 1; d <= days; d++) {
      let date = DateUtil.dateOfMonth(this.month, d);
      let dayBills = this.bills.filter(b => b.date === date);
      let expense = 0;
      let income = 0;
      dayBills.forEach(b => {
        if (b.type === 0) {
          expense += b.amount;
        } else {
          income += b.amount;
        }
      });
      list.push({ day: d, date: date, expense: expense, income: income });
    }
    return list;
  }

  private dayBills(): Bill[] {
    return this.bills.filter(b => b.date === this.selectedDate);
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
        Text('日历账单')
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
            Text('<')
              .fontSize(18)
              .fontColor(AppColors.primary)
              .padding(8)
              .onClick(() => {
                this.month = DateUtil.shiftMonth(this.month, -1);
              })
            Text(DateUtil.monthTitle(this.month))
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.textMain)
              .layoutWeight(1)
              .textAlign(TextAlign.Center)
            Text('>')
              .fontSize(18)
              .fontColor(AppColors.primary)
              .padding(8)
              .onClick(() => {
                this.month = DateUtil.shiftMonth(this.month, 1);
              })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 10 })

          Grid() {
            ForEach(this.cells(), (cell: DayCell) => {
              GridItem() {
                Column() {
                  Text(cell.day === 0 ? '' : cell.day.toString())
                    .fontSize(12)
                    .fontColor(AppColors.textMain)
                  if (cell.expense > 0) {
                    Text(`-${Math.round(cell.expense).toString()}`)
                      .fontSize(10)
                      .fontColor(AppColors.expense)
                  }
                  if (cell.income > 0) {
                    Text(`+${Math.round(cell.income).toString()}`)
                      .fontSize(10)
                      .fontColor(AppColors.income)
                  }
                }
                .width('100%')
                .height(62)
                .justifyContent(FlexAlign.Center)
                .borderRadius(8)
                .backgroundColor(this.selectedDate === cell.date ? AppColors.primaryLight : AppColors.card)
                .onClick(() => {
                  if (cell.date !== '') {
                    this.selectedDate = cell.date;
                  }
                })
              }
            }, (cell: DayCell) => cell.day === 0 ? `blank_${Math.random()}` : cell.date)
          }
          .columnsTemplate('1fr 1fr 1fr 1fr 1fr 1fr 1fr')
          .rowsGap(4)
          .columnsGap(4)
          .width('100%')
          .padding({ left: 12, right: 12, top: 8 })

          Row() {
            Text(this.selectedDate)
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.textMain)
            Blank()
            Button('补记')
              .fontSize(12)
              .height(32)
              .backgroundColor(AppColors.primary)
              .onClick(() => {
                router.pushUrl({ url: PageUrl.addBill, params: { date: this.selectedDate } });
              })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 16, bottom: 8 })

          if (this.dayBills().length === 0) {
            EmptyView({ text: '这天没记账' })
          } else {
            Column() {
              ForEach(this.dayBills(), (b: Bill) => {
                BillItemView({
                  bill: b,
                  categoryName: BillRepository.getCategory(this.categories, b.categoryId).name
                }).margin({ bottom: 8 })
              }, (b: Bill) => b.id)
            }
            .width('100%')
            .padding({ left: 16, right: 16 })
          }
        }
        .width('100%')
        .padding({ bottom: 30 })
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
