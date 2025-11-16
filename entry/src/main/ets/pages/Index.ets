import { TodoList } from '../component/TodoList'
import TodoItem from '../model/TodoItem';
import KVStoreManager from '../store/KVStoreManager';
import LogUtil from '../utils/LogUtil';
import EditItemSheet from '../component/EditItemSheet';
import StatisticItemComponent from '../component/StatisticItemComponent';

//---------------------------------------------------------------------------------
@Extend(Column)
function commonShadow() {
  .shadow({
    radius: 10, // 设置阴影的圆角半径
    color: '#888888', // 设置阴影的颜色
    offsetX: 2, // 设置阴影的水平偏移量
    offsetY: 15 // 设置阴影的垂直偏移量
  })
}

@Extend(Text)
function TextShadow() {
  .shadow({
    radius: 10, // 设置阴影的圆角半径
    color: '#888888', // 设置阴影的颜色
    offsetX: 2, // 设置阴影的水平偏移量
    offsetY: 15 // 设置阴影的垂直偏移量
  })
}

//---------------------------------------------------------------------------------

@Entry
@ComponentV2
struct Index {
  // 待办事项列表
  @Local todoList: TodoItem[] = [];
  // 是否显示编辑弹窗
  @Local isShowSheet: boolean = false;
  // 编辑标题
  editText: string = '';
  //编辑内容
  contentText: string = '';
  // 当前选中的待办事项
  selectedItem: TodoItem | undefined = undefined;

  // 页面即将显示时加载数据
  async aboutToAppear() {
    LogUtil.info('index page aboutToAppear');
    // 创建数据库
    await KVStoreManager.getInstance().createDb();
    // 查询所有待办事项
    await KVStoreManager.getInstance().queryAll().then((data: TodoItem[]) => {
      if (!data) {
        return;
      }
      LogUtil.info('push item to list: ' + JSON.stringify(data));
      // 更新待办事项列表
      this.todoList = data;
    });
  }

  // 编辑弹窗构建器
  @Builder
  sheetBuilder() {
    EditItemSheet({
      selectedItem: this.selectedItem,

      // 更新待办事项
      updateItem: async () => {
        if (this.selectedItem) {
          LogUtil.info('updateItem, editText: ' + this.editText);
          LogUtil.info('updateItem, contentText: ' + this.contentText);
          this.selectedItem.title = this.editText;
          this.selectedItem.content = this.contentText;
          await KVStoreManager.getInstance().updateValue(this.selectedItem);
        }
      },
      // 添加新待办事项
      addTodoItem: async () => {
        if (!this.selectedItem) {
          let item: TodoItem = new TodoItem(this.editText, this.contentText);
          await KVStoreManager.getInstance().insertValue(item);
          this.todoList.push(item);
        }
      },
      // 关闭弹窗
      closeSheet: () => {
        this.closeSheet();
      },
      // 标题输入框内容变化处理
      onTitleChanged: (value: string) => {
        this.editText = value;
      },
      // 内容输入框内容变化处理
      onContentChanged: (value: string) => {
        this.contentText = value;
      }
    })
  }

  // 页面构建
  build() {
    Column() {
      Flex({
        direction: FlexDirection.Row,
        justifyContent: FlexAlign.SpaceBetween,
        alignItems: ItemAlign.Center
      }) {
        Text($r('app.string.todo'))
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 24 })
          .textAlign(TextAlign.Center)
          .height('100%')
        //------------------------------------------------------
        Button() {
          Image($r('app.media.edit'))
            .size({ width: 20, height: 20 }) // 设置图片大小
            .fillColor(Color.White) // 设置图片颜色
        }
        .borderRadius(28) // 设置按钮圆角半径
        .size({ width: 38, height: 38 })
        .fontWeight(FontWeight.Bold)
        .margin({ right: 15 }) // 右侧边距
        .shadow({
          radius: 10, // 设置阴影的圆角半径
          color: '#888888', // 设置阴影的颜色
          offsetX: 2, // 设置阴影的水平偏移量
          offsetY: 15 // 设置阴影的垂直偏移量
        })
        // 点击显示添加待办事项弹窗
        .onClick((_event: ClickEvent) => {
          this.selectedItem = undefined;
          if (!this.isShowSheet) {
            this.isShowSheet = true;
          }
        })
        .bindSheet($$this.isShowSheet, this.sheetBuilder(), {
          detents: [SheetSize.MEDIUM, SheetSize.LARGE, 600],
          showClose: false,
          preferType: SheetType.BOTTOM
        })
        .backgroundColor('#004688')
      }
      .width('100%')
      .height(60)
      .padding({ right: 15 })
      .backgroundColor('#BCC1BE')
      .shadow({
        radius: 10, // 设置阴影的圆角半径
        color: '#888888', // 设置阴影的颜色
        offsetX: 2, // 设置阴影的水平偏移量
        offsetY: 15 // 设置阴影的垂直偏移量
      })

      //------------------------------------------------------
      // 统计组件，显示待办事项总数和已完成数量
      if (this.todoList.length > 0) {
        StatisticItemComponent({ todoList: this.todoList })
          .width('100%')
      }
      //------------------------------------------------------
      // 待办事项列表组件
      TodoList({
        todoList: this.todoList,
        // 编辑待办事项
        editTodoItem: (index: number) => {
          if (index < this.todoList.length) {
            this.selectedItem = this.todoList[index];
            this.showSheet();
          }
        },
        //------------------------------------------------------
        // 删除待办事项
        deleteItem: async (index: number) => {
          if (index < this.todoList.length) {
            await KVStoreManager.getInstance().deleteValue(this.todoList[index].key);
            this.todoList.splice(index, 1);
          }
        },
        //------------------------------------------------------
        // 完成待办事项
        completeTodoItem: async (index: number, isOn: boolean) => {
          if (index < this.todoList.length) {
            this.todoList[index].hasDone = isOn;
            await KVStoreManager.getInstance().updateValue(this.todoList[index]);
          }
          LogUtil.info('after done, todoList: ' + JSON.stringify(this.todoList));
        }
      })
        .width('100%')
        .margin({ top: 8 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F1F3F5')
  }

  //-------------------------------------------------------------------
  // 显示编辑弹窗
  showSheet() {
    if (!this.isShowSheet) {
      this.isShowSheet = true;
    }
  }

  //-------------------------------------------------------------------
  // 关闭编辑弹窗
  closeSheet() {
    if (this.isShowSheet) {
      this.isShowSheet = false;
    }
  }
}
