module U = StarterPackCardUi
module Pack = RescriptAtproto.StarterPackView
module Profile = Bindings.ProfileModeration
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module Lingui = Bindings.Lingui
module V = Bindings.JsValue

type cardProps = {starterPack: U.pack}

let \"Card" = React.component((props: cardProps) => {
  let {starterPack} = props
  let record = Pack.record(starterPack)
  let creator = Pack.creator(starterPack)
  let joinedAllTimeCount = Pack.joinedAllTimeCount(starterPack)->Nullable.toOption->Option.getOr(0.)
  let {translate: l} = Lingui.useLingui()
  let t = Ui.useTheme()
  let {currentAccount} = U.useSession()
  let isOwnStarterPack =
    Pack.optionalCreator(starterPack)->Nullable.toOption->Option.map(Profile.did) ===
      currentAccount->Nullable.toOption->Option.map(account => account.did)
  switch LexiconBindings.asType(LexiconBindings.starterPack, record) {
  | Nullable.Value(record) =>
    <View style={Style.Array([Ui.wFull, Ui.gapMd])}>
      <View style={Style.Array([Ui.flexRow, Ui.gapSm, Ui.wFull])}>
        {React.jsx(
          SvgIconStarterPack.\"StarterPackMultiPathLarge",
          dict{"width": V.toUnknown(40), "gradient": V.toUnknown("sky")},
        )}
        <View style={Style.Array([Ui.flex1])}>
          <Ui.Text
            emoji=true
            style={Style.Array([Ui.textMd, Ui.fontSemiBold, Ui.leadingSnug])}
            numberOfLines=2.
          >
            {React.string(record.name)}
          </Ui.Text>
          <Ui.Text
            emoji=true
            style={Style.Array([Ui.leadingSnug, Style.Object(t.atoms.text_contrast_medium)])}
            numberOfLines=1.
          >
            {React.string(
              isOwnStarterPack
                ? l(Lingui.msg({message: "Starter Pack by you"}))
                : l(
                    Lingui.msgTag`Starter Pack by ${Lingui.Text(
                      Handles.sanitizeHandle(Profile.handle(creator), Some("@"), None),
                    )}`,
                  ),
            )}
          </Ui.Text>
        </View>
      </View>
      {switch record.description {
      | Nullable.Value(description) if description !== "" =>
        <Ui.Text emoji=true numberOfLines=3. style={Style.Array([Ui.leadingSnug])}>
          {React.string(description)}
        </Ui.Text>
      | _ => React.null
      }}
      {joinedAllTimeCount >= 50.
        ? <Ui.Text
            style={Style.Array([Ui.fontSemiBold, Style.Object(t.atoms.text_contrast_medium)])}
          >
            {Lingui.trans(
              Lingui.msg({
                message: `${Lingui.pluralOtherText(
                    joinedAllTimeCount,
                    {other: "# users have"},
                  )} joined!`,
                comment: "Number of users (always at least 50) who have joined Bluesky using a specific Starter Pack",
              }),
            )}
          </Ui.Text>
        : React.null}
    </View>
  | _ => React.null
  }
})

type linkInfo = {rkey: string, handleOrDid: string}

let linkInfo = view => {
  let rkey = RescriptAtproto.AtUri.make(Pack.uri(view))->RescriptAtproto.AtUri.rkey
  let creator = Pack.creator(view)
  let handle = Profile.handle(creator)
  {rkey, handleOrDid: V.isTruthy(handle) ? handle : Profile.did(creator)}
}

type linkProps = {view: U.pack}
type link = {to: string, label: string, precache: unit => unit}

let useStarterPackLink = (props: linkProps) => {
  let {view} = props
  let {translate: l} = Lingui.useLingui()
  let qc = Bindings.ReactQuery.useQueryClient()
  let {rkey, handleOrDid} = React.useMemo1(() => linkInfo(view), [view])
  let precache = () => {
    U.precacheResolvedUri(qc, view->Pack.creator->Profile.handle, view->Pack.creator->Profile.did)
    StarterPackQueries.precacheStarterPack(qc, view)
  }
  {
    to: `/starter-pack/${handleOrDid}/${rkey}`,
    label: switch LexiconBindings.asType(LexiconBindings.starterPack, Pack.record(view)) {
    | Nullable.Value(record) => l(Lingui.msgTag`Navigate to ${Lingui.Text(record.name)}`)
    | _ => l(Lingui.msg({message: "Navigate to Starter Pack"}))
    },
    precache,
  }
}

type baseLinkProps = {starterPack: U.pack, onPress?: unit => unit, children: unknown}

let \"Link" = React.component((props: baseLinkProps) => {
  let {starterPack, children} = props
  let {translate: l} = Lingui.useLingui()
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let record = Pack.record(starterPack)
  let {rkey, handleOrDid} = React.useMemo1(() => linkInfo(starterPack), [starterPack])
  switch LexiconBindings.asType(LexiconBindings.starterPack, record) {
  | Nullable.Value(record) =>
    <U.BaseLink
      to={`/starter-pack/${handleOrDid}/${rkey}`}
      label={l(Lingui.msgTag`Navigate to ${Lingui.Text(record.name)}`)}
      onPress={() => {
        U.precacheResolvedUri(
          queryClient,
          starterPack->Pack.creator->Profile.handle,
          starterPack->Pack.creator->Profile.did,
        )
        StarterPackQueries.precacheStarterPack(queryClient, starterPack)
      }}
      style={Style.Array([Ui.flexCol, U.alignStart])}
    >
      {children}
    </U.BaseLink>
  | _ => React.null
  }
})

module CardView = {
  let make = \"Card"
}

type defaultProps = {starterPack: Nullable.t<U.pack>}

let \"Default" = React.component((props: defaultProps) =>
  switch props.starterPack {
  | Nullable.Value(starterPack) =>
    React.jsx(\"Link", {starterPack, children: V.toUnknown(<CardView starterPack />)})
  | _ => React.null
  }
)

let make = \"Default"

let \"Embed" = React.component((props: cardProps) => {
  let {starterPack} = props
  let t = Ui.useTheme()
  let imageUri = U.getStarterPackOgCard(starterPack)
  <View
    style={Style.Array([
      Ui.border,
      U.roundedSm,
      Ui.overflowHidden,
      Style.Object(t.atoms.border_contrast_low),
    ])}
  >
    {React.jsx(
      \"Link",
      {
        starterPack,
        children: V.toUnknown(
          <>
            <Bindings.ExpoImage.StringSource
              source=imageUri
              style={Style.Array([Ui.wFull, U.aspectCard])}
              accessibilityIgnoresInvertColors=true
            />
            <View style={Style.Array([Ui.pxSm, U.pyMd])}>
              <CardView starterPack />
            </View>
          </>,
        ),
      },
    )}
  </View>
})
