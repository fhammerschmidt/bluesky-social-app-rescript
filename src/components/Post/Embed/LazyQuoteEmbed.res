module Style = NativeStyle

type props = {uri: string, linkDisabled?: bool}
@get external resultType: ResolveLink.resolvedLink => string = "type"
@get external resultKind: ResolveLink.resolvedLink => string = "kind"
@get external postView: ResolveLink.resolvedLink => RescriptAtproto.PostView.t = "view"

@module("#/state/queries/postgate/util")
external createEmbedViewRecordFromPost: RescriptAtproto.PostView.t => Post.postRecord =
  "createEmbedViewRecordFromPost"

let \"LazyQuoteEmbed" = React.component(({uri, ?linkDisabled}: props) => {
  let theme = RescriptUi.useTheme()
  let data = ResolveLink.useResolveLinkQuery(uri)->ReactQuery.fullNullableData
  let view = React.useMemo1(() =>
    switch data {
    | Nullable.Value(data)
      if JsValue.isTruthy(data) && resultType(data) == "record" && resultKind(data) == "post" =>
      Some(createEmbedViewRecordFromPost(postView(data)))
    | _ => None
    }
  , [data])
  switch view {
  | Some(view) if JsValue.isTruthy(view) =>
    <PostEmbedUi.QuoteEmbed embed={{kind: #post, view}} linkDisabled=?linkDisabled />
  | _ =>
    <NativeView
      style={Style.Array([
        RescriptUi.wFull,
        RescriptUi.roundedMd,
        Style.Object(theme.atoms.bg_contrast_25),
        Style.Object(dict{"height": JsValue.toUnknown(68)}),
      ])}
    />
  }
})
