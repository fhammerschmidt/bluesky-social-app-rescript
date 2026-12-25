module Style = NativeStyle
module Lingui = Bindings.Lingui

let linkLabel = (link: ProfileLinkTypes.profileLink) =>
  switch link.title {
  | Some(title) if JsValue.isTruthy(title) => title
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
        "width": JsValue.toUnknown(12.),
        "style": JsValue.toUnknown(
          dict{
            "color": JsValue.toUnknown(color),
            "marginLeft": JsValue.toUnknown(-4.),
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
    "testID": JsValue.toUnknown(testID->Option.getOr("profileLinkPill")),
    "label": JsValue.toUnknown(label),
    "size": JsValue.toUnknown("small"),
    "color": JsValue.toUnknown(provider->Option.isSome ? "primary" : "secondary"),
    "onLongPress": JsValue.toUnknown(onLongPress),
    "accessibilityHint": JsValue.toUnknown(hint),
    ...a11yActions->Option.getOr(dict{}),
    "style": JsValue.toUnknown(
      Style.Array([
        Style.Object(
          dict{
            "paddingVertical": JsValue.toUnknown(PillSize.pillVertical),
            "paddingLeft": JsValue.toUnknown(PillSize.pillLeft),
            "paddingRight": JsValue.toUnknown(
              handle
                ? PillSize.pillRightGrip
                : arrow
                ? PillSize.pillRightArrow
                : PillSize.pillRightText,
            ),
          },
        ),
        provider->Option.isSome
          ? Style.Object(dict{"backgroundColor": JsValue.toUnknown(palette.bg)})
          : Style.Undefined,
      ]),
    ),
    "hoverStyle": JsValue.toUnknown(
      provider->Option.isSome ? Some(dict{"backgroundColor": palette.bgHover}) : None,
    ),
  }
  let content =
    <>
      {switch faviconUrl {
      | Some(uri) if JsValue.isTruthy(uri) =>
        React.jsxKeyed(LinkFavicon.\"ButtonFavicon", {uri: uri}, ~key=uri, ())
      | _ =>
        <LanguagePickerUi.ButtonIcon icon={ProviderLogo.linkIcon(provider->Nullable.fromOption)} />
      }}
      <ProfileLinkDialogUi.PillText
        numberOfLines=1. emoji=true style={Style.Object(dict{"color": JsValue.toUnknown(color)})}
      >
        {switch link.title {
        | Some(title) if JsValue.isTruthy(title) => React.string(title)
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
        "to": JsValue.toUnknown(link.url),
        "onPress": JsValue.toUnknown(onPress),
        "shouldProxy": JsValue.toUnknown(true),
        "rel": JsValue.toUnknown("me noopener noreferrer"),
        "children": JsValue.toUnknown(content),
      },
    )
  } else {
    React.jsx(
      RescriptUi.rawButton,
      dict{
        ...props,
        "onPress": JsValue.toUnknown(onPress),
        "children": JsValue.toUnknown(content),
      },
    )
  }
})

let \"ProfileLinkPill" = make
