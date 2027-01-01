import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Bill } from '../model/Bill';
import { Category } from '../model/Category';
import { Account } from '../model/Account';
import { Statistics, MonthTrend, CategorySummary } from '../model/Statistics';
import { BillRepository } from '../database/BillRepository';
import { DateUtil } from '../utils/DateUtil';
import { FormatUtil } from '../utils/FormatUtil';
import { BackupUtil } from '../utils/BackupUtil';
import { NetUtil } from '../utils/NetUtil';
import { AppColors, PageUrl, StoreKey } from '../common/Constants';
import { AppIcons } from '../common/AppIcons';
import { EventBus } from '../common/EventBus';
import { BillItemView } from '../components/BillItemView';
import { ChartBarView } from '../components/ChartBarView';
import { CategoryShareView } from '../components/CategoryShareView';
import { EmptyView } from '../components/EmptyView';
import { SummaryCard } from '../components/SummaryCard';
import { MenuRowView } from '../components/MenuRowView';

@Entry
@Component
struct Index {
  @StorageLink(StoreKey.bills) bills: Bill[] = [];
  @StorageLink(StoreKey.categories) categories: Category[] = [];
  @StorageLink(StoreKey.accounts) accounts: Account[] = [];
  @StorageLink(StoreKey.monthBudget) monthBudget: number = 0;
  @State currentMonth: string = DateUtil.getThisMonth();
  @State budgetTip: string = '';
  @State searchText: string = '';
  @State activeTab: number = 0;
  @StorageProp('currentBreakpoint') breakpoint: string = 'sm';
  @State quote: string = '加载中…';
  @State quoteError: string = '';

  aboutToAppear(): void {
    this.searchText = '';
    EventBus.onBudgetExceed((msg: string) => {
      this.budgetTip = msg;
    });
    this.loadQuote();
  }

  private loadQuote(): void {
    this.quoteError = '';
    this.quote = '加载中…';
    NetUtil.fetchQuote().then((q: string) => {
      this.quote = q;
    }).catch((e: string) => {
      this.quote = '量入为出，收支有度。';
      this.quoteError = e;
    });
  }

  aboutToDisappear(): void {
    EventBus.offBudgetExceed();
  }

  private monthBills(): Bill[] {
    return Statistics.getMonthBills(this.bills, this.currentMonth);
  }

  private visibleBills(): Bill[] {
    let list = this.monthBills();
    let key = this.searchText.trim();
    if (key === '') {
      return list;
    }
    return list.filter(b => {
      let cat = BillRepository.getCategory(this.categories, b.categoryId);
      return b.remark.includes(key) || cat.name.includes(key);
    });
  }

  private monthExpense(): number {
    return Statistics.sumByType(this.monthBills(), 0);
  }

  private monthIncome(): number {
    return Statistics.sumByType(this.monthBills(), 1);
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
        action: async () => {
          this.bills = this.bills.filter(b => b.id !== id);
          await BillRepository.saveBills(this.bills);
          this.getUIContext().getPromptAction().showToast({ message: '已删除' });
        }
      }
    });
  }

  private exportBackup(): void {
    let ctx: common.Context | undefined = this.getUIContext().getHostContext();
    if (ctx === undefined) {
      return;
    }
    let content = JSON.stringify(this.bills);
    BackupUtil.exportBackup(content, ctx).then(() => {
      this.getUIContext().getPromptAction().showToast({ message: 'JSON 备份已导出' });
    }).catch(() => {
      this.getUIContext().getPromptAction().showToast({ message: '导出失败' });
    });
  }

  private exportCsv(): void {
    let ctx: common.Context | undefined = this.getUIContext().getHostContext();
    if (ctx === undefined) {
      return;
    }
    let content = BackupUtil.buildCsv(this.bills, this.categories);
    BackupUtil.exportBackup(content, ctx, `accountbook_${DateUtil.getToday()}.csv`).then(() => {
      this.getUIContext().getPromptAction().showToast({ message: 'CSV 表格已导出' });
    }).catch(() => {
      this.getUIContext().getPromptAction().showToast({ message: '导出失败' });
    });
  }

  private importBackup(): void {
    let ctx: common.Context | undefined = this.getUIContext().getHostContext();
    if (ctx === undefined) {
      return;
    }
    BackupUtil.importBackup(ctx).then((content: string) => {
      let list: Bill[] = JSON.parse(content) as Bill[];
      if (!Array.isArray(list)) {
        throw new Error('bad format');
      }
      AlertDialog.show({
        message: `导入会覆盖当前 ${list.length} 笔记录，继续？`,
        autoCancel: true,
        alignment: DialogAlignment.Center,
        primaryButton: {
          value: '取消',
          action: () => {}
        },
        secondaryButton: {
          value: '导入',
          fontColor: AppColors.primary,
          action: () => {
            this.bills = list;
            BillRepository.saveBills(this.bills);
            this.getUIContext().getPromptAction().showToast({ message: '导入成功' });
          }
        }
      });
    }).catch(() => {
      this.getUIContext().getPromptAction().showToast({ message: '导入取消或文件格式不正确' });
    });
  }

  build() {
    Tabs({ barPosition: BarPosition.End }) {
      TabContent() {
        this.detailPage()
      }
      .tabBar(this.tabBar($r('app.media.ic_file_list_2_line'), $r('app.media.ic_file_list_2_fill_p'), '明细', 0))

      TabContent() {
        this.statsPage()
      }
      .tabBar(this.tabBar($r('app.media.ic_bar_chart_box_line'), $r('app.media.ic_bar_chart_box_fill_p'), '统计', 1))

      TabContent() {
        this.minePage()
      }
      .tabBar(this.tabBar($r('app.media.ic_user_3_line'), $r('app.media.ic_user_3_fill_p'), '我的', 2))
    }
    .onChange((index: number) => {
      this.activeTab = index;
    })
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.bg)
  }

  @Builder
  tabBar(iconLine: Resource, iconFill: Resource, label: string, index: number) {
    Column() {
      Image(this.activeTab === index ? iconFill : iconLine)
        .width(22)
        .height(22)
      Text(label)
        .fontSize(11)
        .fontColor(this.activeTab === index ? AppColors.primary : AppColors.textSub)
        .margin({ top: 3 })
    }
    .width('100%')
    .padding({ top: 6, bottom: 4 })
  }

  private budgetRatio(): number {
    return this.monthBudget > 0 ? this.monthExpense() / this.monthBudget : 0;
  }

  private budgetColor(): string {
    if (this.budgetRatio() > 1) {
      return AppColors.expense;
    }
    if (this.budgetRatio() >= 0.8) {
      return AppColors.warn;
    }
    return AppColors.primary;
  }

  @Builder
  quoteCard() {
    Column() {
      Row() {
        Image($r('app.media.ic_book_open_line'))
          .width(16)
          .height(16)
        Text('每日一言')
          .fontSize(12)
          .fontColor(AppColors.textSub)
          .margin({ left: 6 })
        Blank()
        Image($r('app.media.ic_repeat_line'))
          .width(16)
          .height(16)
          .onClick(() => {
            this.loadQuote();
          })
      }
      .width('100%')
      Text(this.quote)
        .fontSize(13)
        .fontColor(AppColors.textMain)
        .lineHeight(20)
        .maxLines(2)
        .height(42)
        .margin({ top: 6 })
        .width('100%')
      Text(this.quoteError)
        .fontSize(10)
        .fontColor(AppColors.textSub)
        .height(14)
        .width('100%')
    }
    .width('100%')
    .height(100)
    .padding({ left: 14, right: 14, top: 12, bottom: 10 })
    .borderRadius(12)
    .backgroundColor(AppColors.card)
    .border({ width: 1, color: AppColors.divider })
    .margin({ left: 16, right: 16, top: 12 })
  }

  @Builder
  heroCard() {
    Column() {
      Row() {
        Text('记账本')
          .fontSize(13)
          .fontColor(AppColors.heroText)
        Blank()
        Column() {
          Image($r('app.media.ic_arrow_left_line_w'))
            .width(16)
            .height(16)
        }
        .width(28)
        .height(28)
        .borderRadius(14)
        .backgroundColor('#2F6D5F')
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.currentMonth = DateUtil.shiftMonth(this.currentMonth, -1);
        })
        Text(DateUtil.monthTitle(this.currentMonth))
          .fontSize(13)
          .fontColor(Color.White)
          .margin({ left: 8, right: 8 })
        Column() {
          Image($r('app.media.ic_arrow_left_line_w'))
            .width(16)
            .height(16)
            .rotate({ angle: 180 })
        }
        .width(28)
        .height(28)
        .borderRadius(14)
        .backgroundColor('#2F6D5F')
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.currentMonth = DateUtil.shiftMonth(this.currentMonth, 1);
        })
      }
      .width('100%')

      Text('本月结余')
        .fontSize(12)
        .fontColor(AppColors.heroText)
        .margin({ top: 20 })
      Text(FormatUtil.money(this.monthIncome() - this.monthExpense()))
        .fontSize(32)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .margin({ top: 4 })

      Row() {
        Column() {
          Text('收入')
            .fontSize(11)
            .fontColor(AppColors.heroText)
          Text(FormatUtil.money(this.monthIncome()))
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.White)
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        Column() {
          Text('支出')
            .fontSize(11)
            .fontColor(AppColors.heroText)
          Text(FormatUtil.money(this.monthExpense()))
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.White)
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .margin({ top: 20 })
    }
    .width('100%')
    .padding(20)
    .borderRadius(14)
    .linearGradient({ angle: 135, colors: [[AppColors.primary, 0], ['#2A6154', 1]] })
    .margin({ left: 16, right: 16, top: 12 })
  }

  @Builder
  budgetCard() {
    if (this.budgetTip !== '') {
      Row() {
        Image($r('app.media.ic_alert_line'))
          .width(16)
          .height(16)
        Text(this.budgetTip)
          .fontSize(12)
          .fontColor(AppColors.expense)
          .margin({ left: 8 })
          .layoutWeight(1)
        Image($r('app.media.ic_close_line'))
          .width(16)
          .height(16)
          .onClick(() => {
            this.budgetTip = '';
          })
      }
      .width('100%')
      .padding(10)
      .borderRadius(10)
      .backgroundColor(AppColors.warnLight)
      .margin({ left: 16, right: 16, top: 12 })
    }
    if (this.monthBudget > 0) {
      Column() {
        Row() {
          Text('本月预算')
            .fontSize(12)
            .fontColor(AppColors.textSub)
          Blank()
          Text(`${FormatUtil.money(this.monthExpense())} / ${FormatUtil.money(this.monthBudget)}`)
            .fontSize(12)
            .fontColor(this.budgetColor())
        }
        .width('100%')
        Progress({ value: this.monthExpense(), total: this.monthBudget, type: ProgressType.Linear })
          .width('100%')
          .margin({ top: 8 })
          .height(6)
          .color(this.budgetColor())
        Text(this.budgetRatio() > 1 ?
          `已超 ${FormatUtil.money(this.monthExpense() - this.monthBudget)}` :
          (this.budgetRatio() >= 0.8 ? `已用 ${Math.round(this.budgetRatio() * 100)}%` :
          `剩余 ${FormatUtil.money(this.monthBudget - this.monthExpense())}`))
          .fontSize(11)
          .fontColor(this.budgetColor())
          .margin({ top: 6 })
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 12, bottom: 12 })
      .borderRadius(12)
      .backgroundColor(AppColors.card)
      .margin({ left: 16, right: 16, top: 12 })
    }
  }

  @Builder
  billsHeader() {
    Column() {
      Row() {
        Image($r('app.media.ic_search_line'))
          .width(16)
          .height(16)
        TextInput({ text: $$this.searchText, placeholder: '搜索备注或分类' })
          .height(36)
          .fontSize(13)
          .backgroundColor(Color.Transparent)
          .layoutWeight(1)
          .margin({ left: 8 })
          .onChange((value: string) => {
            this.searchText = value;
          })
        if (this.searchText !== '') {
          Image($r('app.media.ic_close_line'))
            .width(16)
            .height(16)
            .onClick(() => {
              this.searchText = '';
            })
        }
      }
      .width('100%')
      .height(44)
      .padding({ left: 12, right: 12 })
      .borderRadius(10)
      .backgroundColor(AppColors.card)
      .margin({ top: 12 })

      Row() {
        Text('本月账单')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.textMain)
        Blank()
        Text(`${this.visibleBills().length} 笔`)
          .fontSize(12)
          .fontColor(AppColors.textSub)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 18, bottom: 10 })
    }
    .width('100%')
  }

  @Builder
  billsList() {
    Column() {
      if (this.monthBills().length === 0) {
        EmptyView({ text: '这个月还是空的' })
      } else if (this.visibleBills().length === 0) {
        EmptyView({ text: '没有匹配的记录' })
      } else {
        Column() {
          ForEach(this.visibleBills(), (b: Bill) => {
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
            Divider().color(AppColors.divider).margin({ left: 64 })
          }, (b: Bill) => `${b.id}_${b.createTime}`)
        }
        .padding({ left: 12, right: 12 })
        .borderRadius(12)
        .backgroundColor(AppColors.card)
        .margin({ left: 16, right: 16 })
      }
    }
    .width('100%')
  }

  @Builder
  billsSection() {
    Column() {
      this.billsHeader()
      this.billsList()
    }
    .width('100%')
  }

  @Builder
  detailPage() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      if (this.breakpoint === 'lg') {
        Row() {
          Column() {
            this.quoteCard()
            this.heroCard()
            this.budgetCard()
          }
          .width('42%')
          .height('100%')
          .padding({ right: 12 })
          .alignItems(HorizontalAlign.Start)

          Column() {
            this.billsHeader()
            Scroll() {
              this.billsList()
            }
            .layoutWeight(1)
            .scrollBar(BarState.Off)
            .width('100%')
          }
          .width('58%')
          .height('100%')
          .padding({ left: 12 })
        }
        .width('100%')
        .height('100%')
        .alignItems(VerticalAlign.Top)
      } else {
        Column() {
          Column() {
            this.quoteCard()
            this.heroCard()
            this.budgetCard()
            this.billsHeader()
          }
          .width('100%')
          Scroll() {
            this.billsList()
          }
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .width('100%')
          .padding({ bottom: 88 })
        }
        .width('100%')
        .height('100%')
      }

      Button() {
        Row() {
          Image($r('app.media.ic_add_circle_line_w'))
            .width(18)
            .height(18)
          Text('记一笔')
            .fontSize(15)
            .fontColor(Color.White)
            .margin({ left: 6 })
        }
      }
      .height(46)
      .padding({ left: 18, right: 18 })
      .backgroundColor(AppColors.primary)
      .margin(16)
      .onClick(() => {
        router.pushUrl({ url: PageUrl.addBill });
      })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  statsPage() {
    Scroll() {
      Column() {
        Text('收支统计')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.textMain)
          .width('100%')
          .padding({ left: 16, right: 16, top: 10, bottom: 12 })

        SummaryCard({ title: '本月收支对比', marginH: 16 }) {
          Row() {
            Column() {
              Text('支出环比上月')
                .fontSize(12)
                .fontColor(AppColors.textSub)
              Text(`${Statistics.getMonthDelta(this.bills, this.currentMonth, 0) > 0 ? '+' : ''}${Statistics.getMonthDelta(this.bills, this.currentMonth, 0)}%`)
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor(Statistics.getMonthDelta(this.bills, this.currentMonth, 0) > 0 ?
                  AppColors.expense : AppColors.income)
                .margin({ top: 6 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)

            Column() {
              Text('本月储蓄率')
                .fontSize(12)
                .fontColor(AppColors.textSub)
              Text(this.monthIncome() > 0 ? `${Statistics.getSavingsRate(this.monthIncome(), this.monthExpense())}%` : '—')
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppColors.primary)
                .margin({ top: 6 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
        }

        SummaryCard({ title: '近6个月收支趋势', marginH: 16, marginT: 12 }) {
          Column() {
            Row() {
              Circle().width(8).height(8).fill(AppColors.income)
              Text('收入')
                .fontSize(12)
                .fontColor(AppColors.textSub)
                .margin({ left: 4 })
              Circle().width(8).height(8).fill(AppColors.expense)
                .margin({ left: 16 })
              Text('支出')
                .fontSize(12)
                .fontColor(AppColors.textSub)
                .margin({ left: 4 })
            }
            .width('100%')

            ChartBarView({ trend: Statistics.getMonthlyTrend(this.bills, 6) })
              .margin({ top: 8 })
          }
          .width('100%')
        }

        SummaryCard({ title: `${DateUtil.monthTitle(this.currentMonth)}支出分类占比`, marginH: 16, marginT: 12 }) {
          if (this.monthBills().filter(b => b.type === 0).length === 0) {
            EmptyView({ text: '本月还没有支出记录' })
          } else {
            CategoryShareView({ summaries: Statistics.getCategorySummary(this.bills, this.currentMonth, this.categories) })
          }
        }

        SummaryCard({ title: '本月花得最多', marginH: 16, marginT: 12 }) {
          Column() {
            ForEach(Statistics.getCategorySummary(this.bills, this.currentMonth, this.categories).slice(0, 3),
              (s: CategorySummary, idx: number) => {
                Row() {
                  Text(`${idx + 1}`)
                    .fontSize(12)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(AppColors.primary)
                    .width(22)
                    .height(22)
                    .borderRadius(11)
                    .backgroundColor(AppColors.primaryLight)
                    .textAlign(TextAlign.Center)
                  Image(AppIcons.category(s.categoryId))
                    .width(18)
                    .height(18)
                    .margin({ left: 10 })
                  Text(s.name)
                    .fontSize(13)
                    .fontColor(AppColors.textMain)
                    .margin({ left: 8 })
                    .layoutWeight(1)
                  Text(`${FormatUtil.money(s.amount)} · ${Math.round(s.ratio * 100)}%`)
                    .fontSize(13)
                    .fontColor(AppColors.textSub)
                }
                .width('100%')
                .padding({ top: 7, bottom: 7 })
              }, (s: CategorySummary) => s.categoryId)
          }
          .width('100%')
        }
      }
      .width('100%')
      .constraintSize({ minHeight: '100%' })
      .padding({ bottom: 30 })
    }
    .scrollBar(BarState.Off)
    .width('100%')
    .height('100%')
  }

  @Builder
  minePage() {
    Scroll() {
      Column() {
        Row() {
          Column() {
            Image($r('app.media.ic_wallet_line'))
              .width(24)
              .height(24)
          }
          .width(52)
          .height(52)
          .borderRadius(14)
          .backgroundColor(AppColors.primaryLight)
          .justifyContent(FlexAlign.Center)

          Column() {
            Text('我的账本')
              .fontSize(17)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.textMain)
            Text(`共 ${this.bills.length} 笔记录`)
              .fontSize(12)
              .fontColor(AppColors.textSub)
              .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 12 })
          .layoutWeight(1)
        }
        .width('100%')
        .padding(16)
        .borderRadius(12)
        .backgroundColor(AppColors.card)
        .margin({ left: 16, right: 16, top: 12 })

        Column() {
          MenuRowView({
            icon: $r('app.media.ic_percent_line'), label: '预算管理', sub: '月度总额与分类上限',
            onTap: () => { router.pushUrl({ url: PageUrl.budget }); }
          })
          Divider().color(AppColors.divider).margin({ left: 44 })
          MenuRowView({
            icon: $r('app.media.ic_calendar_2_line'), label: '日历账单', sub: '按日查看收支与补记',
            onTap: () => { router.pushUrl({ url: PageUrl.calendar }); }
          })
          Divider().color(AppColors.divider).margin({ left: 44 })
          MenuRowView({
            icon: $r('app.media.ic_repeat_line'), label: '固定账单', sub: '每月固定支出一键入账',
            onTap: () => { router.pushUrl({ url: PageUrl.regular }); }
          })
          Divider().color(AppColors.divider).margin({ left: 44 })
          MenuRowView({
            icon: $r('app.media.ic_price_tag_2_line'), label: '分类管理', sub: '自定义收支分类',
            onTap: () => { router.pushUrl({ url: PageUrl.category }); }
          })
          Divider().color(AppColors.divider).margin({ left: 44 })
          MenuRowView({
            icon: $r('app.media.ic_wallet_line'), label: '账户管理', sub: '现金、银行卡与余额',
            onTap: () => { router.pushUrl({ url: PageUrl.account }); }
          })
        }
        .width('100%')
        .margin({ left: 16, right: 16, top: 16 })
        .borderRadius(12)
        .backgroundColor(AppColors.card)

        Column() {
          MenuRowView({
            icon: $r('app.media.ic_file_download_line'), label: '导出 JSON 备份', sub: '完整数据备份文件',
            onTap: () => { this.exportBackup(); }
          })
          Divider().color(AppColors.divider).margin({ left: 44 })
          MenuRowView({
            icon: $r('app.media.ic_file_upload_line'), label: '从备份导入', sub: '恢复本地账单数据',
            onTap: () => { this.importBackup(); }
          })
          Divider().color(AppColors.divider).margin({ left: 44 })
          MenuRowView({
            icon: $r('app.media.ic_file_text_line'), label: '导出 CSV 表格', sub: '适合用表格软件打开',
            onTap: () => { this.exportCsv(); }
          })
          Divider().color(AppColors.divider).margin({ left: 44 })
          MenuRowView({
            icon: $r('app.media.ic_information_line'), label: '关于', sub: '版本信息',
            onTap: () => { router.pushUrl({ url: PageUrl.about }); }
          })
        }
        .width('100%')
        .margin({ left: 16, right: 16, top: 16 })
        .borderRadius(12)
        .backgroundColor(AppColors.card)
      }
      .width('100%')
      .constraintSize({ minHeight: '100%' })
      .padding({ bottom: 30 })
    }
    .scrollBar(BarState.Off)
    .width('100%')
    .height('100%')
  }
}
