import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import GlobalContext from '../utils/GlobalContext';
import LogUtil from '../utils/LogUtil';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    GlobalContext.getContext().setObject('globalContext', this.context);
    this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    LogUtil.info('Ability onCreate');
  }

  onDestroy(): void {
    LogUtil.info('Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    LogUtil.info('Ability onWindowStageCreate');

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        LogUtil.error('Failed to load the content. Cause: ' + JSON.stringify(err));
        return;
      }
      LogUtil.info('Succeeded in loading the content.');
    });
  }



  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    LogUtil.info('Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    LogUtil.info('Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    LogUtil.info('Ability onBackground');
  }
}