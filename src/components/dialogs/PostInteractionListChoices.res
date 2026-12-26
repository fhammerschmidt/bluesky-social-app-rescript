module Style = NativeStyle
module Graph = RescriptAtproto.Graph
module RenderChild = ReactElements.RenderChild

type haptics
@send external tap: haptics => unknown = "tap"
@module("#/env") external isIos: bool = "IS_IOS"

type props = {
  showLists: bool,
  numberOfListsSelected: float,
  lists: Nullable.t<array<Graph.listView>>,
  isListsPending: bool,
  isListsError: bool,
  translate: Lingui.descriptor => string,
  haptics: haptics,
  setShowLists: (bool => bool) => unit,
}

// Only the visible list picker classifies the query's mutually exclusive
// presentation phases. Independent query fetching and disclosure stay separate.
type phase = Waiting | Failed | Empty | Ready(array<Graph.listView>)

let listPhase = (lists, pending, error) =>
  switch (pending, error) {
  | (true, _) => Waiting
  | (_, true) => Failed
  | _ =>
    let lists = Nullable.getUnsafe(lists)
    JsArray.rawLength(lists) === 0.0 ? Empty : Ready(lists)
  }

module DisclosureButton = {
  type props = {
    label: string,
    accessibilityRole: [#togglebutton],
    hitSlop: float,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

@obj
external listItemProps: (
  ~name: string,
  ~\"type": ToggleGroup.mode,
  ~label: string,
  ~hitSlop: NativeEvents.hitSlopInput,
  ~children: RenderChild.t<ToggleItem.state>,
) => ToggleItem.props = ""

@obj
external listAvatarProps: (
  ~size: float,
  ~\"type": [#list],
  ~avatar: Nullable.t<string>,
) => AvatarReadOnly.props = ""

let make = React.component(@directive("'use no memo'") (props: props) => {
  let {
    showLists,
    numberOfListsSelected,
    lists,
    isListsPending,
    isListsError,
    translate,
    haptics,
    setShowLists,
  } = props
  let buttonLabel = React.useMemo2(
    () =>
      showLists
        ? translate(Lingui.msgTag`Hide lists`)
        : translate(Lingui.msgTag`Show lists of users to select from`),
    (translate, showLists),
  )
  let onPress = React.useCallback3(() => {
    tap(haptics)->ignore
    if isIos && !showLists {
      NativeApi.LayoutAnimation.configureNext(
        JsObject.copyWithOverrides(NativeApi.LayoutAnimation.linear, {"duration": 175}),
      )
    }
    setShowLists(current => !current)
  }, (haptics, showLists, setShowLists))
  let active = numberOfListsSelected > 0.0
  let adjacent = showLists ? #both : #leading
  let title = React.useMemo1(() =>
    <Panel.Text>
      {if numberOfListsSelected === 0.0 {
        Lingui.trans(Lingui.msgTag`Select from your lists`)
      } else {
        Lingui.transWithComponents(
          Lingui.msg({
            message: `Select from your lists <0>${Lingui.pluralOtherText(
                numberOfListsSelected,
                {other: "(# selected)"},
              )}</0>`,
          }),
          dict{
            "0": <NativeControls.TextStyleSlot
              style={Style.Array([RescriptUi.fontNormal, RescriptUi.italic])}
            />,
          },
        )
      }}
    </Panel.Text>
  , [numberOfListsSelected])
  let glyph = showLists
    ? SvgIconChevron.\"ChevronTop_Stroke2_Corner0_Rounded"
    : SvgIconChevron.\"ChevronBottom_Stroke2_Corner0_Rounded"
  let icon = React.useMemo1(() => <Panel.Icon icon=glyph />, [glyph])
  let panel = React.useMemo4(() =>
    <Panel active adjacent>
      {title}
      {icon}
    </Panel>
  , (active, adjacent, title, icon))
  let disclosure = React.useMemo3(
    () =>
      <DisclosureButton label=buttonLabel accessibilityRole=#togglebutton hitSlop=0.0 onPress>
        {panel}
      </DisclosureButton>,
    (buttonLabel, onPress, panel),
  )
  let content = React.useMemo5(() =>
    if showLists {
      switch listPhase(lists, isListsPending, isListsError) {
      | Waiting =>
        <Panel>
          <Panel.Text>{Lingui.trans(Lingui.msgTag`Loading lists...`)}</Panel.Text>
        </Panel>
      | Failed =>
        <Panel>
          <Panel.Text>
            {Lingui.trans(Lingui.msgTag`An error occurred while loading your lists :/`)}
          </Panel.Text>
        </Panel>
      | Empty =>
        <Panel>
          <Panel.Text>{Lingui.trans(Lingui.msgTag`You don't have any lists yet.`)}</Panel.Text>
        </Panel>
      | Ready(lists) =>
        lists
        ->Array.mapWithIndex(
          (list, i) => {
            let name = `list:${Graph.listUri(list)}`
            let label = translate(
              Lingui.msgTag`Allow users in ${Lingui.Text(Graph.listName(list))} to reply`,
            )
            let child = RenderChild.renderer(
              (state: ToggleItem.state) =>
                <Panel
                  active={state.selected}
                  adjacent={Int.toFloat(i) === JsArray.rawLength(lists) - 1.0 ? #leading : #both}
                >
                  {React.jsx(ToggleChoice.\"Checkbox", {})}
                  {React.jsx(
                    UserAvatar.make,
                    listAvatarProps(~size=24.0, ~\"type"=#list, ~avatar=Graph.listAvatar(list)),
                  )}
                  <Panel.Text>{React.string(Graph.listName(list))}</Panel.Text>
                </Panel>,
            )
            React.jsxKeyed(
              ToggleItem.make,
              listItemProps(
                ~name,
                ~\"type"=#checkbox,
                ~label,
                ~hitSlop=NativeEvents.Pixels(0.0),
                ~children=child,
              ),
              ~key=Graph.listUri(list),
              (),
            )
          },
        )
        ->React.array
      }
    } else {
      ReactElements.falseNode
    }
  , (translate, isListsError, isListsPending, lists, showLists))
  React.useMemo2(() => <>
    {disclosure}
    {content}
  </>, (disclosure, content))
})
