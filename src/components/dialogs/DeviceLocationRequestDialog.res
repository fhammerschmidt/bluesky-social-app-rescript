module Style = NativeStyle

type locationAcquired = {
  geolocation: GeolocationTypes.t,
  setDialogError: string => unit,
  disableDialogAction: unit => unit,
  closeDialog: (unit => unit) => unit,
}

type props = {control: BadgeUi.dialogControl, onLocationAcquired?: locationAcquired => unit}
@get external closeCallback: BadgeUi.dialogControl => (unit => unit) => unit = "close"

@module("#/logger") @scope("logger")
external logError: (string, {"safeMessage": string}) => unit = "error"

module DialogHandle = {
  type props = {}
  @module("#/components/Dialog") external make: React.component<props> = "Handle"
}

module DialogClose = {
  type props = {}
  @module("#/components/Dialog") external make: React.component<props> = "Close"
}

module RequestButton = {
  type props<'result> = {
    label: string,
    size: [#small | #large],
    color: [#primary | #secondary],
    disabled?: bool,
    onPress: unit => 'result,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props<'result>> = "Button"
}

module Inner = {
  @react.component
  let make = (~onLocationAcquired=?) => {
    let theme = RescriptUi.useTheme()
    let {translate} = Lingui.useLingui()
    let dialog = BadgeUi.useDialogContext()
    let close = closeCallback(dialog)
    let requestDeviceLocation = GeolocationProvider.useRequestDeviceGeolocation()
    let cleanError = UseCleanError.useCleanError()
    let (isRequesting, setIsRequesting) = ReactState.useBoolState(false)
    let (error, setError) = ReactState.useStringState("")
    let (dialogDisabled, setDialogDisabled) = ReactState.useBoolState(false)
    let onPressConfirm = NativeControl.createPreparedAwaitRecovery(
      () => {
        setError("")
        setIsRequesting(true)
      },
      _ => None,
      (_, _) => (),
      () => Wait.wait(1000.0, requestDeviceLocation()),
      (_, result) => {
        switch result {
        | GeolocationDevice.Granted({location: Some(location)})
          if JsValue.isTruthy(location) && JsValue.isTruthy(location.countryCode) =>
          onLocationAcquired->Option.forEach(onLocationAcquired =>
            onLocationAcquired({
              geolocation: location,
              setDialogError: setError,
              disableDialogAction: () => setDialogDisabled(true),
              closeDialog: close,
            })
          )
        | Granted(_) =>
          setError(translate(Lingui.msgTag`Failed to resolve location. Please try again.`))
        | Denied(_) =>
          setError(
            translate(
              Lingui.msgTag`Unable to access location. You'll need to visit your system settings to enable location services for Bluesky.`,
            ),
          )
        }
        setIsRequesting(false)
      },
      (_, reason) => {
        let {clean, raw} = cleanError(reason)
        setError(
          switch (clean, raw) {
          | (Some(clean), _) if clean !== "" => clean
          | (_, Some(raw)) if raw !== "" => raw
          | _ => JsPromise.errorMessageProperty(reason)
          },
        )
        if !NetworkError.isNetworkError(JsValue.toUnknown(reason)) {
          logError(
            "blockedGeoOverlay: unexpected error",
            {"safeMessage": JsPromise.errorMessageProperty(reason)},
          )
        }
        setIsRequesting(false)
      },
    )
    let size = AppEnv.isWeb ? #small : #large
    <NativeView style={Style.Array([RescriptUi.gapMd])}>
      <RescriptUi.Text style={Style.Array([RescriptUi.textXl, RescriptUi.fontBold])}>
        {Lingui.trans(Lingui.msgTag`Update your location`)}
      </RescriptUi.Text>
      <NativeView style={Style.Array([RescriptUi.gapSm, RescriptUi.pbXs])}>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textMd,
            RescriptUi.leadingSnug,
            Style.Object(theme.atoms.text_contrast_medium),
          ])}
        >
          {Lingui.trans(
            Lingui.msgTag`Tap below to allow Bluesky to access your approximate location via GPS. We will then use that data to more accurately determine the content and features available in your region.`,
          )}
        </RescriptUi.Text>
      </NativeView>
      {error !== ""
        ? <NativeView style={Style.Array([RescriptUi.pbXs])}>
            <AgeAssuranceDialogUi.Admonition kind=#error>
              {React.string(error)}
            </AgeAssuranceDialogUi.Admonition>
          </NativeView>
        : React.null}
      <NativeView style={Style.Array([RescriptUi.gapSm])}>
        {!dialogDisabled
          ? <RequestButton
              disabled=isRequesting
              label={translate(Lingui.msgTag`Allow location access`)}
              onPress=onPressConfirm
              size
              color=#primary
            >
              <BadgeUi.SizedButtonIcon
                icon={isRequesting
                  ? SettingsUtilityUi.loaderIcon
                  : SvgIconPinLocation.\"PinLocation_Stroke2_Corner0_Rounded"}
              />
              <BadgeUi.ButtonText>
                {Lingui.trans(Lingui.msgTag`Allow location access`)}
              </BadgeUi.ButtonText>
            </RequestButton>
          : React.null}
        {!AppEnv.isWeb
          ? <RequestButton
              label={translate(Lingui.msgTag`Cancel`)}
              onPress={() => BadgeUi.close(dialog)}
              size
              color=#secondary
            >
              <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Cancel`)}</BadgeUi.ButtonText>
            </RequestButton>
          : React.null}
      </NativeView>
    </NativeView>
  }
}

@react.componentWithProps
let make = ({control, ?onLocationAcquired}: props) => {
  let {translate} = Lingui.useLingui()
  <AgeAssuranceDialogUi.Outer control>
    <DialogHandle />
    <BadgeUi.DialogScrollableInner
      label={translate(Lingui.msgTag`Update your location`)}
      style={Style.Array([RescriptUi.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(380)}))])}
    >
      <Inner ?onLocationAcquired />
      <DialogClose />
    </BadgeUi.DialogScrollableInner>
  </AgeAssuranceDialogUi.Outer>
}

let \"DeviceLocationRequestDialog" = make
