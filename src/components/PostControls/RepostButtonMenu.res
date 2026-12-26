module Style = NativeStyle
module RenderChild = ReactElements.RenderChild

type props = {
  isReposted: bool,
  repostCount?: float,
  onRepost: unit => unit,
  onQuote: unit => unit,
  big?: bool,
  embeddingDisabled: bool,
  longPressToQuote?: bool,
}

@get external rawCount: props => Nullable.t<float> = "repostCount"
@get external rawBig: props => Nullable.t<bool> = "big"
@get external rawLongPress: props => Nullable.t<bool> = "longPressToQuote"
@get external rawRepost: props => unit => unknown = "onRepost"
@get external rawQuote: props => unit => unknown = "onQuote"

type session = {hasSession: bool}
@module("#/state/session") external useSession: unit => session = "useSession"

@module("#/state/session")
external useRequireAuth: unit => (unit => unknown) => unknown = "useRequireAuth"

@get external triggerLabel: dict<unknown> => string = "accessibilityLabel"
@send external triggerOpen: dict<unknown> => unknown = "onPress"

module Root = {
  type props = {children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "Root"
}

module Outer = {
  type props = {style: Style.t, children: React.element}
  @module("#/components/Menu") external make: React.component<props> = "Outer"
}

module Item = {
  type props = {
    disabled?: bool,
    label: string,
    testID: string,
    onPress: unit => unknown,
    children: React.element,
  }

  @module("#/components/Menu") external make: React.component<props> = "Item"
}

module ItemIcon = {
  type props = {icon: TEMPLATE.icon, position: [#right]}
  @module("#/components/Menu") external make: React.component<props> = "ItemIcon"
}

@obj
external menuProps: (
  ~testID: string,
  ~active: bool,
  ~activeColor: string,
  ~label: string,
  ~big: Nullable.t<bool>,
) => PostControlButton.props = ""

@obj
external guestProps: (
  ~onPress: unit => unknown,
  ~active: bool,
  ~activeColor: string,
  ~label: string,
  ~big: Nullable.t<bool>,
  ~children: RenderChild.t<PostControlButton.buttonContext>,
) => PostControlButton.props = ""

@obj
external menuFinish: (
  ~onLongPress: option<unit => unknown>,
  ~children: RenderChild.t<PostControlButton.buttonContext>,
) => dict<unknown> = ""

let repostIcon = SvgIconRepost.\"Repost_Stroke2_Corner2_Rounded"
let quoteIcon = SvgIconQuote.\"CloseQuote_Stroke2_Corner1_Rounded"

@obj
external countProps: (~testID: string, ~children: React.element) => PostControlButton.textProps = ""

let buttonContent = (count, format) =>
  RenderChild.node(
    React.array([
      React.jsx(PostControlButton.\"PostControlButtonIcon", {icon: repostIcon}),
      switch count {
      | Nullable.Value(count) if count > 0.0 =>
        React.jsx(
          PostControlButton.\"PostControlButtonText",
          countProps(~testID="repostCount", ~children=React.string(format(count))),
        )
      | _ => ReactElements.falseNode
      },
    ]),
  )

let \"RepostButtonMenu" = React.component((props: props) => {
  let isReposted = props.isReposted
  let repostCount = rawCount(props)
  let onRepost = rawRepost(props)
  let onQuote = rawQuote(props)
  let big = rawBig(props)
  let embeddingDisabled = props.embeddingDisabled
  let longPressToQuote = rawLongPress(props)
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let {hasSession} = useSession()
  let requireAuth = useRequireAuth()
  let format = PostControlUtils.useFormatPostStatCount()
  if hasSession {
    <EventStopper onKeyDown=false>
      <Root>
        <ConvoUi.Trigger label={translate(Lingui.msgTag`Repost or quote post`)}>
          {trigger => {
            let triggerProps = trigger.DmEmojiUi.props
            let longPress = if JsValue.isTruthy(longPressToQuote) {
              Some(
                () =>
                  requireAuth(() => {
                    if embeddingDisabled {
                      triggerOpen(triggerProps)->ignore
                    } else {
                      onQuote()->ignore
                    }
                    JsValue.toUnknown()
                  }),
              )
            } else {
              None
            }
            React.jsxs(
              PostControlButton.make,
              JsObject.assignTwo(
                menuProps(
                  ~testID="repostBtn",
                  ~active=isReposted,
                  ~activeColor=RescriptUi.positive500(theme.palette),
                  ~label=triggerLabel(triggerProps),
                  ~big,
                ),
                triggerProps,
                menuFinish(~onLongPress=longPress, ~children=buttonContent(repostCount, format)),
              ),
            )
          }}
        </ConvoUi.Trigger>
        <Outer style={Style.Object(dict{"minWidth": JsValue.toUnknown(170)})}>
          <ConvoUi.Group>
            <Item
              label={isReposted
                ? translate(Lingui.msgTag`Undo repost`)
                : translate(Lingui.msg({message: "Repost", context: "action"}))}
              testID="repostDropdownRepostBtn"
              onPress=onRepost
            >
              <ConvoUi.ItemText>
                {React.string(
                  isReposted
                    ? translate(Lingui.msgTag`Undo repost`)
                    : translate(Lingui.msg({message: "Repost", context: "action"})),
                )}
              </ConvoUi.ItemText>
              <ItemIcon icon=repostIcon position=#right />
            </Item>
            <Item
              disabled=embeddingDisabled
              label={embeddingDisabled
                ? translate(Lingui.msgTag`Quote posts disabled`)
                : translate(Lingui.msgTag`Quote post`)}
              testID="repostDropdownQuoteBtn"
              onPress=onQuote
            >
              <ConvoUi.ItemText>
                {React.string(
                  embeddingDisabled
                    ? translate(Lingui.msgTag`Quote posts disabled`)
                    : translate(Lingui.msgTag`Quote post`),
                )}
              </ConvoUi.ItemText>
              <ItemIcon icon=quoteIcon position=#right />
            </Item>
          </ConvoUi.Group>
        </Outer>
      </Root>
    </EventStopper>
  } else {
    React.jsxs(
      PostControlButton.make,
      guestProps(
        ~onPress=() => requireAuth(() => JsValue.toUnknown()),
        ~active=isReposted,
        ~activeColor=RescriptUi.positive500(theme.palette),
        ~label=translate(Lingui.msgTag`Repost or quote post`),
        ~big,
        ~children=buttonContent(repostCount, format),
      ),
    )
  }
})

let make = \"RepostButtonMenu"
