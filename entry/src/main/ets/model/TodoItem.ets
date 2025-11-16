import { util } from "@kit.ArkTS";

@ObservedV2
class TodoItem {
  key: string = util.generateRandomUUID(true);
  @Trace title: string = '';
  @Trace hasDone: boolean = false;
  time: string = '';
  @Trace content: string = '';

  constructor(title: string, content: string, hasDone?: boolean) {
    this.title = title;
    this.hasDone = hasDone ?? false;
    this.time = new Date().toString();
    this.content = content;
  }
}

export default TodoItem;