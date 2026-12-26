module Profile = ProfileModeration

type layout = [#row | #grid]
type options = {layout?: layout, enabled?: bool}
type item = {convo: Util.convoWithDetails, primaryMember: Profile.view}
@get external rawLayout: options => Nullable.t<layout> = "layout"
@get external rawEnabled: options => Nullable.t<bool> = "enabled"
@get external rawAccount: BadgeUi.session => Nullable.t<BadgeUi.account> = "currentAccount"
@get external rawPrimaryMember: Util.convoWithDetails => Nullable.t<Profile.view> = "primaryMember"
@get external muted: DmLexicon.convo => Nullable.t<bool> = "muted"
@get external rawConvos: DmListQueries.page => Nullable.t<array<DmLexicon.convo>> = "convos"

let gridColumns = 3
let gridMaxChats = gridColumns * 8

@obj external recentLayoutOptions: (~layout: Nullable.t<layout>) => options = ""

let useRecentChats = options => {
  let layout =
    options === Nullable.undefined ? Nullable.make(#row) : rawLayout(Nullable.getUnsafe(options))
  let enabled =
    options === Nullable.undefined ? Nullable.make(true) : rawEnabled(Nullable.getUnsafe(options))
  let enabled = enabled === Nullable.undefined ? Nullable.make(true) : enabled
  let currentAccount = rawAccount(BadgeUi.useSession())
  let isGrid = layout === Nullable.make(#grid)
  let data = DmListQueries.useListConvosQuery(
    DmListQueries.recentOptions(
      ~enabled,
      ~status=#accepted,
      ~lockStatus=#unlocked,
      ~limit=isGrid ? Nullable.make(gridMaxChats + 6) : Nullable.undefined,
    ),
  ).data
  let recent = switch data {
  | Nullable.Value(data) =>
    switch JsArray.getNullable(data.pages, 0) {
    | Nullable.Value(page) => rawConvos(page)
    | _ => Nullable.undefined
    }
  | _ => Nullable.undefined
  }
  switch recent {
  | Nullable.Value(convos) =>
    Nullable.make(
      convos
      ->Array.flatMap(convo => {
        let did = switch currentAccount {
        | Nullable.Value(account) => Some(account.did)
        | _ => None
        }
        switch Util.parseConvoView(convo, did) {
        | Null.Value(convo) =>
          switch rawPrimaryMember(convo) {
          | Nullable.Value(primaryMember)
            if Profile.handle(primaryMember) != "missing.invalid" &&
              !JsValue.isTruthy(muted(convo.view)) => [{convo, primaryMember}]
          | _ => []
          }
        | _ => []
        }
      })
      ->Array.slice(~start=0, ~end=isGrid ? gridMaxChats : 10),
    )
  | _ => Nullable.undefined
  }
}
