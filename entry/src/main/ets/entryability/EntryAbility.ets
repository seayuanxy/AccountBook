import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { PreferencesUtil } from '../database/PreferencesUtil';
import { BillRepository } from '../database/BillRepository';
import { StoreKey } from '../common/Constants';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }
    AppStorage.setOrCreate(StoreKey.bills, []);
    AppStorage.setOrCreate(StoreKey.categories, BillRepository.defaultCategories());
    AppStorage.setOrCreate(StoreKey.accounts, BillRepository.defaultAccounts());
    AppStorage.setOrCreate(StoreKey.monthBudget, 0);
    AppStorage.setOrCreate(StoreKey.regularBills, [] as object[]);
    AppStorage.setOrCreate(StoreKey.transfers, []);
    AppStorage.setOrCreate(StoreKey.transfers, []);
    PreferencesUtil.init(this.context).then(() => {
      return BillRepository.init();
    }).then(() => {
      hilog.info(DOMAIN, 'testTag', '%{public}s', 'Preferences loaded');
    }).catch((err: Error) => {
      hilog.error(DOMAIN, 'testTag', 'Failed to init preferences. Cause: %{public}s', err.message);
    });
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    windowStage.loadContent('pages/SplashPage', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }
}
