type allowSetting = ComposerDraftTypes.allowSetting

type postgate = dict<unknown>

type props = {
  postgate: postgate,
  onChangePostgate: postgate => unit,
  threadgateAllowUISettings: array<allowSetting>,
  onChangeThreadgateAllowUISettings: array<allowSetting> => unit,
  hasPoll?: bool,
  style?: NativeStyle.t,
}

let \"ThreadgateBtn": React.component<props>
