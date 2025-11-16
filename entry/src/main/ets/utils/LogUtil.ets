import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x00002;
const TAG: string = "MyTodoList";

class LogUtil {
  public static  info(message: string): void{
    hilog.info(DOMAIN, TAG, '%{public}s', message);
  }

  public static error(message: string) {
    hilog.error(DOMAIN, TAG, '%{public}s', message);
  }
}

export default LogUtil