module Style = NativeStyle

let scanFrameSize = 333.
let scanFrameRadius = 16.

module ScannerScrim = {
  let make = React.component((_props: SettingsScreenUi.emptyProps) => {
    let {width, height} = NativeDimensions.useWindowDimensions()
    let r = scanFrameRadius
    let half = scanFrameSize /. 2.
    let x = width /. 2. -. half
    let y = height /. 2. -. half
    let right = x +. scanFrameSize
    let bottom = y +. scanFrameSize
    let str = JsValue.toString
    let d =
      `M0 0 H${str(width)} V${str(height)} H0 Z ` ++
      `M${str(x +. r)} ${str(y)} H${str(right -. r)} A${str(r)} ${str(r)} 0 0 1 ${str(right)} ${str(
          y +. r,
        )} ` ++
      `V${str(bottom -. r)} A${str(r)} ${str(r)} 0 0 1 ${str(right -. r)} ${str(bottom)} ` ++
      `H${str(x +. r)} A${str(r)} ${str(r)} 0 0 1 ${str(x)} ${str(bottom -. r)} ` ++
      `V${str(y +. r)} A${str(r)} ${str(r)} 0 0 1 ${str(x +. r)} ${str(y)} Z`
    <NativeSvg.Root
      style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])} width height pointerEvents=#none
    >
      <NativeSvg.FilledPath d fill="rgba(0, 0, 0, 0.55)" fillRule=#evenodd />
    </NativeSvg.Root>
  })
}

let \"InviteScannerScreen" = React.component((_props: SettingsScreenUi.emptyProps) => {
  let {translate: l} = Lingui.useLingui()
  let t = RescriptUi.useTheme()
  let ax = PostUi.useAnalytics()
  let insets = NativeSafeArea.useInsets()
  let navigation = ReactNavigation.useNavigation()
  let (permission, requestPermission) = ExpoCamera.useCameraPermissions()
  let (showError, setShowError) = ReactState.useBoolState(false)
  let (scannerEnabled, setScannerEnabled) = ReactState.useBoolState(true)
  let onClose = React.useCallback1(() => ReactNavigation.goBack(navigation), [navigation])
  let onBarcodeScanned = React.useCallback3((result: ExpoCamera.barcodeResult) => {
    if scannerEnabled {
      switch Nullable.toOption(result.data)->Option.map(String.trim) {
      | Some(url) if url != "" =>
        // Match bsky.app/profile/{handle} URLs (with or without https://).
        switch /^(?:https?:\/\/)?bsky\.app\/profile\/([^/?#]+)/i->RegExp.exec(url) {
        | None =>
          PostUi.metric(
            ax,
            "invite:scanner:scanned",
            dict{"result": JsValue.toUnknown("invalidQr")},
          )
          setScannerEnabled(false)
          setShowError(true)
        | Some(result) =>
          PostUi.metric(
            ax,
            "invite:scanner:scanned",
            dict{"result": JsValue.toUnknown("profileFound")},
          )
          setScannerEnabled(false)
          switch result->RegExp.Result.matches {
          | [Some(handle)] =>
            ReactNavigation.replaceWithParams(navigation, "Profile", {"name": handle})
          | _ => ()
          }
        }
      | _ => ()
      }
    }
  }, (ax, scannerEnabled, navigation))
  let onRetry = React.useCallback0(() => {
    setShowError(false)
    setScannerEnabled(true)
  })
  switch Nullable.toOption(permission) {
  | None => <InviteFriendsUi.Screen />
  | Some(permission) if !permission.granted =>
    <InviteFriendsUi.Screen>
      <SettingsScreenUi.HeaderOuter>
        <SettingsScreenUi.BackButton />
        <SettingsScreenUi.HeaderContent>
          <SettingsScreenUi.TitleText>
            {React.string(l(Lingui.msgTag`Scan QR code`))}
          </SettingsScreenUi.TitleText>
        </SettingsScreenUi.HeaderContent>
        <SettingsScreenUi.HeaderSlot />
      </SettingsScreenUi.HeaderOuter>
      <NativeView
        style={Style.Array([
          RescriptUi.flex1,
          RescriptUi.alignCenter,
          RescriptUi.justifyCenter,
          RescriptUi.pXl,
          RescriptUi.gapMd,
        ])}
      >
        {React.jsx(
          SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
          dict{
            "size": JsValue.toUnknown("xl"),
            "fill": JsValue.toUnknown(RescriptUi.color(t.atoms.text_contrast_medium)),
          },
        )}
        <RescriptUi.Text
          style={Style.Array([RescriptUi.textXl, RescriptUi.fontBold, RescriptUi.textCenter])}
        >
          {React.string(l(Lingui.msgTag`Camera access needed`))}
        </RescriptUi.Text>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textMd,
            RescriptUi.textCenter,
            Style.Object(t.atoms.text_contrast_medium),
            Style.Object(dict{"maxWidth": JsValue.toUnknown(320.)}),
          ])}
        >
          {React.string(
            l(Lingui.msgTag`Bluesky needs camera access to scan QR codes from other profiles.`),
          )}
        </RescriptUi.Text>
        <InviteFriendsUi.Button
          label={l(Lingui.msgTag`Grant access`)}
          color=#primary
          size=#large
          onPress={() => requestPermission()->ignore}
          style={Style.Object(dict{"marginTop": JsValue.toUnknown(8.)})}
        >
          <BadgeUi.ButtonText>{React.string(l(Lingui.msgTag`Grant access`))}</BadgeUi.ButtonText>
        </InviteFriendsUi.Button>
      </NativeView>
    </InviteFriendsUi.Screen>
  | Some(_) =>
    <InviteFriendsUi.Screen
      minimalShell=true
      noInsetTop=true
      style={Style.Object(dict{"backgroundColor": JsValue.toUnknown(RescriptUi.black(t.palette))})}
    >
      <ExpoCamera
        style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
        facing=#back
        barcodeScannerSettings={{barcodeTypes: [#qr]}}
        onBarcodeScanned={scannerEnabled ? Some(onBarcodeScanned) : None}
      />
      <ScannerScrim />
      {/* Colored scan-frame outline around the cutout. */}
      <NativeView
        style={Style.Object(
          dict{
            "position": JsValue.toUnknown("absolute"),
            "top": JsValue.toUnknown("50%"),
            "left": JsValue.toUnknown("50%"),
            "width": JsValue.toUnknown(scanFrameSize),
            "height": JsValue.toUnknown(scanFrameSize),
            "marginTop": JsValue.toUnknown(-.scanFrameSize /. 2.),
            "marginLeft": JsValue.toUnknown(-.scanFrameSize /. 2.),
            "borderWidth": JsValue.toUnknown(2.),
            "borderColor": JsValue.toUnknown("#006aff"),
            "borderRadius": JsValue.toUnknown(scanFrameRadius),
          },
        )}
        pointerEvents=#none
      />
      <NativeView
        style={Style.Object(
          dict{
            "position": JsValue.toUnknown("absolute"),
            "top": JsValue.toUnknown(insets.top),
            "left": JsValue.toUnknown(0.),
            "right": JsValue.toUnknown(0.),
            "height": JsValue.toUnknown(48.),
            "flexDirection": JsValue.toUnknown("row"),
            "alignItems": JsValue.toUnknown("center"),
            "justifyContent": JsValue.toUnknown("space-between"),
            "paddingHorizontal": JsValue.toUnknown(16.),
          },
        )}
      >
        <NativePressable.Pressed
          accessibilityRole=#button
          accessibilityLabel={l(Lingui.msgTag`Close scanner`)}
          accessibilityHint={l(Lingui.msgTag`Dismisses the QR scanner`)}
          onPress=onClose
          hitSlop={12.}
          style={({pressed}) => Style.Array([
            Style.Object(
              dict{
                "width": JsValue.toUnknown(32.),
                "height": JsValue.toUnknown(32.),
                "alignItems": JsValue.toUnknown("center"),
                "justifyContent": JsValue.toUnknown("center"),
                "opacity": JsValue.toUnknown(pressed ? 0.6 : 1.),
              },
            ),
          ])}
        >
          {React.jsx(
            SvgIconArrow.\"ArrowLeft_Stroke2_Corner0_Rounded",
            dict{
              "size": JsValue.toUnknown("lg"),
              "fill": JsValue.toUnknown(RescriptUi.white(t.palette)),
            },
          )}
        </NativePressable.Pressed>
      </NativeView>
      {showError
        ? <NativeView
            style={Style.Object(
              dict{
                "position": JsValue.toUnknown("absolute"),
                "top": JsValue.toUnknown("50%"),
                "left": JsValue.toUnknown(0.),
                "right": JsValue.toUnknown(0.),
                "transform": JsValue.toUnknown([{"translateY": -118.}]),
                "alignItems": JsValue.toUnknown("center"),
              },
            )}
            pointerEvents=#"box-none"
          >
            <NativeView
              style={Style.Array([
                RescriptUi.gapMd,
                RescriptUi.alignCenter,
                Style.Object(
                  dict{
                    "width": JsValue.toUnknown(280.),
                    "paddingHorizontal": JsValue.toUnknown(24.),
                    "paddingVertical": JsValue.toUnknown(24.),
                    "borderRadius": JsValue.toUnknown(16.),
                    "backgroundColor": JsValue.toUnknown(RescriptUi.white(t.palette)),
                  },
                ),
              ])}
            >
              {React.jsx(
                SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
                dict{
                  "size": JsValue.toUnknown("xl"),
                  "fill": JsValue.toUnknown(RescriptUi.negative500(t.palette)),
                },
              )}
              <RescriptUi.Text
                style={Style.Array([RescriptUi.textLg, RescriptUi.fontBold, RescriptUi.textCenter])}
              >
                {React.string(l(Lingui.msgTag`Profile not found`))}
              </RescriptUi.Text>
              <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.textMd,
                  RescriptUi.textCenter,
                  Style.Object(dict{"color": JsValue.toUnknown(RescriptUi.contrast700(t.palette))}),
                ])}
              >
                {React.string(
                  l(Lingui.msgTag`Oops, this profile doesn't exist. Try scanning another one.`),
                )}
              </RescriptUi.Text>
              <InviteFriendsUi.Button
                label={l(Lingui.msgTag`Try again`)}
                color=#negative
                size=#large
                onPress=onRetry
                style={Style.Object(
                  dict{
                    "width": JsValue.toUnknown("100%"),
                    "marginTop": JsValue.toUnknown(4.),
                  },
                )}
              >
                <BadgeUi.ButtonText>{React.string(l(Lingui.msgTag`Try again`))}</BadgeUi.ButtonText>
              </InviteFriendsUi.Button>
            </NativeView>
          </NativeView>
        : ReactElements.falseNode}
    </InviteFriendsUi.Screen>
  }
})
