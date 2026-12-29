module Style = NativeStyle
module Ui = RescriptUi

type languageOption = {label: string, value: string}
let globe = SvgIconGlobe.\"Globe_Stroke2_Corner0_Rounded"
let sectionStyle = Style.Array([Ui.gapMd, Ui.alignStart, Ui.wFull])
let rowStyle = Style.Array([Ui.flexRow, Ui.alignStart, Ui.gapSm])
type toggleKind = [#switchControl | #checkbox | #radio]

module ToggleExample = {
  @react.component
  let make = (~name, ~kind: toggleKind, ~disabled=?, ~isInvalid=?, ~value=?, ~caption="Click me") =>
    <ToggleItem
      name
      label="Click me"
      ?disabled
      ?isInvalid
      ?value
      children={ReactElements.RenderChild.node(
        <>
          {switch kind {
          | #switchControl => <ToggleSwitch />
          | #checkbox => <ToggleChoice.CheckboxView />
          | #radio => <ToggleChoice.RadioView />
          }}
          <ToggleChoice.LabelTextView>{React.string(caption)}</ToggleChoice.LabelTextView>
        </>,
      )}
    />
}

module ToggleSampleGroup = {
  @react.component
  let make = (~kind: toggleKind, ~values, ~onChange) =>
    <ToggleGroup
      label="Toggle"
      kind={kind === #radio ? #radio : #checkbox}
      values
      onChange
      maxSelections=?{kind === #radio ? None : Some(2.)}
    >
      <NativeView style={Style.Array([Ui.gapMd])}>
        <ToggleExample name="a" kind />
        <ToggleExample name="b" kind />
        <ToggleExample name="c" kind />
        <ToggleExample name="d" kind disabled=true />
        <ToggleExample name="e" kind isInvalid=true />
      </NativeView>
    </ToggleGroup>
}

@react.component
let make = () => {
  let theme = Ui.useTheme()
  let (toggleGroupAValues, setToggleGroupAValues) = ReactState.useStringArrayState(["a"])
  let (toggleGroupBValues, setToggleGroupBValues) = ReactState.useStringArrayState(["a", "b"])
  let (toggleGroupCValues, setToggleGroupCValues) = ReactState.useStringArrayState(["a", "b"])
  let (toggleGroupDValues, setToggleGroupDValues) = ReactState.useStringArrayState(["warn"])
  let (segmentedControlValue, setSegmentedControlValue) = ReactState.useStringState("warn")
  let (value, setValue) = ReactState.useStringState("")
  let (date, setDate) = ReactState.useStringState("2001-01-01")
  let (emptyDate, setEmptyDate) = ReactState.useStringState("")
  let (confirmDate, setConfirmDate) = ReactState.useStringState("2001-01-01")
  let (countryCode, setCountryCode) = ReactState.useVariantState(
    (#US: InternationalTelephoneCodes.countryCode),
  )
  let (phoneNumber, setPhoneNumber) = ReactState.useStringState("")
  let (lang, setLang) = ReactState.useStringState("en")
  let inputRef = React.useRef(Nullable.null)
  let textareaStyle = Style.Array([
    Ui.wFull,
    Ui.pMd,
    Ui.roundedSm,
    Ui.border,
    Style.Object(theme.atoms.border_contrast_medium),
  ])
  let onCountryChange = code => setCountryCode(code)
  <NativeView style={Style.Array([Ui.gap4xl, Ui.alignStart])}>
    <Typography.H1View>{React.string("Forms")}</Typography.H1View>
    <NativeView style=sectionStyle>
      <AutosizedTextarea label="minRows=1 maxRows=5" style=textareaStyle maxRows=5. />
      <AutosizedTextarea
        label="defaultValue minRows=1 maxRows=2"
        style=textareaStyle
        maxRows=2.
        defaultValue="Lorem ipsum dolor sit amet, consectetur adipiscing elit. Donec auctor, nisl eget ultricies lacinia, nunc nisl aliquam nisl, eget aliquam nunc nisl eget nunc."
      />
      <AutosizedTextarea label="minRows=3 maxRows=10" style=textareaStyle minRows=3. maxRows=10. />
    </NativeView>
    <Select.RootView value=lang onValueChange=setLang>
      <Select.TriggerView
        label="Select app language"
        children={ReactElements.RenderChild.node(
          <>
            <Select.ValueTextView />
            <Select.IconView />
          </>,
        )}
      />
      <Select.ContentView
        label="App language"
        renderItem={({label, value}, _, _) =>
          <Select.ItemView value label>
            <Select.ItemIndicatorView />
            <Select.ItemTextView>{React.string(label)}</Select.ItemTextView>
          </Select.ItemView>}
        items={Languages.appLanguages->Array.map(({name, code2}) => {
          label: name,
          value: (code2 :> string),
        })}
      />
    </Select.RootView>
    <NativeView style=sectionStyle>
      <Ui.Heading3>{React.string("InputText")}</Ui.Heading3>
      <TextField.InputView value onChangeText=setValue label="Text field" />
      <NativeView style=rowStyle>
        <NativeView style={Style.Array([Ui.flex1])}>
          <TextField.RootComponent>
            <TextField.IconComponent icon=globe />
            <TextField.InputView
              inputRef={ReactRef.Object(inputRef)} value onChangeText=setValue label="Text field"
            />
          </TextField.RootComponent>
        </NativeView>
        <Button
          label="Submit"
          size=#large
          variant=#solid
          color=#primary
          onPress={_ => inputRef.current->Nullable.toOption->Option.forEach(NativeTextInput.clear)}
        >
          <Button.Text>{React.string("Submit")}</Button.Text>
        </Button>
      </NativeView>
      <TextField.RootComponent>
        <TextField.IconComponent icon=globe />
        <TextField.InputView value onChangeText=setValue label="Text field" />
      </TextField.RootComponent>
      <TextField.RootComponent>
        <TextField.IconComponent icon=globe />
        <TextField.InputView value onChangeText=setValue label="Text field" isInvalid=true />
      </TextField.RootComponent>
      <NativeView style={Style.Array([Ui.wFull])}>
        <TextField.LabelComponent>{React.string("Text field")}</TextField.LabelComponent>
        <TextField.RootComponent>
          <TextField.IconComponent icon=globe />
          <TextField.InputView value onChangeText=setValue label="Text field" />
          <TextFieldUi.SuffixText label="@gmail.com">
            {React.string("@gmail.com")}
          </TextFieldUi.SuffixText>
        </TextField.RootComponent>
      </NativeView>
      <NativeView style={Style.Array([Ui.wFull])}>
        <TextField.LabelComponent>{React.string("Textarea")}</TextField.LabelComponent>
        <TextField.InputView
          multiline=true numberOfLines=4. value onChangeText=setValue label="Text field"
        />
      </NativeView>
      <Ui.Heading3>{React.string("DateField")}</Ui.Heading3>
      <NativeView style={Style.Array([Ui.wFull])}>
        <TextFieldUi.LabelText>{React.string("1. Date")}</TextFieldUi.LabelText>
        <DateField
          testID="date"
          value={JsDate.Text(date)}
          label="Input"
          onChangeDate={date => {
            Console.log2("[1] changed", date)
            setDate(date)
          }}
        />
      </NativeView>
      <NativeView style={Style.Array([Ui.wFull])}>
        <TextFieldUi.LabelText>
          {React.string("2. Empty value with placeholder")}
        </TextFieldUi.LabelText>
        <DateField
          testID="dateEmpty"
          value={JsDate.Text(emptyDate)}
          label="Birthday"
          placeholder="Select a date"
          onChangeDate={date => {
            Console.log2("[2] changed", date)
            setEmptyDate(date)
          }}
        />
      </NativeView>
      <NativeView style={Style.Array([Ui.wFull])}>
        <TextFieldUi.LabelText>
          {React.string("3. Empty value with placeholder and maximumDate")}
        </TextFieldUi.LabelText>
        <DateField
          testID="dateEmptyMax"
          value={JsDate.Text(emptyDate)}
          label="Date of birth"
          placeholder="Select a date"
          maximumDate={JsDate.Text(DateFieldUtils.toSimpleDateString(JsDate.Date(Date.make())))}
          onChangeDate={date => {
            Console.log2("[3] changed", date)
            setEmptyDate(date)
          }}
        />
      </NativeView>
      <NativeView style={Style.Array([Ui.wFull])}>
        <TextFieldUi.LabelText>
          {React.string("4. onConfirm vs onChangeDate (check the console)")}
        </TextFieldUi.LabelText>
        <DateField
          testID="dateConfirm"
          value={JsDate.Text(confirmDate)}
          label="Input"
          onChangeDate={date => {
            Console.log2("[4] changed", date)
            setConfirmDate(date)
          }}
          onConfirm={date => Console.log2("[4] confirmed", date)}
        />
      </NativeView>
      <Ui.Heading3>{React.string("InternationalPhoneCodeSelect")}</Ui.Heading3>
      <NativeView style={Style.Array([Ui.flexRow, Ui.gapSm, Ui.alignCenter])}>
        <NativeView>
          <InternationalPhoneCodeSelect value={Some(countryCode)} onChange=onCountryChange />
        </NativeView>
        <NativeView style={Style.Array([Ui.flex1])}>
          <TextField.InputView label="Phone number" value=phoneNumber onChangeText=setPhoneNumber />
        </NativeView>
      </NativeView>
    </NativeView>
    <NativeView style=sectionStyle>
      <Ui.Heading3>{React.string("Toggles")}</Ui.Heading3>
      <ToggleExample name="a" kind=#checkbox caption="Uncontrolled toggle" />
      <ToggleSampleGroup
        kind=#switchControl values=toggleGroupAValues onChange=setToggleGroupAValues
      />
      <ToggleExample name="d" kind=#switchControl disabled=true value=true />
      <ToggleExample name="d" kind=#switchControl disabled=true value=true isInvalid=true />
      <ToggleSampleGroup kind=#checkbox values=toggleGroupBValues onChange=setToggleGroupBValues />
      <ToggleSampleGroup kind=#radio values=toggleGroupCValues onChange=setToggleGroupCValues />
    </NativeView>
    <Button
      variant=#solid
      color=#primary
      size=#small
      label="Reset all toggles"
      onPress={_ => {
        setToggleGroupAValues(["a"])
        setToggleGroupBValues(["a", "b"])
        setToggleGroupCValues(["a"])
      }}
    >
      <Button.Text>{React.string("Reset all toggles")}</Button.Text>
    </Button>
    <NativeView style=sectionStyle>
      <Ui.Heading3>{React.string("ToggleButton")}</Ui.Heading3>
      <ToggleButton.GroupView
        label="Preferences" values=toggleGroupDValues onChange=setToggleGroupDValues
      >
        <ToggleButton.ButtonView name="hide" label="Hide">
          <ToggleButton.TextView>{React.string("Hide")}</ToggleButton.TextView>
        </ToggleButton.ButtonView>
        <ToggleButton.ButtonView name="warn" label="Warn">
          <ToggleButton.TextView>{React.string("Warn")}</ToggleButton.TextView>
        </ToggleButton.ButtonView>
        <ToggleButton.ButtonView name="show" label="Show">
          <ToggleButton.TextView>{React.string("Show")}</ToggleButton.TextView>
        </ToggleButton.ButtonView>
      </ToggleButton.GroupView>
    </NativeView>
    <NativeView style=sectionStyle>
      <Ui.Heading3>{React.string("SegmentedControl")}</Ui.Heading3>
      <SegmentedControl.RootView
        label="Preferences"
        kind=#radio
        value=segmentedControlValue
        onChange=setSegmentedControlValue
      >
        <SegmentedControl.ItemView value="hide" label="Hide">
          <SegmentedControl.ItemTextView>{React.string("Hide")}</SegmentedControl.ItemTextView>
        </SegmentedControl.ItemView>
        <SegmentedControl.ItemView value="warn" label="Warn">
          <SegmentedControl.ItemTextView>{React.string("Warn")}</SegmentedControl.ItemTextView>
        </SegmentedControl.ItemView>
        <SegmentedControl.ItemView value="show" label="Show">
          <SegmentedControl.ItemTextView>{React.string("Show")}</SegmentedControl.ItemTextView>
        </SegmentedControl.ItemView>
      </SegmentedControl.RootView>
    </NativeView>
  </NativeView>
}

let \"Forms" = make
