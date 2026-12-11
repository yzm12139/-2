import { hilog } from '@kit.PerformanceAnalysisKit';

/**
 * 统一日志工具：便于实验报告"测试调试"章节引用错误日志
 */
export class Logger {
  private static readonly DOMAIN: number = 0x0000;
  private static readonly TAG: string = 'HarmonyDaily';

  static info(msg: string): void {
    hilog.info(Logger.DOMAIN, Logger.TAG, '%{public}s', msg);
  }

  static warn(msg: string): void {
    hilog.warn(Logger.DOMAIN, Logger.TAG, '%{public}s', msg);
  }

  static error(msg: string): void {
    hilog.error(Logger.DOMAIN, Logger.TAG, '%{public}s', msg);
  }

  static debug(msg: string): void {
    hilog.debug(Logger.DOMAIN, Logger.TAG, '%{public}s', msg);
  }
}
