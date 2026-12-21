import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

export class PreferencesUtil {
  private static pref: preferences.Preferences | null = null;

  static async init(context: common.Context): Promise<void> {
    PreferencesUtil.pref = await preferences.getPreferences(context, { name: 'accountbook' });
  }

  static async getString(key: string): Promise<string> {
    if (PreferencesUtil.pref === null) {
      return '';
    }
    let value = await PreferencesUtil.pref.get(key, '');
    return value as string;
  }

  static async putString(key: string, value: string): Promise<void> {
    if (PreferencesUtil.pref === null) {
      return;
    }
    await PreferencesUtil.pref.put(key, value);
    await PreferencesUtil.pref.flush();
  }
}
