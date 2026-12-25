module Style = Bindings.NativeStyle

type phoneRequest = {phone: string}

@module("#/lexicons") @scope(("app", "bsky", "contact"))
external startPhoneVerification: RescriptAtproto.Client.method<phoneRequest, unit> =
  "startPhoneVerification"

type gutters = (float, [#wide])
@module("#/alf") external useGutters: gutters => Style.t = "useGutters"
type phoneKeyboard = {ios: [#"number-pad" | #"phone-pad"], android: [#"number-pad" | #"phone-pad"]}

@module("#/alf")
external phoneKeyboard: phoneKeyboard => option<[#"number-pad" | #"phone-pad"]> = "platform"

@module("#/alf") external androidReturnKey: [#next] => option<[#next]> = "android"

@module("#/lib/constants") @scope(("urls", "website", "support"))
external privacyPolicy: string = "findFriendsPrivacyPolicy"

module Content = {
  type props = {
    contentContainerStyle: Style.t,
    keyboardShouldPersistTaps?: [#handled | #always],
    bounces?: bool,
    children: React.element,
  }

  @module("#/components/Layout") external make: React.component<props> = "Content"
}

type verifyRequest = {code: string, phone: string}
type verification = {token: string}

@module("#/lexicons") @scope(("app", "bsky", "contact"))
external verifyPhone: RescriptAtproto.Client.method<verifyRequest, verification> = "verifyPhone"
