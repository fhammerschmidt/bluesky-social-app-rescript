module Style = NativeStyle

let copy = (value, message) => {
  ExpoClipboard.setStringAsync(value)->ignore
  GrowthbookUi.showToast(message, {kind: #success})
}

module FeatureValue = {
  type props = {value: unknown}

  let make = React.component(({value}: props) => {
    let t = RescriptUi.useTheme()
    let (label, color) = if value === JsValue.toUnknown(true) {
      ("true", RescriptUi.positive500(t.palette))
    } else if value === JsValue.toUnknown(false) {
      ("false", RescriptUi.negative500(t.palette))
    } else if (
      value === JsValue.toUnknown(Nullable.null) || value === JsValue.toUnknown(Nullable.undefined)
    ) {
      ("null", RescriptUi.contrast500(t.palette))
    } else {
      (JsObject.stringify(value), RescriptUi.contrast700(t.palette))
    }
    <RescriptUi.Text
      style={Style.Array([
        RescriptUi.textSm,
        RescriptUi.fontBold,
        Style.Object(dict{"color": JsValue.toUnknown(color)}),
      ])}
    >
      {React.string(label)}
    </RescriptUi.Text>
  })
}

module FeatureRow = {
  type props = {name: string, featureKey: string, isRefreshing: bool}

  let make = React.component(({name, featureKey, isRefreshing}: props) => {
    let t = RescriptUi.useTheme()
    let {value} = GrowthBook.evalFeature(Features.features, featureKey)
    <NativePressable
      accessibilityRole=#button
      accessibilityLabel="Copy feature flag key"
      accessibilityHint="Copies the feature flag key to the clipboard"
      onPress={() => copy(featureKey, "Copied feature flag key to clipboard")}
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.justifyBetween,
        RescriptUi.gapMd,
        RescriptUi.pbMd,
        RescriptUi.borderB,
        Style.Object(t.atoms.border_contrast_low),
      ])}
    >
      <NativeView style={Style.Array([RescriptUi.flex1])}>
        <RescriptUi.Text style={Style.Array([RescriptUi.textSm, RescriptUi.fontBold])}>
          {React.string(name)}
        </RescriptUi.Text>
        <RescriptUi.Text
          style={Style.Array([RescriptUi.textXs, Style.Object(t.atoms.text_contrast_medium)])}
        >
          {React.string(featureKey)}
        </RescriptUi.Text>
      </NativeView>
      {isRefreshing ? <GrowthbookUi.Loader size=#sm /> : <FeatureValue value />}
    </NativePressable>
  })
}

module CurrentProfile = {
  let make = React.component((_props: SettingsScreenUi.emptyProps) => {
    let t = RescriptUi.useTheme()
    let {currentAccount} = SettingsAccountUi.useSession()
    let moderationOpts = PostUi.useModerationOpts()
    let profile = ProfileQueries.useProfileQuery({
      did: currentAccount->Nullable.toOption->Option.map(account => account.did),
    })->ReactQuery.fullDataObserved
    switch currentAccount {
    | Nullable.Value(account) =>
      switch (profile, moderationOpts) {
      | (Nullable.Value(profile), Nullable.Value(moderationOpts)) =>
        <NativePressable.NativeHitSlop
          accessibilityRole=#button
          accessibilityLabel="Copy DID"
          accessibilityHint="Copies your DID to the clipboard"
          onPress={() => copy(account.did, "Copied did to clipboard")}
          hitSlop={RescriptUi.nativeHitSlop({top: 8., bottom: 8., left: 8., right: 8.})}
          style={Style.Array([RescriptUi.gapSm])}
        >
          <DmProfilePickerUi.Header>
            <GrowthbookUi.Avatar profile moderationOpts disabledPreview=true />
            <AdvancedSearchAutocompleteUi.NameAndHandle profile moderationOpts />
          </DmProfilePickerUi.Header>
        </NativePressable.NativeHitSlop>
      | _ => React.null
      }
    | _ =>
      <RescriptUi.Text
        style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_medium)])}
      >
        {React.string("No active account")}
      </RescriptUi.Text>
    }
  })
}

module RefreshButton = {
  type props = {isRefreshing: bool, setIsRefreshing: bool => unit}

  let make = React.component(({isRefreshing, setIsRefreshing}: props) => {
    let onPress = () => {
      setIsRefreshing(true)
      GrowthbookUi.refresh({strategy: #"prefer-fresh-gates"})
      ->Promise.thenResolve(_ =>
        GrowthbookUi.showToast("Refreshed feature flags", {kind: #success})->ignore
      )
      ->JsPromise.catchRaw(_ =>
        GrowthbookUi.showToast("Failed to refresh feature flags", {kind: #error})->ignore
      )
      ->Promise.finally(() => setIsRefreshing(false))
      ->ignore
    }
    <GrowthbookUi.RefreshButton
      label="Refresh feature flags" onPress disabled=isRefreshing color=#secondary size=#small
    >
      <OtaInfoUi.ButtonIcon
        icon={isRefreshing
          ? SettingsUtilityUi.loaderIcon
          : SvgIconArrowRotate.\"ArrowRotateClockwise_Stroke2_Corner0_Rounded"}
      />
      <BadgeUi.ButtonText>{React.string("Refresh feature flags")}</BadgeUi.ButtonText>
    </GrowthbookUi.RefreshButton>
  })
}

module Inner = {
  let make = React.component((_props: SettingsScreenUi.emptyProps) => {
    let t = RescriptUi.useTheme()
    let (isRefreshing, setIsRefreshing) = ReactState.useBoolState(false)
    <GrowthbookUi.ScrollableInner
      label="GrowthBook features"
      header={<GrowthbookUi.Header>
        <GrowthbookUi.HeaderText>{React.string("GrowthBook")}</GrowthbookUi.HeaderText>
        <GrowthbookUi.Close />
      </GrowthbookUi.Header>}
    >
      <NativeView
        style={Style.Array([
          RescriptUi.gapSm,
          RescriptUi.pbLg,
          RescriptUi.mbLg,
          RescriptUi.native(RescriptUi.ptLg),
          RescriptUi.borderB,
          Style.Object(t.atoms.border_contrast_low),
        ])}
      >
        <CurrentProfile />
      </NativeView>
      <NativeView
        style={Style.Array([
          RescriptUi.pbLg,
          RescriptUi.mbLg,
          RescriptUi.borderB,
          Style.Object(t.atoms.border_contrast_low),
        ])}
      >
        <RefreshButton isRefreshing setIsRefreshing />
      </NativeView>
      <NativeView style={Style.Array([RescriptUi.gapMd])}>
        {Features.\"Features"
        ->Dict.toArray
        ->Array.map(((name, featureKey)) =>
          <FeatureRow key=featureKey name featureKey isRefreshing />
        )
        ->React.array}
      </NativeView>
    </GrowthbookUi.ScrollableInner>
  })
}

let \"GrowthbookDialog" = React.component(({control}: SettingsAccountUi.controlProps) =>
  <BadgeUi.DialogOuter control nativeOptions={{preventExpansion: true}}>
    <GrowthbookUi.Handle />
    <Inner />
  </BadgeUi.DialogOuter>
)
