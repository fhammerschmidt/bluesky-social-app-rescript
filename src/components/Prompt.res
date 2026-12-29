module Style = NativeStyle
module Ui = RescriptUi

let usePromptControl = Dialog.useDialogControl

type context = {titleId: string, descriptionId: string}
let promptContext = React.createContext({titleId: "", descriptionId: ""})
ReactState.setContextDisplayName(promptContext, "PromptContext")

module Provider = {
  let make = React.Context.provider(promptContext)
}

module OuterView = {
  type props = {
    children?: React.element,
    control: DialogTypes.control,
    testID?: string,
    nativeOptions?: DialogPresentationTypes.nativeOptions,
    webOptions?: DialogPresentationTypes.webOptions,
    onClose?: unit => unit,
  }

  @react.componentWithProps
  let make = ({?children, control, ?testID, ?nativeOptions, ?webOptions, ?onClose}: props) => {
    let titleId = React.useId()
    let descriptionId = React.useId()
    let context = React.useMemo2(() => {titleId, descriptionId}, (titleId, descriptionId))
    let webOptions = ObjectSpread.copyUpdate(
      ({alignCenter: true}: DialogPresentationTypes.webOptions),
      () => webOptions->Option.getOr({}),
    )
    let nativeOptions = ObjectSpread.copyUpdate(
      ({preventExpansion: true}: DialogPresentationTypes.nativeOptions),
      () => nativeOptions->Option.getOr({}),
    )
    <Dialog.OuterView control ?testID ?onClose webOptions nativeOptions>
      <Dialog.HandleView />
      <Provider value=context>
        <Dialog.ScrollableInnerView
          accessibilityLabelledBy=titleId
          accessibilityDescribedBy=descriptionId
          style=?{Ui.web(
            Style.Array([
              Style.Object(
                dict{"maxWidth": JsValue.toUnknown(320), "borderRadius": JsValue.toUnknown(36)},
              ),
            ]),
          )->Style.optionalProp}
        >
          {children->Option.getOr(ReactElements.undefined)}
        </Dialog.ScrollableInnerView>
      </Provider>
    </Dialog.OuterView>
  }
}

module TitleTextView = {
  @react.component
  let make = (~children=?, ~style=?) => {
    let {titleId} = React.useContext(promptContext)
    <Typography
      nativeID=titleId
      style={Style.Array([
        Ui.flex1,
        Ui.text2xl,
        Ui.fontSemiBold,
        Ui.pbXs,
        Ui.leadingSnug,
        style->Option.getOr(Style.Undefined),
      ])}
      ?children
    />
  }
}

module DescriptionTextView = {
  @react.component
  let make = (~children=?, ~selectable=?, ~style=?) => {
    let theme = Ui.useTheme()
    let {descriptionId} = React.useContext(promptContext)
    <Typography
      nativeID=descriptionId
      ?selectable
      style={Style.Array([
        Ui.textMd,
        Ui.leadingSnug,
        Style.Object(theme.atoms.text_contrast_high),
        Ui.pbLg,
        style->Option.getOr(Style.Undefined),
      ])}
      ?children
    />
  }
}

module ActionsView = {
  @react.component
  let make = (~children) =>
    <NativeView style={Style.Array([Ui.wFull, Ui.gapSm, Ui.justifyEnd])}>{children}</NativeView>
}

module ContentView = {
  @react.component
  let make = (~children) => <NativeView style={Style.Array([Ui.pbSm])}>{children}</NativeView>
}

module CancelView = {
  @react.component
  let make = (~cta=?) => {
    let {translate: l} = Lingui.useLingui()
    let {close} = Dialog.useDialogContext()
    let onPress = React.useCallback1(_ => close(None), [close])
    let label = switch cta {
    | Some(cta) if cta !== "" => cta
    | _ => l(Lingui.msgTag`Cancel`)
    }
    <Button variant=#solid color=#secondary size=#large label onPress>
      <Button.Text>{React.string(label)}</Button.Text>
    </Button>
  }
}

module ActionView = {
  type props<'result> = {
    onPress: NativeEvents.gestureResponderEvent => 'result,
    color?: Button.color,
    cta?: string,
    disabled?: bool,
    icon?: TEMPLATE.icon,
    shouldCloseOnPress?: bool,
    testID?: string,
  }

  @react.componentWithProps
  let make = (
    {onPress, ?color, ?cta, ?disabled, ?icon, ?shouldCloseOnPress, ?testID}: props<'result>,
  ) => {
    let color = color->Option.getOr(#primary)
    let disabled = disabled->Option.getOr(false)
    let shouldCloseOnPress = shouldCloseOnPress->Option.getOr(true)
    let {translate: l} = Lingui.useLingui()
    let {close} = Dialog.useDialogContext()
    let handleOnPress = React.useCallback3(event => {
      if shouldCloseOnPress {
        close(Some(() => onPress(event)->ignore))
      } else {
        onPress(event)->ignore
      }
    }, (close, onPress, shouldCloseOnPress))
    let label = switch cta {
    | Some(cta) if cta !== "" => cta
    | _ => l(Lingui.msgTag`Confirm`)
    }
    <Button color disabled size=#large label onPress=handleOnPress ?testID>
      <Button.Text>{React.string(label)}</Button.Text>
      {switch icon {
      | Some(icon) => <Button.Icon icon />
      | None => ReactElements.undefined
      }}
    </Button>
  }
}

module BasicView = {
  type props<'result> = {
    control: DialogTypes.control,
    title: string,
    description?: string,
    cancelButtonCta?: string,
    confirmButtonCta?: string,
    onConfirm: NativeEvents.gestureResponderEvent => 'result,
    onClose?: unit => unit,
    confirmButtonColor?: Button.color,
    showCancel?: bool,
  }

  @react.componentWithProps
  let make = (
    {
      control,
      title,
      ?description,
      ?cancelButtonCta,
      ?confirmButtonCta,
      onConfirm,
      ?onClose,
      ?confirmButtonColor,
      ?showCancel,
    }: props<'result>,
  ) =>
    <OuterView control testID="confirmModal" ?onClose>
      <ContentView>
        <TitleTextView>{React.string(title)}</TitleTextView>
        {switch description {
        | Some(text) if text !== "" =>
          <DescriptionTextView>{React.string(text)}</DescriptionTextView>
        | Some("") => React.string("")
        | _ => ReactElements.undefined
        }}
      </ContentView>
      <ActionsView>
        <ActionView
          cta=?confirmButtonCta onPress=onConfirm color=?confirmButtonColor testID="confirmBtn"
        />
        {showCancel->Option.getOr(true)
          ? <CancelView cta=?cancelButtonCta />
          : ReactElements.falseNode}
      </ActionsView>
    </OuterView>
}

let \"Outer" = OuterView.make
let \"TitleText" = TitleTextView.make
let \"DescriptionText" = DescriptionTextView.make
let \"Actions" = ActionsView.make
let \"Content" = ContentView.make
let \"Cancel" = CancelView.make
let \"Action" = ActionView.make
let \"Basic" = BasicView.make
