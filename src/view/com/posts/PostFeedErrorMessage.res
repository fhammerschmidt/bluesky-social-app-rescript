module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module SavedFeed = RescriptAtproto.SavedFeed
module Palette = ProfileSubpageHeaderUi
module Navigation = Bindings.ReactNavigation

type knownError = [
  | #Block
  | #FeedgenDoesNotExist
  | #FeedgenMisconfigured
  | #FeedgenBadResponse
  | #FeedgenOffline
  | #FeedgenUnknown
  | #FeedSignedInOnly
  | #FeedTooManyRequests
  | #Unknown
]

type knownErrorConstants = {
  @as("Block") block: knownError,
  @as("FeedgenDoesNotExist") feedgenDoesNotExist: knownError,
  @as("FeedgenMisconfigured") feedgenMisconfigured: knownError,
  @as("FeedgenBadResponse") feedgenBadResponse: knownError,
  @as("FeedgenOffline") feedgenOffline: knownError,
  @as("FeedgenUnknown") feedgenUnknown: knownError,
  @as("FeedSignedInOnly") feedSignedInOnly: knownError,
  @as("FeedTooManyRequests") feedTooManyRequests: knownError,
  @as("Unknown") unknown: knownError,
}

type props = {
  feedDesc: string,
  error?: Bindings.JsPromise.reason,
  onPressTryAgain: unit => unit,
  savedFeedConfig?: RescriptAtproto.SavedFeed.t,
}

// The two existing TS feed queries still consume this exact string enum object.
let \"KnownError": knownErrorConstants = {
  block: #Block,
  feedgenDoesNotExist: #FeedgenDoesNotExist,
  feedgenMisconfigured: #FeedgenMisconfigured,
  feedgenBadResponse: #FeedgenBadResponse,
  feedgenOffline: #FeedgenOffline,
  feedgenUnknown: #FeedgenUnknown,
  feedSignedInOnly: #FeedSignedInOnly,
  feedTooManyRequests: #FeedTooManyRequests,
  unknown: #Unknown,
}

@get external errorValue: props => Bindings.JsPromise.reason = "error"
@get external savedFeedValue: props => Nullable.t<SavedFeed.t> = "savedFeedConfig"

@module("#/lib/xrpc-error")
external getErrorName: Bindings.JsPromise.reason => option<string> = "getErrorName"

@module("#/lib/xrpc-error")
external getErrorStatus: Bindings.JsPromise.reason => option<float> = "getErrorStatus"

@module("#/lib/strings/errors")
external cleanError: Bindings.JsPromise.reason => string = "cleanError"

@send external rawToString: Bindings.JsPromise.reason => string = "toString"
@get external rawMessage: Bindings.JsPromise.reason => Bindings.JsPromise.reason = "message"
@get external rawMessageText: Bindings.JsPromise.reason => string = "message"
@module("#/view/com/util/Toast") external toast: (string, [#"exclamation-circle"]) => unit = "show"
type logDetails = {message: Bindings.JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, logDetails) => unit = "error"
type profileRoute = {name: string}

module HiddenPosts = {
  type props = {icon: TEMPLATE.icon, iconSize: [#"2xl"], message: string, style: Style.t}
  @module("#/view/com/util/EmptyState") external make: React.component<props> = "EmptyState"
}

module LegacyButton = {
  type props<'result> = {
    @as("type") kind: [#inverted | #"default-light"],
    label: string,
    onPress: unit => 'result,
  }

  @module("#/view/com/util/forms/Button") external make: React.component<props<'result>> = "Button"
}

let safeParseFeedgenUri = uri =>
  try {
    let parsed = RescriptAtproto.AtUri.make(uri)
    (RescriptAtproto.AtUri.hostname(parsed), RescriptAtproto.AtUri.rkey(parsed))
  } catch {
  | _ => ("", "")
  }

let detectKnownError = (feedDesc, error) =>
  if !Bindings.JsValue.isTruthy(error) {
    None
  } else if (
    getErrorName(error) === Some("BlockedActor") || getErrorName(error) === Some("BlockedByActor")
  ) {
    Some(#Block)
  } else if getErrorStatus(error) === Some(429.) {
    Some(#FeedTooManyRequests)
  } else {
    let message = switch error {
    | Bindings.JsPromise.String(message) => message
    | _ => rawToString(error)
    }
    if String.includes(message, "FeedSignedInOnly") {
      Some(#FeedSignedInOnly)
    } else if !String.startsWith(feedDesc, "feedgen") {
      Some(#Unknown)
    } else if String.includes(message, "could not find feed") {
      Some(#FeedgenDoesNotExist)
    } else if String.includes(message, "feed unavailable") {
      Some(#FeedgenOffline)
    } else if (
      String.includes(message, "invalid did document") ||
      String.includes(message, "could not resolve did document") ||
      String.includes(message, "invalid feed generator service details in did document")
    ) {
      Some(#FeedgenMisconfigured)
    } else if String.includes(message, "invalid response") {
      Some(#FeedgenBadResponse)
    } else {
      Some(#FeedgenUnknown)
    }
  }

module FeedgenErrorMessage = {
  type props = {
    feedDesc: string,
    knownError: knownError,
    rawError: Bindings.JsPromise.reason,
    savedFeedConfig: Nullable.t<SavedFeed.t>,
  }

  let \"FeedgenErrorMessage" = React.component((
    {feedDesc, knownError, rawError, savedFeedConfig}: props,
  ) => {
    let palette = Palette.usePalette("default")
    let {translate} = Lingui.useLingui()
    let navigation = Navigation.useNavigation()
    // The original memo translates all known messages eagerly before selecting.
    let message = React.useMemo2(() =>
      dict{
        "Unknown": "",
        "Block": "",
        "FeedgenDoesNotExist": translate(
          Lingui.msgTag`Hmm, we're having trouble finding this feed. It may have been deleted.`,
        ),
        "FeedgenMisconfigured": translate(
          Lingui.msgTag`Hmm, the feed server appears to be misconfigured. Please let the feed owner know about this issue.`,
        ),
        "FeedgenBadResponse": translate(
          Lingui.msgTag`Hmm, the feed server gave a bad response. Please let the feed owner know about this issue.`,
        ),
        "FeedgenOffline": translate(
          Lingui.msgTag`Hmm, the feed server appears to be offline. Please let the feed owner know about this issue.`,
        ),
        "FeedSignedInOnly": translate(
          Lingui.msgTag`This content is not viewable without a Bluesky account.`,
        ),
        "FeedgenUnknown": translate(
          Lingui.msgTag`Hmm, some kind of issue occurred when contacting the feed server. Please let the feed owner know about this issue.`,
        ),
        "FeedTooManyRequests": translate(
          Lingui.msgTag`This feed is currently receiving high traffic and is temporarily unavailable. Please try again later.`,
        ),
      }->Dict.getUnsafe(knownError :> string)
    , (translate, knownError))
    let (ownerDid, _) = safeParseFeedgenUri(feedDesc->String.split("|")->Array.getUnsafe(1))
    let removePromptControl = DraftUi.usePromptControl()
    let mutation = ProfileListMenuUi.useRemoveFeedMutation()
    let removeFeed = ProfileListMenuUi.mutationAsync(mutation)
    let onViewProfile = React.useCallback2(
      () => Navigation.navigateWithParams(navigation, "Profile", {name: ownerDid})->ignore,
      (navigation, ownerDid),
    )
    let onPressRemoveFeed = React.useCallback1(
      () => BadgeUi.openDialog(removePromptControl),
      [removePromptControl],
    )
    let onRemoveFeed = React.useMemo3(() =>
      Bindings.NativeControl.createSelectedAwaitGuard(
        _ =>
          switch savedFeedConfig {
          | Nullable.Value(config) if Bindings.JsValue.isTruthy(config) =>
            Some({
              start: () => removeFeed(config),
              onSuccess: () => (),
              onFailure: reason => {
                toast(
                  translate(
                    Lingui.msgTag`There was an issue removing this feed. Please check your internet connection and try again.`,
                  ),
                  #"exclamation-circle",
                )
                logError("Failed to remove feed", {message: reason})
              },
            })
          | _ => None
          },
      )
    , (removeFeed, translate, savedFeedConfig))
    let cta = React.useMemo5(() =>
      switch knownError {
      | #FeedSignedInOnly => React.null
      | #FeedgenDoesNotExist
      | #FeedgenMisconfigured
      | #FeedgenBadResponse
      | #FeedgenOffline
      | #FeedgenUnknown =>
        <Bindings.NativeView
          style={Style.Object(
            dict{
              "flexDirection": Bindings.JsValue.toUnknown("row"),
              "alignItems": Bindings.JsValue.toUnknown("center"),
              "gap": Bindings.JsValue.toUnknown(10.),
            },
          )}
        >
          {if knownError == #FeedgenDoesNotExist {
            if Bindings.JsValue.isTruthy(savedFeedConfig) {
              <LegacyButton
                kind=#inverted label={translate(Lingui.msgTag`Remove feed`)} onPress=onRemoveFeed
              />
            } else {
              Bindings.ReactElements.FalsyChild.make(Bindings.JsValue.toUnknown(savedFeedConfig))
            }
          } else {
            Bindings.ReactElements.falseNode
          }}
          <LegacyButton
            kind=#"default-light"
            label={translate(Lingui.msgTag`View profile`)}
            onPress=onViewProfile
          />
        </Bindings.NativeView>
      | #Block | #Unknown | #FeedTooManyRequests => Bindings.ReactElements.undefined
      }
    , (knownError, onViewProfile, onRemoveFeed, translate, savedFeedConfig))
    let serverMessage = switch rawError {
    | Bindings.JsPromise.Null | Undefined => Bindings.JsPromise.Undefined
    | _ => rawMessage(rawError)
    }
    <>
      <Bindings.NativeView
        style={Style.Array([
          Palette.border(palette),
          Palette.viewLight(palette),
          Style.Object(
            dict{
              "borderTopWidth": Bindings.JsValue.toUnknown(1.),
              "paddingHorizontal": Bindings.JsValue.toUnknown(20.),
              "paddingVertical": Bindings.JsValue.toUnknown(18.),
              "gap": Bindings.JsValue.toUnknown(12.),
            },
          ),
        ])}
      >
        <RescriptUi.LegacyText style={palette.text}>{React.string(message)}</RescriptUi.LegacyText>
        {Bindings.JsValue.isTruthy(serverMessage)
          ? <RescriptUi.LegacyText style={palette.textLight}>
              {Lingui.trans(
                Lingui.msgTag`Message from server: ${Lingui.Text(rawMessageText(rawError))}`,
              )}
            </RescriptUi.LegacyText>
          : Bindings.ReactElements.FalsyChild.make(Bindings.JsValue.toUnknown(serverMessage))}
        {cta}
      </Bindings.NativeView>
      <DraftUi.Prompt.Basic
        control=removePromptControl
        title={translate(Lingui.msgTag`Remove feed?`)}
        description={translate(Lingui.msgTag`Remove this feed from your saved feeds`)}
        onConfirm=onPressRemoveFeed
        confirmButtonCta={translate(Lingui.msgTag`Remove`)}
        confirmButtonColor=#negative
      />
    </>
  })

  let make = \"FeedgenErrorMessage"
}

let \"PostFeedErrorMessage" = React.component((props: props) => {
  let feedDesc = props.feedDesc
  let error = errorValue(props)
  let onPressTryAgain = props.onPressTryAgain
  let savedFeedConfig = savedFeedValue(props)
  let {translate} = Lingui.useLingui()
  let knownError = React.useMemo2(() => detectKnownError(feedDesc, error), (feedDesc, error))
  switch knownError {
  | Some(knownError) if knownError != #Unknown && String.startsWith(feedDesc, "feedgen") =>
    <FeedgenErrorMessage feedDesc knownError rawError=error savedFeedConfig />
  | Some(#Block) =>
    <HiddenPosts
      icon=SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded"
      iconSize=#"2xl"
      message={translate(Lingui.msgTag`Posts hidden`)}
      style={Style.Object(dict{"paddingVertical": Bindings.JsValue.toUnknown(40.)})}
    />
  | _ =>
    <ListMembersUi.ErrorMessage
      message={cleanError(error)} onPressTryAgain={Some(onPressTryAgain)}
    />
  }
})

let make = \"PostFeedErrorMessage"
