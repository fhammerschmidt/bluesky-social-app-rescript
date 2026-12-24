// Expo's native registry is open to additional icon names; preserve raw false.
@unboxed type result = Name(string) | @as(false) Failed
@module("@bsky.app/expo-dynamic-app-icon") external getAppIcon: unit => result = "getAppIcon"

@module("@bsky.app/expo-dynamic-app-icon")
external setAppIcon: Nullable.t<string> => result = "setAppIcon"

@module("react") external useIconState: (unit => result) => (result, result => unit) = "useState"
