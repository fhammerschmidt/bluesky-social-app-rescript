module View = Bindings.NativeView
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Ui = RescriptUi
module Lingui = Bindings.Lingui
module AtUri = RescriptAtproto.AtUri
module Embed = StandardSiteEmbedView
module EmbedUtils = StandardSiteEmbedUtils

type props = {
  @as("type") kind?: [#document | #publication],
  view: Embed.t,
  preview?: bool,
}

type item = {key: string, node: React.element}

let \"StandardSiteMetaRow" = React.component((props: props) => {
  let t = Ui.useTheme()
  let view = props.view
  let kind = props.kind->Option.getOr(#document)
  let highlightedPublisher = switch Publishers.matchStandardSiteHostByPublication(view) {
  | Null.Value(_) => true
  | Null.Null => false
  }
  let predicate =
    kind == #document
      ? EmbedUtils.isStandardSiteDocumentUri
      : EmbedUtils.isStandardSitePublicationUri
  let didsFromRecords =
    view.associatedRefs
    ->Nullable.toOption
    ->Option.map(refs =>
      refs->Array.filter(predicate)->Array.map(ref => AtUri.make(ref.uri)->AtUri.host)
    )
    ->Option.getOr([])
  // There should only be one document, but keep the original eager ref scan.
  let authorDid = didsFromRecords->Array.get(0)
  let authorProfile = switch authorDid {
  | Some(authorDid) if JsValue.isTruthy(authorDid) =>
    view.associatedProfiles
    ->Nullable.toOption
    ->Option.flatMap(profiles => profiles->Array.find(profile => profile.did == authorDid))
  | _ => None
  }
  let articleDomain = UrlHelpers.toNiceDomain(view.uri)
  let articlePublisher = Publishers.matchStandardSiteHostByUrl(Nullable.make(view.uri))
  let domainHandleMatch = switch authorProfile {
  | Some(profile) if JsValue.isTruthy(profile.handle) =>
    articleDomain == profile.handle || articleDomain->String.endsWith("." ++ profile.handle)
  | _ => false
  }
  let metaTextStyle = Style.Array([
    Ui.textXs,
    Ui.leadingTight,
    Style.Object(t.atoms.text_contrast_medium),
  ])
  let items: array<item> = []
  if !highlightedPublisher && !domainHandleMatch {
    let domainIcon = switch articlePublisher {
    | Null.Value(publisher) =>
      React.jsx(
        publisher.icon,
        dict{
          "size": JsValue.toUnknown("xs"),
          "fill": JsValue.toUnknown(t.atoms.text_contrast_medium->Ui.color),
        },
      )
    | _ => React.null
    }
    items
    ->Array.push({
      key: "domain",
      node: <View style={Style.Array([Ui.flexShrink, Ui.flexRow, Ui.alignCenter, Ui.gap2xs])}>
        {domainIcon}
        <Ui.Text numberOfLines={1.0} style={Style.Array([metaTextStyle, Ui.flexShrink])}>
          {React.string(articleDomain)}
        </Ui.Text>
      </View>,
    })
    ->ignore
  }
  switch authorProfile {
  | Some(authorProfile) =>
    items
    ->Array.push({
      key: "author",
      node: <Ui.Text numberOfLines={1.0} style={Style.Array([metaTextStyle])}>
        {Lingui.trans(Lingui.msgTag`by @${Lingui.Text(authorProfile.handle)}`)}
      </Ui.Text>,
    })
    ->ignore
  | None => ()
  }
  if items->Array.length == 0 {
    React.null
  } else {
    <View style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapXs, Ui.z10])}>
      {items
      ->Array.mapWithIndex((item, i) =>
        <React.Fragment key={item.key}>
          {i > 0 ? <Ui.Text style={metaTextStyle}>{React.string("•")}</Ui.Text> : React.null}
          {item.node}
        </React.Fragment>
      )
      ->React.array}
    </View>
  }
})

let make = \"StandardSiteMetaRow"
