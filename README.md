# AccountBook 记账本

一个用 HarmonyOS Stage 模型写的个人记账本，数据存在本机。

## 能做什么

- 记一笔：支出/收入、分类、金额、账户、日期、备注，列表里点一下就能改
- 明细：按月翻账、搜备注或分类、长按删除
- 统计：支出环比、储蓄率、近六个月趋势和分类占比
- 日历：按日看收支，选日期记一笔
- 预算：月度总额和分类上限，超支会提醒
- 固定账单：房租话费这类每月固定的账，一键记入当月
- 管理：自己加分类和账户，看各账户余额
- 备份：导出 JSON / CSV，也能从 JSON 恢复
- 每日一言：首页顶部，刷新可换一句（断网时显示本地寄语）

## 用到的技术

- Stage 模型、ArkTS 声明式 UI、自定义组件与 `$$` 双向绑定
- Preferences 持久化、`@StorageLink` / `@StorageProp` 跨页与组件间状态
- `emitter` 公共事件（超支提醒）
- `http` 网络请求与超时/异常提示、`Web` 加载本地 rawfile
- `DocumentViewPicker` 文件导出与导入
- 沉浸式状态栏、窗口断点响应式布局、开屏动画
- RemixIcon 开源 SVG 图标（Apache-2.0）

## 目录

```
entry/src/main/ets/
├── common/        常量、主题色、图标映射、事件总线
├── components/    顶栏、账单条目、分类网格、图表、菜单行等
├── database/      首选项封装、账单仓储
├── entryability/  EntryAbility（初始化、状态栏、断点）
├── model/         账单、分类、账户、预算、分类预算、固定账单、统计
├── pages/         开屏、首页三页签、记一笔、预算、分类、账户、关于、日历、固定账单
└── utils/         日期、格式化、校验、网络、备份工具
```

## 开发环境

DevEco Studio，HarmonyOS 6.0.2 / API 22，ArkTS + ArkUI。

