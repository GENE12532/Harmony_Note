import TodoItem from "../model/TodoItem";

@ComponentV2
struct StatisticItemComponent {
  @Param todoList: TodoItem[] = [];

  doneItemSize(): number {
    let count = 0;
    for (let item of this.todoList) {
      if (item.hasDone) {
        count++;
      }
    }
    return count;
  }

  totalSize(): number {
    return this.todoList.length;
  }

  build() {
    Row() {
      Text($r('app.string.text_done_progress', this.doneItemSize(), this.totalSize()))
        .fontSize(20)
        .margin({ left: 12, right: 12 })
    }
    .width('100%')
    .height(48)
    .backgroundColor(Color.White)
  }
}

export default StatisticItemComponent;