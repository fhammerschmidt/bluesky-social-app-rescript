module Style = NativeStyle
let \"EditPostIcon" = SvgIconPencil.\"Pencil_Stroke2_Corner2_Rounded"

// Preserve the single named plural placeholder through the Lingui Babel macro.
@inline(never)
let getAccountTooNewMessage = daysLeft =>
  Lingui.pluralText(
    daysLeft,
    {one: "You can edit posts in # day", other: "You can edit posts in # days"},
  )

let useEditPostMenuItemLabel = state => {
  let {translate} = Lingui.useLingui()
  switch state {
  | UseEditPostState.AccountTooNew({daysLeft}) => getAccountTooNewMessage(daysLeft)
  | Available({timeRemaining}) =>
    translate(
      Lingui.msgTag`Edit post, ${Lingui.Text(
        EditPostUtil.formatTimeRemaining(timeRemaining),
      )} left`,
    )
  | Unavailable(_) => translate(Lingui.msg({message: "Edit post"}))
  }
}

module ItemText = {
  type props = {style?: Style.t, children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "ItemText"
}

type props = {state: UseEditPostState.state}

// Must be rendered inside a Menu.Item that's a direct child of Menu.Group,
// which drops any other component on native.
let \"EditPostMenuItemText" = React.component(@directive("'use memo'") (props: props) => {
  let theme = RescriptUi.useTheme()
  switch props.state {
  | UseEditPostState.AccountTooNew({daysLeft}) =>
    <ItemText>{React.string(getAccountTooNewMessage(daysLeft))}</ItemText>
  | Unavailable(_) => <ItemText>{Lingui.trans(Lingui.msg({message: "Edit post"}))}</ItemText>
  | Available({timeRemaining}) =>
    // Siblings rather than nested text, so the menu item's gap spaces them.
    <>
      <ItemText style={Style.Array([RescriptUi.flex0])}>
        {Lingui.trans(Lingui.msg({message: "Edit post"}))}
      </ItemText>
      <RescriptUi.Text
        numberOfLines=1.0
        style={Style.Array([
          RescriptUi.flex1,
          RescriptUi.native(RescriptUi.textMd),
          RescriptUi.fontNormal,
          Style.Object(theme.atoms.text_contrast_medium),
          Style.Object(dict{"fontVariant": JsValue.toUnknown(["tabular-nums"])}),
        ])}
      >
        {React.string(EditPostUtil.formatTimeRemaining(timeRemaining))}
      </RescriptUi.Text>
    </>
  }
})

let make = \"EditPostMenuItemText"
