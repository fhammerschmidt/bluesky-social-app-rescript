type nativeEntryPoint = [#ShareMenu | #LongPress | #PostMenu]

type subjectType = [#post | #profile | #feed | #list]

type sharePressCopyLink = {uri: string, subjectType?: subjectType}

type sharePressNativeShare = {
  uri: string,
  authorDid: string,
  subjectType?: subjectType,
  entryPoint: nativeEntryPoint,
  os: NativeApi.Platform.os,
}

type shareNativeShareResult = {
  uri: string,
  authorDid: string,
  subjectType?: subjectType,
  entryPoint: nativeEntryPoint,
  status: [#shared | #dismissed | #failed],
  target?: string,
}

type sharePressOpenDmSearch = {uri: string, authorDid: string, subjectType?: subjectType}

type sharePressRecentDm = {
  uri: string,
  authorDid: string,
  subjectType?: subjectType,
  position: float,
}

type shareDmSend = {
  uri: string,
  authorDid: string,
  source?: [#recentChat | #chatSearch],
  convoId: string,
  isGroup: bool,
}

type sharePressEmbed = {uri: string}

type sharePressPlatform = {
  uri: string,
  authorDid: string,
  subjectType?: subjectType,
  platform: Catalog.id,
  position: float,
}

type sharePlatformOpenFailed = {
  uri: string,
  authorDid: string,
  subjectType?: subjectType,
  platform: Catalog.id,
  step?: Share.step,
  error?: string,
  appState?: string,
}

type sharePressPostImage = {uri: string, authorDid: string, mode: Const.mode}

type sharePostImageShare = {uri: string, authorDid: string, mode: Const.mode, sky: Const.sky}

type sharePostImageFailed = {
  uri: string,
  authorDid: string,
  mode: Const.mode,
  action: [#share | #save],
  reason: [#notInstalled | #noPermission | #error],
}

// The native share result is a tagged object; merging it preserves the actual
// target key presence (shared vs dismissed) and field order.
type nativeResultPrefix = {
  uri: string,
  authorDid: string,
  subjectType?: subjectType,
  entryPoint: nativeEntryPoint,
}

@val @scope("Object")
external nativeResult: (nativeResultPrefix, Sharing.shareResult) => shareNativeShareResult =
  "assign"
