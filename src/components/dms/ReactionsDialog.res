module Lingui = Bindings.Lingui
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module View = Bindings.NativeView
module Profile = Bindings.ProfileModeration
module Actions = DmMessageActionUi
module ReactionUi = DmReactionUi

// The synthetic "All" tab has the same display fields but no senders. Actual
// grouped reactions always have senders; keep the original objects as tabs.
type reaction = {
  key: string,
  value: string,
  senders?: array<DmLexicon.sender>,
  mutable count: float,
}

type props = {
  control: BadgeUi.dialogControl,
  relatedProfiles: Util.relatedProfiles,
  message: DmLexicon.message,
  onClose?: unit => unit,
}

let groupReactions = (reactions: Nullable.t<array<DmLexicon.reaction>>) => {
  let grouped = Map.make()
  for reaction of reactions->Nullable.getOr([]) {
    if JsValue.isTruthy(reaction) {
      switch grouped->Map.get(reaction.value) {
      | Some(existing) =>
        existing.senders->Option.getOrThrow->Array.push(reaction.sender)->ignore
        existing.count = existing.count +. 1.0
      | None =>
        grouped->Map.set(
          reaction.value,
          {key: reaction.value, value: reaction.value, senders: [reaction.sender], count: 1.0},
        )
      }
    }
  }
  grouped->Map.values->IteratorObject.asIterable->Array.fromIterable
}

@module("#/alf") @scope("atoms") external px2xl: Style.t = "px_2xl"
@module("#/alf") @scope("atoms") external ptXl: Style.t = "pt_xl"
@module("#/alf") @scope("atoms") external pt3xl: Style.t = "pt_3xl"
@module("#/alf") @scope("atoms") external fontBold: Style.t = "font_bold"
@module("#/alf") @scope("atoms") external mbSm: Style.t = "mb_sm"
@module("#/alf") @scope("atoms") external pt0: Style.t = "pt_0"
@module("#/alf") @scope("atoms") external text5xl: Style.t = "text_5xl"
@module("#/alf") @scope("atoms") external mySm: Style.t = "my_sm"
@module("#/alf") @scope("atoms") external flexGrow: Style.t = "flex_grow"
@module("#/alf") @scope("atoms") external roundedLg: Style.t = "rounded_lg"
@module("#/alf") @scope("atoms") external ml2xl: Style.t = "ml_2xl"
@module("#/alf") @scope("atoms") external mr2xl: Style.t = "mr_2xl"

module DialogOuter = {
  type nativeOptions = {preventExpansion: bool, minHeight: float, maxHeight: float}

  type props = {
    control: BadgeUi.dialogControl,
    onClose: unit => unit,
    nativeOptions: nativeOptions,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module DialogHandle = {
  @module("#/components/Dialog") external make: React.component<dict<unknown>> = "Handle"
}

module DialogClose = {
  @module("#/components/Dialog") external make: React.component<dict<unknown>> = "Close"
}

module ScrollableInner = {
  type props = {
    label: string,
    contentContainerStyle: Style.t,
    header: React.element,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module UserAvatar = {
  type props = {
    avatar: Nullable.t<string>,
    size: float,
    @as("type") kind: [#user],
    hideLiveBadge: bool,
  }

  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

module RowPressable = {
  type props = {
    accessibilityRole: [#button],
    accessibilityHint: string,
    style: Style.t,
    onPress: unit => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

type rowProps = {
  control: BadgeUi.dialogControl,
  convo: Util.convoState,
  currentAccount: Nullable.t<DmEmojiUi.account>,
  message: DmLexicon.message,
  profile: Profile.view,
  reaction: DmLexicon.reaction,
  allReactions: array<DmLexicon.reaction>,
  selected: string,
  setSelected: string => unit,
}

let \"ReactionRow" = (props: rowProps) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let reaction = props.reaction
  let profile = props.profile
  let isFromSelf = Actions.accountDid(props.currentAccount) === Some(profile->Profile.did)
  let displayName = CreateSanitizedDisplayName.createSanitizedDisplayName(
    profile,
    Some(true),
    Nullable.undefined,
  )
  let handle = Handles.sanitizeHandle(PostUi.handle(profile), Some("@"), None)
  let handleOnPress = () => {
    let remainingReactions =
      props.allReactions->Array.filter(r =>
        !(
          r.value === reaction.value &&
            Some(r.sender.did) === Actions.accountDid(props.currentAccount)
        )
      )
    if remainingReactions->Array.length == 0 {
      props.control->BadgeUi.close
    } else if (
      props.selected != "all" && !(remainingReactions->Array.some(r => r.value === reaction.value))
    ) {
      ReactionUi.configureNext(ReactionUi.easeInEaseOut)
      props.setSelected("all")
    }
    props.convo
    ->Actions.removeReaction(props.message->Actions.messageId, reaction.value)
    ->Actions.catchReaction(() =>
      Actions.toast(l(Lingui.msg({message: "Failed to remove emoji reaction"})))
    )
    ->ignore
  }
  let inner =
    <>
      <View style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapSm])}>
        <UserAvatar avatar={profile->Profile.avatar} size=42.0 kind=#user hideLiveBadge=true />
        <View>
          <Ui.Text
            numberOfLines=1.0
            style={Style.Array([Ui.textMd, Ui.fontSemiBold, Style.Object(t.atoms.text)])}
          >
            {React.string(displayName)}
          </Ui.Text>
          <Ui.Text
            numberOfLines=1.0
            style={Style.Array([
              Ui.textXs,
              Style.Object(t.atoms.text_contrast_medium),
              Ui.web(Style.Array([Ui.mtXs])),
            ])}
          >
            {React.string(isFromSelf ? l(Lingui.msg({message: "Tap to remove"})) : handle)}
          </Ui.Text>
        </View>
      </View>
      <View>
        <Ui.Text
          style={Style.Array([
            text5xl,
            Style.Object(dict{"includeFontPadding": JsValue.toUnknown(false)}),
          ])}
          emoji=true
        >
          {React.string(reaction.value)}
        </Ui.Text>
      </View>
    </>
  let style = Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapSm, DmEmojiUi.justifyBetween, mySm])
  isFromSelf
    ? <RowPressable
        accessibilityRole=#button
        accessibilityHint={l(
          Lingui.msgTag`Tap to remove your ${Lingui.Text(reaction.value)} reaction`,
        )}
        style
        onPress=handleOnPress
      >
        {inner}
      </RowPressable>
    : <View style>{inner}</View>
}

let \"ReactionRow" = React.component(\"ReactionRow")

type tabLayout = {x: float, width: float}
type layout = {x: float, width: float}
// Native layout events include other fields; the tab only reads x and width.
type layoutNativeEvent = {layout: layout}
type nativeLayoutEvent = {nativeEvent: layoutNativeEvent}
type selectedState = {selected: bool}

module TabPressable = {
  type props = {
    accessibilityRole: [#tab],
    accessibilityState: selectedState,
    accessibilityHint: string,
    hitSlop: Ui.hitSlop,
    style: Style.t,
    onLayout: nativeLayoutEvent => unit,
    onPress: unit => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

type tabProps = {
  index: int,
  tab: reaction,
  selected: string,
  total: int,
  onPress: string => unit,
  onTabLayout: (string, tabLayout) => unit,
}

let \"ReactionTab" = (props: tabProps) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let tab = props.tab
  let selected = props.selected == tab.key
  <TabPressable
    accessibilityRole=#tab
    accessibilityState={{selected: selected}}
    accessibilityHint={tab.key == "all"
      ? l(Lingui.msg({message: "Tap to show all reactions"}))
      : l(Lingui.msgTag`Tap to show ${Lingui.Text(tab.value)} reactions`)}
    hitSlop={Ui.hitSlop10}
    style={Style.Array([
      Ui.flexRow,
      Ui.alignCenter,
      Ui.border,
      Ui.justifyCenter,
      roundedLg,
      Ui.pxMd,
      Ui.pySm,
      mbSm,
      selected
        ? Style.Object(t.atoms.border_contrast_low)
        : Style.Object(dict{"borderColor": JsValue.toUnknown(t.palette.contrast_50)}),
      selected ? Style.Object(t.atoms->DmEmojiUi.bgContrast50) : Style.Object(t.atoms.bg),
      props.index == 0 ? ml2xl : props.index == props.total - 1 ? mr2xl : Style.Null,
    ])}
    onLayout={event =>
      props.onTabLayout(
        tab.key,
        {x: event.nativeEvent.layout.x, width: event.nativeEvent.layout.width},
      )}
    onPress={() => props.onPress(tab.key)}
  >
    <Ui.Text emoji=true style={Style.Array([Ui.textSm])}>
      {React.string(
        tab.key == "all"
          ? l(
              Lingui.msg({
                message: Lingui.macroTemplate`All ${Lingui.Number(tab.count)}`,
                comment: "Tab label showing the total count of reactions on a chat message.",
              }),
            )
          : `${tab.value} ${Float.toString(tab.count)}`,
      )}
    </Ui.Text>
  </TabPressable>
}

let \"ReactionTab" = React.component(\"ReactionTab")

type scrollView
type scrollToOptions = {x: float, animated: bool}
@send external scrollTo: (scrollView, scrollToOptions) => unit = "scrollTo"
type scrollState = {x: float, mutable width: float}
type offset = {x: float}
type measurement = {width: float}
type scrollNativeEvent = {contentOffset: offset, layoutMeasurement: measurement}
type scrollEvent = {nativeEvent: scrollNativeEvent}

module DraggableScrollView = {
  type props = {
    ref: React.ref<Null.t<scrollView>>,
    horizontal: bool,
    scrollEventThrottle: float,
    showsHorizontalScrollIndicator: bool,
    onScroll: scrollEvent => unit,
    onLayout: nativeLayoutEvent => unit,
    children: React.element,
  }

  @module("#/view/com/pager/DraggableScrollView")
  external make: React.component<props> = "DraggableScrollView"
}

module TabList = {
  type props = {accessibilityRole: [#tablist], style: Style.t, children: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

type tabsProps = {
  groupedReactions?: array<reaction>,
  selected: string,
  totalReactions: float,
  onFilter: string => unit,
}

let \"ReactionTabs" = (props: tabsProps) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let scrollViewRef = React.useRef(Null.null)
  let scrollState: React.ref<scrollState> = React.useRef({x: 0.0, width: 0.0})
  let tabLayouts: React.ref<Map.t<string, tabLayout>> = React.useRef(Map.make())
  let handlePress = value => {
    props.onFilter(value)
    switch (tabLayouts.current->Map.get(value), scrollViewRef.current) {
    | (Some(layout), Null.Value(scrollView)) if scrollState.current.width > 0.0 =>
      let tabLeft = layout.x
      let tabRight = layout.x +. layout.width
      let viewLeft = scrollState.current.x
      let viewRight = viewLeft +. scrollState.current.width
      if tabLeft < viewLeft {
        scrollView->scrollTo({x: Math.max(0.0, tabLeft -. 24.0), animated: true})
      } else if tabRight > viewRight {
        scrollView->scrollTo({x: tabRight -. scrollState.current.width +. 24.0, animated: true})
      }
    | _ => ()
    }
  }
  let handleTabLayout = (key, layout) => tabLayouts.current->Map.set(key, layout)
  let tabs = [
    {key: "all", value: l(Lingui.msg({message: "All"})), count: props.totalReactions},
    ...props.groupedReactions->Option.getOr([]),
  ]
  <TabList accessibilityRole=#tablist style={Style.Array([Style.Object(t.atoms.bg)])}>
    <DraggableScrollView
      ref=scrollViewRef
      horizontal=true
      scrollEventThrottle=16.0
      showsHorizontalScrollIndicator=false
      onScroll={event =>
        scrollState.current = {
          x: event.nativeEvent.contentOffset.x,
          width: event.nativeEvent.layoutMeasurement.width,
        }}
      onLayout={event => scrollState.current.width = event.nativeEvent.layout.width}
    >
      <View style={Style.Array([Ui.flexRow, flexGrow, Ui.gapSm, Ui.alignCenter, Ui.justifyStart])}>
        {tabs
        ->Array.mapWithIndex((tab, index) =>
          React.jsxKeyed(
            \"ReactionTab",
            {
              index,
              tab,
              selected: props.selected,
              total: tabs->Array.length,
              onPress: handlePress,
              onTabLayout: handleTabLayout,
            },
            ~key=tab.key,
            (),
          )
        )
        ->React.array}
      </View>
    </DraggableScrollView>
  </TabList>
}

let \"ReactionTabs" = React.component(\"ReactionTabs")

let \"ReactionsDialog" = (props: props) => {
  let l = Lingui.useLingui().translate
  let {height: screenHeight} = Bindings.NativeDimensions.useWindowDimensions()
  let {currentAccount} = DmEmojiUi.useSession()
  let convo = Actions.useConvoActive()
  let (selected, setSelected) = ReactionUi.useStringState("all")
  let message = props.message
  let relatedProfiles = props.relatedProfiles
  let reactions = React.useMemo2(
    () => Util.filterBlockedReactions(message.reactions, relatedProfiles),
    (message.reactions, relatedProfiles),
  )
  let groupedReactions = React.useMemo1(() => groupReactions(Nullable.make(reactions)), [reactions])
  let filteredReactions = reactions->Array.filter(r => selected == "all" || r.value == selected)
  let header =
    <>
      <View style={Style.Array([px2xl, ReactionUi.isWeb ? Style.Array([ptXl, Ui.pbMd]) : pt3xl])}>
        <Ui.Text style={Style.Array([fontBold, Ui.text2xl, mbSm])}>
          {Lingui.trans(Lingui.msg({message: "Reactions"}))}
        </Ui.Text>
      </View>
      {React.jsx(
        \"ReactionTabs",
        {
          groupedReactions,
          selected,
          totalReactions: reactions->Array.length->Int.toFloat,
          onFilter: setSelected,
        },
      )}
      {React.jsx(DialogClose.make, dict{})}
    </>
  filteredReactions->Array.sort((a, b) => {
    let did = Actions.accountDid(currentAccount)
    if Some(a.sender.did) === did {
      Ordering.less
    } else if Some(b.sender.did) === did {
      Ordering.greater
    } else {
      Ordering.equal
    }
  })
  <DialogOuter
    control={props.control}
    onClose={() => {
      setSelected("all")
      props.onClose->Option.forEach(f => f())
    }}
    nativeOptions={{
      preventExpansion: true,
      minHeight: screenHeight /. 2.0,
      maxHeight: screenHeight /. 2.0,
    }}
  >
    {React.jsx(DialogHandle.make, dict{})}
    {ReactionUi.isNative ? header : React.null}
    <ScrollableInner
      label={l(Lingui.msg({message: "Reactions"}))}
      contentContainerStyle={Style.Array([pt0])}
      header={ReactionUi.isWeb ? header : React.null}
      style={Style.Array([Ui.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(400.0)}))])}
    >
      {filteredReactions
      ->Array.map(reaction =>
        switch relatedProfiles->Map.get(reaction.sender.did) {
        | Some(profile) if JsValue.isTruthy(profile) =>
          React.jsxKeyed(
            \"ReactionRow",
            {
              control: props.control,
              convo,
              currentAccount,
              message,
              profile,
              reaction,
              allReactions: reactions,
              selected,
              setSelected,
            },
            ~key=reaction.sender.did ++ "-" ++ reaction.value,
            (),
          )
        | _ => React.null
        }
      )
      ->React.array}
    </ScrollableInner>
  </DialogOuter>
}

let \"ReactionsDialog" = React.component(\"ReactionsDialog")
