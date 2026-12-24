module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

let iconSize = 32.

let useReportableProfileLinks = profile =>
  ProfileLinkDialogUi.useProfileViewLinks(profile)->Array.filter(link =>
    Bindings.JsValue.isTruthy(link.uri) && Bindings.JsValue.isTruthy(link.cid)
  )

let linkRowLabel = (link: ProfileLinkTypes.profileLink) =>
  switch link.title {
  | Some(title) if Bindings.JsValue.isTruthy(title) => title
  | _ =>
    switch ProfileLinkProviders.getSupportProvider(link.url) {
    | Some(provider) if Bindings.JsValue.isTruthy(provider.name) => provider.name
    | _ => ProfileLinkProviders.getLinkHost(link.url)
    }
  }

type iconProps = {link: ProfileLinkTypes.profileLink}

let linkRowIcon = React.component(({link}: iconProps) => {
  let t = RescriptUi.useTheme()
  let palette = Palette.useSupportPalette()
  let provider = ProfileLinkProviders.getSupportProvider(link.url)
  let globe = React.jsx(
    SvgIconGlobe.\"Globe_Stroke2_Corner0_Rounded",
    dict{
      "size": Bindings.JsValue.toUnknown("lg"),
      "style": Bindings.JsValue.toUnknown(t.atoms.text_contrast_medium),
    },
  )
  switch provider {
  | Some(provider) =>
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.alignCenter,
        RescriptUi.justifyCenter,
        RescriptUi.roundedFull,
        RescriptUi.border,
        Style.Object(
          dict{
            "width": Bindings.JsValue.toUnknown(iconSize),
            "height": Bindings.JsValue.toUnknown(iconSize),
            "backgroundColor": Bindings.JsValue.toUnknown(palette.tintBg),
            "borderColor": Bindings.JsValue.toUnknown(palette.tintBorder),
          },
        ),
      ])}
    >
      {React.jsx(
        ProviderLogo.make,
        dict{
          "provider": Bindings.JsValue.toUnknown(provider),
          "size": Bindings.JsValue.toUnknown("md"),
          "style": Bindings.JsValue.toUnknown(dict{"color": palette.tintText}),
        },
      )}
    </Bindings.NativeView>
  | None =>
    let faviconUrl = LinkFavicon.linkFaviconUrl(link, None)
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.alignCenter,
        RescriptUi.justifyCenter,
        Style.Object(
          dict{
            "width": Bindings.JsValue.toUnknown(iconSize),
            "height": Bindings.JsValue.toUnknown(iconSize),
          },
        ),
      ])}
    >
      {switch faviconUrl {
      | Some(uri) if Bindings.JsValue.isTruthy(uri) => <LinkFavicon uri size=24. fallback=globe />
      | _ => globe
      }}
    </Bindings.NativeView>
  }
})

type pickerProps = {
  links: array<ProfileLinkTypes.profileLink>,
  onSelect: ProfileLinkTypes.profileLink => unit,
}

let reportLinkPicker = React.component(({links, onSelect}: pickerProps) => {
  let l = Lingui.useLingui().translate
  let t = RescriptUi.useTheme()
  <BadgeUi.DialogScrollableInner
    style={RescriptUi.web(Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(480.)}))}
    label={l(Lingui.msgTag`Report a link`)}
  >
    <Bindings.NativeView style={Style.Array([RescriptUi.gapSm, RescriptUi.pbMd])}>
      <RescriptUi.Text
        style={Style.Array([RescriptUi.text2xl, RescriptUi.fontBold, RescriptUi.leadingTight])}
      >
        {Lingui.trans(Lingui.msgTag`Report a link`)}
      </RescriptUi.Text>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textMd,
          RescriptUi.leadingSnug,
          Style.Object(t.atoms.text_contrast_high),
        ])}
      >
        {Lingui.trans(Lingui.msgTag`Which link do you want to report?`)}
      </RescriptUi.Text>
    </Bindings.NativeView>
    <Bindings.NativeView>
      {React.array(
        links->Array.map(link => {
          let label = linkRowLabel(link)
          <ProfileLinkDialogUi.PickerButton
            key={link.url}
            testID="profileLinkReportPickerItem"
            label={l(Lingui.msgTag`Report ${Lingui.Text(label)}`)}
            onPress={() => onSelect(link)}
          >
            {({hovered, pressed}) =>
              <Bindings.NativeView
                style={Style.Array([
                  RescriptUi.flex1,
                  RescriptUi.flexRow,
                  RescriptUi.alignCenter,
                  RescriptUi.gapMd,
                  RescriptUi.pyMd,
                  RescriptUi.borderB,
                  Style.Object(t.atoms.border_contrast_low),
                ])}
              >
                {React.jsx(linkRowIcon, {link: link})}
                <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gap2xs])}>
                  <RescriptUi.Text
                    emoji=true
                    numberOfLines=1.
                    style={Style.Array([
                      RescriptUi.textMd,
                      RescriptUi.fontSemiBold,
                      RescriptUi.leadingSnug,
                    ])}
                  >
                    {React.string(label)}
                  </RescriptUi.Text>
                  <RescriptUi.Text
                    numberOfLines=1.
                    style={Style.Array([
                      RescriptUi.textSm,
                      RescriptUi.leadingSnug,
                      Style.Object(t.atoms.text_contrast_medium),
                    ])}
                  >
                    {React.string(ProfileLinkProviders.formatLinkUrl(link.url))}
                  </RescriptUi.Text>
                </Bindings.NativeView>
                {React.jsx(
                  SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded",
                  dict{
                    "size": Bindings.JsValue.toUnknown("md"),
                    "style": Bindings.JsValue.toUnknown(
                      hovered || pressed ? t.atoms.text : t.atoms->RescriptUi.textContrastLow,
                    ),
                  },
                )}
              </Bindings.NativeView>}
          </ProfileLinkDialogUi.PickerButton>
        }),
      )}
    </Bindings.NativeView>
    {React.jsx(AfterReportUi.Close.make, dict{})}
  </BadgeUi.DialogScrollableInner>
})

type props = {control: BadgeUi.dialogControl, links: array<ProfileLinkTypes.profileLink>}

let make = React.component(({control, links}: props) => {
  let reportControl = ProfileLinkDialogUi.useReportDialogControl()
  let (selected, setSelected) = ProfileLinkDialogUi.useSelectedLink(Null.null)
  let reported = switch selected {
  | Null.Value(link) => Some(link)
  | Null => links[0]
  }
  <>
    <DmStatusUi.DialogOuter control>
      {React.jsx(AfterReportUi.Handle.make, dict{})}
      {React.jsx(
        reportLinkPicker,
        {
          links,
          onSelect: link =>
            control->BadgeUi.closeThen(() => {
              setSelected(Null.make(link))
              reportControl->BadgeUi.openDialog
            }),
        },
      )}
    </DmStatusUi.DialogOuter>
    {switch reported {
    | Some(link) =>
      switch (link.uri, link.cid) {
      | (Some(uri), Some(cid))
        if Bindings.JsValue.isTruthy(uri) && Bindings.JsValue.isTruthy(cid) =>
        <ProfileLinkDialogUi.ReportDialog
          control=reportControl
          subject={{tag: #"app.bsky.actor.defs#profileLinkView", uri, cid, url: link.url}}
        />
      | _ => React.null
      }
    | None => React.null
    }}
  </>
})

let \"ReportLinkDialog" = make
