module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

// Max four hours in five-minute intervals.
let durations =
  Bindings.JsArray.fromLength({length: 48.})->Array.mapWithIndex((_, i) => Int.toFloat(i + 1) *. 5.)

module Inner = {
  type props = {profile: Bindings.ProfileModeration.view}

  let make = React.component(({profile}: props) => {
    let control = LanguagePickerUi.useDialogContext()
    let {translate: l, i18n} = Lingui.useLingui()
    let t = RescriptUi.useTheme()
    let (liveLinkError, setLiveLinkError) = Bindings.ReactState.useStringState("")
    let (duration, setDuration) = Bindings.ReactState.useFloatState(60.)
    let moderationOpts = PostUi.useModerationOpts()
    let tick = LiveDialogUi.useTickEveryMinute()
    let liveNowConfig = LiveDialogUi.useLiveNowConfig()
    let status = LiveDialogUi.useActorStatus(profile)
    let {formatted: allowedServices} = LiveNowUtils.getLiveServiceNames(
      liveNowConfig.currentAccountAllowedHosts,
    )
    let (liveLink, setLiveLink) = Bindings.ReactState.useLazyStringState(() =>
      LiveNowUtils.getLiveLinkFromStatusRecord(status->LiveStatusTypes.record)
    )
    let time = React.useCallback2(offset => {
      let date = Date.make()
      date->Bindings.JsDate.setMinutesFloat(date->Bindings.JsDate.getMinutesFloat +. offset)
      LiveDialogUi.formatTime(i18n, date)
    }, (tick, i18n))
    let onChangeDuration = React.useCallback0(newDuration =>
      setDuration(Bindings.JsValue.toNumber(newDuration))
    )
    let liveLinkUrl = UrlHelpers.definitelyUrl(liveLink)
    let debouncedUrl = LiveDialogUi.useDebouncedUrl(liveLinkUrl, 500.)
    let {
      data: linkMeta,
      isSuccess: hasValidLinkMeta,
      isLoading: linkMetaLoading,
      error: linkMetaError,
    } = LiveDialogUi.useLiveLinkMetaQuery(debouncedUrl)
    let {
      mutate: goLive,
      isPending: isGoingLive,
      error: goLiveError,
    } = LiveDialogUi.upsertLiveStatus(duration, linkMeta)
    let isSourceInvalid = LiveDialogUi.isInvalid(liveLinkError, linkMetaError)
    let hasLink = Bindings.JsValue.isTruthy(debouncedUrl) && !isSourceInvalid

    <BadgeUi.DialogScrollableInner
      label={l(Lingui.msgTag`Go Live`)}
      style={RescriptUi.web(Style.Object(dict{"maxWidth": Bindings.JsValue.toUnknown(420.)}))}
    >
      <Bindings.NativeView style={Style.Array([RescriptUi.gapXl])}>
        <Bindings.NativeView style={Style.Array([RescriptUi.gapSm])}>
          <RescriptUi.Text style={Style.Array([RescriptUi.fontSemiBold, RescriptUi.text2xl])}>
            {Lingui.trans(Lingui.msgTag`Go Live`)}
          </RescriptUi.Text>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textMd,
              RescriptUi.leadingSnug,
              Style.Object(t.atoms.text_contrast_high),
            ])}
          >
            {Lingui.trans(
              Lingui.msgTag`Add a temporary live status to your profile. When someone clicks on your avatar, they’ll see information about your live event.`,
            )}
          </RescriptUi.Text>
        </Bindings.NativeView>
        {switch moderationOpts {
        | Nullable.Value(moderationOpts) =>
          <LiveDialogUi.ProfileHeader>
            <LiveDialogUi.ProfileAvatar
              profile moderationOpts liveOverride=true disabledPreview=true
            />
            <LiveDialogUi.ProfileNameAndHandle profile moderationOpts />
          </LiveDialogUi.ProfileHeader>
        | _ => React.null
        }}
        <Bindings.NativeView style={Style.Array([RescriptUi.gapSm])}>
          {LiveDialogUi.linkInput(
            l,
            liveLink,
            setLiveLink,
            setLiveLinkError,
            isSourceInvalid,
            None,
          )}
          {isSourceInvalid
            ? LiveDialogUi.linkError(liveLinkError, linkMetaError)
            : <LiveDialogUi.Admonition kind=#tip>
                {Lingui.trans(
                  Lingui.msgTag`The following services are enabled for your account: ${Lingui.Text(
                    allowedServices,
                  )}`,
                )}
              </LiveDialogUi.Admonition>}
          <LinkPreview linkMeta=?linkMeta loading=linkMetaLoading />
        </Bindings.NativeView>
        {hasLink
          ? <Bindings.NativeView>
              <LiveDialogUi.Label>{Lingui.trans(Lingui.msgTag`Go live for`)}</LiveDialogUi.Label>
              <LiveDialogUi.Select.Root
                value={Bindings.JsValue.toString(duration)} onValueChange=onChangeDuration
              >
                <LiveDialogUi.Select.Trigger label={l(Lingui.msgTag`Select duration`)}>
                  <RescriptUi.Text style={Style.Array([RescriptUi.ios(RescriptUi.pyXs)])}>
                    {React.string(LiveNowUtils.displayDuration(i18n, duration))}
                    {React.string("  ")}
                    <RescriptUi.Text
                      style={Style.Array([Style.Object(t.atoms->RescriptUi.textContrastLow)])}
                    >
                      {React.string(time(duration))}
                    </RescriptUi.Text>
                    <SettingsScreenUi.Select.Icon />
                  </RescriptUi.Text>
                </LiveDialogUi.Select.Trigger>
                <LiveDialogUi.Select.Content
                  renderItem={(item, _i, selectedValue) => {
                    let label = LiveNowUtils.displayDuration(i18n, item)
                    <SettingsScreenUi.Select.Item value={Bindings.JsValue.toString(item)} label>
                      <SettingsScreenUi.Select.ItemIndicator />
                      <SettingsScreenUi.Select.ItemText>
                        {React.string(label)}
                        {React.string("  ")}
                        <RescriptUi.Text
                          style={Style.Array([
                            RescriptUi.native(RescriptUi.textMd),
                            RescriptUi.web(RescriptUi.mlXs),
                            Style.Object(
                              selectedValue == Bindings.JsValue.toString(item)
                                ? t.atoms.text_contrast_medium
                                : t.atoms->RescriptUi.textContrastLow,
                            ),
                            RescriptUi.fontNormal,
                          ])}
                        >
                          {React.string(time(item))}
                        </RescriptUi.Text>
                      </SettingsScreenUi.Select.ItemText>
                    </SettingsScreenUi.Select.Item>
                  }}
                  items=durations
                  valueExtractor={d => Bindings.JsValue.toString(d)}
                />
              </LiveDialogUi.Select.Root>
            </Bindings.NativeView>
          : React.null}
        {LiveDialogUi.errorBanner(goLiveError)}
        <Bindings.NativeView style={LiveDialogUi.actionLayout()}>
          {hasLink
            ? <LiveDialogUi.Button
                label={l(Lingui.msgTag`Go Live`)}
                size={LiveDialogUi.buttonSize()}
                color=#primary
                variant=#solid
                onPress={() => goLive()}
                disabled={isGoingLive || !hasValidLinkMeta || debouncedUrl != liveLinkUrl}
              >
                <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Go Live`)}</BadgeUi.ButtonText>
                {isGoingLive
                  ? <LanguagePickerUi.ButtonIcon icon=SettingsUtilityUi.loaderIcon />
                  : React.null}
              </LiveDialogUi.Button>
            : React.null}
          <LiveDialogUi.Button
            label={l(Lingui.msgTag`Cancel`)}
            onPress={() => BadgeUi.close(control)}
            size={LiveDialogUi.buttonSize()}
            color=#secondary
            variant={LiveDialogUi.platformVariant({native: #solid, web: #ghost})}
          >
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Cancel`)}</BadgeUi.ButtonText>
          </LiveDialogUi.Button>
        </Bindings.NativeView>
      </Bindings.NativeView>
      {React.jsx(LanguagePickerUi.close, dict{})}
    </BadgeUi.DialogScrollableInner>
  })
}

type props = {control: BadgeUi.dialogControl, profile: Bindings.ProfileModeration.view}

let \"GoLiveDialog" = React.component(({control, profile}: props) =>
  <BadgeUi.DialogOuter control nativeOptions={{preventExpansion: true}}>
    {React.jsx(LanguagePickerUi.handle, dict{})}
    <Inner profile />
  </BadgeUi.DialogOuter>
)
