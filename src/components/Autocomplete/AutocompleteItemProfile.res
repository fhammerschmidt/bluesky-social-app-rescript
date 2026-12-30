module Style = NativeStyle

type props = Sift.row<AutocompleteItemTypes.t>
let atom = name => Alf.atoms->Dict.getUnsafe(name)

@react.componentWithProps
let make = ({active, isFirst, isLast, props: controls, item}: props) => {
  let theme = Alf.useTheme(None)
  let moderationOpts = ModerationOptions.useModerationOpts()
  switch (item, moderationOpts) {
  | (AutocompleteItemTypes.Profile({profile}), Some(moderationOpts)) =>
    <Sift.Item
      role=controls.role
      ariaSelected=controls.ariaSelected
      onPress=controls.onPress
      style={state => Style.Array([
        atom("py_sm"),
        atom("px_md"),
        Style.Array(
          active || state.hovered || state.pressed
            ? [Style.Object(theme.atoms.bg_contrast_25)]
            : [],
        ),
        isFirst
          ? Style.Object(
              dict{"paddingTop": JsValue.toUnknown(RescriptUi.paddingTop(atom("py_sm")) * 1.2)},
            )
          : Style.False,
        isLast
          ? Style.Object(
              dict{"paddingBottom": JsValue.toUnknown(RescriptUi.paddingTop(atom("py_sm")) * 1.2)},
            )
          : Style.False,
      ])}
    >
      <ProfileCardMain.HeaderView>
        <ProfileCardMain.AvatarView disabledPreview=true profile moderationOpts />
        <ProfileCardMain.NameAndHandleView profile moderationOpts />
      </ProfileCardMain.HeaderView>
    </Sift.Item>
  | _ => React.null
  }
}

let \"AutocompleteItemProfile" = make
