let minimumMinimizeTime = 15.0 * 60000.0
let otaRecoveryWindow = 5.0 * 60000.0
let defaultChannel = AppEnv.isTestFlight ? "testflight" : "production"
let standardChannels = ["production", "testflight", "development"]

let getDeploymentName = channel =>
  switch RegExp.exec(/^pull-request-(\d+)$/, channel) {
  | Some(matches) =>
    switch matches->Array.getUnsafe(1) {
    | Some(number) if number !== "" => `PR #${number}`
    | _ => channel
    }
  | None => channel
  }

let buildChannel = (currentlyRunning: option<ExpoUpdates.running>) =>
  currentlyRunning->Option.flatMap(running => running.channel)->Option.filter(JsValue.isTruthy)

let getRunningChannel = (currentlyRunning: option<ExpoUpdates.running>) => {
  let metadataChannel =
    currentlyRunning
    ->Option.flatMap(running => running.manifest->Nullable.toOption)
    ->Option.flatMap(manifest => manifest.metadata->Nullable.toOption)
    ->Option.map(metadata => metadata.channel)
  switch metadataChannel {
  | Some(channel) if Type.typeof(channel) === #string && JsValue.isTruthy(channel) =>
    Some(JsValue.toString(channel))
  | _ => buildChannel(currentlyRunning)
  }
}

let isApplyOTAIntent = url =>
  switch url {
  | Null.Value(url) if url !== "" =>
    try {
      let path = ParseLinkingUrl.parseLinkingUrl(url)->Url.pathname->String.split("/")
      path->Array.getUnsafe(1) === "intent" && path->Array.getUnsafe(2) === "apply-ota"
    } catch {
    | _ => false
    }
  | _ => false
  }

// Read at module initialization, before the intent handler clears the launch URL.
let hasRequestedDeployment = ref(isApplyOTAIntent(ExpoLinking.getLinkingUrl()))

let setExtraParams = async channel => {
  await ExpoUpdates.setExtraParamAsync(
    AppEnv.isIos ? "ios-build-number" : "android-build-number",
    JsValue.toString(ExpoApplication.nativeBuildVersion),
  )
  await ExpoUpdates.setExtraParamAsync("channel", channel)
}

let updateTestflight = async (scheme, buildChannel) => {
  await setExtraParams(buildChannel)
  switch await ExpoUpdates.checkDeployment() {
  | ExpoUpdates.Available(_) =>
    let _ = await ExpoUpdates.fetchUpdateAsync()
    NativeApi.Alert.alertAsync(
      "Update Available",
      "A new version of the app is available. Relaunch now?",
      [
        {text: "No", style: #cancel},
        {
          text: "Relaunch",
          style: #default,
          onPress: async () =>
            await ExpoUpdates.reloadAsync({reloadScreenOptions: OtaSplash.splash(scheme)}),
        },
      ],
    )
  | Unavailable(_) => ()
  }
}

let guardedAction = (run, onFailure, onFinally) =>
  NativeControl.createSelectedAwaitFinallyGuard(() => Some(
    (
      {
        start: run,
        onSuccess: _ => (),
        onFailure,
        onFinally,
      }: NativeControl.awaitFinallySelection<unit>
    ),
  ))()

let useApplyPullRequestOTAUpdate =
  @directive("'use no memo'") () => {
    let {scheme} = RescriptUi.useTheme()
    let {currentlyRunning} = ExpoUpdates.useUpdates()
    let (pending, setPending) = React.useState(() => false)
    let currentChannel = getRunningChannel(currentlyRunning)
    let buildDefault = buildChannel(currentlyRunning)->Option.getOr(defaultChannel)
    let isCurrentlyRunningPullRequestDeployment =
      currentChannel->Option.map(channel => channel->String.startsWith("pull-request"))
    let isCurrentlyRunningNonStandardChannel = switch currentChannel {
    | Some(channel) => !Array.includes(standardChannels, channel)
    | None => false
    }
    let setPendingFalse = () => setPending(_ => false)
    let checkError = (deploymentName, reason) => {
      let error = JsPromise.stringify(reason)
      OtaUpdateStorage.error("Internal OTA Update Error", {"error": error})
      NativeApi.Alert.message(
        "Update Check Failed",
        `Could not check the ${deploymentName} deployment: ${error}`,
      )
    }
    let tryApplyUpdate = (channel, declaredAppVersion) => {
      hasRequestedDeployment := true
      let deploymentName = getDeploymentName(channel)
      let checkForDeployment = async () => {
        await setExtraParams(channel)
        switch await ExpoUpdates.checkDeployment() {
        | ExpoUpdates.Available(_) => true
        | Unavailable({reason}) =>
          if reason === Some(ExpoUpdates.previouslyFailedReason) {
            NativeApi.Alert.message(
              "Deployment Blocked",
              `The ${deploymentName} deployment previously failed to start on this device, so the app will not try to apply it again.`,
            )
          } else if currentChannel !== Some(channel) {
            NativeApi.Alert.message(
              "No Deployment Available",
              `No new deployments of ${channel} are currently available for your current native build.`,
            )
          }
          false
        }
      }
      let applyUpdate = () => {
        setPending(_ => true)
        guardedAction(
          async () => {
            if await checkForDeployment() {
              let fetched = await ExpoUpdates.fetchDeployment()
              switch fetched {
              | ExpoUpdates.NewUpdate({manifest}) =>
                OtaUpdateStorage.set(
                  OtaUpdateStorage.recoveryKey,
                  {attemptedAt: Date.now(), channel, updateId: manifest.id},
                )
                await NativeControl.awaitWithMappedError(
                  () => ExpoUpdates.reloadAsync({reloadScreenOptions: OtaSplash.splash(scheme)}),
                  reason => {
                    OtaUpdateStorage.remove(OtaUpdateStorage.recoveryKey)
                    JsValue.toUnknown(reason)
                  },
                )
              | NotNew(_) => JsError.throwWithMessage("Expo did not download a new update.")
              }
            }
          },
          reason => {
            let error = JsPromise.stringify(reason)
            OtaUpdateStorage.error("Internal OTA Update Error", {"error": error})
            NativeApi.Alert.message(
              "Update Failed",
              `Could not apply the ${deploymentName} deployment: ${error}`,
            )
          },
          setPendingFalse,
        )->ignore
      }
      setPending(_ => true)
      guardedAction(
        async () => {
          if await checkForDeployment() {
            switch declaredAppVersion {
            | Nullable.Value(version) if version !== "" && version !== AppEnv.appVersion =>
              NativeApi.Alert.alert(
                "App Version Mismatch",
                `This OTA update was built for a different version of the app.\n\nCurrent app version: ${AppEnv.appVersion}\nOTA app version: ${version}\n\nApplying it anyway may cause the app to stop working and require a reinstall.`,
                [
                  {text: "Cancel", style: #cancel},
                  {text: "Apply Anyway", style: #destructive, onPress: applyUpdate},
                ],
              )
            | _ =>
              NativeApi.Alert.alert(
                `Apply update from ${deploymentName}?`,
                `The app will relaunch after the update is applied.`,
                [
                  {text: "Cancel", style: #cancel},
                  {text: "Apply", style: #default, onPress: applyUpdate},
                ],
              )
            }
          }
        },
        reason => checkError(deploymentName, reason),
        setPendingFalse,
      )
    }
    let checkForUpdates = () => {
      let channel = currentChannel->Option.getOr(defaultChannel)
      let deploymentName = getDeploymentName(channel)
      setPending(_ => true)
      guardedAction(
        async () => {
          await setExtraParams(channel)
          switch await ExpoUpdates.checkDeployment() {
          | ExpoUpdates.Unavailable(_) =>
            NativeApi.Alert.message(
              "Up to Date",
              `You're already running the newest available update of ${deploymentName}.`,
            )
          | Available(_) =>
            let _ = await ExpoUpdates.fetchUpdateAsync()
            NativeApi.Alert.alert(
              "Update Available",
              `A newer update of ${deploymentName} has been downloaded. Relaunch now?`,
              [
                {text: "No", style: #cancel},
                {
                  text: "Relaunch",
                  style: #default,
                  onPress: () =>
                    ExpoUpdates.reloadAsync({
                      reloadScreenOptions: OtaSplash.splash(scheme),
                    })->ignore,
                },
              ],
            )
          }
        },
        reason => checkError(deploymentName, reason),
        setPendingFalse,
      )
    }
    let restoreDefaultChannel = () => {
      setPending(_ => true)
      guardedAction(
        async () => {
          await setExtraParams(buildDefault)
          let _ = await ExpoUpdates.fetchUpdateAsync()
          await ExpoUpdates.reloadAsync({reloadScreenOptions: OtaSplash.splash(scheme)})
        },
        reason => {
          OtaUpdateStorage.error(
            "Internal OTA Update Error",
            {"error": JsString.concatReason("", reason)},
          )
          NativeApi.Alert.message(
            "Restore Failed",
            `Could not restore the ${buildDefault} deployment: ${JsString.concatReason(
                "",
                reason,
              )}`,
          )
        },
        setPendingFalse,
      )
    }

    (
      {
        tryApplyUpdate,
        checkForUpdates,
        restoreDefaultChannel,
        isCurrentlyRunningPullRequestDeployment,
        isCurrentlyRunningNonStandardChannel,
        currentChannel,
        defaultChannel: buildDefault,
        pending,
      }: OtaUpdateTypes.api
    )
  }

let useOTAUpdateRecovery = () => {
  let {currentlyRunning} = ExpoUpdates.useUpdates()
  React.useEffect1(() => {
    switch (OtaUpdateStorage.get(OtaUpdateStorage.recoveryKey), currentlyRunning) {
    | (Some(pending), Some(running)) if JsValue.isTruthy(pending) && JsValue.isTruthy(running) =>
      OtaUpdateStorage.remove(OtaUpdateStorage.recoveryKey)
      let currentUpdateId = running.updateId->Option.map(String.toLowerCase)
      if (
        currentUpdateId !== Some(pending.updateId->String.toLowerCase) &&
        Type.typeof(pending.attemptedAt) === #number &&
        !(Date.now() - JsValue.toNumberValue(pending.attemptedAt) >= otaRecoveryWindow)
      ) {
        let deploymentName = getDeploymentName(pending.channel)
        OtaUpdateStorage.recoveryError(
          "Custom OTA Update Failed to Launch",
          {
            channel: pending.channel,
            attemptedUpdateId: pending.updateId,
            currentUpdateId: running.updateId,
            isEmergencyLaunch: running.isEmergencyLaunch,
            emergencyLaunchReason: running.emergencyLaunchReason,
          },
        )
        NativeApi.Alert.message(
          "Update Failed",
          `The ${deploymentName} deployment could not start. The app recovered by loading a working version instead.`,
        )
      }
    | _ => ()
    }
    None
  }, [currentlyRunning])
}

@val external dev: bool = "__DEV__"

let useOTAUpdates = () => {
  let shouldReceiveUpdates = ExpoUpdates.isEnabled && !dev
  let {scheme} = RescriptUi.useTheme()
  let appState = React.useRef((#active: NativeApi.AppState.status))
  let lastMinimize = React.useRef(0.0)
  let ranInitialCheck = React.useRef(false)
  let timeout = React.useRef(None)
  let {currentlyRunning, isUpdatePending} = ExpoUpdates.useUpdates()
  let currentChannel = React.useMemo1(() => getRunningChannel(currentlyRunning), [currentlyRunning])
  let buildDefault = buildChannel(currentlyRunning)->Option.getOr(defaultChannel)
  let isPr =
    currentChannel
    ->Option.map(channel => channel->String.startsWith("pull-request"))
    ->Option.getOr(false)
  let setCheckTimeout = React.useCallback1(() => {
    timeout.current = Some(Timer.setTimeoutReturning(() => {
        NativeControl.createSelectedAwaitGuard(
          () =>
            if hasRequestedDeployment.contents {
              None
            } else {
              Some(
                (
                  {
                    start: async () => {
                      await setExtraParams(buildDefault)
                      OtaUpdateStorage.debug("Checking for update...")
                      switch await ExpoUpdates.checkDeployment() {
                      | ExpoUpdates.Available(_) =>
                        OtaUpdateStorage.debug("Attempting to fetch update...")
                        let _ = await ExpoUpdates.fetchUpdateAsync()
                      | Unavailable(_) => OtaUpdateStorage.debug("No update available.")
                      }
                    },
                    onSuccess: () => (),
                    onFailure: reason =>
                      if !NetworkError.isNetworkError(JsValue.toUnknown(reason)) {
                        OtaUpdateStorage.safeError("OTA Update Error", {"safeMessage": reason})
                      },
                  }: NativeControl.awaitSelection<unit>
                ),
              )
            },
        )()
      }, 10000.0))
  }, [buildDefault])
  let onIsTestFlight = React.useMemo2(() =>
    NativeControl.createAwaitResultGuard(
      () => updateTestflight(scheme, buildDefault),
      () => (),
      reason =>
        if !NetworkError.isNetworkError(JsValue.toUnknown(reason)) {
          OtaUpdateStorage.safeError("Internal OTA Update Error", {"safeMessage": reason})
        },
    )
  , (buildDefault, scheme))
  React.useEffect4(() => {
    if !isPr && !hasRequestedDeployment.contents {
      if AppEnv.isTestFlight {
        onIsTestFlight()->ignore
      } else if shouldReceiveUpdates && !ranInitialCheck.current {
        setCheckTimeout()
        ranInitialCheck.current = true
      }
    }
    None
  }, (onIsTestFlight, currentChannel, setCheckTimeout, shouldReceiveUpdates))
  React.useEffect4(() => {
    if !ExpoUpdates.isEnabled || isPr {
      None
    } else {
      let subscription = NativeApi.AppState.addAsyncChangeListener(async nextAppState => {
        switch (appState.current, nextAppState) {
        | (#inactive | #background, #active) =>
          if (
            !hasRequestedDeployment.contents &&
            lastMinimize.current <= Date.now() - minimumMinimizeTime
          ) {
            if isUpdatePending {
              await ExpoUpdates.reloadAsync({reloadScreenOptions: OtaSplash.splash(scheme)})
            } else {
              setCheckTimeout()
            }
          }
        | _ => lastMinimize.current = Date.now()
        }
        appState.current = nextAppState
      })
      Some(
        () => {
          Timer.clearOptionalTimeout(timeout.current)
          subscription->NativeApi.AppState.remove
        },
      )
    }
  }, (isUpdatePending, currentChannel, setCheckTimeout, scheme))
}
