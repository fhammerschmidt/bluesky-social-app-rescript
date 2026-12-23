module Profile = Bindings.ProfileModeration
module Pack = RescriptAtproto.StarterPackView
module Style = Bindings.NativeStyle
module Ui = RescriptUi

type pack = Pack.t<Profile.view>
type account = {did: string}
type session = {currentAccount: Nullable.t<account>}
@module("#/state/session") external useSession: unit => session = "useSession"

@module("#/state/queries/resolve-uri")
external precacheResolvedUri: (Bindings.ReactQuery.client, string, string) => unit =
  "precacheResolvedUri"

@module("#/state/queries/starter-packs")
external precacheStarterPack: (Bindings.ReactQuery.client, pack) => unit = "precacheStarterPack"

@module("#/lib/strings/starterPack")
external getStarterPackOgCard: pack => string = "getStarterPackOgCard"

module BaseLink = {
  type props = {to: string, label: string, onPress: unit => unit, style: Style.t, children: unknown}
  @module("#/components/Link") external make: React.component<props> = "Link"
}

@module("#/alf") @scope("atoms") external alignStart: Style.t = "align_start"
@module("#/alf") @scope("atoms") external roundedSm: Style.t = "rounded_sm"
@module("#/alf") @scope("atoms") external aspectCard: Style.t = "aspect_card"
@module("#/alf") @scope("atoms") external pyMd: Style.t = "py_md"
