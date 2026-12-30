import { http } from '@kit.NetworkKit';

interface QuoteResult {
  hitokoto: string;
}

export class NetUtil {
  static fetchQuote(): Promise<string> {
    return new Promise<string>((resolve, reject) => {
      let req = http.createHttp();
      let options: http.HttpRequestOptions = {
        method: http.RequestMethod.GET,
        connectTimeout: 4000,
        readTimeout: 4000
      };
      req.request('https://v1.hitokoto.cn/?c=i&c=k', options, (err, data) => {
        if (!err && data.responseCode === 200) {
          try {
            let result = JSON.parse(data.result as string) as QuoteResult;
            if (result.hitokoto !== undefined && result.hitokoto.length > 0) {
              resolve(result.hitokoto);
            } else {
              reject('数据解析失败');
            }
          } catch (e) {
            reject('数据解析失败');
          }
        } else {
          reject('网络不可用');
        }
        req.destroy();
      });
    });
  }
}
