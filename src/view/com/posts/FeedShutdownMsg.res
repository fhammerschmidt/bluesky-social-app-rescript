module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module SavedFeed = RescriptAtproto.SavedFeed

@get
external preferenceData: ProfileListScreenUi.preferencesQuery => Nullable.t<
  ProfileListScreenUi.preferences,
> = "data"

@get
external savedFeeds: ProfileListScreenUi.preferences => Nullable.t<array<SavedFeed.t>> =
  "savedFeeds"

type replacement = {
  forYouFeedConfig: Nullable.t<SavedFeed.t>,
  discoverFeedConfig: Nullable.t<SavedFeed.t>,
}

@module("#/state/queries/preferences")
external useReplaceFeedMutation: unit => ProfileListMenuUi.mutation<replacement> =
  "useReplaceForYouWithDiscoverFeedMutation"

type warning = {@as("type") kind: [#warning]}
@module("#/components/Toast") external showWarning: (string, warning) => unit = "show"
type logError = {message: Bindings.JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, logError) => unit = "error"
@module("#/components/Loader") external loaderIcon: TEMPLATE.icon = "Loader"

module Button = {
  type props = {
    variant: [#outline | #solid],
    color: [#primary],
    size: [#small],
    label: string,
    disabled: bool,
    onPress: unit => promise<unit>,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonText = {
  type props = {children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

// Lingui injects the translated child into this template, not the caller.
module DiscoverLink = {
  type props = {label: string, to: string, style: Style.t}
  @module("#/components/Link") external make: React.component<props> = "InlineLinkText"
}

let findFeed = (feeds, predicate) =>
  switch feeds {
  | Nullable.Value(feeds) => feeds->Bindings.JsArray.findRaw(predicate)
  | _ => Nullable.undefined
  }

// Keep the raw saved-feed array as the cache key even when preferences retains its identity.
let useFeedConfigs =
  @directive("'use no memo'") (preferences, feedUri) => {
    let feeds = switch preferences {
    | Nullable.Value(preferences) => savedFeeds(preferences)
    | _ => Nullable.undefined
    }
    // Match the original React Compiler's two independent saved-feed caches.
    let feedConfig = React.useMemo2(
      () => findFeed(feeds, feed => SavedFeed.value(feed) == feedUri && SavedFeed.pinned(feed)),
      (feedUri, feeds),
    )
    let discoverFeedConfig = React.useMemo1(
      () =>
        findFeed(feeds, feed => SavedFeed.value(feed) == HomePagerUi.prodDefaultFeed("whats-hot")),
      [feeds],
    )
    (feedConfig, discoverFeedConfig)
  }

let failure = (translate, reason) => {
  showWarning(
    translate(
      Lingui.msgTag`There was an issue updating your feeds, please check your internet connection and try again.`,
    ),
    {kind: #warning},
  )
  logError("Failed to update feeds", {message: reason})
}

let selectDiscover = setSelectedFeed =>
  setSelectedFeed(Nullable.make(`feedgen|${HomePagerUi.prodDefaultFeed("whats-hot")}`))

type props = {feedUri: string}

let \"FeedShutdownMsg" = React.component(({feedUri}: props) => {
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let setSelectedFeed = SelectedFeed.useSetSelectedFeed()
  let preferences = preferenceData(ProfileListScreenUi.usePreferencesQuery())
  // Read each tracked mutation property eagerly, in the original order.
  let removeMutation = ProfileListMenuUi.useRemoveFeedMutation()
  let removeFeed = ProfileListMenuUi.mutationAsync(removeMutation)
  let isRemovePending = ProfileListMenuUi.mutationPending(removeMutation)
  let replaceMutation = useReplaceFeedMutation()
  let replaceFeedWithDiscover = ProfileListMenuUi.mutationAsync(replaceMutation)
  let isReplacePending = ProfileListMenuUi.mutationPending(replaceMutation)
  let (feedConfig, discoverFeedConfig) = useFeedConfigs(preferences, feedUri)
  let hasDiscoverPinned = switch discoverFeedConfig {
  | Nullable.Value(feed) => Bindings.JsValue.isTruthy(SavedFeed.pinned(feed))
  | _ => false
  }
  let onRemoveFeed = React.useMemo5(() =>
    switch feedConfig {
    | Nullable.Value(config) =>
      Bindings.NativeControl.createAwaitGuard(
        () => removeFeed(config),
        () => {
          ProfileListMenuUi.showToast(translate(Lingui.msgTag`Removed from your feeds`))
          if hasDiscoverPinned {
            selectDiscover(setSelectedFeed)
          }
        },
        reason => failure(translate, reason),
      )
    | _ =>
      async () => {
        Bindings.NativeControl.tryCatchSync(
          () =>
            if hasDiscoverPinned {
              selectDiscover(setSelectedFeed)
            },
          reason => failure(translate, reason),
        )->ignore
      }
    }
  , (removeFeed, feedConfig, translate, hasDiscoverPinned, setSelectedFeed))
  let onReplaceFeed = React.useMemo5(() =>
    Bindings.NativeControl.createAwaitGuard(
      () => replaceFeedWithDiscover({forYouFeedConfig: feedConfig, discoverFeedConfig}),
      () => {
        selectDiscover(setSelectedFeed)
        ProfileListMenuUi.showToast(
          translate(Lingui.msgTag`The feed has been replaced with Discover.`),
        )
      },
      reason => failure(translate, reason),
    )
  , (replaceFeedWithDiscover, discoverFeedConfig, feedConfig, setSelectedFeed, translate))
  let isProcessing = isReplacePending || isRemovePending
  <Bindings.NativeView
    style={Style.Array([
      RescriptUi.py3xl,
      RescriptUi.px2xl,
      RescriptUi.gapXl,
      Style.Object(theme.atoms.border_contrast_low),
      RescriptUi.borderT,
    ])}
  >
    <RescriptUi.Text
      style={Style.Array([
        RescriptUi.text5xl,
        RescriptUi.fontSemiBold,
        Style.Object(theme.atoms.text),
        RescriptUi.textCenter,
      ])}
    >
      {React.string(":(")}
    </RescriptUi.Text>
    <RescriptUi.Text
      style={Style.Array([
        RescriptUi.textMd,
        RescriptUi.leadingSnug,
        Style.Object(theme.atoms.text),
        RescriptUi.textCenter,
      ])}
    >
      {Lingui.transWithComponents(
        Lingui.msg({
          message: "This feed is no longer online. We are showing <0>Discover</0> instead.",
        }),
        dict{
          "0": <DiscoverLink
            label={translate(Lingui.msgTag`The Discover feed`)}
            to="/profile/bsky.app/feed/whats-hot"
            style={Style.Array([RescriptUi.textMd])}
          />,
        },
      )}
    </RescriptUi.Text>
    {switch feedConfig {
    | Nullable.Value(_) =>
      <Bindings.NativeView
        style={Style.Array([RescriptUi.flexRow, RescriptUi.justifyCenter, RescriptUi.gapSm])}
      >
        <Button
          variant=#outline
          color=#primary
          size=#small
          label={translate(Lingui.msgTag`Remove feed`)}
          disabled=isProcessing
          onPress=onRemoveFeed
        >
          <ButtonText>{Lingui.trans(Lingui.msgTag`Remove feed`)}</ButtonText>
          {isRemovePending ? <ButtonIcon icon=loaderIcon /> : Bindings.ReactElements.falseNode}
        </Button>
        {!hasDiscoverPinned
          ? <Button
              variant=#solid
              color=#primary
              size=#small
              label={translate(Lingui.msgTag`Replace with Discover`)}
              disabled=isProcessing
              onPress=onReplaceFeed
            >
              <ButtonText>{Lingui.trans(Lingui.msgTag`Replace with Discover`)}</ButtonText>
              {isReplacePending ? <ButtonIcon icon=loaderIcon /> : Bindings.ReactElements.falseNode}
            </Button>
          : Bindings.ReactElements.falseNode}
      </Bindings.NativeView>
    | _ => Bindings.ReactElements.undefined
    }}
  </Bindings.NativeView>
})

let make = \"FeedShutdownMsg"
