package id.localgallery.lan;

import com.facebook.react.*;
import com.facebook.react.bridge.*;
import com.facebook.react.shell.MainReactPackage;
import com.facebook.react.uimanager.ViewManager;
import com.facebook.soloader.SoLoader;
import java.util.*;

public class App extends android.app.Application implements ReactApplication {
  private final ReactNativeHost host =
      new ReactNativeHost(this) {
        public boolean getUseDeveloperSupport() {
          return false;
        }

        protected JavaScriptExecutorFactory getJavaScriptExecutorFactory() {
          return new com.facebook.hermes.reactexecutor.HermesExecutorFactory();
        }

        protected List<ReactPackage> getPackages() {
          return Arrays.asList(
              new MainReactPackage(),
              new ReactPackage() {
                public List<NativeModule> createNativeModules(ReactApplicationContext ctx) {
                  return Collections.singletonList(new Gallery(ctx));
                }

                public List<ViewManager> createViewManagers(ReactApplicationContext ctx) {
                  return Collections.singletonList(new Petal.Manager());
                }
              });
        }
      };

  public ReactNativeHost getReactNativeHost() {
    return host;
  }

  public ReactHost getReactHost() {
    return null;
  }

  public void onCreate() {
    super.onCreate();
    try {
      SoLoader.init(this, com.facebook.react.soloader.OpenSourceMergedSoMapping.INSTANCE);
    } catch (java.io.IOException e) {
      throw new RuntimeException(e);
    }
  }
}
