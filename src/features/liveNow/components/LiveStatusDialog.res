module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type statusProps = {
  status: LiveViewerUi.status,
  profile: Bindings.ProfileModeration.view,
  embed: LiveViewerUi.embed,
  padding?: [#lg | #xl],
  onPressOpenProfile: unit => unit,
}

let moderatedImage = React.component((_props: dict<unknown>) => {
  let t = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let hider = LiveViewerUi.Hider.useHider()
  <Bindings.NativeView
    style={Style.Array([
      RescriptUi.pLg,
      RescriptUi.pyXl,
      RescriptUi.alignCenter,
      RescriptUi.justifyCenter,
      Style.Object(t.atoms.bg_contrast_25),
    ])}
  >
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.alignCenter,
        RescriptUi.gapSm,
        Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(200.)}),
      ])}
    >
      {React.jsx(
        SvgIconImage.\"Image_Stroke2_Corner2_Rounded",
        dict{
          "size": Bindings.JsValue.toUnknown("lg"),
          "fill": Bindings.JsValue.toUnknown(t.atoms.text_contrast_medium->RescriptUi.color),
        },
      )}
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.italic,
          RescriptUi.leadingSnug,
          RescriptUi.textCenter,
          Style.Object(t.atoms.text_contrast_medium),
        ])}
      >
        {hider.meta.allowOverride
          ? Lingui.trans(
              Lingui.msg({
                message: "Image is hidden due to your moderation settings.",
                comment: "Image has been moderated and user has the option of showing it temporarily",
              }),
            )
          : Lingui.trans(
              Lingui.msg({
                message: "Image is unavailable.",
                comment: "Image has been moderated and is not visible to the user",
              }),
            )}
      </RescriptUi.Text>
      {if hider.meta.allowOverride {
        let click = LiveViewerUi.createStaticClick(() => hider.setIsContentVisible(true))
        <LiveViewerUi.InlineLink
          label={l(Lingui.msgTag`Show anyway`)} to={click.to} onPress={click.onPress}
        >
          {Lingui.trans(Lingui.msgTag`Show anyway`)}
        </LiveViewerUi.InlineLink>
      } else {
        React.null
      }}
    </Bindings.NativeView>
  </Bindings.NativeView>
})

let \"LiveStatus" = React.component((
  {status, profile, embed, ?padding, onPressOpenProfile}: statusProps,
) => {
  let ax = PostUi.useAnalytics()
  let l = Lingui.useLingui().translate
  let t = RescriptUi.useTheme()
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let openLink = LiveViewerUi.useOpenLink()
  let moderationOpts = PostUi.useModerationOpts()
  let reportDialogControl = LiveViewerUi.useGlobalReportDialogControl()
  let dialogContext = LiveViewerUi.useDialogContext()
  let moderation = React.useMemo2(() =>
    moderationOpts
    ->Nullable.toOption
    ->Option.map(opts => Bindings.ProfileModeration.moderateStatus(profile, opts))
  , (profile, moderationOpts))
  let {externalData: {uri, title, thumb}} = embed
  let padding = padding->Option.getOr(#xl)
  <>
    {switch thumb {
    | Nullable.Value(thumb) if thumb !== "" =>
      <LiveViewerUi.Hider.Outer
        modui={moderation->Option.map(decision =>
          decision->Bindings.ProfileModeration.ui("contentMedia")
        )}
      >
        <LiveViewerUi.Hider.Mask>{React.jsx(moderatedImage, dict{})}</LiveViewerUi.Hider.Mask>
        <LiveViewerUi.Hider.Content>
          <Bindings.NativeView
            style={Style.Array([
              Style.Object(t.atoms.bg_contrast_25),
              RescriptUi.wFull,
              RescriptUi.aspectCard,
              RescriptUi.android(
                Style.Array([
                  RescriptUi.overflowHidden,
                  Style.Object(
                    dict{
                      "borderTopLeftRadius": Bindings.JsValue.toUnknown(RescriptUi.roundedMdRadius),
                      "borderTopRightRadius": Bindings.JsValue.toUnknown(
                        RescriptUi.roundedMdRadius,
                      ),
                    },
                  ),
                ]),
              ),
            ])}
          >
            <Bindings.ExpoImage.CoverString
              source=thumb
              contentFit=#cover
              style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
              accessibilityIgnoresInvertColors=true
              useAppleWebpCodec=true
            />
            <LiveIndicator
              size=#large
              style={Style.Array([
                RescriptUi.absolute,
                Style.Object(
                  dict{
                    "top": Bindings.JsValue.toUnknown(RescriptUi.spaceLg),
                    "left": Bindings.JsValue.toUnknown(RescriptUi.spaceLg),
                  },
                ),
                RescriptUi.alignStart,
              ])}
            />
          </Bindings.NativeView>
        </LiveViewerUi.Hider.Content>
      </LiveViewerUi.Hider.Outer>
    | _ => React.null
    }}
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.gapLg,
        padding === #xl
          ? Style.Array([
              RescriptUi.pxXl,
              Bindings.JsValue.isTruthy(thumb) ? RescriptUi.ptLg : RescriptUi.pt2xl,
            ])
          : RescriptUi.pLg,
      ])}
    >
      <Bindings.NativeView
        style={Style.Array([RescriptUi.wFull, RescriptUi.justifyCenter, RescriptUi.gap2xs])}
      >
        <RescriptUi.Text
          numberOfLines=3.
          style={Style.Array([RescriptUi.leadingSnug, RescriptUi.fontSemiBold, RescriptUi.textXl])}
        >
          {React.string(Bindings.JsValue.isTruthy(title) ? title : uri)}
        </RescriptUi.Text>
        <Bindings.NativeView
          style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gap2xs])}
        >
          {React.jsx(
            SvgIconGlobe.\"Globe_Stroke2_Corner0_Rounded",
            dict{
              "size": Bindings.JsValue.toUnknown("xs"),
              "style": Bindings.JsValue.toUnknown([t.atoms.text_contrast_medium]),
            },
          )}
          <RescriptUi.Text
            numberOfLines=1.
            style={Style.Array([
              RescriptUi.textSm,
              RescriptUi.leadingSnug,
              Style.Object(t.atoms.text_contrast_medium),
            ])}
          >
            {React.string(UrlHelpers.toNiceDomain(uri))}
          </RescriptUi.Text>
        </Bindings.NativeView>
      </Bindings.NativeView>
      <LiveDialogUi.Button
        label={l(Lingui.msgTag`Watch now`)}
        size={LiveDialogUi.platformSize({native: #large, web: #small})}
        color=#primary
        variant=#solid
        onPress={() => {
          ax->PostUi.metric(
            "live:card:watch",
            dict{"subject": Bindings.JsValue.toUnknown(profile->Bindings.ProfileModeration.did)},
          )
          openLink(uri, false)
        }}
      >
        <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Watch now`)}</BadgeUi.ButtonText>
        <LanguagePickerUi.ButtonIcon
          icon=SvgIconSquareArrowTopRight.\"SquareArrowTopRight_Stroke2_Corner0_Rounded"
        />
      </LiveDialogUi.Button>
      <Bindings.NativeView
        style={Style.Array([
          Style.Object(t.atoms.border_contrast_low),
          RescriptUi.borderT,
          RescriptUi.wFull,
        ])}
      />
      {switch moderationOpts {
      | Nullable.Value(moderationOpts) =>
        <LiveDialogUi.ProfileHeader>
          <LiveViewerUi.Avatar profile moderationOpts disabledPreview=true />
          <Bindings.NativeView
            style={Style.Array([
              RescriptUi.flex1,
              RescriptUi.web(Style.Object(dict{"minWidth": Bindings.JsValue.toUnknown(100.)})),
            ])}
          >
            <LiveDialogUi.ProfileNameAndHandle profile moderationOpts />
          </Bindings.NativeView>
          <LiveDialogUi.Button
            label={l(Lingui.msgTag`Open profile`)}
            size=#small
            color=#secondary
            variant=#solid
            onPress={() => {
              ax->PostUi.metric(
                "live:card:openProfile",
                dict{
                  "subject": Bindings.JsValue.toUnknown(profile->Bindings.ProfileModeration.did),
                },
              )
              LiveViewerUi.unstableCacheProfileView(queryClient, profile)
              onPressOpenProfile()
            }}
          >
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Open profile`)}</BadgeUi.ButtonText>
          </LiveDialogUi.Button>
        </LiveDialogUi.ProfileHeader>
      | _ => React.null
      }}
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          RescriptUi.justifyBetween,
          RescriptUi.wFull,
          RescriptUi.ptSm,
        ])}
      >
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.gapXs,
            RescriptUi.flex1,
          ])}
        >
          {React.jsx(
            SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
            dict{
              "size": Bindings.JsValue.toUnknown("sm"),
              "fill": Bindings.JsValue.toUnknown(
                t.atoms->RescriptUi.textContrastLow->RescriptUi.color,
              ),
            },
          )}
          <RescriptUi.Text
            style={Style.Array([
              Style.Object(t.atoms->RescriptUi.textContrastLow),
              RescriptUi.textSm,
            ])}
          >
            {Lingui.trans(Lingui.msgTag`Live feature is in beta`)}
          </RescriptUi.Text>
        </Bindings.NativeView>
        {if Bindings.JsValue.isTruthy(status) {
          let click = LiveViewerUi.createStaticClick(() => {
            let openReport = () =>
              reportDialogControl->LiveViewerUi.openReport({
                subject: dict{
                  ...LiveViewerUi.statusView(status),
                  "$type": Bindings.JsValue.toUnknown("app.bsky.actor.defs#statusView"),
                },
              })
            if dialogContext.isWithinDialog {
              dialogContext.close(openReport)
            } else {
              openReport()
            }
          })
          <LiveViewerUi.InlineLink
            label={l(Lingui.msgTag`Report this livestream`)}
            to={click.to}
            onPress={click.onPress}
            style={Style.Array([
              RescriptUi.textSm,
              RescriptUi.underline,
              Style.Object(t.atoms.text_contrast_medium),
            ])}
          >
            {Lingui.trans(Lingui.msgTag`Report`)}
          </LiveViewerUi.InlineLink>
        } else {
          React.null
        }}
      </Bindings.NativeView>
    </Bindings.NativeView>
  </>
})

type dialogProps = {
  control: BadgeUi.dialogControl,
  profile: Bindings.ProfileModeration.view,
  status: LiveViewerUi.status,
  embed: LiveViewerUi.embed,
}

type innerProps = {
  status: LiveViewerUi.status,
  profile: Bindings.ProfileModeration.view,
  embed: LiveViewerUi.embed,
  navigation: Bindings.ReactNavigation.navigation,
}

let dialogInner = React.component(({profile, embed, navigation, status}: innerProps) => {
  let l = Lingui.useLingui().translate
  let control = LiveViewerUi.useDialogContext()
  let handle = profile->Bindings.ProfileModeration.handle
  let onPressOpenProfile = React.useCallback3(() => {
    control.close(() => navigation->Bindings.ReactNavigation.push("Profile", {"name": handle}))
  }, (navigation, handle, control))
  <LiveViewerUi.ScrollableInner
    label={l(Lingui.msgTag`${Lingui.Text(Handles.sanitizeHandle(handle, None, None))} is live`)}
    contentContainerStyle={Style.Array([RescriptUi.pt0, RescriptUi.px0])}
    style={Style.Array([
      RescriptUi.web(Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(420.)})),
      RescriptUi.overflowHidden,
    ])}
  >
    {React.jsx(\"LiveStatus", {status, profile, embed, onPressOpenProfile})}
    {React.jsx(AfterReportUi.Close.make, dict{})}
  </LiveViewerUi.ScrollableInner>
})

let make = React.component(({control, profile, embed, status}: dialogProps) => {
  let navigation = Bindings.ReactNavigation.useNavigation()
  <BadgeUi.DialogOuter control nativeOptions={{preventExpansion: true}}>
    <LiveViewerUi.Handle difference={Bindings.JsValue.isTruthy(embed.externalData.thumb)} />
    {React.jsx(dialogInner, {status, profile, embed, navigation})}
  </BadgeUi.DialogOuter>
})

let \"LiveStatusDialog" = make
