module Style = Bindings.NativeStyle

type session = {currentAccount: Nullable.t<StarterPackCardUi.account>, hasSession: bool}
@module("#/state/session") external useSession: unit => session = "useSession"

type requestAccount = {requestedAccount: [#new]}
type loggedOutControls = {requestSwitchToAccount: requestAccount => unit}

@module("#/state/shell/logged-out")
external useLoggedOutViewControls: unit => loggedOutControls = "useLoggedOutViewControls"

type progressControls = {captureAction: ([#follow], int) => unit}

@module("#/state/shell/progress-guide")
external useProgressGuideControls: unit => progressControls = "useProgressGuideControls"

type packReference = {uri: string, cid: string}

@module("#/screens/Onboarding/onboardingFollow")
external bulkWriteFollows: (
  RescriptAtproto.Client.t,
  RescriptAtproto.Client.t,
  array<string>,
  packReference,
) => promise<Map.t<string, string>> = "bulkWriteFollows"

@module("#/lib/batchedUpdates") external batchedUpdates: (unit => unit) => unit = "batchedUpdates"

@module("./starterPackNativeFollow")
external followStarterPackMembers: (
  unit => bool,
  unit => promise<array<RescriptAtproto.Graph.listItemView>>,
  array<RescriptAtproto.Graph.listItemView> => array<string>,
  array<string> => promise<Map.t<string, string>>,
  Bindings.JsPromise.reason => unit,
  Bindings.JsPromise.reason => unit,
  (array<string>, Map.t<string, string>) => unit,
) => promise<unit> = "followStarterPackMembers"

@get
external creatorLink: StarterPackQueryContext.pack => Nullable.t<AvatarPreviewUi.profileLink> =
  "creator"

@module("#/lib/routes/links")
external makeProfileLink: Nullable.t<AvatarPreviewUi.profileLink> => string = "makeProfileLink"

@get
external descriptionFacets: LexiconBindings.starterPackRecord => option<
  array<Bindings.RichText.facet>,
> = "descriptionFacets"

module Button = {
  type props<'a> = {
    label: string,
    hitSlop?: RescriptUi.hitSlop,
    variant?: [#solid],
    color: [#primary],
    size: [#small | #large],
    disabled?: bool,
    onPress: unit => 'a,
    style?: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props<'a>> = "Button"
}
