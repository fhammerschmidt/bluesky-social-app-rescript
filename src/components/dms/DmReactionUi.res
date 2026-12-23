module Style = Bindings.NativeStyle
module Ui = RescriptUi

type layoutPreset

@module("react-native") @scope(("LayoutAnimation", "Presets"))
external easeInEaseOut: layoutPreset = "easeInEaseOut"

@module("react-native") @scope("LayoutAnimation")
external configureNext: layoutPreset => unit = "configureNext"

@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isWeb: bool = "IS_WEB"
@module("react") external useStringState: string => (string, string => unit) = "useState"
@module("react") external useNullState: Null.t<'a> => (Null.t<'a>, Null.t<'a> => unit) = "useState"

@module("#/components/Prompt")
external usePromptControl: unit => BadgeUi.dialogControl = "usePromptControl"

@get external relatedProfiles: Util.convoState => Util.relatedProfiles = "relatedProfiles"
@send external deleteMessage: (Util.convoState, string) => promise<unknown> = "deleteMessage"
@send external thenDelete: (promise<unknown>, unit => unit) => promise<unknown> = "then"
