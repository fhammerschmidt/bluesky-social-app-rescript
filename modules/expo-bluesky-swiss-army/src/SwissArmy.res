// JavaScript package namespaces expose the platform-selected functions.
type appLink = {tryOpen: string => promise<bool>}

type instagramStory = {
  isAvailable: unit => promise<bool>,
  share: SwissArmyTypes.instagramStoryOptions => promise<unit>,
}

type platformInfo = {
  getIsReducedMotionEnabled: unit => bool,
  setAudioActive: bool => unit,
  setAudioCategory: SwissArmyTypes.audioCategory => unit,
}

type referrer = {
  @as("NativeModule") rawNativeModule?: unknown,
  getGooglePlayReferrerInfoAsync: unit => promise<Null.t<SwissArmyTypes.googlePlayReferrer>>,
  getReferrerInfo: unit => promise<Null.t<SwissArmyTypes.referrer>>,
}

type share = {
  isAvailable: bool,
  shareText: string => promise<SwissArmyTypes.shareResult>,
  getInstalledPackages: array<string> => promise<Null.t<array<string>>>,
  shareTextToPackage: (string, string) => promise<unit>,
}

type sharedPrefs = {
  setValue: (string, SwissArmyTypes.preferenceValue) => unknown,
  removeValue: string => unknown,
  getString: string => option<string>,
  getNumber: string => option<float>,
  getBool: string => option<bool>,
  addToSet: (string, string) => unknown,
  removeFromSet: (string, string) => unknown,
  setContains: (string, string) => bool,
}

type widgetInfo = {isInstalled: string => promise<bool>}

let \"AppLink": appLink = {
  tryOpen: AppLink.tryOpen,
}

let \"InstagramStory": instagramStory = {
  isAvailable: InstagramStory.isAvailable,
  share: InstagramStory.share,
}

let \"PlatformInfo": platformInfo = {
  getIsReducedMotionEnabled: PlatformInfo.getIsReducedMotionEnabled,
  setAudioActive: PlatformInfo.setAudioActive,
  setAudioCategory: PlatformInfo.setAudioCategory,
}

let \"Referrer": referrer = {
  let api = {
    getGooglePlayReferrerInfoAsync: Referrer.getGooglePlayReferrerInfoAsync,
    getReferrerInfo: Referrer.getReferrerInfo,
  }
  switch Referrer.rawNativeModule {
  | Some(rawNativeModule) => {...api, rawNativeModule}
  | None => api
  }
}

let \"Share": share = {
  isAvailable: Share.isAvailable,
  shareText: Share.shareText,
  getInstalledPackages: Share.getInstalledPackages,
  shareTextToPackage: Share.shareTextToPackage,
}

let \"SharedPrefs": sharedPrefs = {
  setValue: SharedPrefs.setValue,
  removeValue: SharedPrefs.removeValue,
  getString: SharedPrefs.getString,
  getNumber: SharedPrefs.getNumber,
  getBool: SharedPrefs.getBool,
  addToSet: SharedPrefs.addToSet,
  removeFromSet: SharedPrefs.removeFromSet,
  setContains: SharedPrefs.setContains,
}

let \"WidgetInfo": widgetInfo = {
  isInstalled: WidgetInfo.isInstalled,
}

let \"VisibilityView" = VisibilityView.make

let \"AudioCategory": dict<SwissArmyTypes.audioCategory> = dict{
  "Ambient": #AVAudioSessionCategoryAmbient,
  "Playback": #AVAudioSessionCategoryPlayback,
  "_SoloAmbient": #AVAudioSessionCategorySoloAmbient,
  "_Record": #AVAudioSessionCategoryRecord,
  "_PlayAndRecord": #AVAudioSessionCategoryPlayAndRecord,
  "_MultiRoute": #AVAudioSessionCategoryMultiRoute,
}
