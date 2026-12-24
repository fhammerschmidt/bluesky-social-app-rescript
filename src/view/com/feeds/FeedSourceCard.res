module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

// Both generated lexicon view types are open JS objects. Their identity is
// retained across the same generator-view predicate and exhaustive list fallback
// as the original Card; a tagged wrapper would change that foreign value.
type feedData
external generatorData: RescriptAtproto.FeedView.t => feedData = "%identity"
external listData: RescriptAtproto.Graph.listView => feedData = "%identity"
external listAfterGeneratorCheck: feedData => RescriptAtproto.Graph.listView = "%identity"

type props = {
  feedUri: string,
  feedData?: feedData,
  style?: Style.t,
  showSaveBtn?: bool,
  showDescription?: bool,
  showLikes?: bool,
  pinOnSave?: bool,
  showMinimalPlaceholder?: bool,
  hideTopBorder?: bool,
  link?: bool,
}

type withoutDataProps = {
  feedUri: string,
  style?: Style.t,
  showSaveBtn?: bool,
  showDescription?: bool,
  showLikes?: bool,
  pinOnSave?: bool,
  showMinimalPlaceholder?: bool,
  hideTopBorder?: bool,
  link?: bool,
}

type loadedProps = {
  feedUri: string,
  feed?: Nullable.t<FeedSourceInfo.t>,
  style?: Style.t,
  showDescription?: bool,
  showLikes?: bool,
  showMinimalPlaceholder?: bool,
  hideTopBorder?: bool,
  link?: bool,
  error?: Bindings.JsPromise.reason,
}

module Avatar = {
  type props = {@as("type") kind: [#algo], size: float, avatar: Nullable.t<string>}
  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

module Description = {
  type props = {style: Style.t, value: Bindings.RichText.t, numberOfLines: float}
  @module("#/components/RichText") external make: React.component<props> = "RichText"
}

module RouteLink = {
  type routeParams = {name: string, rkey: string}
  type route = {screen: [#CustomFeed | #ProfileList], params: routeParams}
  type props = {testID: string, label: string, to: route, style: Style.t, children: React.element}
  @module("#/components/Link") external make: React.component<props> = "Link"
}

let likeCount = feed =>
  switch feed->FeedSourceInfo.likeCount {
  | Nullable.Value(count) if Bindings.JsValue.isTruthy(count) => count
  | _ => 0.0
  }

let \"FeedSourceCardLoaded" = React.component((props: loadedProps) => {
  let t = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let style = props.style->Option.getOr(Style.Undefined)
  let showDescription = props.showDescription->Option.getOr(false)
  let showLikes = props.showLikes->Option.getOr(false)
  let showMinimalPlaceholder = props.showMinimalPlaceholder->Option.getOr(false)
  let hideTopBorder = props.hideTopBorder->Option.getOr(false)
  let link = props.link->Option.getOr(true)
  let error = props.error->Option.getOr(Bindings.JsPromise.Undefined)
  switch props.feed->Option.getOr(Nullable.undefined) {
  | Nullable.Value(feed) =>
    let inner =
      <>
        <Bindings.NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter])}>
          <Bindings.NativeView style={Style.Array([RescriptUi.mrMd])}>
            <Avatar kind=#algo size=36.0 avatar={feed->FeedSourceInfo.avatar} />
          </Bindings.NativeView>
          <Bindings.NativeView style={Style.Array([RescriptUi.flex1])}>
            <RescriptUi.Text
              emoji=true
              style={Style.Array([
                RescriptUi.textSm,
                RescriptUi.fontSemiBold,
                RescriptUi.leadingSnug,
              ])}
              numberOfLines=1.0
            >
              {React.string(feed->FeedSourceInfo.displayName)}
            </RescriptUi.Text>
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.textSm,
                Style.Object(t.atoms.text_contrast_medium),
                RescriptUi.leadingSnug,
              ])}
              numberOfLines=1.0
            >
              {feed->FeedSourceInfo.kind == #feed
                ? Lingui.trans(
                    Lingui.msgTag`Feed by ${Lingui.Text(
                      Handles.sanitizeHandle(feed->FeedSourceInfo.creatorHandle, Some("@"), None),
                    )}`,
                  )
                : Lingui.trans(
                    Lingui.msgTag`List by ${Lingui.Text(
                      Handles.sanitizeHandle(feed->FeedSourceInfo.creatorHandle, Some("@"), None),
                    )}`,
                  )}
            </RescriptUi.Text>
          </Bindings.NativeView>
        </Bindings.NativeView>
        {showDescription
          ? switch feed->FeedSourceInfo.description {
            | Nullable.Value(description) =>
              <Description
                style={Style.Array([
                  Style.Object(t.atoms.text_contrast_high),
                  RescriptUi.flex1,
                  RescriptUi.flexWrap,
                ])}
                value=description
                numberOfLines=3.0
              />
            | _ => React.null
            }
          : React.null}
        {showLikes && feed->FeedSourceInfo.kind == #feed
          ? <RescriptUi.Text
              style={Style.Array([
                RescriptUi.textSm,
                RescriptUi.fontSemiBold,
                Style.Object(t.atoms.text_contrast_medium),
                RescriptUi.leadingSnug,
              ])}
            >
              {Lingui.trans(
                Lingui.msg({
                  message: `Liked by ${Lingui.pluralText(
                      likeCount(feed),
                      {one: "# user", other: "# users"},
                    )}`,
                }),
              )}
            </RescriptUi.Text>
          : React.null}
      </>
    // The existing TS expression is !hideTopBorder && !a.border_t. Since
    // border_t is a truthy ALF atom, this slot was always false when loaded.
    let cardStyle = Style.Array([
      RescriptUi.flex1,
      RescriptUi.pLg,
      RescriptUi.gapMd,
      Style.False,
      Style.Object(t.atoms.border_contrast_low),
      style,
    ])
    if link {
      let label =
        feed->FeedSourceInfo.kind == #feed
          ? l(
              Lingui.msgTag`${Lingui.Text(
                feed->FeedSourceInfo.displayName,
              )}, a feed by ${Lingui.Text(
                Handles.sanitizeHandle(feed->FeedSourceInfo.creatorHandle, Some("@"), None),
              )}, liked by ${Lingui.Number(likeCount(feed))}`,
            )
          : l(
              Lingui.msgTag`${Lingui.Text(
                feed->FeedSourceInfo.displayName,
              )}, a list by ${Lingui.Text(
                Handles.sanitizeHandle(feed->FeedSourceInfo.creatorHandle, Some("@"), None),
              )}`,
            )
      <RouteLink
        testID={`feed-${feed->FeedSourceInfo.displayName}`}
        label
        to={{
          screen: feed->FeedSourceInfo.kind == #feed ? #CustomFeed : #ProfileList,
          params: {
            name: feed->FeedSourceInfo.creatorDid,
            rkey: feed->FeedSourceInfo.uri->RescriptAtproto.AtUri.make->RescriptAtproto.AtUri.rkey,
          },
        }}
        style=cardStyle
      >
        {inner}
      </RouteLink>
    } else {
      <Bindings.NativeView style=cardStyle>{inner}</Bindings.NativeView>
    }
  | _ =>
    if Bindings.JsValue.isTruthy(error) {
      <MissingFeed
        uri={props.feedUri} style=?{props.style} hideTopBorder=?{props.hideTopBorder} error
      />
    } else {
      <FeedCardSkeleton
        style={Style.Array([
          Style.Object(t.atoms.border_contrast_low),
          showMinimalPlaceholder || hideTopBorder ? Style.False : RescriptUi.borderT,
          RescriptUi.flex1,
          style,
        ])}
        showTopBorder={Nullable.make(false)}
        showDescription={!showMinimalPlaceholder}
      />
    }
  }
})

// Forward the existing JS rest records, including enumerable symbol keys.
// These private projections are solely the targets of the corresponding typed
// source component's native object spread; no arbitrary foreign value is cast.
external loadedFromRest: React.component<loadedProps> => React.component<dict<unknown>> =
  "%identity"

external withoutDataFromRest: React.component<withoutDataProps> => React.component<dict<unknown>> =
  "%identity"

let \"FeedSourceCardWithoutData" = React.component((props: withoutDataProps) => {
  let rest = Bindings.JsObject.omitOwnEnumerable(props, ["feedUri"])
  let {data, error} = FeedSourceInfo.useFeedSourceInfoQuery({uri: props.feedUri})
  React.jsx(
    loadedFromRest(\"FeedSourceCardLoaded"),
    dict{
      "feedUri": Bindings.JsValue.toUnknown(props.feedUri),
      "feed": Bindings.JsValue.toUnknown(data),
      "error": Bindings.JsValue.toUnknown(error),
      ...rest,
    },
  )
})

let \"FeedSourceCard" = React.component((props: props) => {
  let rest = Bindings.JsObject.omitOwnEnumerable(props, ["feedUri", "feedData"])
  switch props.feedData {
  | Some(data) if Bindings.JsValue.isTruthy(data) =>
    let feed = switch LexiconBindings.asType(LexiconBindings.generatorView, data) {
    | Nullable.Value(view) => FeedSourceInfo.hydrateFeedGenerator(view)
    | _ => FeedSourceInfo.hydrateList(listAfterGeneratorCheck(data))
    }
    React.jsx(
      loadedFromRest(\"FeedSourceCardLoaded"),
      dict{
        "feedUri": Bindings.JsValue.toUnknown(props.feedUri),
        "feed": Bindings.JsValue.toUnknown(feed),
        ...rest,
      },
    )
  | _ =>
    React.jsx(
      withoutDataFromRest(\"FeedSourceCardWithoutData"),
      dict{
        "feedUri": Bindings.JsValue.toUnknown(props.feedUri),
        ...rest,
      },
    )
  }
})

let make = \"FeedSourceCard"
