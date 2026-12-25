module Style = NativeStyle
module Lingui = Bindings.Lingui
module SavedFeed = RescriptAtproto.SavedFeed

type emptyProps = {}

let \"FollowingFeedCard" = React.component((_: emptyProps) => {
  let t = RescriptUi.useTheme()
  <NativeView
    style={Style.Array([
      RescriptUi.flexRow,
      RescriptUi.alignCenter,
      RescriptUi.flex1,
      RescriptUi.pLg,
    ])}
  >
    <NativeView
      style={Style.Array([
        RescriptUi.alignCenter,
        RescriptUi.justifyCenter,
        RescriptUi.roundedSm,
        RescriptUi.mrMd,
        Style.Object(
          dict{
            "width": JsValue.toUnknown(36),
            "height": JsValue.toUnknown(36),
            "backgroundColor": JsValue.toUnknown(t.palette.primary_500),
          },
        ),
      ])}
    >
      {React.jsx(
        SvgIconFilter.\"FilterTimeline_Stroke2_Corner0_Rounded",
        dict{
          "style": JsValue.toUnknown([dict{"width": 22, "height": 22}]),
          "fill": JsValue.toUnknown(t.palette->RescriptUi.white),
        },
      )}
    </NativeView>
    <NativeView
      style={Style.Array([
        RescriptUi.flex1,
        RescriptUi.flexRow,
        RescriptUi.gapSm,
        RescriptUi.alignCenter,
      ])}
    >
      <RescriptUi.Text
        style={Style.Array([RescriptUi.textSm, RescriptUi.fontSemiBold, RescriptUi.leadingSnug])}
      >
        {Lingui.trans(Lingui.msg({message: "Following", context: "feed-name"}))}
      </RescriptUi.Text>
    </NativeView>
  </NativeView>
})

type invalidCardProps = {@as("type") kind: string}

let \"InvalidFeedCard" = React.component(({kind}: invalidCardProps) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let title =
    kind == "list" ? l(Lingui.msgTag`Invalid saved list`) : l(Lingui.msgTag`Invalid saved feed`)
  let description = l(Lingui.msgTag`Remove this entry to continue.`)
  <NativeView
    accessible=true
    accessibilityLabel={l(Lingui.msgTag`${Lingui.Text(title)}. ${Lingui.Text(description)}`)}
    accessibilityHint=""
    style={Style.Array([
      RescriptUi.flex1,
      RescriptUi.flexRow,
      RescriptUi.alignCenter,
      RescriptUi.pLg,
      RescriptUi.prSm,
    ])}
  >
    <NativeView
      style={Style.Array([
        RescriptUi.alignCenter,
        RescriptUi.justifyCenter,
        RescriptUi.roundedSm,
        RescriptUi.mrMd,
        Style.Object(t.atoms.bg_contrast_25),
        Style.Object(dict{"width": JsValue.toUnknown(36), "height": JsValue.toUnknown(36)}),
      ])}
    >
      {React.jsx(
        SvgIconWarning.\"Warning_Stroke2_Corner0_Rounded",
        dict{"size": JsValue.toUnknown("lg")},
      )}
    </NativeView>
    <NativeView style={Style.Array([RescriptUi.flex1])}>
      <RescriptUi.Text
        style={Style.Array([RescriptUi.textSm, RescriptUi.fontSemiBold, RescriptUi.leadingSnug])}
        numberOfLines=1.
      >
        {React.string(title)}
      </RescriptUi.Text>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textSm,
          RescriptUi.leadingSnug,
          Style.Object(t.atoms.text_contrast_medium),
        ])}
        numberOfLines=1.
      >
        {React.string(description)}
      </RescriptUi.Text>
    </NativeView>
  </NativeView>
})

type sectionProps = {children: React.element}

let \"SectionHeaderText" = React.component(({children}: sectionProps) => {
  let t = RescriptUi.useTheme()
  <NativeView
    style={Style.Array([
      RescriptUi.flexRow,
      RescriptUi.flex1,
      RescriptUi.pxLg,
      RescriptUi.pt2xl,
      RescriptUi.pbMd,
      RescriptUi.borderB,
      Style.Object(t.atoms.border_contrast_low),
    ])}
  >
    <RescriptUi.Text
      style={Style.Array([RescriptUi.textXl, RescriptUi.fontBold, RescriptUi.leadingSnug])}
    >
      {children}
    </RescriptUi.Text>
  </NativeView>
})

type noticeProps = {invalidCount: int, removedCount: int}

let \"InvalidFeedsNotice" = React.component(({invalidCount, removedCount}: noticeProps) => {
  let {translate: l} = Lingui.useLingui()
  let {screenReaderEnabled} = RescriptUi.useA11y()
  let removedMessage =
    removedCount > 0
      ? Lingui.pluralText(
          removedCount->Int.toFloat,
          {
            one: "# invalid saved feed marked for removal. Save your changes to apply.",
            other: "# invalid saved feeds marked for removal. Save your changes to apply.",
          },
        )
      : ""
  let remainingMessage =
    invalidCount > 0
      ? l(Lingui.msgTag`Some saved feeds are invalid. Remove them before saving your changes.`)
      : ""
  let message = [removedMessage, remainingMessage]->Array.filter(JsValue.isTruthy)->Array.join(" ")
  let previousMessage = React.useRef(message)
  React.useEffect2(() => {
    if (
      SettingsUtilityUi.isIos &&
      screenReaderEnabled &&
      JsValue.isTruthy(message) &&
      message != previousMessage.current
    ) {
      NativeApi.announceForAccessibilityWithOptions(message, {queue: true})
    }
    previousMessage.current = message
    None
  }, (message, screenReaderEnabled))
  <NativeView.LiveRegion
    accessibilityLiveRegion=#polite
    style={JsValue.isTruthy(message) ? RescriptUi.pLg : Style.Undefined}
  >
    {JsValue.isTruthy(message)
      ? <SavedFeedRowsUi.Admonition kind={invalidCount > 0 ? #warning : #info}>
          {React.string(message)}
        </SavedFeedRowsUi.Admonition>
      : React.null}
  </NativeView.LiveRegion>
})

type rowProps = {
  feed: SavedFeed.t,
  currentFeeds: array<SavedFeed.t>,
  setCurrentFeeds: SavedFeedsDraft.setter,
}

type pinnedProps = {
  feed: SavedFeed.t,
  currentFeeds: array<SavedFeed.t>,
  setCurrentFeeds: SavedFeedsDraft.setter,
  dragHandle?: React.element,
  index?: float,
  total?: float,
  onMoveUp?: unit => unit,
  onMoveDown?: unit => unit,
}

// A row has either the drag handle or both screen-reader move controls. The
// native prop boundary still permits absent down-handler/index/total values.
type controls =
  | DragHandle(option<React.element>)
  | MoveButtons({
      onMoveUp: unit => unit,
      onMoveDown: option<unit => unit>,
      index: option<float>,
      total: option<float>,
    })

let togglePinned = (
  haptics: ProfileHeaderActionsUi.haptics,
  feed,
  currentFeeds,
  setCurrentFeeds,
) => {
  haptics.confirm()
  setCurrentFeeds(
    ReactState.ArrayUpdate.Set(
      currentFeeds->Array.map(f =>
        SavedFeed.id(f) == SavedFeed.id(feed) ? SavedFeed.togglePinned(feed) : f
      ),
    ),
  )
}

let \"PinnedFeedItem" = React.component((
  {
    feed,
    currentFeeds,
    setCurrentFeeds,
    ?dragHandle,
    ?index,
    ?total,
    ?onMoveUp,
    ?onMoveDown,
  }: pinnedProps,
) => {
  let {translate: l} = Lingui.useLingui()
  let t = RescriptUi.useTheme()
  let haptics = ProfileHeaderActionsUi.useHaptics()
  let feedUri = SavedFeed.value(feed)
  let classification = SavedFeedsDraft.classify(feed)
  let control = switch onMoveUp {
  | Some(onMoveUp) => MoveButtons({onMoveUp, onMoveDown, index, total})
  | None => DragHandle(dragHandle)
  }
  let (testID, label, onPress, color, icon) = switch classification {
  | SavedFeedsDraft.Invalid => (
      `feed-${SavedFeed.id(feed)}-removeInvalid`,
      l(Lingui.msgTag`Remove from my feeds`),
      () => {
        haptics.confirm()
        setCurrentFeeds(
          ReactState.ArrayUpdate.Modify(
            feeds => feeds->Array.filter(f => SavedFeed.id(f) != SavedFeed.id(feed)),
          ),
        )
      },
      #secondary,
      SvgIconTrash.\"Trash_Stroke2_Corner0_Rounded",
    )
  | Timeline | Valid => (
      `feed-${SavedFeed.kind(feed)}-togglePin`,
      l(Lingui.msgTag`Unpin feed`),
      () => togglePinned(haptics, feed, currentFeeds, setCurrentFeeds),
      #primary_subtle,
      SvgIconPin.\"Pin_Filled_Corner0_Rounded",
    )
  }
  <NativeView style={Style.Array([RescriptUi.flexRow, Style.Object(t.atoms.bg)])}>
    {switch classification {
    | Timeline => React.jsx(\"FollowingFeedCard", {})
    | Invalid => React.jsx(\"InvalidFeedCard", {kind: SavedFeed.kind(feed)})
    | Valid =>
      <FeedSourceCard
        feedUri
        style={Style.Array([RescriptUi.prSm])}
        showMinimalPlaceholder=true
        hideTopBorder=true
      />
    }}
    <NativeView
      style={Style.Array([
        RescriptUi.prSm,
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.gapSm,
      ])}
    >
      <SavedFeedRowsUi.Button testID label onPress={Some(onPress)} size=#small color shape=#square>
        <InterestTabsUi.ButtonIcon icon />
      </SavedFeedRowsUi.Button>
      {switch control {
      | DragHandle(handle) => handle->Option.getOr(ReactElements.undefined)
      | MoveButtons({onMoveUp, onMoveDown, index, total}) =>
        <>
          <SavedFeedRowsUi.Button
            testID={`feed-${SavedFeed.kind(feed)}-moveUp`}
            label={l(Lingui.msgTag`Move feed up`)}
            onPress={Some(onMoveUp)}
            disabled={index === Some(0.)}
            size=#small
            color=#secondary
            shape=#square
          >
            <InterestTabsUi.ButtonIcon icon=SvgIconArrow.\"ArrowTop_Stroke2_Corner0_Rounded" />
          </SavedFeedRowsUi.Button>
          <SavedFeedRowsUi.Button
            testID={`feed-${SavedFeed.kind(feed)}-moveDown`}
            label={l(Lingui.msgTag`Move feed down`)}
            onPress=onMoveDown
            disabled={total->Option.mapOr(false, total => index === Some(total - 1.))}
            size=#small
            color=#secondary
            shape=#square
          >
            <InterestTabsUi.ButtonIcon icon=SvgIconArrow.\"ArrowBottom_Stroke2_Corner0_Rounded" />
          </SavedFeedRowsUi.Button>
        </>
      }}
    </NativeView>
  </NativeView>
})

let \"UnpinnedFeedItem" = React.component(({feed, currentFeeds, setCurrentFeeds}: rowProps) => {
  let {translate: l} = Lingui.useLingui()
  let t = RescriptUi.useTheme()
  let haptics = ProfileHeaderActionsUi.useHaptics()
  let feedUri = SavedFeed.value(feed)
  let classification = SavedFeedsDraft.classify(feed)
  let onPressRemove = () => {
    haptics.confirm()
    setCurrentFeeds(
      ReactState.ArrayUpdate.Set(
        currentFeeds->Array.filter(f => SavedFeed.id(f) != SavedFeed.id(feed)),
      ),
    )
  }
  let removeTestID = switch classification {
  | SavedFeedsDraft.Invalid => `feed-${SavedFeed.id(feed)}-removeInvalid`
  | Timeline | Valid => `feed-${feedUri}-toggleSave`
  }
  <NativeView
    style={Style.Array([
      RescriptUi.flexRow,
      RescriptUi.borderB,
      Style.Object(t.atoms.border_contrast_low),
    ])}
  >
    {switch classification {
    | Timeline => React.jsx(\"FollowingFeedCard", {})
    | Invalid => React.jsx(\"InvalidFeedCard", {kind: SavedFeed.kind(feed)})
    | Valid => <FeedSourceCard feedUri showMinimalPlaceholder=true hideTopBorder=true />
    }}
    <NativeView
      style={Style.Array([
        RescriptUi.prLg,
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.gapSm,
      ])}
    >
      <SavedFeedRowsUi.Button
        testID=removeTestID
        label={l(Lingui.msgTag`Remove from my feeds`)}
        onPress={Some(onPressRemove)}
        size=#small
        color=#secondary
        variant=#ghost
        shape=#square
      >
        <InterestTabsUi.ButtonIcon icon=SvgIconTrash.\"Trash_Stroke2_Corner0_Rounded" />
      </SavedFeedRowsUi.Button>
      {switch classification {
      | Invalid => ReactElements.falseNode
      | Timeline | Valid =>
        <SavedFeedRowsUi.Button
          testID={`feed-${SavedFeed.kind(feed)}-togglePin`}
          label={l(Lingui.msgTag`Pin feed`)}
          onPress={Some(() => togglePinned(haptics, feed, currentFeeds, setCurrentFeeds))}
          size=#small
          color=#secondary
          shape=#square
        >
          <InterestTabsUi.ButtonIcon icon=SvgIconPin.\"Pin_Filled_Corner0_Rounded" />
        </SavedFeedRowsUi.Button>
      }}
    </NativeView>
  </NativeView>
})

module Pinned = {
  let make = \"PinnedFeedItem"
}

module Unpinned = {
  let make = \"UnpinnedFeedItem"
}

module SectionHeader = {
  let make = \"SectionHeaderText"
}

module InvalidNotice = {
  let make = \"InvalidFeedsNotice"
}
