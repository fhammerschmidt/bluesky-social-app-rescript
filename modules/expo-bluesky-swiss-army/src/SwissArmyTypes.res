type audioCategory = [
  | #AVAudioSessionCategoryAmbient
  | #AVAudioSessionCategoryPlayback
  | #AVAudioSessionCategorySoloAmbient
  | #AVAudioSessionCategoryRecord
  | #AVAudioSessionCategoryPlayAndRecord
  | #AVAudioSessionCategoryMultiRoute
]

type instagramStoryOptions = {
  appId: string,
  backgroundImage?: string,
  stickerImage?: string,
  backgroundTopColor?: string,
  backgroundBottomColor?: string,
}

type googlePlayReferrer = {
  installReferrer?: string,
  clickTimestamp?: float,
  installTimestamp?: float,
}

type referrer = {referrer: string, hostname: string}

type shareResult = {action: [#sharedAction | #dismissedAction], target?: string}

@unboxed
type preferenceValue =
  | Text(string)
  | Number(float)
  | Boolean(bool)
  | @as(null) Null
  | @as(undefined) Undefined

type visibilityProps = {
  children: React.element,
  onChangeStatus: bool => unit,
  enabled: bool,
}
