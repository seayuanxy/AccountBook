import { picker, fileIo as fs } from '@kit.CoreFileKit';
import { util } from '@kit.ArkTS';
import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { DateUtil } from './DateUtil';
import { Bill } from '../model/Bill';
import { Category } from '../model/Category';
import { BillRepository } from '../database/BillRepository';

export class BackupUtil {
  static exportBackup(content: string, context: common.Context, fileName?: string): Promise<string> {
    return new Promise<string>((resolve, reject) => {
      let docPicker = new picker.DocumentViewPicker(context);
      let saveOptions = new picker.DocumentSaveOptions();
      let name = fileName ?? `accountbook_backup_${DateUtil.getToday()}.json`;
      saveOptions.newFileNames = [name];
      docPicker.save(saveOptions).then((uris: string[]) => {
        if (uris.length === 0) {
          reject('已取消导出');
          return;
        }
        let file = fs.openSync(uris[0], fs.OpenMode.READ_WRITE | fs.OpenMode.TRUNC);
        fs.writeSync(file.fd, content);
        fs.closeSync(file.fd);
        resolve(uris[0]);
      }).catch((err: BusinessError) => {
        reject('导出失败');
      });
    });
  }

  static importBackup(context: common.Context): Promise<string> {
    return new Promise<string>((resolve, reject) => {
      let docPicker = new picker.DocumentViewPicker(context);
      let selectOptions = new picker.DocumentSelectOptions();
      selectOptions.fileSuffixFilters = ['.json'];
      docPicker.select(selectOptions).then((uris: string[]) => {
        if (uris.length === 0) {
          reject('已取消导入');
          return;
        }
        let file = fs.openSync(uris[0], fs.OpenMode.READ_ONLY);
        let stat = fs.statSync(file.fd);
        let buf = new ArrayBuffer(stat.size);
        fs.readSync(file.fd, buf);
        fs.closeSync(file.fd);
        let decoder = util.TextDecoder.create('utf-8');
        resolve(decoder.decodeWithStream(new Uint8Array(buf)));
      }).catch((err: BusinessError) => {
        reject('导入失败');
      });
    });
  }

  static buildCsv(bills: Bill[], categories: Category[]): string {
    let rows: string[] = ['日期,类型,分类,金额,备注'];
    bills.forEach(b => {
      let cat = BillRepository.getCategory(categories, b.categoryId);
      let type = b.type === 0 ? '支出' : '收入';
      let remark = b.remark.replace(/"/g, '""');
      rows.push(`${b.date},${type},${cat.name},${b.amount},"${remark}"`);
    });
    return '\uFEFF' + rows.join('\r\n');
  }
}
