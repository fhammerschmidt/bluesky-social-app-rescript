module Style = NativeStyle
module Ui = RescriptUi

type props = {control: DialogTypes.control}
type logDetails = {safeMessage: unknown}

module Form = {
  @react.component
  let make = () => {
    let {translate} = Lingui.useLingui()
    let control = Dialog.useDialogContext()
    let {currentAccount} = SessionContexts.useSession()
    let (title, setTitle) = ReactState.useStringState("")
    let (description, setDescription) = ReactState.useStringState("")
    let {mutate: onSubmit, isPending} = ReactQuery.useMutationCallbacks({
      mutationFn: async () => {
        SendErrorReport.sendErrorReport({
          title,
          description,
          handle: currentAccount->Option.map(account => account.handle)->Option.getOr(""),
        })
      },
      onSuccess: () =>
        control.close(
          Some(() => Toast.show(React.string(translate(Lingui.msgTag`Report sent`)), None)),
        ),
      onError: error => {
        Logger.logger.error(
          LoggerTypes.Text("Error sending user report"),
          Some(({safeMessage: error}: logDetails)),
        )
        Toast.showText(translate(Lingui.msgTag`Failed to send report`), {kind: #error})
      },
    })
    let canSubmit = title->String.trim->String.length > 0 && !isPending
    <Dialog.ScrollableInnerView
      label={translate(Lingui.msgTag`Send error report`)}
      style=?{Style.optionalProp(Ui.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(420)})))}
    >
      <NativeView style={Style.Array([Ui.gapLg])}>
        <Ui.Text style={Style.Array([Ui.text2xl, Ui.fontSemiBold])}>
          {React.string(translate(Lingui.msgTag`Send error report`))}
        </Ui.Text>
        <NativeView style={Style.Array([Ui.gapMd])}>
          <NativeView>
            <TextField.LabelComponent>
              {React.string(translate(Lingui.msgTag`Title`))}
            </TextField.LabelComponent>
            <TextField.RootComponent>
              <TextField.InputView
                label={translate(Lingui.msgTag`Title (100 characters max)`)}
                value=title
                onChangeText={value => setTitle(String.slice(value, ~start=0, ~end=100))}
              />
            </TextField.RootComponent>
          </NativeView>
          <NativeView>
            <TextField.LabelComponent>
              {React.string(translate(Lingui.msgTag`Description`))}
            </TextField.LabelComponent>
            <TextField.InputView
              multiline=true
              numberOfLines=8.
              label={translate(Lingui.msgTag`Description (1000 characters max)`)}
              value=description
              onChangeText={value => setDescription(String.slice(value, ~start=0, ~end=1000))}
            />
          </NativeView>
        </NativeView>
        <NativeView style={Style.Array([Ui.gapSm])}>
          <Button
            label={translate(Lingui.msgTag`Submit`)}
            size=#large
            color=#primary
            disabled={!canSubmit}
            onPress={_ => onSubmit()}
          >
            <Button.Text>{React.string(translate(Lingui.msgTag`Submit`))}</Button.Text>
          </Button>
          <Button
            label={translate(Lingui.msgTag`Cancel`)}
            size=#large
            color=#secondary
            onPress={_ => control.close(None)}
          >
            <Button.Text>{React.string(translate(Lingui.msgTag`Cancel`))}</Button.Text>
          </Button>
        </NativeView>
      </NativeView>
    </Dialog.ScrollableInnerView>
  }
}

@react.componentWithProps
let make = ({control}: props) =>
  <Dialog.OuterView control>
    <Dialog.HandleView />
    <Form />
    <Dialog.CloseView />
  </Dialog.OuterView>

let \"SendErrorReportDialog" = make
