module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type themeColors = {custom: bool, accent: string, accentForeground: string}

type primaryLinkProps = {
  ref?: Bindings.ReactRef.t<Bindings.NativeView.node>,
  tabIndex?: int,
  onFocus?: Bindings.NativeEvents.focusEvent => unit,
}

@send
external callFocus: (primaryLinkProps, Bindings.NativeEvents.focusEvent) => unknown = "onFocus"

type cardProps = {
  view: StandardSiteEmbedView.t,
  preview?: bool,
  onPress?: unit => unit,
  onLongPress?: unit => unit,
  themeColors: themeColors,
  style?: Style.t,
  linkProps?: primaryLinkProps,
  onEmbedInteractionCallback?: unit => unit,
  hideSubscribe?: bool,
}

type footerProps = {
  view: StandardSiteEmbedView.t,
  preview?: bool,
  themeColors: themeColors,
  onPress?: unit => unit,
  onLongPress?: unit => unit,
  interactedOuter?: bool,
  onEmbedInteractionCallback?: unit => unit,
}

@get external styleValue: cardProps => Style.t = "style"
@module("#/alf") @scope(("atoms", "rounded_sm")) external roundedSmRadius: float = "borderRadius"
@module("#/alf") @scope(("atoms", "rounded_lg")) external roundedLgRadius: float = "borderRadius"
@module("#/components/Link") external rawLink: React.component<dict<unknown>> = "Link"

module Avatar = {
  type props = {
    noBorder: bool,
    @as("type") kind: [#labeler],
    size: float,
    avatar: string,
    extraAviStyle: Style.t,
  }

  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

module MediaInsetBorder = {
  type props = {opaque?: bool, style?: Style.t}

  @module("#/components/MediaInsetBorder")
  external make: React.component<props> = "MediaInsetBorder"
}

let publicationAvatarStyle = Style.Object(
  dict{"borderRadius": Bindings.JsValue.toUnknown(roundedSmRadius)},
)

let firstCodePoint = text =>
  switch String.codePointAt(text, 0) {
  | Some(value) => text->String.slice(~start=0, ~end=value > 0xffff ? 2 : 1)
  | None => ""
  }

module PublicationIcon = {
  type props = {
    view: StandardSiteEmbedView.t,
    size: float,
    interacted?: bool,
    themeColors: themeColors,
  }

  let make = React.component(({view, size, themeColors}: props) => {
    let t = RescriptUi.useTheme()
    switch view.source {
    | Nullable.Value(source) =>
      let icon = switch source.icon {
      | Some(avatar) if Bindings.JsValue.isTruthy(avatar) =>
        <Bindings.NativeView>
          <Avatar noBorder=true kind=#labeler size avatar extraAviStyle=publicationAvatarStyle />
          <MediaInsetBorder opaque=true style={Style.Array([RescriptUi.roundedSm])} />
        </Bindings.NativeView>
      | _ =>
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.alignCenter,
            RescriptUi.justifyCenter,
            RescriptUi.roundedSm,
            Style.Object(
              dict{
                "width": Bindings.JsValue.toUnknown(size),
                "height": Bindings.JsValue.toUnknown(size),
                "backgroundColor": Bindings.JsValue.toUnknown(themeColors.accent),
              },
            ),
          ])}
        >
          <RescriptUi.Text
            emoji=true
            style={Style.Array([
              RescriptUi.textXl,
              RescriptUi.fontBold,
              Style.Object(dict{"color": Bindings.JsValue.toUnknown(themeColors.accentForeground)}),
            ])}
          >
            {React.string(firstCodePoint(source.title))}
          </RescriptUi.Text>
          <MediaInsetBorder opaque=true style={Style.Array([RescriptUi.roundedSm])} />
        </Bindings.NativeView>
      }
      <Bindings.NativeView style={Style.Array([RescriptUi.relative])}>
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.absolute,
            RescriptUi.roundedFull,
            RescriptUi.z10,
            RescriptUi.justifyCenter,
            RescriptUi.alignCenter,
            Style.Object(t.atoms.bg),
            Style.Object(
              dict{
                "width": Bindings.JsValue.toUnknown(16),
                "height": Bindings.JsValue.toUnknown(16),
                "top": Bindings.JsValue.toUnknown(-6),
                "left": Bindings.JsValue.toUnknown(-6),
              },
            ),
          ])}
        >
          {React.jsx(
            SvgIconCommunityStandardSite.\"StandardSite",
            dict{
              "size": Bindings.JsValue.toUnknown("xs"),
              "fill": Bindings.JsValue.toUnknown(RescriptUi.color(t.atoms.text_contrast_medium)),
            },
          )}
          <MediaInsetBorder />
        </Bindings.NativeView>
        {icon}
      </Bindings.NativeView>
    | _ => React.null
    }
  })
}

let labelForPublication = (source: StandardSiteEmbedView.source, l) =>
  Bindings.JsValue.isTruthy(source.title)
    ? l(Lingui.msgTag`View ${Lingui.Text(source.title)}`)
    : l(Lingui.msgTag`View publication`)

let activeStyle = (flag, style) =>
  switch flag {
  | Some(true) => style
  | Some(false) => Style.False
  | None => Style.Undefined
  }

let \"PublicationCard" = React.component((props: cardProps) => {
  let {
    view,
    ?preview,
    ?onPress,
    ?onLongPress,
    themeColors,
    ?linkProps,
    ?onEmbedInteractionCallback,
    ?hideSubscribe,
  } = props
  let style = styleValue(props)
  let t = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let {gtPhone} = RescriptUi.useBreakpoints()
  let {
    state: interacted,
    onIn: onInteract,
    onOut: onInteractOut,
  } = UseInteractionState.useInteractionState()
  switch view.source {
  | Nullable.Value(source) =>
    let subscribeLinkProps = linkProps->Option.map(p => {
      StandardSiteSubscribeButton.tabIndex: ?p.tabIndex,
      onFocus: ?p.onFocus,
    })
    let onFocus = e => {
      onInteract()
      switch linkProps {
      | Some(p) if Option.isSome(p.onFocus) => callFocus(p, e)->ignore
      | _ => ()
      }
    }
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.roundedLg,
        RescriptUi.overflowHidden,
        RescriptUi.wFull,
        RescriptUi.border,
        RescriptUi.pMd,
        interacted
          ? Style.Array([
              Style.Object(t.atoms.bg_contrast_25),
              Style.Object(t.atoms->RescriptUi.borderContrastHigh),
            ])
          : Style.Array([Style.Object(t.atoms.bg), Style.Object(t.atoms.border_contrast_low)]),
        style,
      ])}
    >
      {React.jsx(
        rawLink,
        dict{
          "shouldProxy": Bindings.JsValue.toUnknown(true),
          "to": Bindings.JsValue.toUnknown(source.uri),
          "label": Bindings.JsValue.toUnknown(labelForPublication(source, l)),
          "onPress": Bindings.JsValue.toUnknown(onPress),
          "onLongPress": Bindings.JsValue.toUnknown(onLongPress),
          ...RescriptUi.webProps(
            dict{
              "onMouseEnter": Bindings.JsValue.toUnknown(onInteract),
              "onMouseLeave": Bindings.JsValue.toUnknown(onInteractOut),
            },
          ),
          "ref": Bindings.JsValue.toUnknown(linkProps->Option.flatMap(p => p.ref)),
          "tabIndex": Bindings.JsValue.toUnknown(linkProps->Option.flatMap(p => p.tabIndex)),
          "onFocus": Bindings.JsValue.toUnknown(onFocus),
          "onBlur": Bindings.JsValue.toUnknown(onInteractOut),
          "style": Bindings.JsValue.toUnknown(
            Style.Array([RescriptUi.absolute, RescriptUi.inset0]),
          ),
          "children": Bindings.JsValue.toUnknown(<></>),
        },
      )}
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.alignCenter,
          RescriptUi.justifyBetween,
          RescriptUi.gapMd,
          RescriptUi.pointerEventsNone,
          gtPhone ? Style.Array([RescriptUi.flexRow, RescriptUi.gapSm]) : Style.False,
        ])}
      >
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.wFull,
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.gapSm,
            gtPhone ? RescriptUi.flex1 : Style.False,
          ])}
        >
          <PublicationIcon view size=40.0 interacted themeColors />
          <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gap2xs])}>
            <RescriptUi.Text
              emoji=true
              numberOfLines=1.0
              style={Style.Array([
                RescriptUi.textMd,
                RescriptUi.fontSemiBold,
                Style.Object(t.atoms.text),
                RescriptUi.leadingSnug,
              ])}
            >
              {React.string(source.title)}
            </RescriptUi.Text>
            <StandardSiteMetaRow preview=?preview kind=#publication view />
          </Bindings.NativeView>
        </Bindings.NativeView>
        {gtPhone && !Bindings.JsValue.isTruthy(hideSubscribe)
          ? <StandardSiteSubscribeButton
              preview=?preview
              view
              style={Style.Array([Style.False])}
              linkProps=?subscribeLinkProps
              onEmbedInteractionCallback=?onEmbedInteractionCallback
            />
          : Bindings.ReactElements.falseNode}
      </Bindings.NativeView>
      <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.pointerEventsNone])}>
        {Bindings.JsValue.isTruthy(view.description)
          ? <Bindings.NativeView style={Style.Array([RescriptUi.ptSm])}>
              <RescriptUi.Text
                emoji=true
                numberOfLines=3.0
                style={Style.Array([RescriptUi.textSm, RescriptUi.leadingSnug])}
              >
                {React.string(view.description)}
              </RescriptUi.Text>
            </Bindings.NativeView>
          : Bindings.ReactElements.falseNode}
        {!gtPhone
          ? <Bindings.NativeView style={Style.Array([RescriptUi.ptSm])}>
              <StandardSiteSubscribeButton
                preview=?preview
                view
                style={Style.Array([Style.Array([RescriptUi.wFull, RescriptUi.justifyCenter])])}
                linkProps=?subscribeLinkProps
                onEmbedInteractionCallback=?onEmbedInteractionCallback
              />
            </Bindings.NativeView>
          : Bindings.ReactElements.falseNode}
      </Bindings.NativeView>
    </Bindings.NativeView>
  | _ => React.null
  }
})

module Card = {
  let make = \"PublicationCard"
}

let \"PublicationFooter" = React.component((
  {
    view,
    ?preview,
    themeColors,
    ?onPress,
    ?onLongPress,
    ?interactedOuter,
    ?onEmbedInteractionCallback,
  }: footerProps,
) => {
  let t = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let {gtPhone} = RescriptUi.useBreakpoints()
  let {
    state: interacted,
    onIn: onInteract,
    onOut: onInteractOut,
  } = UseInteractionState.useInteractionState()
  switch view.source {
  | Nullable.Value(source) =>
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.flex1,
        RescriptUi.alignCenter,
        RescriptUi.justifyBetween,
        RescriptUi.pMd,
        RescriptUi.gapMd,
        RescriptUi.overflowHidden,
        Style.Object(
          dict{
            "borderBottomLeftRadius": Bindings.JsValue.toUnknown(roundedLgRadius),
            "borderBottomRightRadius": Bindings.JsValue.toUnknown(roundedLgRadius),
          },
        ),
        gtPhone ? Style.Array([RescriptUi.flexRow, RescriptUi.gapSm]) : Style.False,
        activeStyle(interactedOuter, Style.Object(t.atoms.bg_contrast_25)),
        activeStyle(preview, RescriptUi.pointerEventsNone),
      ])}
    >
      {React.jsx(
        rawLink,
        dict{
          "shouldProxy": Bindings.JsValue.toUnknown(true),
          "to": Bindings.JsValue.toUnknown(source.uri),
          "label": Bindings.JsValue.toUnknown(labelForPublication(source, l)),
          "onPress": Bindings.JsValue.toUnknown(onPress),
          "onLongPress": Bindings.JsValue.toUnknown(onLongPress),
          "style": Bindings.JsValue.toUnknown(
            Style.Array([
              RescriptUi.absolute,
              RescriptUi.inset0,
              RescriptUi.web(Style.Object(dict{"outline": Bindings.JsValue.toUnknown(0)})),
            ]),
          ),
          ...RescriptUi.webProps(
            dict{
              "onMouseEnter": Bindings.JsValue.toUnknown(onInteract),
              "onMouseLeave": Bindings.JsValue.toUnknown(onInteractOut),
            },
          ),
          "onFocus": Bindings.JsValue.toUnknown(onInteract),
          "onBlur": Bindings.JsValue.toUnknown(onInteractOut),
          "children": Bindings.JsValue.toUnknown(<></>),
        },
      )}
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.wFull,
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          RescriptUi.gapSm,
          gtPhone ? RescriptUi.flex1 : Style.False,
          RescriptUi.pointerEventsNone,
        ])}
      >
        <PublicationIcon view size=32.0 interacted themeColors />
        <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gap2xs])}>
          <RescriptUi.Text
            emoji=true
            numberOfLines=1.0
            style={Style.Array([
              RescriptUi.textSm,
              RescriptUi.fontMedium,
              RescriptUi.leadingTight,
              Style.Object(t.atoms.text),
              interacted ? RescriptUi.underline : Style.False,
            ])}
          >
            {React.string(source.title)}
          </RescriptUi.Text>
          <StandardSiteMetaRow preview=?preview kind=#publication view />
        </Bindings.NativeView>
      </Bindings.NativeView>
      <StandardSiteSubscribeButton
        preview=?preview
        view
        style={Style.Array([
          RescriptUi.z10,
          !gtPhone ? Style.Array([RescriptUi.wFull, RescriptUi.justifyCenter]) : Style.False,
        ])}
        onEmbedInteractionCallback=?onEmbedInteractionCallback
      />
    </Bindings.NativeView>
  | _ => React.null
  }
})

module Footer = {
  let make = \"PublicationFooter"
}
