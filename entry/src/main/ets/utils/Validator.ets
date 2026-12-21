export class Validator {
  static isPositiveAmount(s: string): boolean {
    let reg = /^\d+(\.\d{1,2})?$/;
    if (!reg.test(s)) {
      return false;
    }
    return Number(s) > 0;
  }

  static isValidRemark(s: string): boolean {
    return s.length <= 30;
  }

  static isValidName(s: string): boolean {
    return s.trim().length > 0 && s.trim().length <= 10;
  }
}
