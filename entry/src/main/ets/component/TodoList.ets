import TodoItem from "../model/TodoItem";

@ComponentV2
export struct TodoList {
  @Param todoList: TodoItem[] = [];
  @Event editTodoItem: (index: number) => void;
  @Event deleteItem: (index: number) => void;
  @Event completeTodoItem: (index: number, isOn: boolean) => void;

  build() {
    List({ space: 10 }) {
      ForEach(this.todoList, (todoItem: TodoItem, index: number) => {
        ListItem() {
          Row() {
            Column(){
              Toggle({ type: ToggleType.Checkbox, isOn: todoItem.hasDone })
                .width('10%')
                .height(20)
                .align(Alignment.Center)
                .onChange((isOn: boolean) => {
                  this.completeTodoItem(index, isOn);
                })
            }
            .height("100%")
            .justifyContent(FlexAlign.Center) // 关键属性：实现垂直居中
            .backgroundColor("#004688")


            //条目内层
            Text(todoItem.title)
              .width('80%')
              .padding({ left: 12, right: 12 })
              .fontWeight(FontWeight.Bold)
              .fontSize(15)
              .textAlign(TextAlign.Start)
              .decoration({
                type: todoItem.hasDone ? TextDecorationType.LineThrough : TextDecorationType.None,
                color: Color.Grey
              })
              .fontColor(todoItem.hasDone ? Color.Grey : Color.Black)

            SymbolGlyph($r('sys.symbol.dot_grid_1x2'))
              .fontSize(15)
              .fontColor([todoItem.hasDone ? Color.Grey : Color.Black])
              .width('10%')
              .bindMenu([
                {
                  value: $r('app.string.text_edit'),
                  action: () => {
                    this.editTodoItem(index);
                  }
                },
                {
                  value: $r('app.string.text_delete'),
                  action: () => {
                    this.deleteItem(index);
                  }
                }
              ])
          }
          .width('100%')
          .height('100%')
        }
        .width('100%')
        .height(64)
        .backgroundColor($r('sys.color.comp_background_list_card'))
        .borderRadius(4)
        .border({
          // 设置边框样式
          width: 1.5,
          color: Color.Black
        })
        .shadow({
          radius: 4,       // 模糊半径（必选）
          color: Color.Grey, // 阴影颜色（推荐显式指定）
          offsetY: 8        // Y轴偏移量（可选）
        })
      }, (item: TodoItem) => item.key);
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F1F3F5')
    .padding({ left: 12, right: 12 })
  }
}