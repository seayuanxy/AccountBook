@Component
export struct CategoryIconView {
  icon: Resource = $r('app.media.ic_more_2_line');
  @Prop bgColor: string = '#F2F1ED';
  iconSize: number = 40;

  build() {
    Column() {
      Image(this.icon)
        .width(this.iconSize * 0.5)
        .height(this.iconSize * 0.5)
    }
    .width(this.iconSize)
    .height(this.iconSize)
    .borderRadius(this.iconSize / 2)
    .backgroundColor(this.bgColor)
    .justifyContent(FlexAlign.Center)
  }
}
