type target
type inputRef = React.ref<Nullable.t<target>>

type props = {
  ref: inputRef,
  placeholder: string,
  value: string,
  onChangeText: string => unit,
  onFocus: unit => unit,
  onBlur: unit => unit,
  style: NativeStyle.t,
  placeholderTextColor: string,
  keyboardAppearance: [#light | #dark],
  returnKeyType: [#search],
  clearButtonMode: [#"while-editing"],
  maxLength: float,
  onKeyPress: NativeEvents.keyEvent => unit,
  autoCorrect: bool,
  autoComplete: [#off],
  autoCapitalize: [#none],
  autoFocus: bool,
  accessibilityLabel: string,
  accessibilityHint: string,
}

@module("react-native") external make: React.component<props> = "TextInput"

@send external focus: target => unit = "focus"

@send external blur: target => unit = "blur"
@send external clear: target => unit = "clear"
@module("react-native") external raw: React.component<dict<unknown>> = "TextInput"
type selection = {start: int, end: int}
type selectionNativeEvent = {selection: Nullable.t<selection>}
type selectionEvent = {nativeEvent: selectionNativeEvent}

module NumericCode = {
  type selection = {start: float, end: float}
  type selectionNativeEvent = {selection: selection}
  type selectionEvent = {nativeEvent: selectionNativeEvent}

  @module("react")
  external useSelectionState: selection => (selection, selection => unit) = "useState"

  type props = {
    onLayout: option<unit => Timer.timeoutId>,
    autoFocus: bool,
    accessible: bool,
    accessibilityLabel: string,
    accessibilityHint: string,
    accessibilityRole: [#text],
    ref: ReactRef.callback<target>,
    value: string,
    onChangeText: string => unit,
    onSelectionChange: selectionEvent => unit,
    keyboardAppearance: [#light | #dark],
    inputMode: [#numeric],
    keyboardType: [#"number-pad"],
    textContentType: [#oneTimeCode],
    autoComplete: option<[#"sms-otp" | #"one-time-code"]>,
    onFocus: unit => unit,
    onBlur: unit => unit,
    maxLength: float,
    style: NativeStyle.t,
    caretHidden: bool,
    clearTextOnFocus: bool,
  }

  @module("react-native") external make: React.component<props> = "TextInput"
}

module SearchField = {
  type props = {
    placeholder: string,
    value: string,
    onChangeText: string => unit,
    onFocus: unit => unit,
    onBlur: unit => unit,
    style: NativeStyle.t,
    placeholderTextColor: string,
    keyboardAppearance: [#light | #dark],
    returnKeyType: [#search],
    clearButtonMode: [#"while-editing"],
    maxLength: float,
    onKeyPress: NativeEvents.keyEvent => unit,
    autoCorrect: bool,
    autoComplete: [#off],
    autoCapitalize: [#none],
    accessibilityLabel: string,
    accessibilityHint: string,
  }

  @module("react-native") external make: React.component<props> = "TextInput"
}

// The common optional RN TextInput props used by form fields. Native and web
// custom inputs retain their own additional host props at their boundary.
module Field = {
  type autoComplete = [
    | #"2fa-app-otp"
    | #"additional-name"
    | #"address-line1"
    | #"address-line2"
    | #"birthdate-day"
    | #"birthdate-full"
    | #"birthdate-month"
    | #"birthdate-year"
    | #"cc-csc"
    | #"cc-exp"
    | #"cc-exp-day"
    | #"cc-exp-month"
    | #"cc-exp-year"
    | #"cc-number"
    | #"cc-name"
    | #"cc-given-name"
    | #"cc-middle-name"
    | #"cc-family-name"
    | #"cc-type"
    | #country
    | #"current-password"
    | #email
    | #"email-otp"
    | #"flight-confirmation-code"
    | #"flight-number"
    | #"family-name"
    | #gender
    | #"gift-card-number"
    | #"gift-card-pin"
    | #"given-name"
    | #"honorific-prefix"
    | #"honorific-suffix"
    | #"loyalty-account-number"
    | #name
    | #"name-family"
    | #"name-given"
    | #"name-middle"
    | #"name-middle-initial"
    | #"name-prefix"
    | #"name-suffix"
    | #"new-password"
    | #nickname
    | #"one-time-code"
    | #organization
    | #"organization-title"
    | #password
    | #"password-new"
    | #"postal-address"
    | #"postal-address-country"
    | #"postal-address-dependent-locality"
    | #"postal-address-extended"
    | #"postal-address-extended-postal-code"
    | #"postal-address-locality"
    | #"postal-address-region"
    | #"postal-address-unit"
    | #"postal-code"
    | #"promo-code"
    | #"street-address"
    | #"sms-otp"
    | #tel
    | #"tel-country-code"
    | #"tel-national"
    | #"tel-device"
    | #"upi-vpa"
    | #url
    | #"wifi-password"
    | #username
    | #"username-new"
    | #off
  ]

  type keyboardType = [
    | #default
    | #"email-address"
    | #numeric
    | #"phone-pad"
    | #"number-pad"
    | #"decimal-pad"
    | #url
    | #"ascii-capable"
    | #"numbers-and-punctuation"
    | #"name-phone-pad"
    | #twitter
    | #"web-search"
    | #"ascii-capable-number-pad"
    | #"visible-password"
  ]

  type returnKeyType = [
    | #done
    | #go
    | #next
    | #search
    | #send
    | #default
    | #"emergency-call"
    | #google
    | #join
    | #route
    | #yahoo
    | #none
    | #previous
  ]

  type inputMode = [#none | #text | #decimal | #numeric | #tel | #search | #email | #url]
  type submitBehavior = [#submit | #blurAndSubmit | #newline]

  type textContentType = [
    | #none
    | #URL
    | #addressCity
    | #addressCityAndState
    | #addressState
    | #countryName
    | #creditCardNumber
    | #creditCardExpiration
    | #creditCardExpirationMonth
    | #creditCardExpirationYear
    | #creditCardSecurityCode
    | #creditCardType
    | #creditCardName
    | #creditCardGivenName
    | #creditCardMiddleName
    | #creditCardFamilyName
    | #emailAddress
    | #familyName
    | #fullStreetAddress
    | #givenName
    | #jobTitle
    | #location
    | #middleName
    | #name
    | #namePrefix
    | #nameSuffix
    | #nickname
    | #organizationName
    | #postalCode
    | #streetAddressLine1
    | #streetAddressLine2
    | #sublocality
    | #telephoneNumber
    | #username
    | #password
    | #newPassword
    | #oneTimeCode
    | #birthdate
    | #birthdateDay
    | #birthdateMonth
    | #birthdateYear
    | #cellularEID
    | #cellularIMEI
    | #dateTime
    | #flightNumber
    | #shipmentTrackingNumber
  ]

  type editingEvent = {nativeEvent: {text: string, eventCount: float, target: float}}
  type contentSizeEvent = {nativeEvent: {contentSize: {width: float, height: float}}}
  @send external preventEditingDefault: editingEvent => unit = "preventDefault"

  type composableOptions = {
    accessibilityHint?: string,
    accessibilityLabel?: string,
    accessibilityLabelledBy?: string,
    accessibilityRole?: [#none | #text | #search | #button],
    accessibilityState?: NativeEvents.accessibilityState,
    accessible?: bool,
    allowFontScaling?: bool,
    autoCapitalize?: [#none | #sentences | #words | #characters],
    autoComplete?: autoComplete,
    autoCorrect?: bool,
    autoFocus?: bool,
    blurOnSubmit?: bool,
    caretHidden?: bool,
    clearButtonMode?: [#never | #"while-editing" | #"unless-editing" | #always],
    clearTextOnFocus?: bool,
    contextMenuHidden?: bool,
    cursorColor?: string,
    defaultValue?: string,
    editable?: bool,
    enablesReturnKeyAutomatically?: bool,
    hitSlop?: NativeEvents.hitSlopInput,
    inputAccessoryViewID?: string,
    inputMode?: inputMode,
    keyboardAppearance?: [#default | #light | #dark],
    keyboardType?: keyboardType,
    maxFontSizeMultiplier?: float,
    maxLength?: float,
    nativeID?: string,
    numberOfLines?: float,
    onBlur?: NativeEvents.focusEvent => unit,
    onContentSizeChange?: contentSizeEvent => unit,
    onEndEditing?: editingEvent => unit,
    onFocus?: NativeEvents.focusEvent => unit,
    onKeyPress?: NativeEvents.keyEvent => unit,
    onLayout?: NativeEvents.layoutEvent => unit,
    onPress?: NativeEvents.gestureResponderEvent => unit,
    onScroll?: NativeEvents.scrollEvent => unit,
    passwordRules?: string,
    placeholderTextColor?: string,
    readOnly?: bool,
    returnKeyType?: returnKeyType,
    scrollEnabled?: bool,
    selectTextOnFocus?: bool,
    selectionColor?: string,
    showSoftInputOnFocus?: bool,
    spellCheck?: bool,
    submitBehavior?: submitBehavior,
    testID?: string,
    textContentType?: textContentType,
  }

  type baseOptions = {
    ...composableOptions,
    onChange?: editingEvent => unit,
    onChangeText?: string => unit,
    onSelectionChange?: selectionEvent => unit,
    onSubmitEditing?: editingEvent => unit,
    selection?: selection,
    style?: NativeStyle.t,
    value?: string,
  }

  type options = {...baseOptions, multiline?: bool}

  type props = {
    ...options,
    ref?: ReactRef.t<target>,
    placeholder?: string,
    secureTextEntry?: bool,
    children?: React.element,
  }

  @module("react-native") external make: React.component<props> = "TextInput"
}

// RN Web TextInput supplies an actual textarea host. Used only on web.
module Web = {
  type style

  type keyEvent = {
    key: string,
    keyCode: int,
    shiftKey: bool,
    metaKey: bool,
    nativeEvent: BrowserNavigation.keyboardEvent,
  }

  type scrollTarget
  @get external scrollTarget: NativeEvents.scrollEvent => scrollTarget = "target"
  @get external scrollTop: scrollTarget => float = "scrollTop"
  @get external scrollHeight: target => float = "scrollHeight"
  @get external style: target => style = "style"
  @set external setHeight: (style, string) => unit = "height"
  @set external setOverflowY: (style, [#auto | #hidden]) => unit = "overflowY"
}
