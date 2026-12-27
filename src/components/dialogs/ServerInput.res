module Style = NativeStyle

type choice = Bluesky | Custom

let valueForChoice = choice =>
  switch choice {
  | Bluesky => UrlHelpers.bskyService
  | Custom => "custom"
  }

let choiceForValue = value => value === "custom" ? Custom : Bluesky

type formHandle = ServerAddress.formHandle
type props = {control: BadgeUi.dialogControl, onSelect: string => unit}

let resolveAddress = (choice, address) =>
  switch choice {
  | Bluesky => Null.make(ServerAddress.ensureScheme(UrlHelpers.bskyService))
  | Custom => ServerAddress.normalize(address)
  }

module DialogInner = {
  type props = {
    formRef: ReactRef.t<formHandle>,
    fixedOption: choice,
    setFixedOption: choice => unit,
    initialCustomAddress: string,
  }

  @react.componentWithProps
  let make = ({formRef, fixedOption, setFixedOption, initialCustomAddress}: props) => {
    let control = BadgeUi.useDialogContext()
    let {translate: l} = Lingui.useLingui()
    let theme = RescriptUi.useTheme()
    let accounts = BadgeUi.useSession()->BadgeUi.accounts
    let {gtMobile} = RescriptUi.useBreakpoints()
    let (customAddress, setCustomAddress) = ReactState.useStringState(initialCustomAddress)
    let (pdsAddressHistory, setPdsAddressHistory) = ServerAddress.useHistory()
    ReactState.useImperativeHandleRef3(
      Some(formRef),
      () => {
        getFormState: () => {
          let url = resolveAddress(fixedOption, customAddress)
          switch (fixedOption, url->Null.toOption) {
          | (Custom, Some(address)) =>
            ServerAddress.remember(address, pdsAddressHistory, setPdsAddressHistory)
          | _ => ()
          }
          url
        },
      },
      (customAddress, fixedOption, pdsAddressHistory),
    )
    let isFirstTimeUser = Array.length(accounts) === 0
    let onChangeChoice = React.useCallback1(
      value => setFixedOption(choiceForValue(value)),
      [setFixedOption],
    )
    <ServerInputUi.ScrollableInner
      accessibilityDescribedBy="dialog-description"
      accessibilityLabelledBy="dialog-title"
      style={RescriptUi.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(500)}))}
    >
      <NativeView style={Style.Array([RescriptUi.relative, RescriptUi.gapMd, RescriptUi.wFull])}>
        <RescriptUi.Text
          nativeID="dialog-title" style={Style.Array([RescriptUi.text2xl, RescriptUi.fontBold])}
        >
          {Lingui.trans(Lingui.msgTag`Choose your hosting provider`)}
        </RescriptUi.Text>
        <SegmentedControl.RootView
          kind=#tabs
          label={l(Lingui.msgTag`Hosting provider`)}
          value={valueForChoice(fixedOption)}
          onChange=onChangeChoice
        >
          <SegmentedControl.ItemView
            testID="bskyServiceSelectBtn"
            value=UrlHelpers.bskyService
            label={l(Lingui.msgTag`Bluesky`)}
          >
            <SegmentedControl.ItemTextView>
              {React.string(l(Lingui.msgTag`Bluesky`))}
            </SegmentedControl.ItemTextView>
          </SegmentedControl.ItemView>
          <SegmentedControl.ItemView
            testID="customSelectBtn" value="custom" label={l(Lingui.msgTag`Custom`)}
          >
            <SegmentedControl.ItemTextView>
              {React.string(l(Lingui.msgTag`Custom`))}
            </SegmentedControl.ItemTextView>
          </SegmentedControl.ItemView>
        </SegmentedControl.RootView>
        {switch (fixedOption, isFirstTimeUser) {
        | (Bluesky, true) =>
          <NativeView.LabeledRole role=#tabpanel>
            <ServerInputUi.Admonition kind=#tip>
              {Lingui.trans(
                Lingui.msgTag`Bluesky is an open network where you can choose your own provider. If you're new here, we recommend sticking with the default Bluesky Social option.`,
              )}
            </ServerInputUi.Admonition>
          </NativeView.LabeledRole>
        | _ => React.null
        }}
        {switch fixedOption {
        | Custom =>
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
            {Array.length(pdsAddressHistory) > 0
              ? <NativeView
                  style={Style.Array([RescriptUi.flexRow, RescriptUi.flexWrap, RescriptUi.mtXs])}
                >
                  {pdsAddressHistory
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
        | Bluesky => React.null
        }}
        <NativeView style={Style.Array([RescriptUi.pyXs])}>
          <RescriptUi.Text
            style={Style.Array([
              Style.Object(theme.atoms.text_contrast_medium),
              RescriptUi.textSm,
              RescriptUi.leadingSnug,
            ])}
          >
            {isFirstTimeUser
              ? Lingui.trans(Lingui.msgTag`If you're a developer, you can host your own server.`)
              : Lingui.trans(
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
        <NativeView
          style={gtMobile ? Style.Array([RescriptUi.flexRow, RescriptUi.justifyEnd]) : Style.False}
        >
          <ServerInputUi.DoneButton
            testID="doneBtn"
            variant=#solid
            color=#primary
            size={AppEnv.isNative ? #large : #small}
            onPress={() => BadgeUi.close(control)}
            label={l(Lingui.msgTag`Done`)}
          >
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Done`)}</BadgeUi.ButtonText>
          </ServerInputUi.DoneButton>
        </NativeView>
      </NativeView>
    </ServerInputUi.ScrollableInner>
  }
}

@react.componentWithProps
let make = ({control, onSelect}: props) => {
  let analytics = PostUi.useAnalytics()
  let formRef = React.useRef(Nullable.null)
  let (fixedOption, setFixedOption) = React.useState(() => Bluesky)
  let setChoice = React.useCallback0(option => setFixedOption(_ => option))
  let (previousCustomAddress, setPreviousCustomAddress) = ReactState.useStringState("")
  let onClose = React.useCallback3(() => {
    formRef.current
    ->Nullable.toOption
    ->Option.forEach(handle =>
      handle.ServerAddress.getFormState()
      ->Null.toOption
      ->Option.forEach(
        result => {
          onSelect(result)
          if result !== UrlHelpers.bskyService {
            setPreviousCustomAddress(result)
          }
        },
      )
    )
    PostUi.metric(
      analytics,
      "signin:hostingProviderPressed",
      dict{"hostingProviderDidChange": JsValue.toUnknown(fixedOption === Custom)},
    )
  }, (analytics, onSelect, fixedOption))
  <ServerInputUi.Outer control onClose nativeOptions={{preventExpansion: true}}>
    <DateFieldUi.DialogHandle />
    <DialogInner
      formRef={ReactRef.Object(formRef)}
      fixedOption
      setFixedOption=setChoice
      initialCustomAddress=previousCustomAddress
    />
  </ServerInputUi.Outer>
}

let \"ServerInputDialog" = make
