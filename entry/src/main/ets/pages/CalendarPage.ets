import { router } from '@kit.ArkUI';
import { Bill } from '../model/Bill';
import { Category } from '../model/Category';
import { Statistics } from '../model/Statistics';
import { BillRepository } from '../database/BillRepository';
import { DateUtil } from '../utils/DateUtil';
import { FormatUtil } from '../utils/FormatUtil';
import { AppColors, PageUrl, StoreKey } from '../common/Constants';
import { AppIcons } from '../common/AppIcons';
import { AppBar } from '../components/AppBar';
import { BillItemView } from '../components/BillItemView';
import { EmptyView } from '../components/EmptyView';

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
  @State currentMonth: string = DateUtil.getThisMonth();
  @State selectedDay: string = DateUtil.getToday();

  private cells(): DayCell[] {
    let result: DayCell[] = [];
    let blanks = (DateUtil.firstWeekday(this.currentMonth) + 6) % 7;
    for (let i = 0; i < blanks; i++) {
      result.push({ day: 0, date: '', expense: 0, income: 0 });
    }
    let total = DateUtil.daysInMonth(this.currentMonth);
    for (let day = 1; day <= total; day++) {
      let date = DateUtil.dateOfMonth(this.currentMonth, day);
      let dayBills = Statistics.getDayBills(this.bills, date);
      result.push({
        day: day,
        date: date,
        expense: Statistics.sumByType(dayBills, 0),
        income: Statistics.sumByType(dayBills, 1)
      });
    }
    return result;
  }

  private dayBills(): Bill[] {
    return Statistics.getDayBills(this.bills, this.selectedDay);
  }

  private monthExpense(): number {
    return Statistics.getMonthTotal(this.bills, this.currentMonth, 0);
  }

  private monthIncome(): number {
    return Statistics.getMonthTotal(this.bills, this.currentMonth, 1);
  }

  private confirmDelete(id: string): void {
    AlertDialog.show({
      message: '删除这笔记录？',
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
          this.bills = this.bills.filter(b => b.id !== id);
          BillRepository.saveBills(this.bills);
          this.getUIContext().getPromptAction().showToast({ message: '已删除' });
        }
      }
    });
  }

  build() {
    Column() {
      AppBar({ title: '日历账单', onBack: () => { router.back(); } })

      Scroll() {
        Column() {
          Row() {
            Column() {
              Image($r('app.media.ic_arrow_left_line'))
                .width(16)
                .height(16)
            }
            .width(32)
            .height(32)
            .borderRadius(16)
            .backgroundColor(AppColors.card)
            .border({ width: 1, color: AppColors.divider })
            .justifyContent(FlexAlign.Center)
            .onClick(() => {
              this.currentMonth = DateUtil.shiftMonth(this.currentMonth, -1);
            })
            Text(DateUtil.monthTitle(this.currentMonth))
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.textMain)
              .margin({ left: 12, right: 12 })
            Column() {
              Image($r('app.media.ic_arrow_right_line'))
                .width(16)
                .height(16)
            }
            .width(32)
            .height(32)
            .borderRadius(16)
            .backgroundColor(AppColors.card)
            .border({ width: 1, color: AppColors.divider })
            .justifyContent(FlexAlign.Center)
            .onClick(() => {
              this.currentMonth = DateUtil.shiftMonth(this.currentMonth, 1);
            })
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .margin({ top: 12 })

          Row() {
            Text(`支出 ${FormatUtil.money(this.monthExpense())}    收入 ${FormatUtil.money(this.monthIncome())}`)
              .fontSize(12)
              .fontColor(AppColors.textSub)
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .margin({ top: 10 })

          Row() {
            ForEach(['一', '二', '三', '四', '五', '六', '日'], (label: string) => {
              Text(label)
                .fontSize(12)
                .fontColor(AppColors.textSub)
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
            }, (label: string) => label)
          }
          .width('100%')
          .padding({ left: 10, right: 10, top: 14, bottom: 6 })

          Grid() {
            ForEach(this.cells(), (cell: DayCell) => {
              GridItem() {
                if (cell.day === 0) {
                  Column().width('100%').height(64)
                } else {
                  Column() {
                    Text(cell.day.toString())
                      .fontSize(13)
                      .fontColor(cell.date === this.selectedDay ? Color.White : AppColors.textMain)
                      .fontWeight(cell.date === this.selectedDay ? FontWeight.Bold : FontWeight.Normal)
                    if (cell.expense > 0) {
                      Text(`-${(Math.round(cell.expense * 100) / 100).toString()}`)
                        .fontSize(10)
                        .fontColor(cell.date === this.selectedDay ? Color.White : AppColors.expense)
                        .margin({ top: 3 })
                    }
                    if (cell.income > 0) {
                      Text(`+${(Math.round(cell.income * 100) / 100).toString()}`)
                        .fontSize(10)
                        .fontColor(cell.date === this.selectedDay ? Color.White : AppColors.income)
                        .margin({ top: 2 })
                    }
                  }
                  .width('100%')
                  .height(64)
                  .justifyContent(FlexAlign.Center)
                  .borderRadius(8)
                  .backgroundColor(cell.date === this.selectedDay ? AppColors.primary :
                    (cell.expense > 0 || cell.income > 0 ? AppColors.primaryLight : AppColors.card))
                  .onClick(() => {
                    this.selectedDay = cell.date;
                  })
                }
              }
            }, (cell: DayCell, index: number) => cell.day === 0 ? `blank_${index}` : cell.date)
          }
          .columnsTemplate('1fr 1fr 1fr 1fr 1fr 1fr 1fr')
          .columnsGap(4)
          .rowsGap(4)
          .width('100%')
          .padding({ left: 10, right: 10 })
          .margin({ top: 4 })

          Row() {
            Text(this.selectedDay)
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.textMain)
            Blank()
            Button('记一笔')
              .height(32)
              .fontSize(12)
              .backgroundColor(AppColors.primaryLight)
              .fontColor(AppColors.primary)
              .onClick(() => {
                router.pushUrl({ url: PageUrl.addBill, params: { date: this.selectedDay } });
              })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 18, bottom: 10 })

          if (this.dayBills().length === 0) {
            EmptyView({ text: '这天没记账' })
          } else {
            Column() {
              ForEach(this.dayBills(), (b: Bill) => {
                BillItemView({
                  bill: b,
                  categoryName: BillRepository.getCategory(this.categories, b.categoryId).name,
                  categoryIcon: AppIcons.category(b.categoryId),
                  iconBg: AppIcons.categoryBgById(b.categoryId),
                  onDelete: () => {
                    this.confirmDelete(b.id);
                  },
                  onEdit: () => {
                    router.pushUrl({ url: PageUrl.addBill, params: { billId: b.id } });
                  }
                })
                Divider().color(AppColors.divider).margin({ left: 56 })
              }, (b: Bill) => `${b.id}_${b.createTime}`)
            }
            .padding({ left: 16, right: 16 })
            .borderRadius(16)
            .backgroundColor(AppColors.card)
            .margin({ left: 16, right: 16 })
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
