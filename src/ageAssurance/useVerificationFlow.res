type input = {initDialogControl: BadgeUi.dialogControl}

type result = {
  onPressVerify: unit => promise<unit>,
  openInitDialog: unit => unit,
  isVerifying: bool,
  verifyCta: string,
  deviceSignalsFailed: bool,
}

/** Shared device-first verification flow for the two age assurance surfaces.
    The dialog remains caller-owned; device failure is local to this hook. */
let useAgeAssuranceVerificationFlow = ({initDialogControl}: input): result => {
  let {translate} = Lingui.useLingui()
  let analytics = PostUi.useAnalytics()
  let {?currentAccount} = BadgeUi.useSession()
  let region = AgeAssuranceUtil.useAgeAssuranceRegionConfig()
  let aa = AgeAssuranceUi.useAgeAssurance()
  let hasInitiated = JsValue.isTruthy(aa.state.lastInitiatedAt)
  let allowsDeviceVerification = switch region {
  | Nullable.Value(_) => Some(aa.flags.allowsDeviceVerification)
  | _ => None
  }
  let (isVerifying, setIsVerifying) = ReactState.useBoolState(false)
  // This is a soft, per-instance signal. Remounts start fresh.
  let (deviceSignalsFailed, setDeviceSignalsFailed) = ReactState.useBoolState(false)
  let offerDevice = JsValue.isTruthy(allowsDeviceVerification) && !deviceSignalsFailed
  let verifyCta = switch (offerDevice, hasInitiated) {
  | (true, _) => translate(Lingui.msgTag`Share age range`)
  | (_, true) => translate(Lingui.msgTag`Verify again`)
  | _ => translate(Lingui.msgTag`Verify now`)
  }

  let openInitDialog = React.useCallback3(() => {
    BadgeUi.openDialog(initDialogControl)
    AgeAssuranceUi.metricInitDialogOpen(
      analytics,
      "ageAssurance:initDialogOpen",
      {hasInitiatedPreviously: hasInitiated},
    )->ignore
  }, (initDialogControl, analytics, hasInitiated))

  let did = currentAccount->Option.map(account => account.did)
  let onPressVerify = ReactState.useCallback8(async () => {
    switch did {
    | Some(did) if did !== "" =>
      switch region {
      | Nullable.Value(region) if offerDevice =>
        // Keep the native prompt in the original try/finally, including rejection.
        setIsVerifying(true)
        let signals = try {
          await AgeAssuranceServerDataUi.getDeviceSignals()
        } finally {
          setIsVerifying(false)
        }
        switch signals {
        | Some(signals) if JsValue.isTruthy(signals) =>
          let {?assuredAge} = AgeAssuranceUtil.getAgeAssuranceDataFromDeviceSignals(
            region,
            Nullable.make(signals),
          )
          switch assuredAge {
          | Some(_) =>
            AgeAssuranceServerDataUi.setDeviceSignalsForRegion({did, region, signals})
            let {state} = AgeAssuranceState.unsafeGetAndComputeAgeAssurance({did: did})
            switch state.access {
            | #none =>
              RescriptUi.Toast.showText(
                translate(
                  Lingui.msgTag`We're sorry, but based on the data shared by your device, you are not old enough to access Bluesky.`,
                ),
                {kind: #info},
              )->ignore
            | #unknown =>
              RescriptUi.Toast.showText(
                translate(
                  Lingui.msgTag`Hmm, it seems we weren't able to compute your level of access. Please try again.`,
                ),
                {kind: #warning},
              )->ignore
            | #safe =>
              RescriptUi.Toast.showText(
                translate(
                  Lingui.msgTag`You're all set! However, certain features may still be restricted until you're able to verify you're an adult.`,
                ),
                {kind: #success},
              )->ignore
            | #full =>
              RescriptUi.Toast.showText(
                translate(Lingui.msgTag`You're all set!`),
                {kind: #success},
              )->ignore
            }
          | None =>
            RescriptUi.Toast.showText(
              translate(
                Lingui.msgTag`Hmm, it seems your device was unable to share age information with us.`,
              ),
              {kind: #warning},
            )
            setDeviceSignalsFailed(true)
          }
        | _ =>
          AgeAssuranceLogger.debugMessage(
            AgeAssuranceLogger.logger,
            "onPressVerify: no device signals available (web/error), falling back to KWS",
          )->ignore
          openInitDialog()
        }
      | _ => openInitDialog()
      }
    | _ => ()
    }
  }, (
    region,
    did,
    openInitDialog,
    allowsDeviceVerification,
    aa,
    translate,
    deviceSignalsFailed,
    setDeviceSignalsFailed,
  ))

  {onPressVerify, openInitDialog, isVerifying, verifyCta, deviceSignalsFailed}
}
