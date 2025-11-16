import TodoItem from '../model/TodoItem';

@ComponentV2
struct EditItemSheet {
  @Require @Param selectedItem: TodoItem | undefined;
  @Event updateItem: () => void;
  @Event addTodoItem: () => void;
  @Event closeSheet: () => void;
  @Event onTitleChanged: (value: string) => void;
  @Event onContentChanged: (value: string) => void;

  build() {
    Column() {
      Flex({ direction: FlexDirection.Row, justifyContent: FlexAlign.SpaceBetween }) {
        Text($r('app.string.text_cancel'))
          .fontSize(15)
          .onClick((_event: ClickEvent) => {
            this.closeSheet();
          })
        Text(this.selectedItem ? $r('app.string.text_edit') : $r('app.string.create_new_item'))
          .fontSize(15)
        Text('OK')
          .fontSize(15)
          .onClick((_event: ClickEvent) => {
            if (this.selectedItem) {
              this.updateItem();
            } else {
              this.addTodoItem();
            }
            this.closeSheet();
          })
      }
      .margin({ left: 16, right: 16 })
      //------------------------------------------------------
      TextInput({
        placeholder: $r('app.string.todo_list'),
        text: this.selectedItem ? this.selectedItem.title : ''
      })
        .type(InputType.Normal)
        .fontSize(20)
        .margin({ top: 24 })
        .onChange((value: string) => {
          this.onTitleChanged(value);
        })
      //------------------------------------------------------
      TextInput({
        placeholder: $r('app.string.todo_content'),
        text: this.selectedItem ? this.selectedItem.content : ''
      })
        .type(InputType.Normal)
        .fontSize(15)
        .margin({ top: 20 })
        .textAlign(TextAlign.Start)  // 设置水平方向对齐
        .padding({ top: 20 })
        .height("60%")
        .onChange((value: string) => {
          this.onContentChanged(value);
        })
        .align(Alignment.TopStart)
        .enterKeyType(EnterKeyType.Done)
      //------------------------------------------------------
    }
    .height('100%')
    .width('100%')

  }
}

export default EditItemSheet;