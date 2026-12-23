module Style = Bindings.NativeStyle
module Ui = RescriptUi

@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isWeb: bool = "IS_WEB"
@module("react") external useStringState: string => (string, string => unit) = "useState"
@module("react") external useNullState: Null.t<'a> => (Null.t<'a>, Null.t<'a> => unit) = "useState"

@module("#/components/Prompt")
external usePromptControl: unit => BadgeUi.dialogControl = "usePromptControl"

@get external relatedProfiles: Util.convoState => Util.relatedProfiles = "relatedProfiles"
@send external deleteMessage: (Util.convoState, string) => promise<unknown> = "deleteMessage"
@send external thenDelete: (promise<unknown>, unit => unit) => promise<unknown> = "then"
