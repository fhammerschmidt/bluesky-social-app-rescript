module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue

type size = [#sm | #lg]
type commonProps = {size?: size}
type rowProps = {size?: size, style?: Style.t, children: React.element}

type labelProps = {
  cause: UseModerationCauseDescription.cause,
  size?: size,
  disableDetailsDialog?: bool,
  noBg?: bool,
}

type labelBaseProps = {
  label: string,
  cta?: string,
  onPress: unit => unit,
  disabled?: bool,
  noBg?: bool,
  icon?: React.element,
  size?: size,
}

@get external rowStyle: rowProps => Style.t = "style"

let \"Row" = React.component((props: rowProps) => {
  let {?size, children} = props
  let size = size->Option.getOr(#sm)
  let styles = React.useMemo1(
    () => Style.Array([Style.Object(dict{"gap": JsValue.toUnknown(size === #lg ? 5 : 3)})]),
    [size],
  )
  <Bindings.NativeView
    style={Style.Array([
      RescriptUi.flexRow,
      RescriptUi.flexWrap,
      RescriptUi.gapXs,
      styles,
      rowStyle(props),
    ])}
  >
    {children}
  </Bindings.NativeView>
})

module RenderButton = {
  type props = {
    disabled: option<bool>,
    label: string,
    onPress: RescriptUi.gestureEvent => unit,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

let \"LabelBase" = React.component((
  {label, ?cta, onPress, ?disabled, ?size, ?noBg, ?icon}: labelBaseProps,
) => {
  let t = RescriptUi.useTheme()
  let size = size->Option.getOr(#sm)
  let (outer, text) = React.useMemo3(() =>
    if size === #lg {
      (
        Style.Array([
          Style.Object(t.atoms.bg_contrast_25),
          Style.Object(
            dict{
              "gap": JsValue.toUnknown(5),
              "paddingHorizontal": JsValue.toUnknown(5),
              "paddingVertical": JsValue.toUnknown(5),
            },
          ),
        ]),
        Style.Array([RescriptUi.textSm]),
      )
    } else {
      (
        Style.Array([
          !JsValue.isTruthy(noBg) ? Style.Object(t.atoms.bg_contrast_25) : Style.False,
          Style.Object(
            dict{
              "gap": JsValue.toUnknown(3),
              "paddingHorizontal": JsValue.toUnknown(3),
              "paddingVertical": JsValue.toUnknown(3),
            },
          ),
        ]),
        Style.Array([RescriptUi.textXs]),
      )
    }
  , (t, size, noBg))
  <RenderButton
    disabled={disabled}
    label
    onPress={e => {
      BadgeUi.preventDefault(e)
      RescriptUi.stopPropagation(e)
      onPress()
    }}
  >
    {({hovered, pressed}) =>
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          RescriptUi.roundedFull,
          outer,
          hovered || pressed ? Style.Object(RescriptUi.bgContrast50(t.atoms)) : Style.False,
        ])}
      >
        {icon->Option.getOr(Bindings.ReactElements.undefined)}
        <RescriptUi.Text
          emoji=true
          style={Style.Array([
            text,
            RescriptUi.fontSemiBold,
            RescriptUi.leadingTight,
            RescriptUi.flexShrink,
            Style.Object(t.atoms.text_contrast_medium),
            Style.Object(dict{"paddingRight": JsValue.toUnknown(3)}),
          ])}
        >
          {React.string(cta->Option.getOr(label))}
        </RescriptUi.Text>
      </Bindings.NativeView>}
  </RenderButton>
})

@module("@bsky/sdk") @scope(("api", "moderation")) external moderationDid: string = "did"

@module("#/components/moderation/ModerationDetailsDialog")
external useModerationDetailsDialogControl: unit => BadgeUi.dialogControl =
  "useModerationDetailsDialogControl"

module ModerationDetailsDialog = {
  type props = {control: BadgeUi.dialogControl, modcause: UseModerationCauseDescription.cause}

  @module("#/components/moderation/ModerationDetailsDialog")
  external make: React.component<props> = "ModerationDetailsDialog"
}

module UserAvatar = {
  type props = {avatar: option<string>, @as("type") kind: [#user], size: float}
  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

let \"Label" = React.component(({cause, ?size, ?disableDetailsDialog, ?noBg}: labelProps) => {
  let t = RescriptUi.useTheme()
  let control = useModerationDetailsDialogControl()
  let desc = UseModerationCauseDescription.useModerationCauseDescription(Nullable.make(cause))
  let isLabeler = JsValue.isTruthy(desc.sourceType) && JsValue.isTruthy(desc.sourceDid)
  let isBlueskyLabel = desc.sourceType === Some("labeler") && desc.sourceDid === Some(moderationDid)
  let size = size->Option.getOr(#sm)
  let avi = size === #lg ? 16.0 : 12.0
  <>
    {React.jsx(
      \"LabelBase",
      {
        label: desc.name,
        size,
        ?noBg,
        disabled: ?disableDetailsDialog,
        onPress: () => BadgeUi.openDialog(control),
        icon: isBlueskyLabel || !isLabeler
          ? React.jsx(
              desc.icon,
              dict{
                "width": JsValue.toUnknown(avi),
                "fill": JsValue.toUnknown(RescriptUi.color(t.atoms.text_contrast_medium)),
              },
            )
          : <UserAvatar avatar=desc.sourceAvi kind=#user size=avi />,
      },
    )}
    {!JsValue.isTruthy(disableDetailsDialog)
      ? <ModerationDetailsDialog control modcause=cause />
      : Bindings.ReactElements.falseNode}
  </>
})

let \"FollowsYou" = React.component(({?size}: commonProps) => {
  let size = size->Option.getOr(#sm)
  let t = RescriptUi.useTheme()
  let variantStyles = React.useMemo1(() => Style.Array([
    Style.Object(
      dict{
        "paddingHorizontal": JsValue.toUnknown(6),
        "paddingVertical": JsValue.toUnknown(3),
        "borderRadius": JsValue.toUnknown(4),
      },
    ),
  ]), [size])
  <Bindings.NativeView
    style={Style.Array([
      variantStyles,
      RescriptUi.justifyCenter,
      Style.Object(RescriptUi.bgContrast50(t.atoms)),
    ])}
  >
    <RescriptUi.Text style={Style.Array([RescriptUi.textXs, RescriptUi.leadingTight])}>
      {Lingui.trans(Lingui.msgTag`Follows you`)}
    </RescriptUi.Text>
  </Bindings.NativeView>
})

external labelBaseFromSpread: dict<unknown> => labelBaseProps = "%identity"

let \"MutedOnlyReposts" = React.component((props: commonProps) => {
  let t = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let size = props.size === Some(#lg) ? 16.0 : 12.0
  let spread = Bindings.JsObject.omitOwnEnumerable(props, [])
  React.jsx(
    \"LabelBase",
    labelBaseFromSpread(
      dict{
        ...spread,
        "label": JsValue.toUnknown(translate(Lingui.msgTag`Reposts Hidden`)),
        "icon": JsValue.toUnknown(
          React.jsx(
            SvgIconRepost.\"RepostStrike_Stroke2_Corner0_Rounded",
            dict{
              "width": JsValue.toUnknown(size),
              "fill": JsValue.toUnknown(RescriptUi.color(t.atoms.text_contrast_medium)),
            },
          ),
        ),
        "disabled": JsValue.toUnknown(true),
        "onPress": JsValue.toUnknown(() => ()),
      },
    ),
  )
})
