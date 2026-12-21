export class Category {
  id: string;
  name: string;
  icon: string;
  type: number;
  isCustom: boolean;

  constructor(id: string, name: string, icon: string, type: number, isCustom: boolean) {
    this.id = id;
    this.name = name;
    this.icon = icon;
    this.type = type;
    this.isCustom = isCustom;
  }
}
