module Style = NativeStyle

module RegionNotice = {
  @react.component
  let make = () => {
    let {translate, i18n} = Lingui.useLingui()
    let {access: accessValues} = AgeAssuranceUi.useAgeAssurance()
    let geolocation = AgeAssuranceUtil.useGeolocation()
    let {setDeviceGeolocation} = GeolocationProvider.useDeviceGeolocationApi()
    let computeAccess = UseComputeAgeAssuranceRegionAccess.useComputeAgeAssuranceRegionAccess()
    let locationControl = BadgeUi.useDialogControl()
    let region = AgeAssuranceUtil.createGeolocationString(geolocation, Lingui.locale(i18n))
    let usingGps =
      JsValue.isTruthy(
        geolocation.deviceGeolocation->Option.flatMap(device => device.countryCode),
      ) &&
      AppEnv.isNative
    <>
      {AppEnv.isNative
        ? <DeviceLocationRequestDialog
            control=locationControl
            onLocationAcquired={({geolocation, disableDialogAction, setDialogError, closeDialog}) =>
              if computeAccess(geolocation) === accessValues.full {
                closeDialog(() => {
                  // Persist the new location after the dialog closes.
                  setDeviceGeolocation(Some(geolocation))
                  RescriptUi.Toast.showText(
                    translate(Lingui.msgTag`Thanks! You're all set.`),
                    {kind: #success},
                  )
                })
              } else {
                disableDialogAction()
                setDialogError(
                  translate(
                    Lingui.msgTag`We're sorry, but based on your device's location, you are currently located in a region that requires age assurance.`,
                  ),
                )
              }}
          />
        : React.null}
      {switch region {
      | Some(region) if region !== "" =>
        <RescriptUi.Text style={Style.Array([RescriptUi.textSm, RescriptUi.leadingSnug])}>
          {
            let emphasis = dict{
              "0": <RescriptUi.TextSlot
                style={Style.Array([RescriptUi.textSm, RescriptUi.fontBold])}
              />,
            }
            usingGps
              ? Lingui.transWithComponents(
                  Lingui.msg({
                    message: Lingui.macroTemplate`Based on your device's location, we think you're in <0>${Lingui.Text(
                      region,
                    )}</0>.`,
                  }),
                  emphasis,
                )
              : Lingui.transWithComponents(
                  Lingui.msg({
                    message: Lingui.macroTemplate`Based on your network, we think you're in <0>${Lingui.Text(
                      region,
                    )}</0>. This estimate may be inaccurate if you're using a VPN.`,
                  }),
                  emphasis,
                )
          }
          {AppEnv.isNative
            ? <RescriptUi.Text style={Style.Array([RescriptUi.textSm, RescriptUi.leadingSnug])}>
                {React.string(" ")}
                {
                  let label = translate(Lingui.msgTag`Update your location`)
                  let {to, onPress} = RescriptUi.createStaticClick(() =>
                    BadgeUi.openDialog(locationControl)
                  )
                  Lingui.transWithComponents(
                    Lingui.msgTag`<0>Tap here to update your approximate location via GPS.</0>`,
                    dict{"0": <RescriptUi.StaticLinkSlot label to onPress />},
                  )
                }
              </RescriptUi.Text>
            : React.null}
        </RescriptUi.Text>
      | _ => React.null
      }}
    </>
  }
}

type props = {style?: Style.t}

module Inner = {
  type props = {style?: Style.t}

  @react.componentWithProps
  let make = ({?style}: props) => {
    let theme = RescriptUi.useTheme()
    let {translate, i18n} = Lingui.useLingui()
    let analytics = PostUi.useAnalytics()
    let control = AgeAssuranceInitDialog.useDialogControl()
    let appealControl = BadgeUi.useDialogControl()
    let getTimeAgo = UseTimeAgo.useGetTimeAgo(None)
    let {gtPhone} = RescriptUi.useBreakpoints()
    let copy = UseAgeAssuranceCopy.useAgeAssuranceCopy()
    let {state: {status, ?lastInitiatedAt}, flags} = AgeAssuranceUi.useAgeAssurance()
    let hasInitiated = JsValue.isTruthy(lastInitiatedAt)
    let elapsed = switch lastInitiatedAt {
    | Some(lastInitiatedAt) if lastInitiatedAt !== "" =>
      let formattedTimeAgo = getTimeAgo(
        Text(lastInitiatedAt),
        Date(Date.make()),
        Nullable.undefined,
      )
      let diff = UseTimeAgo.dateDiff(Text(lastInitiatedAt), Date(Date.make()), Some(#down))
      Some((lastInitiatedAt, formattedTimeAgo, diff))
    | _ => None
    }
    let {
      onPressVerify,
      openInitDialog,
      isVerifying,
      verifyCta,
      deviceSignalsFailed,
    } = UseVerificationFlow.useAgeAssuranceVerificationFlow({initDialogControl: control})
    let useDeviceSignals = flags.allowsDeviceVerification && !deviceSignalsFailed
    let smallTextStyle = Style.Array([
      RescriptUi.textSm,
      RescriptUi.italic,
      Style.Object(theme.atoms.text_contrast_medium),
    ])
    <>
      <AgeAssuranceInitDialog control />
      <AgeAssuranceAppealDialog control=appealControl />
      <NativeView style={style->Option.getOr(Style.Undefined)}>
        <NativeView
          style={Style.Array([
            RescriptUi.pLg,
            RescriptUi.roundedMd,
            RescriptUi.border,
            Style.Object(theme.atoms.border_contrast_low),
          ])}
        >
          <NativeView
            style={Style.Array([
              RescriptUi.flexRow,
              RescriptUi.justifyBetween,
              RescriptUi.alignCenter,
              RescriptUi.gapLg,
              RescriptUi.pbMd,
              RescriptUi.z10,
            ])}
          >
            <NativeView style={Style.Array([RescriptUi.alignStart])}>
              <AgeAssuranceBadge />
            </NativeView>
          </NativeView>
          <NativeView style={Style.Array([RescriptUi.pbMd, RescriptUi.gapSm])}>
            <RescriptUi.Text style={Style.Array([RescriptUi.textSm, RescriptUi.leadingSnug])}>
              {React.string(copy.notice)}
            </RescriptUi.Text>
            {status === #assured
              ? <RescriptUi.Text style={Style.Array([RescriptUi.textSm, RescriptUi.leadingSnug])}>
                  {
                    let label = translate(Lingui.msgTag`Contact our support team`)
                    let {to, onPress} = RescriptUi.createStaticClick(() =>
                      BadgeUi.openDialog(appealControl)
                    )
                    Lingui.transWithComponents(
                      Lingui.msgTag`If you are 18 years of age or older and want to try again, click the button below and use a different verification method if one is available in your region. If you have questions or concerns, <0>our support team can help.</0>`,
                      dict{"0": <RescriptUi.StaticLinkSlot label to onPress />},
                    )
                  }
                </RescriptUi.Text>
              : React.null}
            <RegionNotice />
          </NativeView>
          {switch status {
          | #blocked =>
            <AgeAssuranceUi.Warning kind=#warning>
              {
                let label = translate(Lingui.msgTag`Contact our moderation team`)
                let {to, onPress} = RescriptUi.createStaticClick(() => {
                  BadgeUi.openDialog(appealControl)
                  PostUi.metricEvent(
                    analytics,
                    MetricEvent.ageAssuranceAppealDialogOpen,
                    {},
                  )->ignore
                })
                Lingui.transWithComponents(
                  Lingui.msgTag`You are currently unable to access Bluesky's Age Assurance flow. Please <0>contact our moderation team</0> if you believe this is an error.`,
                  dict{"0": <RescriptUi.StaticLinkSlot label to onPress />},
                )
              }
            </AgeAssuranceUi.Warning>
          | _ =>
            <>
              <Divider />
              <NativeView
                style={Style.Array([
                  RescriptUi.ptMd,
                  gtPhone
                    ? Style.Array([
                        RescriptUi.flexRowReverse,
                        RescriptUi.gapXl,
                        RescriptUi.justifyBetween,
                        RescriptUi.alignCenter,
                      ])
                    : Style.Array([RescriptUi.gapMd]),
                ])}
              >
                <AgeAssuranceUi.VerifyButton
                  label=verifyCta
                  size=#small
                  color={hasInitiated || flags.hasSharedDeviceSignals ? #secondary : #primary}
                  disabled=isVerifying
                  onPress={() => onPressVerify()->ignore}
                >
                  <AgeAssuranceUi.ButtonIcon
                    icon={isVerifying
                      ? AccountDataDialogsUi.loaderIcon
                      : SvgIconShield.\"ShieldCheck_Stroke2_Corner0_Rounded"}
                  />
                  <BadgeUi.ButtonText>{React.string(verifyCta)}</BadgeUi.ButtonText>
                </AgeAssuranceUi.VerifyButton>
                {switch (useDeviceSignals, elapsed) {
                | (true, _) => <DeviceSignalsNotice onPressKws=openInitDialog />
                | (_, Some((lastInitiatedAt, timeAgo, diff))) if timeAgo !== "" =>
                  <RescriptUi.Text
                    style=smallTextStyle
                    title={AgeAssuranceUi.formatDateTime(
                      i18n,
                      lastInitiatedAt,
                      {dateStyle: #medium, timeStyle: #medium},
                    )}
                  >
                    {diff.value === 0.0
                      ? Lingui.trans(Lingui.msgTag`Last initiated just now`)
                      : Lingui.trans(Lingui.msgTag`Last initiated ${Lingui.Text(timeAgo)} ago`)}
                  </RescriptUi.Text>
                | _ =>
                  <RescriptUi.Text style=smallTextStyle>
                    {Lingui.trans(Lingui.msgTag`Age assurance only takes a few minutes`)}
                  </RescriptUi.Text>
                }}
              </NativeView>
            </>
          }}
        </NativeView>
      </NativeView>
    </>
  }
}

@react.componentWithProps
let make = ({?style}: props) => {
  let {state: {access, ?error}} = AgeAssuranceUi.useAgeAssurance()
  switch (access, error) {
  | (#full, _) => React.null
  | (_, Some(#config)) =>
    <NativeView style={style->Option.getOr(Style.Undefined)}>
      <AgeAssuranceErrors />
    </NativeView>
  | _ => <Inner ?style />
  }
}

let \"AgeAssuranceAccountCard" = make
