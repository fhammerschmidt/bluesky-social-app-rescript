module Style = NativeStyle

type mode = [#automatic | #manual]

type props = {
  control: BadgeUi.dialogControl,
  currentOverride: Null.t<string>,
  isEmail: bool,
  onSelectManual: string => unit,
  onSelectAutomatic: unit => unit,
}

module DialogInner = {
  type props = {
    formRef: ReactRef.t<ServerAddress.formHandle>,
    fixedOption: mode,
    setFixedOption: mode => unit,
    initialCustomAddress: string,
    isEmail: bool,
  }

  @react.componentWithProps
  let make = ({formRef, fixedOption, setFixedOption, initialCustomAddress, isEmail}: props) => {
    let control = BadgeUi.useDialogContext()
    let {translate: l} = Lingui.useLingui()
    let theme = RescriptUi.useTheme()
    let (customAddress, setCustomAddress) = ReactState.useStringState(initialCustomAddress)
    let (history, setHistory) = ServerAddress.useHistory()
    ReactState.useImperativeHandleRef3(
      Some(formRef),
      () => {
        ServerAddress.getFormState: () =>
          switch fixedOption {
          | #automatic => Null.null
          | #manual =>
            let url = ServerAddress.normalize(customAddress)
            url
            ->Null.toOption
            ->Option.forEach(address => ServerAddress.remember(address, history, setHistory))
            url
          },
      },
      (customAddress, fixedOption, history),
    )
    let onChangeChoice = React.useCallback1(
      value => setFixedOption(value === "manual" ? #manual : #automatic),
      [setFixedOption],
    )
    <ServerInputUi.ScrollableInner
      accessibilityDescribedBy="dialog-description"
      accessibilityLabelledBy="dialog-title"
      style={RescriptUi.web(
        Style.Array([
          Style.Object(
            dict{"maxWidth": JsValue.toUnknown(400), "borderRadius": JsValue.toUnknown(36)},
          ),
        ]),
      )}
    >
      <NativeView style={Style.Array([RescriptUi.relative, RescriptUi.gapMd, RescriptUi.wFull])}>
        <RescriptUi.Text
          nativeID="dialog-title"
          style={Style.Array([RescriptUi.text2xl, RescriptUi.fontBold, RescriptUi.pr5xl])}
        >
          {Lingui.trans(Lingui.msgTag`Choose your hosting provider`)}
        </RescriptUi.Text>
        <SegmentedControl.RootView
          kind=#tabs
          label={l(Lingui.msgTag`Hosting provider`)}
          value={fixedOption :> string}
          onChange=onChangeChoice
        >
          <SegmentedControl.ItemView
            testID="automaticSelectBtn" value="automatic" label={l(Lingui.msgTag`Automatic`)}
          >
            <SegmentedControl.ItemTextView>
              {React.string(l(Lingui.msgTag`Automatic`))}
            </SegmentedControl.ItemTextView>
          </SegmentedControl.ItemView>
          <SegmentedControl.ItemView
            testID="manualSelectBtn" value="manual" label={l(Lingui.msgTag`Manual`)}
          >
            <SegmentedControl.ItemTextView>
              {React.string(l(Lingui.msgTag`Manual`))}
            </SegmentedControl.ItemTextView>
          </SegmentedControl.ItemView>
        </SegmentedControl.RootView>
        {switch fixedOption {
        | #automatic =>
          <NativeView.LabeledRole role=#tabpanel>
            <ServerInputUi.Admonition kind=#tip>
              {isEmail
                ? Lingui.trans(
                    Lingui.msgTag`Your hosting provider can’t be detected from an email address, so the default Bluesky service will be used. Enter your username instead, or set your provider manually.`,
                  )
                : Lingui.trans(
                    Lingui.msgTag`Your hosting provider is detected automatically from the username you enter.`,
                  )}
            </ServerInputUi.Admonition>
          </NativeView.LabeledRole>
        | #manual =>
          <NativeView.LabeledRole role=#tabpanel>
            <TextFieldUi.LabelText nativeID="address-input-label">
              {Lingui.trans(Lingui.msgTag`Server address`)}
            </TextFieldUi.LabelText>
            <TextFieldUi.Root>
              <TextFieldUi.Icon icon=SvgIconGlobe.\"Globe_Stroke2_Corner0_Rounded" />
              <ServerInputUi.Input
                testID="customServerTextInput"
                value=customAddress
                onChangeText=setCustomAddress
                label="my-server.com"
                accessibilityLabelledBy="address-input-label"
                autoCapitalize=#none
                keyboardType=#url
              />
            </TextFieldUi.Root>
            {Array.length(history) > 0
              ? <NativeView
                  style={Style.Array([RescriptUi.flexRow, RescriptUi.flexWrap, RescriptUi.mtXs])}
                >
                  {history
                  ->Array.map(uri =>
                    <ServerInputUi.HistoryButton
                      key=uri
                      variant=#ghost
                      color=#primary
                      label=uri
                      style={Style.Array([
                        RescriptUi.pxSm,
                        RescriptUi.pyXs,
                        RescriptUi.roundedSm,
                        RescriptUi.gapSm,
                      ])}
                      onPress={() => setCustomAddress(uri)}
                    >
                      <BadgeUi.ButtonText>{React.string(uri)}</BadgeUi.ButtonText>
                    </ServerInputUi.HistoryButton>
                  )
                  ->React.array}
                </NativeView>
              : React.null}
          </NativeView.LabeledRole>
        }}
        <NativeView style={Style.Array([RescriptUi.pyXs])}>
          <RescriptUi.Text
            nativeID="dialog-description"
            style={Style.Array([
              Style.Object(theme.atoms.text_contrast_medium),
              RescriptUi.textSm,
              RescriptUi.leadingSnug,
            ])}
          >
            {Lingui.trans(
              Lingui.msgTag`Bluesky is an open network where you can choose your hosting provider. If you're a developer, you can host your own server.`,
            )}
            {React.string(" ")}
            <ServerInputUi.Link
              label={l(Lingui.msgTag`Learn more about self hosting your PDS.`)}
              to="https://atproto.com/guides/self-hosting"
            >
              {Lingui.trans(Lingui.msgTag`Learn more.`)}
            </ServerInputUi.Link>
          </RescriptUi.Text>
        </NativeView>
        <LoginResetUi.Button
          testID="doneBtn"
          color=#primary
          size=#large
          onPress={() => BadgeUi.close(control)}
          label={l(Lingui.msgTag`Done`)}
        >
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Done`)}</BadgeUi.ButtonText>
        </LoginResetUi.Button>
      </NativeView>
      <ServerInputUi.Close />
    </ServerInputUi.ScrollableInner>
  }
}

@react.componentWithProps
let make = ({control, currentOverride, isEmail, onSelectManual, onSelectAutomatic}: props) => {
  let analytics = PostUi.useAnalytics()
  let formRef = React.useRef(Nullable.null)
  let (fixedOption, setFixedOption) = ReactState.useVariantState(
    JsValue.isTruthy(currentOverride) ? #manual : #automatic,
  )
  let (previousCustomAddress, setPreviousCustomAddress) = ReactState.useStringState(
    currentOverride->Null.toOption->Option.getOr(""),
  )
  let onClose = React.useCallback4(() => {
    let nextOverride = switch formRef.current->Nullable.toOption {
    | Some(handle) => handle.ServerAddress.getFormState()
    | None => Null.null
    }
    switch nextOverride->Null.toOption {
    | Some(address) =>
      onSelectManual(address)
      setPreviousCustomAddress(address)
    | None => onSelectAutomatic()
    }
    PostUi.metric(
      analytics,
      "signin:hostingProviderPressed",
      dict{"hostingProviderDidChange": JsValue.toUnknown(nextOverride !== currentOverride)},
    )
  }, (analytics, onSelectManual, onSelectAutomatic, currentOverride))
  <ServerInputUi.Outer control onClose nativeOptions={{preventExpansion: true}}>
    <DateFieldUi.DialogHandle />
    <DialogInner
      formRef={ReactRef.Object(formRef)}
      fixedOption
      setFixedOption
      initialCustomAddress=previousCustomAddress
      isEmail
    />
  </ServerInputUi.Outer>
}

let \"HostingProviderDialog" = make
