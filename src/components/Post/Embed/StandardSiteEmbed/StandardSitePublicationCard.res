module Style = NativeStyle

type themeColors = {custom: bool, accent: string, accentForeground: string}

type primaryLinkProps = {
  ref?: ReactRef.t<NativeView.node>,
  tabIndex?: int,
  onFocus?: NativeEvents.focusEvent => unit,
}

@send
external callFocus: (primaryLinkProps, NativeEvents.focusEvent) => unknown = "onFocus"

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

let publicationAvatarStyle = Style.Object(dict{"borderRadius": JsValue.toUnknown(roundedSmRadius)})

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
      | Some(avatar) if JsValue.isTruthy(avatar) =>
        <NativeView>
          <Avatar noBorder=true kind=#labeler size avatar extraAviStyle=publicationAvatarStyle />
          <MediaInsetBorder opaque=true style={Style.Array([RescriptUi.roundedSm])} />
        </NativeView>
      | _ =>
        <NativeView
          style={Style.Array([
            RescriptUi.alignCenter,
            RescriptUi.justifyCenter,
            RescriptUi.roundedSm,
            Style.Object(
              dict{
                "width": JsValue.toUnknown(size),
                "height": JsValue.toUnknown(size),
                "backgroundColor": JsValue.toUnknown(themeColors.accent),
              },
            ),
          ])}
        >
          <RescriptUi.Text
            emoji=true
            style={Style.Array([
              RescriptUi.textXl,
              RescriptUi.fontBold,
              Style.Object(dict{"color": JsValue.toUnknown(themeColors.accentForeground)}),
            ])}
          >
            {React.string(firstCodePoint(source.title))}
          </RescriptUi.Text>
          <MediaInsetBorder opaque=true style={Style.Array([RescriptUi.roundedSm])} />
        </NativeView>
      }
      <NativeView style={Style.Array([RescriptUi.relative])}>
        <NativeView
          style={Style.Array([
            RescriptUi.absolute,
            RescriptUi.roundedFull,
            RescriptUi.z10,
            RescriptUi.justifyCenter,
            RescriptUi.alignCenter,
            Style.Object(t.atoms.bg),
            Style.Object(
              dict{
                "width": JsValue.toUnknown(16),
                "height": JsValue.toUnknown(16),
                "top": JsValue.toUnknown(-6),
                "left": JsValue.toUnknown(-6),
              },
            ),
          ])}
        >
          {React.jsx(
            SvgIconCommunityStandardSite.\"StandardSite",
            dict{
              "size": JsValue.toUnknown("xs"),
              "fill": JsValue.toUnknown(RescriptUi.color(t.atoms.text_contrast_medium)),
            },
          )}
          <MediaInsetBorder />
        </NativeView>
        {icon}
      </NativeView>
    | _ => React.null
    }
  })
}

let labelForPublication = (source: StandardSiteEmbedView.source, l) =>
  JsValue.isTruthy(source.title)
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
    <NativeView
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
          "shouldProxy": JsValue.toUnknown(true),
          "to": JsValue.toUnknown(source.uri),
          "label": JsValue.toUnknown(labelForPublication(source, l)),
          "onPress": JsValue.toUnknown(onPress),
          "onLongPress": JsValue.toUnknown(onLongPress),
          ...RescriptUi.webProps(
            dict{
              "onMouseEnter": JsValue.toUnknown(onInteract),
              "onMouseLeave": JsValue.toUnknown(onInteractOut),
            },
          ),
          "ref": JsValue.toUnknown(linkProps->Option.flatMap(p => p.ref)),
          "tabIndex": JsValue.toUnknown(linkProps->Option.flatMap(p => p.tabIndex)),
          "onFocus": JsValue.toUnknown(onFocus),
          "onBlur": JsValue.toUnknown(onInteractOut),
          "style": JsValue.toUnknown(Style.Array([RescriptUi.absolute, RescriptUi.inset0])),
          "children": JsValue.toUnknown(<></>),
        },
      )}
      <NativeView
        style={Style.Array([
          RescriptUi.alignCenter,
          RescriptUi.justifyBetween,
          RescriptUi.gapMd,
          RescriptUi.pointerEventsNone,
          gtPhone ? Style.Array([RescriptUi.flexRow, RescriptUi.gapSm]) : Style.False,
        ])}
      >
        <NativeView
          style={Style.Array([
            RescriptUi.wFull,
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.gapSm,
            gtPhone ? RescriptUi.flex1 : Style.False,
          ])}
        >
          <PublicationIcon view size=40.0 interacted themeColors />
          <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gap2xs])}>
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
          </NativeView>
        </NativeView>
        {gtPhone && !JsValue.isTruthy(hideSubscribe)
          ? <StandardSiteSubscribeButton
              preview=?preview
              view
              style={Style.Array([Style.False])}
              linkProps=?subscribeLinkProps
              onEmbedInteractionCallback=?onEmbedInteractionCallback
            />
          : ReactElements.falseNode}
      </NativeView>
      <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.pointerEventsNone])}>
        {JsValue.isTruthy(view.description)
          ? <NativeView style={Style.Array([RescriptUi.ptSm])}>
              <RescriptUi.Text
                emoji=true
                numberOfLines=3.0
                style={Style.Array([RescriptUi.textSm, RescriptUi.leadingSnug])}
              >
                {React.string(view.description)}
              </RescriptUi.Text>
            </NativeView>
          : ReactElements.falseNode}
        {!gtPhone
          ? <NativeView style={Style.Array([RescriptUi.ptSm])}>
              <StandardSiteSubscribeButton
                preview=?preview
                view
                style={Style.Array([Style.Array([RescriptUi.wFull, RescriptUi.justifyCenter])])}
                linkProps=?subscribeLinkProps
                onEmbedInteractionCallback=?onEmbedInteractionCallback
              />
            </NativeView>
          : ReactElements.falseNode}
      </NativeView>
    </NativeView>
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
    <NativeView
      style={Style.Array([
        RescriptUi.flex1,
        RescriptUi.alignCenter,
        RescriptUi.justifyBetween,
        RescriptUi.pMd,
        RescriptUi.gapMd,
        RescriptUi.overflowHidden,
        Style.Object(
          dict{
            "borderBottomLeftRadius": JsValue.toUnknown(roundedLgRadius),
            "borderBottomRightRadius": JsValue.toUnknown(roundedLgRadius),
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
          "shouldProxy": JsValue.toUnknown(true),
          "to": JsValue.toUnknown(source.uri),
          "label": JsValue.toUnknown(labelForPublication(source, l)),
          "onPress": JsValue.toUnknown(onPress),
          "onLongPress": JsValue.toUnknown(onLongPress),
          "style": JsValue.toUnknown(
            Style.Array([
              RescriptUi.absolute,
              RescriptUi.inset0,
              RescriptUi.web(Style.Object(dict{"outline": JsValue.toUnknown(0)})),
            ]),
          ),
          ...RescriptUi.webProps(
            dict{
              "onMouseEnter": JsValue.toUnknown(onInteract),
              "onMouseLeave": JsValue.toUnknown(onInteractOut),
            },
          ),
          "onFocus": JsValue.toUnknown(onInteract),
          "onBlur": JsValue.toUnknown(onInteractOut),
          "children": JsValue.toUnknown(<></>),
        },
      )}
      <NativeView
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
        <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gap2xs])}>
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
        </NativeView>
      </NativeView>
      <StandardSiteSubscribeButton
        preview=?preview
        view
        style={Style.Array([
          RescriptUi.z10,
          !gtPhone ? Style.Array([RescriptUi.wFull, RescriptUi.justifyCenter]) : Style.False,
        ])}
        onEmbedInteractionCallback=?onEmbedInteractionCallback
      />
    </NativeView>
  | _ => React.null
  }
})

module Footer = {
  let make = \"PublicationFooter"
}
