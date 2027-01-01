import { router, common } from '@kit.ArkUI';
import { BackupUtil } from '../utils/BackupUtil';
import { promptAction } from '@kit.ArkUI';
import { Bill } from '../model/Bill';
import { BillRepository } from '../database/BillRepository';
import { Category } from '../model/Category';
import { AppColors, PageUrl, StoreKey } from '../common/Constants';
import { DateUtil } from '../utils/DateUtil';
import { FormatUtil } from '../utils/FormatUtil';
import { EventBus } from '../common/EventBus';
import { NetUtil } from '../utils/NetUtil';
import { SummaryCard } from '../components/SummaryCard';
import { EmptyView } from '../components/EmptyView';
import { BillItemView } from '../components/BillItemView';
import { ChartBarView } from '../components/ChartBarView';
import { Statistics, MonthTrend } from '../model/Statistics';
import { CategoryShareView } from '../components/CategoryShareView';

@Entry
@Component
struct Index {
  @StorageLink(StoreKey.bills) bills: Bill[] = [];
  @StorageLink(StoreKey.categories) categories: Category[] = [];
  @State currentMonth: string = DateUtil.getThisMonth();
  @State activeTab: number = 0;
  @StorageProp('currentBreakpoint') breakpoint: string = 'sm';
  @State searchText: string = '';
  @StorageLink(StoreKey.monthBudget) monthBudget: number = 0;
  @State budgetTip: string = '';
  @State quote: string = '加载中…';
  @State localQuote: string = '把每天的收支记下来，月底心里有数。';
  @State quoteError: string = '';

  aboutToAppear(): void {
    EventBus.onBudgetExceed((msg: string) => {
      this.budgetTip = msg;
    });
    this.loadQuote();
  }

  private loadQuote(): void {
    this.quote = '加载中…';
    this.quoteError = '';
    NetUtil.fetchQuote().then((q: string) => {
      this.quote = q;
    }).catch((e: string) => {
      this.quoteError = e;
      this.quote = this.localQuote;
    });
  }

  private monthBills(): Bill[] {
    let list = this.bills.filter(b => b.date.startsWith(this.currentMonth));
    let kw = this.searchText.trim();
    if (kw !== '') {
      list = list.filter(b => b.remark.includes(kw) || this.categoryName(b).includes(kw));
    }
    return list;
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

  private confirmDelete(id: string): void {
    AlertDialog.show({
      title: '删除这笔记录？',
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
        }
      }
    });
  }

  build() {
    Column() {
      Column() {
        Text('每日一言')
          .fontSize(11)
          .fontColor(AppColors.textSub)
        Text(this.quote)
          .fontSize(13)
          .fontColor(AppColors.textMain)
          .maxLines(2)
          .margin({ top: 6 })
          .width('100%')
      }
      .width('100%')
      .padding(12)
      .borderRadius(12)
      .backgroundColor(AppColors.card)
      .border({ width: 1, color: AppColors.divider })
      .margin({ left: 16, right: 16, top: 8 })
      Tabs({ barPosition: BarPosition.End }) {
        TabContent() {
          this.detailPage()
        }.tabBar('明细')
        TabContent() {
          this.statsPage()
        }.tabBar('统计')
        TabContent() {
          this.minePage()
        }.tabBar('我的')
      }
      .width('100%')
      .layoutWeight(1)
      Stack({ alignContent: Alignment.BottomEnd }) {
        Button('+ 记一笔')
          .height(46)
          .padding({ left: 18, right: 18 })
          .backgroundColor(AppColors.primary)
          .fontColor(Color.White)
          .margin(16)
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

  @Builder
  detailPage() {
    Column() {
      Row() {
        Text('记账本')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.textMain)
        Blank()
        Text('<')
          .fontSize(18)
          .fontColor(AppColors.primary)
          .padding(8)
          .onClick(() => {
            this.currentMonth = DateUtil.shiftMonth(this.currentMonth, -1);
          })
        Text(DateUtil.monthTitle(this.currentMonth))
          .fontSize(13)
          .fontColor(AppColors.textSub)
        Text('>')
          .fontSize(18)
          .fontColor(AppColors.primary)
          .padding(8)
          .onClick(() => {
            this.currentMonth = DateUtil.shiftMonth(this.currentMonth, 1);
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 10 })
      if (this.budgetTip !== '') {
        Row() {
          Text(this.budgetTip)
            .fontSize(12)
            .fontColor(AppColors.expense)
          Blank()
          Text('×')
            .fontSize(16)
            .onClick(() => {
              this.budgetTip = '';
            })
        }
        .width('100%')
        .padding(10)
        .margin({ left: 16, right: 16 })
        .backgroundColor(AppColors.card)
        .borderRadius(10)
      }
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
              }.layoutWeight(1).alignItems(HorizontalAlign.Start)
              Column() {
                Text('支出')
                  .fontSize(11)
                  .fontColor(AppColors.textSub)
                Text(FormatUtil.money(this.monthExpense()))
                  .fontSize(17)
                  .fontColor(AppColors.expense)
                  .margin({ top: 4 })
              }.layoutWeight(1).alignItems(HorizontalAlign.Start)
              Column() {
                Text('结余')
                  .fontSize(11)
                  .fontColor(AppColors.textSub)
                Text(FormatUtil.money(this.monthIncome() - this.monthExpense()))
                  .fontSize(17)
                  .fontColor(AppColors.primary)
                  .margin({ top: 4 })
              }.layoutWeight(1).alignItems(HorizontalAlign.Start)
            }.width('100%').margin({ top: 10 })
          }
          SummaryCard({ title: '本月预算' }) {
            Row() {
              Text(this.monthBudget > 0 ? `${this.monthExpense().toFixed(2)} / ¥${this.monthBudget.toFixed(2)}` : '还没设预算')
                .fontSize(13)
                .fontColor(AppColors.textMain)
              Blank()
              Text('去设置 >')
                .fontSize(12)
                .fontColor(AppColors.primary)
                .onClick(() => {
                  router.pushUrl({ url: PageUrl.budget });
                })
            }.width('100%')
            if (this.monthBudget > 0) {
              Progress({ value: this.monthExpense(), total: this.monthBudget, type: ProgressType.Linear })
                .width('100%')
                .margin({ top: 10 })
                .color(this.monthExpense() > this.monthBudget ? AppColors.expense : AppColors.primary)
            }
          }
          Row() {
            TextInput({ text: this.searchText, placeholder: '搜索备注或分类' })
              .height(40)
              .layoutWeight(1)
              .backgroundColor(AppColors.card)
              .borderRadius(10)
            if (this.searchText !== '') {
              Text('×')
                .fontSize(18)
                .fontColor(AppColors.textSub)
                .padding({ left: 10 })
                .onClick(() => {
                  this.searchText = '';
                })
            }
          }.width('100%').padding({ left: 16, right: 16, top: 12 })
          Row() {
            Text('本月账单')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.textMain)
            Blank()
            Text(`${this.monthBills().length} 笔`)
              .fontSize(12)
              .fontColor(AppColors.textSub)
          }.width('100%').padding({ left: 16, right: 16, top: 14, bottom: 10 })
          if (this.monthBills().length === 0) {
            EmptyView({ text: '没有匹配的记录' })
          } else {
            Column() {
              ForEach(this.monthBills(), (b: Bill) => {
                BillItemView({
                  bill: b,
                  categoryName: this.categoryName(b),
                  onDelete: () => {
                    this.confirmDelete(b.id);
                  }
                  onEdit: () => {
                    router.pushUrl({ url: PageUrl.addBill, params: { billId: b.id } });
                  }
                })
                .margin({ bottom: 8 })
              }, (b: Bill) => b.id)
            }.width('100%').padding({ left: 16, right: 16 })
          }
        }.width('100%').padding({ bottom: 90 })
      }.scrollBar(BarState.Off).width('100%').layoutWeight(1)
    }.width('100%').height('100%')
  }

  @Builder
  statsPage() {
    Scroll() {
      Column() {
        SummaryCard({ title: '近6个月收支趋势' }) {
          ChartBarView({ trend: Statistics.getMonthlyTrend(this.bills, 6) })
        }
        SummaryCard({ title: `${DateUtil.monthTitle(this.currentMonth)}支出分类占比` }) {
          CategoryShareView({ summaries: Statistics.getCategorySummary(this.bills, this.currentMonth, this.categories) })
        }
      }.width('100%').padding({ bottom: 30 })
    }.scrollBar(BarState.Off).width('100%').height('100%')
  }

  @Builder
  minePage() {
    Column() {
      Row() {
        Text('我的')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.textMain)
      }.width('100%').padding({ left: 16, right: 16, top: 14, bottom: 10 })
      Scroll() {
        Column() {
          this.menuItem('预算管理', PageUrl.budget)
          this.menuItem('日历账单', PageUrl.calendar)
          this.menuItem('固定账单', PageUrl.regular)
          this.menuItem('分类管理', PageUrl.category)
          this.menuItem('账户管理', PageUrl.account)
          this.menuItem('账户转账', PageUrl.transfer)
          this.menuItem('数据备份', 'backup')
          this.menuItem('导出 CSV', 'csv')
          this.menuItem('关于', PageUrl.about)
        }.width('100%')
      }.scrollBar(BarState.Off).width('100%').layoutWeight(1)
    }.width('100%').height('100%')
  }

  private exportBackup(): void {
    let ctx: common.Context | undefined = this.getUIContext().getHostContext();
    if (ctx === undefined) {
      return;
    }
    BackupUtil.exportBackup(JSON.stringify(this.bills), ctx).then(() => {
      this.getUIContext().getPromptAction().showToast({ message: '备份导出成功' });
    }).catch(() => {
      this.getUIContext().getPromptAction().showToast({ message: '备份导出失败' });
    });
  }
  private exportCsv(): void {
    let ctx: common.Context | undefined = this.getUIContext().getHostContext();
    if (ctx === undefined) {
      return;
    }
    BackupUtil.exportBackup(BackupUtil.buildCsv(this.bills, this.categories), ctx).then(() => {
      this.getUIContext().getPromptAction().showToast({ message: 'CSV 导出成功' });
    }).catch(() => {
      this.getUIContext().getPromptAction().showToast({ message: 'CSV 导出失败' });
    });
  }

  @Builder
  menuItem(label: string, url: string) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor(AppColors.textMain)
      Blank()
      Text('>')
        .fontSize(14)
        .fontColor(AppColors.textSub)
    }
    .width('100%')
    .padding({ left: 18, right: 18, top: 14, bottom: 14 })
    .backgroundColor(AppColors.card)
    .borderRadius(10)
    .margin({ left: 16, right: 16, bottom: 8 })
    .onClick(() => {
      if (url === 'backup') {
        this.exportBackup();
      } else if (url === 'csv') {
        this.exportCsv();
      } else if (url !== '') {
        router.pushUrl({ url: url });
      }
    })
  }
}
