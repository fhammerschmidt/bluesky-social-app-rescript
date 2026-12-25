module V = Bindings.JsValue
module View = Bindings.NativeView
module Style = Bindings.NativeStyle
module Ui = RescriptUi

type gifProps = {onRemove: unit => unit, gif: GifPickerTypes.gif}
type linkProps = {uri: string, hasQuote: bool, onRemove: unit => unit, style?: Style.t}
type thumbSource = {path: Nullable.t<string>}
type thumb = {source: thumbSource}
// Resolved links are JS discriminated objects; their view and record payloads
// are forwarded structurally, preserving fields outside this component's view.
type resolved
@get external kind: resolved => option<string> = "kind"
@get external type_: resolved => string = "type"
@get external title: resolved => Nullable.t<string> = "title"
@get external uri: resolved => string = "uri"
@get external description: resolved => Nullable.t<string> = "description"
@get external thumb: resolved => Nullable.t<thumb> = "thumb"
@get external authorDid: resolved => option<string> = "authorDid"
@get external payload: resolved => unknown = "data"
@get external code: resolved => string = "code"
@get external view: resolved => Nullable.t<dict<unknown>> = "view"
@get external viewRecord: resolved => dict<unknown> = "view"
@get external externalView: dict<unknown> => Nullable.t<dict<unknown>> = "external"
@get external viewTitle: dict<unknown> => Nullable.t<string> = "title"
@get external viewDescription: dict<unknown> => Nullable.t<string> = "description"
@get external viewThumb: dict<unknown> => Nullable.t<string> = "thumb"

@get
external gifMedia: GifPickerTypes.mediaFormats => Nullable.t<GifPickerTypes.mediaObject> = "gif"

let thumbPath = data =>
  switch data->thumb {
  | Nullable.Value(thumb) => thumb.source.path
  | _ => Nullable.undefined
  }

let externalOf = (data: resolved) =>
  data->view->Nullable.toOption->Option.flatMap(v => v->externalView->Nullable.toOption)

let fallback = (value, defaultValue) =>
  switch value {
  | Some(v) if V.isTruthy(v) => v
  | _ => defaultValue
  }

let titleOr = (data, uri) => fallback(data->title->Nullable.toOption, uri)
type queryResult = {data: Nullable.t<resolved>, error: Nullable.t<unknown>}

@module("#/state/queries/resolveLink")
external useResolveGifQuery: GifPickerTypes.gif => queryResult = "useResolveGifQuery"

@module("#/state/queries/resolveLink")
external useResolveLinkQuery: string => queryResult = "useResolveLinkQuery"

@module("#/lib/strings/errors") external cleanError: unknown => string = "cleanError"
@get external borderContrastMedium: Ui.themeAtoms => Ui.colorAtom = "border_contrast_medium"
@get external negative400: Ui.palette => string = "negative_400"
@get external atmosphereFlag: PostUi.features => string = "AtmosphereScreenEnable"
@module("#/alf") @scope("atoms") external overflowHidden: Style.t = "overflow_hidden"
@module("#/alf") @scope("atoms") external roundedSm: Style.t = "rounded_sm"
@module("#/alf") @scope("atoms") external border: Style.t = "border"
@module("#/alf") @scope("atoms") external py5xl: Style.t = "py_5xl"
@module("#/alf") @scope("atoms") external pMd: Style.t = "p_md"
@module("#/alf") @scope("atoms") external alignStart: Style.t = "align_start"
@module("#/alf") @scope("atoms") external mbXl: Style.t = "mb_xl"
@module("#/alf") @scope("atoms") external mt0: Style.t = "mt_0"

type link = {title: string, uri: string, description: Nullable.t<string>, thumb: Nullable.t<string>}

module PostEmbed = {
  type props = {link: link, hideAlt: bool}

  @module("#/components/Post/Embed/ExternalEmbed/PostExternalEmbed")
  external make: React.component<props> = "ExternalEmbed"
}

type content

type atmosphereLink = {
  uri: string,
  title: string,
  description: Nullable.t<string>,
  thumb: Nullable.t<string>,
}

type atmosphereEmbed = {@as("external") external_: atmosphereLink, data: unknown}

@module("#/components/atmosphere/AtmospherePostEmbed")
external getAtmospherePostEmbedContent: atmosphereEmbed => Nullable.t<content> =
  "getAtmospherePostEmbedContent"

module AtmospherePostEmbed = {
  type props = {content: content, @as("external") external_: atmosphereLink, style: Style.t}

  @module("#/components/atmosphere/AtmospherePostEmbed")
  external make: React.component<props> = "AtmospherePostEmbed"
}

type provider

@module("#/components/Post/Embed/AtCard/atCardProviders")
external getAtCardProvider: string => Nullable.t<provider> = "getAtCardProvider"

@module("#/components/Post/Embed/StandardSiteEmbed/standardSiteEmbedUtils")
external isStandardSiteEmbed: Nullable.t<dict<unknown>> => bool = "isStandardSiteEmbed"

type cardProps = {preview: bool, authorDid: option<string>, view: dict<unknown>}

module AtCard = {
  @module("#/components/Post/Embed/AtCard/AtCard")
  external make: React.component<cardProps> = "AtCard"
}

module StandardSiteEmbed = {
  @module("#/components/Post/Embed/StandardSiteEmbed/StandardSiteEmbed")
  external make: React.component<cardProps> = "StandardSiteEmbed"
}

module JoinRequestEmbed = {
  type props = {code: string, preview: Nullable.t<dict<unknown>>}

  @module("#/components/Post/Embed/JoinRequestEmbed")
  external make: React.component<props> = "JoinRequestEmbed"
}

type recordEmbed = {@as("type") kind: [#feed | #list], view: dict<unknown>}

module FeedEmbed = {
  type props = {embed: recordEmbed}

  @module("#/components/Post/Embed/FeedEmbed")
  external make: React.component<props> = "ModeratedFeedEmbed"
}

module ListEmbed = {
  type props = {embed: recordEmbed}

  @module("#/components/Post/Embed/ListEmbed")
  external make: React.component<props> = "ModeratedListEmbed"
}

module StarterPack = {
  type props = {starterPack: dict<unknown>}

  @module("#/components/StarterPack/StarterPackCard")
  external make: React.component<props> = "Embed"
}

module Loader = {
  type props = {size: [#xl]}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

module Container = {
  @react.component
  let make = (~style: option<Style.t>=?, ~children) => {
    let t = Ui.useTheme()
    <View
      style={Style.Array([
        roundedSm,
        border,
        Ui.alignCenter,
        Ui.justifyCenter,
        py5xl,
        Style.Object(t.atoms.bg_contrast_25),
        Style.Object(t.atoms->borderContrastMedium),
        style->Option.getOr(Style.Undefined),
      ])}
    >
      {children}
    </View>
  }
}

let errorContainer = (t: Ui.theme, uri, error) =>
  <Container style={Style.Array([alignStart, pMd, Ui.gapXs])}>
    <Ui.Text numberOfLines=1. style={Style.Object(t.atoms.text_contrast_high)}>
      {React.string(uri)}
    </Ui.Text>
    <Ui.Text
      numberOfLines=2.
      style={Style.Array([Style.Object(dict{"color": V.toUnknown(t.palette->negative400)})])}
    >
      {React.string(cleanError(error))}
    </Ui.Text>
  </Container>

let pointerStyle = value => Style.Object(dict{"pointerEvents": V.toUnknown(value)})

let \"ExternalEmbedGif" = ({onRemove, gif}: gifProps) => {
  let t = Ui.useTheme()
  let {data, error} = useResolveGifQuery(gif)
  let linkInfo: option<link> = React.useMemo1(() =>
    switch data {
    | Nullable.Value(data) if V.isTruthy(data) =>
      Some(
        (
          {
            title: switch data->title {
            | Nullable.Value(title) => title
            | _ => data->uri
            },
            uri: data->uri,
            description: data->description->Nullable.toOption->Option.getOr("")->Nullable.make,
            thumb: thumbPath(data),
          }: link
        ),
      )
    | _ => None
    }
  , [data])
  let aspectRatio = switch gif.media_formats->gifMedia {
  | Nullable.Value(media) if V.isTruthy(media.dims) =>
    let (w, h) = media.dims
    w > 0. && h > 0. ? w /. h : 16. /. 9.
  | _ => 16. /. 9.
  }
  let loadingStyle = Style.Object(
    dict{"aspectRatio": V.toUnknown(aspectRatio), "width": V.toUnknown("100%")},
  )
  <View style={Style.Array([overflowHidden, Style.Object(t.atoms->borderContrastMedium)])}>
    {switch linkInfo {
    | Some(link) =>
      <View style={pointerStyle("auto")}>
        <PostEmbed link hideAlt=true />
      </View>
    | None =>
      switch error {
      | Nullable.Value(error) if V.isTruthy(error) => errorContainer(t, gif.url, error)
      | _ =>
        <Container style=loadingStyle>
          <Loader size=#xl />
        </Container>
      }
    }}
    {React.jsx(ExternalEmbedRemoveBtn.\"ExternalEmbedRemoveBtn", {onRemove: onRemove})}
  </View>
}

let \"ExternalEmbedGif" = React.component(\"ExternalEmbedGif")

let externalLink = (data, uri): link => {
  title: titleOr(data, uri),
  uri,
  description: data->description,
  thumb: thumbPath(data),
}

let externalCard = (data, uri) => {
  let atProvider = getAtCardProvider(uri)
  let standard = switch data->view {
  | Nullable.Value(view) if V.isTruthy(view) => isStandardSiteEmbed(data->viewRecord->externalView)
  | _ => false
  }
  if standard || V.isTruthy(atProvider) {
    let authorDid = data->authorDid
    // Copy first, preserving the original native object-spread getter order and unknown fields.
    let base = dict{...externalOf(data)->Option.getOr(dict{})}
    let title = switch externalOf(data)->Option.flatMap(v => v->viewTitle->Nullable.toOption) {
    | Some(title) if V.isTruthy(title) => title
    | _ => titleOr(data, uri)
    }
    let description = switch externalOf(data)->Option.flatMap(v =>
      v->viewDescription->Nullable.toOption
    ) {
    | Some(description) if V.isTruthy(description) => Nullable.make(description)
    | _ => data->description
    }
    let thumb = switch thumbPath(data) {
    | Nullable.Value(path) if V.isTruthy(path) => Nullable.make(path)
    | _ =>
      switch externalOf(data) {
      | Some(v) => v->viewThumb
      | None => Nullable.undefined
      }
    }
    let props = {
      preview: true,
      authorDid,
      view: dict{
        ...base,
        "title": V.toUnknown(title),
        "uri": V.toUnknown(uri),
        "description": V.toUnknown(description),
        "thumb": V.toUnknown(thumb),
      },
    }
    V.isTruthy(atProvider)
      ? React.jsx(AtCard.make, props)
      : React.jsx(StandardSiteEmbed.make, props)
  } else {
    <PostEmbed link={externalLink(data, uri)} hideAlt=true />
  }
}

let linkComponent = (data, uri, atmosphereEnabled) => {
  let result = switch data {
  | Nullable.Value(data) if V.isTruthy(data) =>
    switch data->type_ {
    | "external" =>
      if atmosphereEnabled {
        let external_: atmosphereLink = {
          uri,
          title: titleOr(data, uri),
          description: data->description,
          thumb: thumbPath(data),
        }
        switch getAtmospherePostEmbedContent({external_, data: data->payload}) {
        | Nullable.Value(content) if V.isTruthy(content) =>
          Some(<AtmospherePostEmbed content external_ style=mt0 />)
        | _ => Some(externalCard(data, uri))
        }
      } else {
        Some(externalCard(data, uri))
      }
    | "chat-invite" => Some(<JoinRequestEmbed code={data->code} preview={data->view} />)
    | _ =>
      switch data->kind {
      | Some("feed") =>
        Some(
          <FeedEmbed
            embed={{
              kind: #feed,
              view: dict{
                "$type": V.toUnknown("app.bsky.feed.defs#generatorView"),
                ...data->viewRecord,
              },
            }}
          />,
        )
      | Some("list") =>
        Some(
          <ListEmbed
            embed={{
              kind: #list,
              view: dict{"$type": V.toUnknown("app.bsky.graph.defs#listView"), ...data->viewRecord},
            }}
          />,
        )
      | Some("starter-pack") => Some(<StarterPack starterPack={data->viewRecord} />)
      | _ => None
      }
    }
  | _ => None
  }
  result
}

let \"ExternalEmbedLink" = ({uri, hasQuote, onRemove, ?style}: linkProps) => {
  let t = Ui.useTheme()
  let features = PostUi.useAnalytics()->PostUi.features
  let atmosphereEnabled = features->PostUi.enabled(features->atmosphereFlag)
  let {data, error} = useResolveLinkQuery(uri)
  let component = React.useMemo3(
    () => linkComponent(data, uri, atmosphereEnabled),
    (data, uri, atmosphereEnabled),
  )
  let recordWithQuote = switch data {
  | Nullable.Value(data) => data->type_ == "record" && hasQuote
  | _ => false
  }
  if recordWithQuote {
    React.null
  } else {
    <View
      style={Style.Array([
        mbXl,
        overflowHidden,
        Style.Object(t.atoms->borderContrastMedium),
        style->Option.getOr(Style.Undefined),
      ])}
    >
      {switch component {
      | Some(component) => <View style={pointerStyle("none")}>{component}</View>
      | None =>
        switch error {
        | Nullable.Value(error) if V.isTruthy(error) => errorContainer(t, uri, error)
        | _ =>
          <Container>
            <Loader size=#xl />
          </Container>
        }
      }}
      {React.jsx(ExternalEmbedRemoveBtn.\"ExternalEmbedRemoveBtn", {onRemove: onRemove})}
    </View>
  }
}

let \"ExternalEmbedLink" = React.component(\"ExternalEmbedLink")
