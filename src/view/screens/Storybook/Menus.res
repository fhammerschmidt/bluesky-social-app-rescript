module Style = NativeStyle
module Ui = RescriptUi

let search = SvgIconMagnifyingGlass.\"MagnifyingGlass_Stroke2_Corner0_Rounded"
let trash = SvgIconTrash.\"Trash_Stroke2_Corner0_Rounded"
type replySort = [#top | #oldest | #newest]
type triggerText = {style: Style.t, children: React.element}

@val @scope("Object")
external withTrigger: (@as(json`{}`) _, 'host, triggerText) => Typography.props = "assign"

let triggerText = (theme: Ui.theme, state: MenuTypes.state, host, text) =>
  React.jsx(
    Typography.TextView.make,
    withTrigger(
      host,
      {
        style: Style.Array([
          Ui.pySm,
          Ui.pxMd,
          Ui.roundedSm,
          Style.Object(theme.atoms.bg_contrast_50),
          state.hovered || state.focused || state.pressed
            ? Style.Array([Style.Object(theme.atoms.bg_contrast_200)])
            : Style.False,
        ]),
        children: React.string(text),
      },
    ),
  )

let triggerChild = (theme, label, trigger) =>
  switch trigger {
  | MenuTypes.Native({state, props}) => triggerText(theme, state, props, label)
  | Web({state, props}) => triggerText(theme, state, props, label)
  }

@react.component
let make = () => {
  let theme = Ui.useTheme()
  let menuControl = Menu.useMenuControl()
  let (sort, setSort) = ReactState.useVariantState((#top: replySort))
  let rowStyle = Style.Array([Ui.flexRow, Ui.alignStart])
  <NativeView style={Style.Array([Ui.gapMd])}>
    <NativeView style=rowStyle>
      <Menu.RootView control=menuControl>
        <Menu.TriggerView label="Open basic menu">
          {trigger => triggerChild(theme, "Open", trigger)}
        </Menu.TriggerView>
        <Menu.OuterView>
          <Menu.GroupView>
            <Menu.ItemView label="Click me" onPress={_ => ()}>
              <Menu.ItemIconView icon=search />
              <Menu.ItemTextView>{React.string("Click me")}</Menu.ItemTextView>
            </Menu.ItemView>
            <Menu.ItemView
              label="Another item" onPress={_ => DialogTypes.closeControl(menuControl)}
            >
              <Menu.ItemTextView>{React.string("Another item")}</Menu.ItemTextView>
            </Menu.ItemView>
          </Menu.GroupView>
          <Menu.DividerView />
          <Menu.GroupView>
            <Menu.ItemView label="Click me" onPress={_ => ()}>
              <Menu.ItemIconView icon=search />
              <Menu.ItemTextView>{React.string("Click me")}</Menu.ItemTextView>
            </Menu.ItemView>
            <Menu.ItemView
              label="Another item" onPress={_ => DialogTypes.closeControl(menuControl)}
            >
              <Menu.ItemTextView>{React.string("Another item")}</Menu.ItemTextView>
            </Menu.ItemView>
          </Menu.GroupView>
          <Menu.DividerView />
          <Menu.ItemView label="Click me" onPress={_ => ()}>
            <Menu.ItemIconView icon=search />
            <Menu.ItemTextView>{React.string("Click me")}</Menu.ItemTextView>
          </Menu.ItemView>
        </Menu.OuterView>
      </Menu.RootView>
    </NativeView>
    <NativeView style=rowStyle>
      <InlineMenu.RootView>
        <InlineMenu.TriggerView label="Open inline menu">
          {trigger => triggerChild(theme, "Open inline menu", trigger)}
        </InlineMenu.TriggerView>
        <InlineMenu.OuterView>
          <InlineMenu.ItemView label="Search" onPress={_ => ()}>
            <InlineMenu.ItemTextView>{"Search"}</InlineMenu.ItemTextView>
            <InlineMenu.ItemIconView icon=search />
          </InlineMenu.ItemView>
          <InlineMenu.ItemView label="Disabled" onPress={_ => ()} disabled=true>
            <InlineMenu.ItemTextView>{"Disabled"}</InlineMenu.ItemTextView>
          </InlineMenu.ItemView>
          <InlineMenu.LabelTextView>{"Reply sorting"}</InlineMenu.LabelTextView>
          {([#top, #oldest, #newest]: array<replySort>)
          ->Array.map(value => {
            let label = (value :> string)
            <InlineMenu.ItemView key=label label onPress={_ => setSort(value)}>
              <InlineMenu.ItemTextView>{label}</InlineMenu.ItemTextView>
              <InlineMenu.ItemRadioView selected={sort === value} />
            </InlineMenu.ItemView>
          })
          ->React.array}
          <InlineMenu.DividerView />
          <InlineMenu.ItemView label="Delete" onPress={_ => ()} destructive=true>
            <InlineMenu.ItemTextView>{"Delete"}</InlineMenu.ItemTextView>
            <InlineMenu.ItemIconView icon=trash />
          </InlineMenu.ItemView>
        </InlineMenu.OuterView>
      </InlineMenu.RootView>
    </NativeView>
  </NativeView>
}

let \"Menus" = make
