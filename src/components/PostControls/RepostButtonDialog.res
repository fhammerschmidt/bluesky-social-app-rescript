module Style = NativeStyle
module RenderChild = ReactElements.RenderChild

type props = RepostButtonMenu.props

type dialogProps = {
  isReposted: bool,
  onRepost: unit => unit,
  onQuote: unit => unknown,
  embeddingDisabled: bool,
}

@module("#/state/session")
external useRequireAuth: unit => (unit => unknown) => unknown = "useRequireAuth"

@module("#/components/Dialog")
external useDialogContext: unit => BadgeUi.dialogControl = "useDialogContext"

@send external openDialog: BadgeUi.dialogControl => unknown = "open"
@send external closeDialog: BadgeUi.dialogControl => unknown = "close"
@send external closeThen: (BadgeUi.dialogControl, unit => unit) => unit = "close"
@get external rawCount: props => Nullable.t<float> = "repostCount"
@get external rawBig: props => Nullable.t<bool> = "big"
@get external rawQuote: props => unit => unknown = "onQuote"
@get external dialogRepost: dialogProps => unit => unknown = "onRepost"
@get external dialogQuote: dialogProps => unit => unknown = "onQuote"

type haptics
@module("#/lib/haptics") external useHaptics: unit => haptics = "useHaptics"
@send external confirm: haptics => unit = "confirm"

module ScrollableInner = {
  type props = {label: string, children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module ActionButton = {
  type props = {
    disabled?: bool,
    testID?: string,
    style?: Style.t,
    label: string,
    onPress: unit => unknown,
    size: [#large],
    variant?: [#ghost],
    color: [#primary | #secondary],
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonText = {
  type props = {children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

@obj
external buttonProps: (
  ~testID: string,
  ~active: bool,
  ~activeColor: string,
  ~big: Nullable.t<bool>,
  ~onPress: unit => unknown,
  ~onLongPress: unit => unknown,
  ~label: string,
  ~children: RenderChild.t<PostControlButton.buttonContext>,
) => PostControlButton.props = ""

@obj
external countProps: (~testID: string, ~children: React.element) => PostControlButton.textProps = ""

let repostIcon = SvgIconRepost.\"Repost_Stroke2_Corner3_Rounded"
let quoteIcon = SvgIconQuote.\"CloseQuote_Stroke2_Corner1_Rounded"

let \"RepostButtonDialogInner" = React.memo(
  React.component((props: dialogProps) => {
    let isReposted = props.isReposted
    let onRepost = dialogRepost(props)
    let onQuote = dialogQuote(props)
    let embeddingDisabled = props.embeddingDisabled
    let theme = RescriptUi.useTheme()
    let {translate} = Lingui.useLingui()
    let haptics = useHaptics()
    let control = useDialogContext()
    let onPressRepost = React.useCallback4(() => {
      if !isReposted {
        confirm(haptics)
      }
      closeThen(control, () => onRepost()->ignore)
      JsValue.toUnknown()
    }, (control, isReposted, onRepost, haptics))
    let onPressQuote = React.useCallback3(() => {
      confirm(haptics)
      closeThen(control, () => onQuote()->ignore)
      JsValue.toUnknown()
    }, (control, onQuote, haptics))
    let onPressClose = React.useCallback1(() => closeDialog(control), [control])
    <ScrollableInner label={translate(Lingui.msgTag`Repost or quote post`)}>
      <NativeView.Styled style=RescriptUi.gapXl>
        <NativeView.Styled style=RescriptUi.gapXs>
          <ActionButton
            style={Style.Array([RescriptUi.justifyStart, RescriptUi.pxMd, RescriptUi.gapSm])}
            label={isReposted
              ? translate(Lingui.msgTag`Remove repost`)
              : translate(Lingui.msg({message: "Repost", context: "action"}))}
            onPress=onPressRepost
            size=#large
            variant=#ghost
            color=#primary
          >
            {React.jsx(
              repostIcon,
              dict{
                "size": JsValue.toUnknown("lg"),
                "fill": JsValue.toUnknown(theme.palette.primary_500),
              },
            )}
            <RescriptUi.Text style={Style.Array([RescriptUi.fontSemiBold, RescriptUi.textXl])}>
              {isReposted
                ? Lingui.trans(Lingui.msgTag`Remove repost`)
                : Lingui.trans(Lingui.msg({message: "Repost", context: "action"}))}
            </RescriptUi.Text>
          </ActionButton>
          <ActionButton
            disabled=embeddingDisabled
            testID="quoteBtn"
            style={Style.Array([RescriptUi.justifyStart, RescriptUi.pxMd, RescriptUi.gapSm])}
            label={embeddingDisabled
              ? translate(Lingui.msgTag`Quote posts disabled`)
              : translate(Lingui.msgTag`Quote post`)}
            onPress=onPressQuote
            size=#large
            variant=#ghost
            color=#primary
          >
            {React.jsx(
              quoteIcon,
              dict{
                "size": JsValue.toUnknown("lg"),
                "fill": JsValue.toUnknown(
                  embeddingDisabled
                    ? RescriptUi.color(RescriptUi.textContrastLow(theme.atoms))
                    : theme.palette.primary_500,
                ),
              },
            )}
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.fontSemiBold,
                RescriptUi.textXl,
                embeddingDisabled
                  ? Style.Object(RescriptUi.textContrastLow(theme.atoms))
                  : Style.False,
              ])}
            >
              {embeddingDisabled
                ? Lingui.trans(Lingui.msgTag`Quote posts disabled`)
                : Lingui.trans(Lingui.msgTag`Quote post`)}
            </RescriptUi.Text>
          </ActionButton>
        </NativeView.Styled>
        <ActionButton
          label={translate(Lingui.msgTag`Cancel quote post`)}
          onPress=onPressClose
          size=#large
          color=#secondary
        >
          <ButtonText>{Lingui.trans(Lingui.msgTag`Cancel`)}</ButtonText>
        </ActionButton>
      </NativeView.Styled>
    </ScrollableInner>
  }),
)

let \"RepostButtonDialog" = React.component((props: props) => {
  let isReposted = props.isReposted
  let repostCount = rawCount(props)
  let onRepost = props.onRepost
  let onQuote = rawQuote(props)
  let big = rawBig(props)
  let embeddingDisabled = props.embeddingDisabled
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let requireAuth = useRequireAuth()
  let dialogControl = BadgeUi.useDialogControl()
  let format = PostControlUtils.useFormatPostStatCount()
  let onPress = () => requireAuth(() => openDialog(dialogControl))
  let onLongPress = () =>
    requireAuth(() => {
      if embeddingDisabled {
        openDialog(dialogControl)->ignore
      } else {
        onQuote()->ignore
      }
      JsValue.toUnknown()
    })
  let label = if isReposted {
    translate(
      Lingui.msg({
        message: Lingui.macroTemplate`Undo repost (${Lingui.Text(
          Lingui.pluralText(
            JsValue.isTruthy(repostCount) ? Nullable.getUnsafe(repostCount) : 0.0,
            {one: "# repost", other: "# reposts"},
          ),
        )})`,
        comment: "Accessibility label for the repost button when the post has been reposted, verb followed by number of reposts and noun",
      }),
    )
  } else {
    translate(
      Lingui.msg({
        message: Lingui.macroTemplate`Repost (${Lingui.Text(
          Lingui.pluralText(
            JsValue.isTruthy(repostCount) ? Nullable.getUnsafe(repostCount) : 0.0,
            {one: "# repost", other: "# reposts"},
          ),
        )})`,
        comment: "Accessibility label for the repost button when the post has not been reposted, verb form followed by number of reposts and noun form",
      }),
    )
  }
  let children = RenderChild.node(
    React.array([
      React.jsx(PostControlButton.\"PostControlButtonIcon", {icon: repostIcon}),
      switch repostCount {
      | Nullable.Value(count) if count > 0.0 =>
        React.jsx(
          PostControlButton.\"PostControlButtonText",
          countProps(~testID="repostCount", ~children=React.string(format(count))),
        )
      | _ => ReactElements.falseNode
      },
    ]),
  )
  <>
    {React.jsxs(
      PostControlButton.make,
      buttonProps(
        ~testID="repostBtn",
        ~active=isReposted,
        ~activeColor=RescriptUi.positive500(theme.palette),
        ~big,
        ~onPress,
        ~onLongPress,
        ~label,
        ~children,
      ),
    )}
    <BadgeUi.DialogOuter control=dialogControl nativeOptions={{preventExpansion: true}}>
      <NuxDialogUi.Handle />
      {React.jsx(\"RepostButtonDialogInner", {isReposted, onRepost, onQuote, embeddingDisabled})}
    </BadgeUi.DialogOuter>
  </>
})

let make = \"RepostButtonDialog"
