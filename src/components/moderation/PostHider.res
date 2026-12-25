module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui
module Profile = Bindings.ProfileModeration

type props = {
  testID?: string,
  href?: string,
  disabled: bool,
  modui: Profile.ui,
  style?: Style.t,
  hiderStyle?: Style.t,
  children?: React.element,
  iconSize: float,
  iconStyles: Style.t,
  profile: Profile.view,
  interpretFilterAsBlur?: bool,
}

@get external rawStyle: props => Style.t = "style"
@get external rawHiderStyle: props => Style.t = "hiderStyle"
@get external rawChildren: props => React.element = "children"
@module("#/view/com/util/Link") external rawLink: React.component<dict<unknown>> = "Link"
@module("#/lib/styles") external addStyle: (Style.t, Style.t) => Style.t = "addStyle"

let styles = Bindings.NativeApi.StyleSheet.create({
  "child": Style.Object(
    dict{
      "borderWidth": JsValue.toUnknown(0),
      "borderTopWidth": JsValue.toUnknown(0),
      "borderRadius": JsValue.toUnknown(8),
    },
  ),
})

let \"PostHider" = React.component((props: props) => {
  let {
    ?testID,
    ?href,
    disabled,
    modui,
    iconSize,
    iconStyles,
    profile,
    ?interpretFilterAsBlur,
  } = props
  let style = rawStyle(props)
  let hiderStyle = rawHiderStyle(props)
  let children = rawChildren(props)
  let rest = Bindings.JsObject.omitOwnEnumerable(
    props,
    [
      "testID",
      "href",
      "disabled",
      "modui",
      "style",
      "hiderStyle",
      "children",
      "iconSize",
      "iconStyles",
      "profile",
      "interpretFilterAsBlur",
    ],
  )
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let (override, setOverride) = BadgeUi.useBoolState(false)
  let control = ModerationDetailsDialog.useModerationDetailsDialogControl()
  let first = Moderation.firstBlur(modui)
  let blur = if JsValue.isTruthy(first) {
    first
  } else if JsValue.isTruthy(interpretFilterAsBlur) {
    Moderation.getBlurrableFilter(modui)
  } else {
    None
  }
  let desc = UseModerationCauseDescription.useModerationCauseDescription(Nullable.fromOption(blur))
  let onBeforePress = React.useCallback2(() => {
    UnstableProfileCache.unstableCacheProfileView(queryClient, profile)
  }, (queryClient, profile))
  if !JsValue.isTruthy(blur) || (disabled && !Profile.noOverride(modui)) {
    React.jsx(
      rawLink,
      dict{
        "testID": JsValue.toUnknown(testID),
        "style": JsValue.toUnknown(style),
        "href": JsValue.toUnknown(href),
        "accessible": JsValue.toUnknown(false),
        "onBeforePress": JsValue.toUnknown(onBeforePress),
        ...rest,
        "children": JsValue.toUnknown(children),
      },
    )
  } else if !override {
    <Bindings.NativePressable.StyledAction
      onPress={() => {
        if !Profile.noOverride(modui) {
          Bindings.NativeApi.LayoutAnimation.configureNext(
            Bindings.NativeApi.LayoutAnimation.easeInEaseOut,
          )
          setOverride(BadgeUi.Update(value => !value))
        }
      }}
      accessibilityRole=#button
      accessibilityLabel={override
        ? l(Lingui.msgTag`Hides the content`)
        : l(Lingui.msgTag`Shows the content`)}
      accessibilityHint=""
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.gapSm,
        RescriptUi.pyMd,
        Style.Object(
          dict{"paddingLeft": JsValue.toUnknown(6), "paddingRight": JsValue.toUnknown(18)},
        ),
        override ? Style.Object(dict{"paddingBottom": JsValue.toUnknown(0)}) : Style.Undefined,
        Style.Object(t.atoms.bg),
        hiderStyle,
      ])}
    >
      <ModerationDetailsDialog control modcause=?blur />
      <Bindings.NativePressable.Accessible
        onPress={() => BadgeUi.openDialog(control)}
        accessibilityRole=#button
        accessibilityLabel={l(Lingui.msgTag`Learn more about this warning`)}
        accessibilityHint=""
        children={Some(
          <Bindings.NativeView
            style={Style.Array([
              Style.Object(t.atoms.bg_contrast_25),
              RescriptUi.alignCenter,
              RescriptUi.justifyCenter,
              Style.Object(
                dict{
                  "width": JsValue.toUnknown(iconSize),
                  "height": JsValue.toUnknown(iconSize),
                  "borderRadius": JsValue.toUnknown(iconSize),
                },
              ),
              iconStyles,
            ])}
          >
            {React.jsx(
              desc.icon,
              dict{
                "size": JsValue.toUnknown("sm"),
                "fill": JsValue.toUnknown(RescriptUi.color(t.atoms.text_contrast_medium)),
              },
            )}
          </Bindings.NativeView>,
        )}
      />
      <RescriptUi.Text
        style={Style.Array([
          Style.Object(t.atoms.text_contrast_medium),
          RescriptUi.flex1,
          RescriptUi.leadingSnug,
        ])}
        numberOfLines=1.0
      >
        {React.string(desc.name)}
      </RescriptUi.Text>
      {!Profile.noOverride(modui)
        ? <RescriptUi.Text
            style={Style.Array([
              Style.Object(dict{"color": JsValue.toUnknown(t.palette.primary_500)}),
            ])}
          >
            {override ? Lingui.trans(Lingui.msgTag`Hide`) : Lingui.trans(Lingui.msgTag`Show`)}
          </RescriptUi.Text>
        : Bindings.ReactElements.falseNode}
    </Bindings.NativePressable.StyledAction>
  } else {
    React.jsx(
      rawLink,
      dict{
        "testID": JsValue.toUnknown(testID),
        "style": JsValue.toUnknown(addStyle(style, styles["child"])),
        "href": JsValue.toUnknown(href),
        "accessible": JsValue.toUnknown(false),
        ...rest,
        "children": JsValue.toUnknown(children),
      },
    )
  }
})

let make = \"PostHider"
