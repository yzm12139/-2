import { preferences as dataPreferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { Constants } from './Constants';
import { Logger } from './Logger';

/**
 * 本地持久化工具（P1）：收藏、缓存、离线开关
 */
export class PreferencesUtil {
  private static pref: dataPreferences.Preferences | undefined = undefined;

  static init(context: common.Context): void {
    try {
      PreferencesUtil.pref = dataPreferences.getPreferencesSync(context, { name: Constants.PREF_NAME });
      Logger.info('PreferencesUtil init success');
    } catch (e) {
      Logger.error(`PreferencesUtil init failed: ${JSON.stringify(e)}`);
    }
  }

  static async save(key: string, value: string): Promise<void> {
    if (!PreferencesUtil.pref) {
      return;
    }
    try {
      await PreferencesUtil.pref.put(key, value);
      await PreferencesUtil.pref.flush();
    } catch (e) {
      Logger.error(`Preferences save failed: ${JSON.stringify(e)}`);
    }
  }

  static async get(key: string, defaultValue: string): Promise<string> {
    if (!PreferencesUtil.pref) {
      return defaultValue;
    }
    try {
      return PreferencesUtil.pref.getSync(key, defaultValue) as string;
    } catch (e) {
      Logger.error(`Preferences get failed: ${JSON.stringify(e)}`);
      return defaultValue;
    }
  }
}
