export class CategoryBudget {
  categoryId: string;
  limit: number;

  constructor(categoryId: string, limit: number) {
    this.categoryId = categoryId;
    this.limit = limit;
  }
}
