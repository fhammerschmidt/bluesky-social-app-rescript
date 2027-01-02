module Style = NativeStyle
module Lingui = Bindings.Lingui

module Inner = {
  type props = {status: LiveStatusTypes.status, embed: LiveStatusTypes.embedView}

  let make = React.component(({status, embed}: props) => {
    let control = LanguagePickerUi.useDialogContext()
    let {translate: l, i18n} = Lingui.useLingui()
    let t = RescriptUi.useTheme()
    let (liveLink, setLiveLink) = ReactState.useStringState(embed.externalData.uri)
    let (liveLinkError, setLiveLinkError) = ReactState.useStringState("")
    let tick = LiveDialogUi.useTickEveryMinute()
    let liveLinkUrl = UrlHelpers.definitelyUrl(liveLink)
    let debouncedUrl = LiveDialogUi.useDebouncedUrl(liveLinkUrl, 500.)
    let isDirty = liveLinkUrl != Null.make(embed.externalData.uri)
    let query = LiveNowState.useLiveLinkMetaQuery(debouncedUrl)
    let linkMetaError = ReactQuery.fullErrorObserved(query)
    let linkMetaLoading = ReactQuery.fullLoadingObserved(query)
    let hasValidLinkMeta = ReactQuery.fullSuccessObserved(query)
    let linkMeta = ReactQuery.fullOptionalDataOption(query)
    let record = React.useMemo1(
      () => LiveNowUtils.getValidLiveStatusRecord(status->LiveStatusTypes.record),
      [status],
    )
    let durationMinutes = record->Null.toOption->Option.flatMap(record => record.durationMinutes)
    let createdAt = record->Null.toOption->Option.map(record => record.createdAt)
    let {
      mutate: goLive,
      isPending: isGoingLive,
      error: goLiveError,
    } = LiveStatusUpsert.useUpsertLiveStatusMutation(
      durationMinutes->Option.getOr(0.),
      Nullable.fromOption(linkMeta),
      createdAt,
    )
    let removeMutation = LiveNowState.useRemoveLiveStatusMutation()
    let removeLiveStatusError = ReactQuery.fullMutationError(removeMutation)
    let isRemovingLiveStatus = ReactQuery.fullMutationPending(removeMutation)
    let removeLiveStatus = ReactQuery.fullMutationMutate(removeMutation)
    let (minutesUntilExpiry, expiryDateTime) = React.useMemo2(() => {
      let expiry = switch status->LiveStatusTypes.expiresAtNullable {
      | Nullable.Value(expiresAt) => Date.fromString(expiresAt)
      | _ => JsDate.clone(Date.make())
      }
      (DateFns.differenceInMinutes(expiry, Date.make()), expiry)
    }, (tick, status->LiveStatusTypes.expiresAtNullable))
    let submitDisabled =
      isGoingLive || !hasValidLinkMeta || debouncedUrl != liveLinkUrl || isRemovingLiveStatus
    let isSourceInvalid = LiveDialogUi.isInvalid(liveLinkError, linkMetaError)

    <BadgeUi.DialogScrollableInner
      label={l(Lingui.msgTag`You are Live`)}
      style={RescriptUi.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(420.)}))}
    >
      <NativeView style={Style.Array([RescriptUi.gapLg])}>
        <NativeView style={Style.Array([RescriptUi.gapSm])}>
          <RescriptUi.Text style={Style.Array([RescriptUi.fontSemiBold, RescriptUi.text2xl])}>
            {Lingui.trans(Lingui.msgTag`You are Live`)}
          </RescriptUi.Text>
          <NativeView
            style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapXs])}
          >
            {React.jsx(
              SvgIconClock.\"Clock_Stroke2_Corner0_Rounded",
              dict{
                "style": JsValue.toUnknown([t.atoms.text_contrast_high]),
                "size": JsValue.toUnknown("sm"),
              },
            )}
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.textMd,
                RescriptUi.leadingSnug,
                Style.Object(t.atoms.text_contrast_high),
              ])}
            >
              {switch durationMinutes {
              | Some(value) if Type.typeof(value) == #number =>
                Lingui.trans(
                  Lingui.msgTag`Expires in ${Lingui.Text(
                    LiveNowUtils.displayDuration(i18n, minutesUntilExpiry),
                  )} at ${Lingui.Text(LiveDialogUi.formatTime(i18n, expiryDateTime))}`,
                )
              | _ => Lingui.trans(Lingui.msgTag`No expiry set`)
              }}
            </RescriptUi.Text>
          </NativeView>
        </NativeView>
        <NativeView style={Style.Array([RescriptUi.gapSm])}>
          {LiveDialogUi.linkInput(
            l,
            liveLink,
            setLiveLink,
            setLiveLinkError,
            isSourceInvalid,
            Some(
              () => {
                if isDirty && !submitDisabled {
                  goLive()
                }
              },
            ),
          )}
          {isSourceInvalid ? LiveDialogUi.linkError(liveLinkError, linkMetaError) : React.null}
          <LinkPreview linkMeta=?linkMeta loading=linkMetaLoading />
        </NativeView>
        {LiveDialogUi.errorBanner(goLiveError)}
        {LiveDialogUi.errorBanner(removeLiveStatusError)}
        <NativeView style={LiveDialogUi.actionLayout()}>
          {isDirty
            ? <LiveDialogUi.Button
                label={l(Lingui.msgTag`Save`)}
                size={LiveDialogUi.buttonSize()}
                color=#primary
                variant=#solid
                onPress={() => goLive()}
                disabled=submitDisabled
              >
                <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Save`)}</BadgeUi.ButtonText>
                {isGoingLive
                  ? <LanguagePickerUi.ButtonIcon icon=SettingsUtilityUi.loaderIcon />
                  : React.null}
              </LiveDialogUi.Button>
            : <LiveDialogUi.Button
                label={l(Lingui.msgTag`Close`)}
                size={LiveDialogUi.buttonSize()}
                color=#primary
                variant=#solid
                onPress={() => BadgeUi.close(control)}
              >
                <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Close`)}</BadgeUi.ButtonText>
              </LiveDialogUi.Button>}
          <LiveDialogUi.Button
            label={l(Lingui.msgTag`Remove live status`)}
            onPress={() => removeLiveStatus()}
            size={LiveDialogUi.buttonSize()}
            color=#negative_subtle
            variant=#solid
            disabled={isRemovingLiveStatus || isGoingLive}
          >
            <BadgeUi.ButtonText>
              {Lingui.trans(Lingui.msgTag`Remove live status`)}
            </BadgeUi.ButtonText>
            {isRemovingLiveStatus
              ? <LanguagePickerUi.ButtonIcon icon=SettingsUtilityUi.loaderIcon />
              : React.null}
          </LiveDialogUi.Button>
        </NativeView>
      </NativeView>
      {React.jsx(LanguagePickerUi.close, dict{})}
    </BadgeUi.DialogScrollableInner>
  })
}

type props = {
  control: BadgeUi.dialogControl,
  status: LiveStatusTypes.status,
  embed: LiveStatusTypes.embedView,
}

let \"EditLiveDialog" = React.component(({control, status, embed}: props) =>
  <BadgeUi.DialogOuter control nativeOptions={{preventExpansion: true}}>
    {React.jsx(LanguagePickerUi.handle, dict{})}
    <Inner status embed />
  </BadgeUi.DialogOuter>
)

let make = \"EditLiveDialog"
