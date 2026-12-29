const { getDefaultConfig } = require("@react-native/metro-config");
const config = getDefaultConfig(__dirname);
const escaped = __dirname.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
config.resolver.blockList = new RegExp(
  "^" + escaped + "/(jd|m2|app|android-ndk-r27c|gradle-8.10.2|core|web)/",
);
module.exports = config;
