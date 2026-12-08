import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { GameService } from '../service/GameService';

const DOMAIN: number = 0x0000;
const TAG: string = 'Closing';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_DARK);
    GameService.get().init(this.context).then(() => {
      hilog.info(DOMAIN, TAG, '%{public}s', 'store ready');
    });
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onCreate');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG, 'Failed to load content: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, TAG, '%{public}s', 'Content loaded');
    });

    try {
      const mainWindow: window.Window = windowStage.getMainWindowSync();
      mainWindow.setWindowBackgroundColor('#0B0B0C');
      mainWindow.setWindowSystemBarProperties({
        statusBarColor: '#0B0B0C',
        isStatusBarLightIcon: false,
        navigationBarColor: '#0B0B0C',
        isNavigationBarLightIcon: false
      });
    } catch (err) {
      hilog.warn(DOMAIN, TAG, 'set window style failed: %{public}s', JSON.stringify(err));
    }
  }

  onBackground(): void {
    GameService.get().persist();
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onBackground');
  }

  onDestroy(): void {
    GameService.get().persist();
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onDestroy');
  }
}
