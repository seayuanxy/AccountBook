import { AppColors } from './Constants';

export class AppIcons {
  static category(id: string): Resource {
    switch (id) {
      case 'c01':
        return $r('app.media.ic_restaurant_line');
      case 'c02':
        return $r('app.media.ic_bus_line');
      case 'c03':
        return $r('app.media.ic_shopping_bag_2_line');
      case 'c04':
        return $r('app.media.ic_gamepad_line');
      case 'c05':
        return $r('app.media.ic_book_open_line');
      case 'c06':
        return $r('app.media.ic_medicine_bottle_line');
      case 'c07':
        return $r('app.media.ic_home_3_line');
      case 'i01':
        return $r('app.media.ic_briefcase_3_line');
      case 'i02':
        return $r('app.media.ic_gift_line');
      case 'i03':
        return $r('app.media.ic_funds_line');
      case 'i04':
        return $r('app.media.ic_computer_line');
      case 'i05':
        return $r('app.media.ic_coins_line');
      default:
        return $r('app.media.ic_more_2_line');
    }
  }

  static categoryBg(index: number): string {
    let list = AppColors.categoryBg;
    return list[index % list.length];
  }

  static categoryBgById(id: string): string {
    switch (id) {
      case 'c01': return AppIcons.categoryBg(0);
      case 'c02': return AppIcons.categoryBg(1);
      case 'c03': return AppIcons.categoryBg(2);
      case 'c04': return AppIcons.categoryBg(3);
      case 'c05': return AppIcons.categoryBg(4);
      case 'c06': return AppIcons.categoryBg(5);
      case 'c07': return AppIcons.categoryBg(6);
      case 'i01': return AppIcons.categoryBg(4);
      case 'i02': return AppIcons.categoryBg(0);
      case 'i03': return AppIcons.categoryBg(1);
      case 'i04': return AppIcons.categoryBg(3);
      case 'i05': return AppIcons.categoryBg(2);
      default: return AppIcons.categoryBg(7);
    }
  }

  static account(id: string): Resource {
    switch (id) {
      case 'a1':
        return $r('app.media.ic_money_cny_box_line');
      case 'a2':
        return $r('app.media.ic_bank_card_line');
      case 'a3':
        return $r('app.media.ic_chat_3_line');
      case 'a4':
        return $r('app.media.ic_smartphone_line');
      default:
        return $r('app.media.ic_wallet_line');
    }
  }
}
