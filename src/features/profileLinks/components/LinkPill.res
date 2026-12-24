module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

let linkLabel = (link: ProfileLinkTypes.profileLink) =>
  switch link.title {
  | Some(title) if Bindings.JsValue.isTruthy(title) => title
  | _ => ProfileLinkProviders.getLinkHost(link.url)
  }

type props = {
  link: ProfileLinkTypes.profileLink,
  did?: string,
  onPress?: unit => unit,
  onLongPress?: unit => unit,
  label?: string,
  hint?: string,
  arrow?: bool,
  handle?: bool,
  testID?: string,
  a11yActions?: dict<unknown>,
  opensLink?: bool,
}

// The link and button share an open native props object. Preserve the original
// a11y spread and own optional keys rather than rebuilding the caller's props.
let make = React.component((
  {
    link,
    ?did,
    ?onPress,
    ?onLongPress,
    ?label,
    ?hint,
    ?arrow,
    ?handle,
    ?testID,
    ?a11yActions,
    ?opensLink,
  }: props,
) => {
  let l = Lingui.useLingui().translate
  let t = RescriptUi.useTheme()
  let palette = Palette.useSupportPalette()
  let provider = ProfileLinkProviders.getSupportProvider(link.url)
  let color = provider->Option.isSome ? palette.fg : t.atoms.text->RescriptUi.color
  let faviconUrl = provider->Option.isSome ? None : LinkFavicon.linkFaviconUrl(link, did)
  let handle = handle->Option.getOr(false)
  let arrow = arrow->Option.getOr(false)
  let trailing = if handle {
    <DragHandle onGreen={provider->Option.isSome} />
  } else if arrow {
    React.jsx(
      SvgIconArrow.\"ArrowTopRight_Stroke2_Corner0_Rounded",
      dict{
        "width": Bindings.JsValue.toUnknown(12.),
        "style": Bindings.JsValue.toUnknown(
          dict{
            "color": Bindings.JsValue.toUnknown(color),
            "marginLeft": Bindings.JsValue.toUnknown(-4.),
          },
        ),
      },
    )
  } else {
    React.null
  }
  let label = switch label->Nullable.fromOption->Nullable.toOption {
  | Some(label) => label
  | _ => l(Lingui.msgTag`Open ${Lingui.Text(linkLabel(link))}`)
  }
  let props = dict{
    "testID": Bindings.JsValue.toUnknown(testID->Option.getOr("profileLinkPill")),
    "label": Bindings.JsValue.toUnknown(label),
    "size": Bindings.JsValue.toUnknown("small"),
    "color": Bindings.JsValue.toUnknown(provider->Option.isSome ? "primary" : "secondary"),
    "onLongPress": Bindings.JsValue.toUnknown(onLongPress),
    "accessibilityHint": Bindings.JsValue.toUnknown(hint),
    ...a11yActions->Option.getOr(dict{}),
    "style": Bindings.JsValue.toUnknown(
      Style.Array([
        Style.Object(
          dict{
            "paddingVertical": Bindings.JsValue.toUnknown(PillSize.pillVertical),
            "paddingLeft": Bindings.JsValue.toUnknown(PillSize.pillLeft),
            "paddingRight": Bindings.JsValue.toUnknown(
              handle
                ? PillSize.pillRightGrip
                : arrow
                ? PillSize.pillRightArrow
                : PillSize.pillRightText,
            ),
          },
        ),
        provider->Option.isSome
          ? Style.Object(dict{"backgroundColor": Bindings.JsValue.toUnknown(palette.bg)})
          : Style.Undefined,
      ]),
    ),
    "hoverStyle": Bindings.JsValue.toUnknown(
      provider->Option.isSome ? Some(dict{"backgroundColor": palette.bgHover}) : None,
    ),
  }
  let content =
    <>
      {switch faviconUrl {
      | Some(uri) if Bindings.JsValue.isTruthy(uri) =>
        React.jsxKeyed(LinkFavicon.\"ButtonFavicon", {uri: uri}, ~key=uri, ())
      | _ =>
        <LanguagePickerUi.ButtonIcon icon={ProviderLogo.linkIcon(provider->Nullable.fromOption)} />
      }}
      <ProfileLinkDialogUi.PillText
        numberOfLines=1.
        emoji=true
        style={Style.Object(dict{"color": Bindings.JsValue.toUnknown(color)})}
      >
        {switch link.title {
        | Some(title) if Bindings.JsValue.isTruthy(title) => React.string(title)
        | _ =>
          switch provider {
          | Some(provider) =>
            Lingui.trans(
              Lingui.msg({
                context: "Creator support button, e.g. Support on Ko-fi",
                message: Lingui.macroTemplate`Support on ${Lingui.Text(provider.name)}`,
              }),
            )
          | None => React.string(ProfileLinkProviders.getLinkHost(link.url))
          }
        }}
      </ProfileLinkDialogUi.PillText>
      {trailing}
    </>
  if opensLink->Option.getOr(false) {
    React.jsx(
      RescriptUi.rawLink,
      dict{
        ...props,
        "to": Bindings.JsValue.toUnknown(link.url),
        "onPress": Bindings.JsValue.toUnknown(onPress),
        "shouldProxy": Bindings.JsValue.toUnknown(true),
        "rel": Bindings.JsValue.toUnknown("me noopener noreferrer"),
        "children": Bindings.JsValue.toUnknown(content),
      },
    )
  } else {
    React.jsx(
      RescriptUi.rawButton,
      dict{
        ...props,
        "onPress": Bindings.JsValue.toUnknown(onPress),
        "children": Bindings.JsValue.toUnknown(content),
      },
    )
  }
})

let \"ProfileLinkPill" = make
