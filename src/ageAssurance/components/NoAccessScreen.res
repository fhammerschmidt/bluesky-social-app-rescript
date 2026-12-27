module Style = NativeStyle

let textStyles = Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug])
let textStyle = Style.Array([textStyles])
let boldTextStyle = Style.Array([textStyles, RescriptUi.fontBold])

module AccessSection = {
  @react.component
  let make = () => {
    let theme = RescriptUi.useTheme()
    let {translate, i18n} = Lingui.useLingui()
    let analytics = PostUi.useAnalytics()
    let control = BadgeUi.useDialogControl()
    let appealControl = BadgeUi.useDialogControl()
    let getTimeAgo = UseTimeAgo.useGetTimeAgo(None)
    let {state: {status, ?lastInitiatedAt}, flags} = AgeAssuranceUi.useAgeAssurance()
    let hasInitiated = JsValue.isTruthy(lastInitiatedAt)
    let elapsed = switch lastInitiatedAt {
    | Some(value) if value !== "" =>
      let formattedTimeAgo = getTimeAgo(Text(value), Date(Date.make()), Nullable.undefined)
      let diff = UseTimeAgo.dateDiff(Text(value), Date(Date.make()), Some(#down))
      Some((value, formattedTimeAgo, diff))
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
      <AgeAssuranceUi.InitDialog control />
      <AgeAssuranceUi.AppealDialog control=appealControl />
      <NativeView style={Style.Array([RescriptUi.gapXl])}>
        {switch status {
        | #blocked =>
          <AgeAssuranceUi.Warning kind=#warning>
            {
              let label = translate(Lingui.msgTag`Contact our moderation team`)
              let {to, onPress} = RescriptUi.createStaticClick(() => {
                BadgeUi.openDialog(appealControl)
                PostUi.metricRaw(analytics, "ageAssurance:appealDialogOpen", dict{})->ignore
              })
              Lingui.transWithComponents(
                Lingui.msgTag`You are currently unable to access Bluesky's Age Assurance flow. Please <0>contact our moderation team</0> if you believe this is an error.`,
                dict{"0": <RescriptUi.SimpleStaticLinkSlot label to onPress />},
              )
            }
          </AgeAssuranceUi.Warning>
        | _ =>
          <NativeView style={Style.Array([RescriptUi.gapMd])}>
            <AgeAssuranceUi.VerifyButton
              label=verifyCta
              size=#large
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
                {Lingui.trans(Lingui.msgTag`Age assurance only takes a few minutes.`)}
              </RescriptUi.Text>
            }}
          </NativeView>
        }}
      </NativeView>
    </>
  }
}

type gate = BirthdateRequired | RegionVerification | BelowMinimumAge

@react.component
let make = () => {
  let theme = RescriptUi.useTheme()
  let {translate, i18n} = Lingui.useLingui()
  let analytics = PostUi.useAnalytics()
  let {gtPhone} = RescriptUi.useBreakpoints()
  let insets = NativeSafeArea.useInsets()
  let birthdateControl = BadgeUi.useDialogControl()
  let deactivateAccountControl = BadgeUi.useDialogControl()
  let deleteAccountControl = BadgeUi.useDialogControl()
  let {metadata, deviceSignals} = AgeAssuranceServerDataUi.useContext()
  let region = AgeAssuranceUtil.useAgeAssuranceRegionConfig()
  let birthdateUpdateAllowed = AgeAssuranceScreenUi.useIsBirthdateUpdateAllowed()
  let {logoutCurrentAccount} = AgeAssuranceScreenUi.useSessionApi()
  let geolocation = AgeAssuranceUtil.useGeolocation()
  let {setDeviceGeolocation} = AgeAssuranceUi.useDeviceGeolocationApi()
  let locationControl = BadgeUi.useDialogControl()
  let computeAccess = UseComputeAgeAssuranceRegionAccess.useComputeAgeAssuranceRegionAccess()
  let {state: {status}, flags, access: accessValues} = AgeAssuranceUi.useAgeAssurance()
  let hasDeclaredAge = flags.hasDeclaredAge
  let isAARegion = JsValue.isTruthy(region)
  let gate = switch (hasDeclaredAge, isAARegion) {
  | (false, _) => BirthdateRequired
  | (_, true) => RegionVerification
  | _ => BelowMinimumAge
  }
  let birthdateMightIncreaseAccess = switch region {
  | Nullable.Value(region) =>
    AgeAssuranceUtil.canBirthdateUpdateIncreaseAccess({region, ?metadata, ?deviceSignals})
  | _ => false
  }
  let canUpdateBirthday =
    (birthdateUpdateAllowed ||
    AgeAssuranceUtil.isLegacyBirthdateBug(
      metadata->Option.flatMap(metadata => metadata.birthdate)->Option.getOr(""),
    )) && birthdateMightIncreaseAccess
  let geolocationString = AgeAssuranceUtil.createGeolocationString(geolocation, Lingui.locale(i18n))
  let usingGps =
    JsValue.isTruthy(geolocation.deviceGeolocation->Option.flatMap(device => device.countryCode)) &&
    AppEnv.isNative
  let onShown = React.useEffectEvent(() => {
    PostUi.metricRaw(analytics, "blockedGeoOverlay:shown", dict{})->ignore
    let accountCreatedAt = switch metadata->Option.flatMap(metadata => metadata.accountCreatedAt) {
    | Some(value) if value !== "" => value
    | _ => "unknown"
    }
    AgeAssuranceScreenUi.metricShown(
      analytics,
      "ageAssurance:noAccessScreen:shown",
      {accountCreatedAt, isAARegion, hasDeclaredAge, canUpdateBirthday},
    )->ignore
  })
  React.useEffect0(() => {
    onShown()
    None
  })
  let onPressLogout = React.useCallback1(() => {
    if AppEnv.isWeb {
      // The shell remounts on logout; reset the URL before it does.
      BrowserNavigation.pushNullHistoryEntry("", "/")
    }
    logoutCurrentAccount(#AgeAssuranceNoAccessScreen)
  }, [logoutCurrentAccount])
  let orgAdmonition =
    <AgeAssuranceUi.Admonition.Tip kind=#tip>
      {Lingui.trans(
        Lingui.msgTag`For organizational accounts, use the birthdate of the person who is responsible for the account.`,
      )}
    </AgeAssuranceUi.Admonition.Tip>
  let birthdateUpdateText = canUpdateBirthday
    ? <>
        <RescriptUi.Text style=textStyle>
          {
            let label = translate(Lingui.msgTag`Click here to update your birthdate`)
            let {to, onPress} = RescriptUi.createStaticClick(() => {
              PostUi.metricRaw(
                analytics,
                "ageAssurance:noAccessScreen:openBirthdateDialog",
                dict{},
              )->ignore
              BadgeUi.openDialog(birthdateControl)
            })
            Lingui.transWithComponents(
              Lingui.msgTag`If you believe your birthdate is incorrect, you can update it by <0>clicking here</0>.`,
              dict{"0": <RescriptUi.SimpleStaticLinkSlot label to onPress style=textStyle />},
            )
          }
        </RescriptUi.Text>
        {orgAdmonition}
      </>
    : React.null
  <>
    <NativeView style={Style.Array([RescriptUi.utilScreenOuter, RescriptUi.flex1])}>
      <NativeControls.ScrollView
        contentContainerStyle={Style.Array([
          RescriptUi.px2xl,
          Style.Object(
            dict{
              "paddingTop": JsValue.toUnknown(
                AppEnv.isWeb
                  ? RescriptUi.padding(RescriptUi.p5xl)
                  : insets.top + RescriptUi.padding(RescriptUi.p2xl),
              ),
              "paddingBottom": JsValue.toUnknown(100),
            },
          ),
        ])}
      >
        <NativeView
          style={Style.Array([
            RescriptUi.mxAuto,
            RescriptUi.wFull,
            RescriptUi.web(
              Style.Object(
                dict{
                  "maxWidth": JsValue.toUnknown(380),
                  "paddingTop": JsValue.toUnknown(gtPhone ? Some("8vh") : None),
                },
              ),
            ),
            Style.Object(dict{"gap": JsValue.toUnknown(32)}),
          ])}
        >
          <NativeView style={Style.Array([RescriptUi.alignStart])}>
            <AgeAssuranceBadge />
          </NativeView>
          <NativeView style={Style.Array([RescriptUi.gapLg])}>
            {switch gate {
            | RegionVerification =>
              <>
                <NativeView style={Style.Array([RescriptUi.gapLg])}>
                  <RescriptUi.Text style=textStyle>
                    {Lingui.trans(Lingui.msgTag`Hey there!`)}
                  </RescriptUi.Text>
                  <RescriptUi.Text style=textStyle>
                    {Lingui.trans(
                      Lingui.msgTag`You are accessing Bluesky from a region that legally requires us to verify your age before allowing you to access the app.`,
                    )}
                  </RescriptUi.Text>
                  {switch (region, geolocationString) {
                  | (Nullable.Value(_), Some(locationName)) if locationName !== "" =>
                    <RescriptUi.Text style=textStyle>
                      {
                        let components = dict{"0": <RescriptUi.TextSlot style=boldTextStyle />}
                        usingGps
                          ? Lingui.transWithComponents(
                              Lingui.msg({
                                message: Lingui.macroTemplate`Based on your device's location, we think you're in <0>${Lingui.Text(
                                  locationName,
                                )}</0>.`,
                              }),
                              components,
                            )
                          : Lingui.transWithComponents(
                              Lingui.msg({
                                message: Lingui.macroTemplate`Based on your network, we think you're in <0>${Lingui.Text(
                                  locationName,
                                )}</0>. This estimate may be inaccurate if you're using a VPN.`,
                              }),
                              components,
                            )
                      }
                      {AppEnv.isNative
                        ? <>
                            {React.string(" ")}
                            {
                              let label = translate(Lingui.msgTag`Update your location`)
                              let {to, onPress} = RescriptUi.createStaticClick(() =>
                                BadgeUi.openDialog(locationControl)
                              )
                              <RescriptUi.SimpleStaticLinkSlot label to onPress style=textStyle>
                                {Lingui.trans(
                                  Lingui.msgTag`Tap here to update your approximate location via GPS.`,
                                )}
                              </RescriptUi.SimpleStaticLinkSlot>
                            }
                            <AgeAssuranceUi.DeviceLocationRequestDialog
                              control=locationControl
                              onLocationAcquired={({
                                geolocation,
                                disableDialogAction,
                                setDialogError,
                                closeDialog,
                              }) =>
                                if computeAccess(geolocation) === accessValues.full {
                                  closeDialog(() => {
                                    setDeviceGeolocation(geolocation)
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
                          </>
                        : React.null}
                    </RescriptUi.Text>
                  | _ => React.null
                  }}
                  {!flags.isOverRegionMinAccessAge
                    ? <RescriptUi.Text style=textStyle>
                        {Lingui.trans(
                          Lingui.msgTag`Unfortunately, your declared age indicates that you are not old enough to access Bluesky in your region.`,
                        )}
                      </RescriptUi.Text>
                    : React.null}
                  {status !== #blocked ? birthdateUpdateText : React.null}
                </NativeView>
                {flags.isOverRegionMinAccessAge ? <AccessSection /> : React.null}
              </>
            | BelowMinimumAge =>
              <NativeView style={Style.Array([RescriptUi.gapLg])}>
                <RescriptUi.Text style=textStyle>
                  {Lingui.trans(
                    Lingui.msgTag`Unfortunately, the birthdate you have saved to your profile makes you too young to access Bluesky.`,
                  )}
                </RescriptUi.Text>
                {birthdateUpdateText}
              </NativeView>
            | BirthdateRequired =>
              <NativeView style={Style.Array([RescriptUi.gapLg])}>
                <RescriptUi.Text style=textStyle>
                  {Lingui.trans(Lingui.msgTag`Hi there!`)}
                </RescriptUi.Text>
                <RescriptUi.Text style=textStyle>
                  {Lingui.trans(
                    Lingui.msgTag`In order to provide an age-appropriate experience, we need to know your birthdate. This is a one-time thing, and your data will be kept private.`,
                  )}
                </RescriptUi.Text>
                <RescriptUi.Text style=textStyle>
                  {Lingui.trans(
                    Lingui.msgTag`Set your birthdate below and we'll get you back to posting and exploring in no time!`,
                  )}
                </RescriptUi.Text>
                <AgeAssuranceScreenUi.BirthdateButton
                  color=#primary
                  size=#large
                  label={translate(Lingui.msgTag`Click here to update your birthdate`)}
                  onPress={() => BadgeUi.openDialog(birthdateControl)}
                >
                  <BadgeUi.ButtonText>
                    {Lingui.trans(Lingui.msgTag`Add your birthdate`)}
                  </BadgeUi.ButtonText>
                </AgeAssuranceScreenUi.BirthdateButton>
                {orgAdmonition}
              </NativeView>
            }}
          </NativeView>
          <NativeView
            style={Style.Array([
              RescriptUi.ptLg,
              RescriptUi.gapXl,
              Style.Object(dict{"maxWidth": JsValue.toUnknown(280)}),
            ])}
          >
            <AgeAssuranceScreenUi.Logo width=120.0 textFill={RescriptUi.color(theme.atoms.text)} />
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.textSm,
                RescriptUi.italic,
                RescriptUi.leadingSnug,
                Style.Object(theme.atoms.text_contrast_medium),
              ])}
            >
              {
                let logoutLabel = translate(Lingui.msgTag`Click here to log out`)
                let logout = RescriptUi.createStaticClick(onPressLogout)
                let deleteLabel = translate(Lingui.msgTag`Click here to delete your account`)
                let delete = RescriptUi.createStaticClick(() => {
                  PostUi.metricRaw(
                    analytics,
                    "ageAssurance:noAccessScreen:openDeleteAccountDialog",
                    dict{},
                  )->ignore
                  BadgeUi.openDialog(deleteAccountControl)
                })
                Lingui.transWithComponents(
                  Lingui.msgTag`To log out, <0>click here</0>. Or if you’d prefer, you can <1>delete your account</1>.`,
                  dict{
                    "0": <RescriptUi.SimpleStaticLinkSlot
                      label=logoutLabel
                      to=logout.to
                      onPress=logout.onPress
                      style={Style.Array([RescriptUi.italic])}
                    />,
                    "1": <RescriptUi.SimpleStaticLinkSlot
                      label=deleteLabel
                      to=delete.to
                      onPress=delete.onPress
                      style={Style.Array([RescriptUi.italic])}
                    />,
                  },
                )
              }
            </RescriptUi.Text>
          </NativeView>
        </NativeView>
      </NativeControls.ScrollView>
    </NativeView>
    <SettingsAccountUi.BirthDateSettingsDialog control=birthdateControl />
    <DeactivateAccountDialog control=deactivateAccountControl />
    <DeleteAccountDialog
      control=deleteAccountControl deactivateDialogControl=deactivateAccountControl
    />
    {/* Other shell dialogs are unmounted while the blocking overlay is visible. */}
    <AgeAssuranceScreenUi.BottomSheetOutlet />
    <AgeAssuranceScreenUi.PortalOutlet />
  </>
}

let \"NoAccessScreen" = make
