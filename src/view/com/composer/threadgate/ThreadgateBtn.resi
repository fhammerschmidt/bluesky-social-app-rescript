type allowSetting = {
  @as("type") kind: [#everybody | #nobody | #mention | #following | #followers | #list],
}

type postgate = dict<unknown>

type props = {
  postgate: postgate,
  onChangePostgate: postgate => unit,
  threadgateAllowUISettings: array<allowSetting>,
  onChangeThreadgateAllowUISettings: array<allowSetting> => unit,
  hasPoll?: bool,
  style?: Bindings.NativeStyle.t,
}

let \"ThreadgateBtn": React.component<props>
