import http from '@ohos.net.http';
import { BusinessError } from '@ohos.base';
import { Constants } from '../common/Constants';
import { Logger } from '../common/Logger';

/**
 * 统一 HTTP 封装：超时 + 重试 + 错误码
 * 对应技术要求⑤：HTTP 网络请求
 */
export class HttpUtil {
  /**
   * GET 请求，返回原始字符串；失败时抛出异常，由上层决定降级
   */
  static async get(url: string, retryTimes: number = Constants.MAX_RETRY): Promise<string> {
    let lastError: Error = new Error('unknown error');
    for (let attempt = 0; attempt <= retryTimes; attempt++) {
      let request: http.HttpRequest | undefined = undefined;
      try {
        request = http.createHttp();
        const response: http.HttpResponse = await request.request(url, {
          method: http.RequestMethod.GET,
          connectTimeout: Constants.CONNECT_TIMEOUT,
          readTimeout: Constants.READ_TIMEOUT,
          expectDataType: http.HttpDataType.STRING,
          header: { 'Content-Type': 'application/json' }
        });
        if (response.responseCode >= 200 && response.responseCode < 300) {
          const result = response.result as string;
          Logger.info(`HTTP success (${response.responseCode}): ${url}`);
          request.destroy();
          return result;
        }
        lastError = new Error(`HTTP code ${response.responseCode}`);
        Logger.warn(`HTTP bad code ${response.responseCode}, attempt ${attempt + 1}`);
      } catch (e) {
        lastError = e as Error;
        Logger.error(`HTTP error attempt ${attempt + 1}: ${JSON.stringify(e)}`);
      } finally {
        if (request) {
          request.destroy();
        }
      }
    }
    throw lastError;
  }

  /**
   * POST 请求（用于 AI 代理转发）
   */
  static async post(url: string, body: string): Promise<string> {
    let request: http.HttpRequest | undefined = undefined;
    try {
      request = http.createHttp();
      const response: http.HttpResponse = await request.request(url, {
        method: http.RequestMethod.POST,
        connectTimeout: Constants.CONNECT_TIMEOUT,
        readTimeout: Constants.READ_TIMEOUT,
        expectDataType: http.HttpDataType.STRING,
        header: { 'Content-Type': 'application/json' },
        extraData: body
      });
      if (response.responseCode >= 200 && response.responseCode < 300) {
        return response.result as string;
      }
      throw new Error(`HTTP code ${response.responseCode}`);
    } finally {
      if (request) {
        request.destroy();
      }
    }
  }
}
