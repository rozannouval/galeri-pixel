set -eu
node_modules/.bin/react-native bundle --entry-file index.js --platform android --dev false --max-workers 3 --bundle-output mobile.jsbundle
node_modules/react-native/sdks/hermesc/linux64-bin/hermesc -O -emit-binary -out app/src/main/assets/index.android.bundle mobile.jsbundle
