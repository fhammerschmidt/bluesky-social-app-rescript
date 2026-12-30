module Style = NativeStyle
module Ui = RescriptUi

type props = {style?: Style.t}
type activeAction = [#restore | #check]
type dialogProps = {control: DialogTypes.control, defaultChannel: string, onSubmit: string => unit}

// Internal builds can submit any channel known to the update server.
module SwitchChannelDialog = {
  @react.componentWithProps
  let make = ({control, defaultChannel, onSubmit}: dialogProps) => {
    let translate = Lingui.useLingui().translate
    let channel = React.useRef(defaultChannel)
    let onPressApply = _ => {
      let value = channel.current->String.trim
      if value != "" {
        // Native alerts must wait until the closing sheet animation finishes.
        control.close(Some(() => onSubmit(value)))
      }
    }
    <Dialog.OuterView control nativeOptions={{preventExpansion: true}}>
      <Dialog.HandleView />
      <Dialog.ScrollableInnerView
        label={translate(Lingui.msgTag`Switch OTA channel`)}
        style={Ui.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(400.)}))}
      >
        <NativeView style={Style.Array([Ui.gapMd])}>
          <Typography.TextView style={Style.Array([Ui.textXl, Ui.fontBold])}>
            {Lingui.trans(Lingui.msgTag`Switch OTA channel`)}
          </Typography.TextView>
          <NativeView style={Style.Array([Ui.gapSm])}>
            <TextField.LabelComponent nativeID="ota-channel-label">
              {Lingui.trans(Lingui.msgTag`Channel`)}
            </TextField.LabelComponent>
            <TextField.RootComponent>
              <Dialog.InputView
                label={translate(Lingui.msgTag`Channel`)}
                defaultValue=defaultChannel
                onChangeText={value => channel.current = value}
                accessibilityLabelledBy="ota-channel-label"
                autoCapitalize=#none
                autoCorrect=false
                autoComplete=#off
                spellCheck=false
              />
            </TextField.RootComponent>
          </NativeView>
          <Button
            color=#primary
            size=#large
            label={translate(Lingui.msgTag`Apply update from this channel`)}
            onPress=onPressApply
          >
            <Button.Text>{Lingui.trans(Lingui.msgTag`Apply`)}</Button.Text>
          </Button>
        </NativeView>
      </Dialog.ScrollableInnerView>
    </Dialog.OuterView>
  }
}

let channelTextStyle = () => Style.Array([Ui.textSm, Ui.fontBold, Ui.leadingSnug])
let boldChannel = () => <Typography.TextView style={channelTextStyle()} />

// Show the nonstandard deployment to everyone; internal native builds also
// have update-check and switch-channel actions. Development/web builds do not.
@react.componentWithProps
let make = ({?style}: props) => {
  let theme = Ui.useTheme()
  let translate = Lingui.useLingui().translate
  let switchChannelControl = Dialog.useDialogControl()
  let (activeAction, setActiveAction) = ReactState.useOptionalVariantState(
    (None: option<activeAction>),
  )
  let {
    currentChannel,
    defaultChannel,
    isCurrentlyRunningNonStandardChannel,
    isCurrentlyRunningPullRequestDeployment,
    restoreDefaultChannel,
    checkForUpdates,
    tryApplyUpdate,
    pending,
  } = UseOTAUpdates.useApplyPullRequestOTAUpdate()
  let showDevTools = AppEnv.isInternal && AppEnv.isNative
  if AppEnv.isDev || (!isCurrentlyRunningNonStandardChannel && !showDevTools) {
    React.null
  } else {
    <>
      <Admonition.OuterView
        kind={isCurrentlyRunningNonStandardChannel ? #warning : #info}
        style={Style.Array([
          Style.Object(theme.atoms.bg_contrast_25),
          style->Option.getOr(Style.Undefined),
        ])}
      >
        <Admonition.RowView>
          <Admonition.IconView />
          <Admonition.ContentView>
            <NativeView style={Style.Array([Ui.gap2xs])}>
              {if isCurrentlyRunningNonStandardChannel {
                <>
                  <Typography.TextView style={channelTextStyle()}>
                    {Lingui.trans(Lingui.msgTag`Non-standard OTA channel`)}
                  </Typography.TextView>
                  <Admonition.TextView>
                    {
                      let defaultChannel = Some(defaultChannel)
                      Lingui.transWithComponents(
                        Lingui.optionalTextMsgTag`This app is running a deployment of <0>${currentChannel}</0>. Restore the ${defaultChannel} deployment to get back to a standard build.`,
                        dict{"0": boldChannel()},
                      )
                    }
                  </Admonition.TextView>
                </>
              } else {
                <>
                  <Typography.TextView style={channelTextStyle()}>
                    {Lingui.trans(Lingui.msgTag`OTA channel`)}
                  </Typography.TextView>
                  <Admonition.TextView>
                    {Lingui.transWithComponents(
                      Lingui.msgTag`This app is receiving updates from <0>${Text(
                        currentChannel->Option.getOr(defaultChannel),
                      )}</0>.`,
                      dict{"0": boldChannel()},
                    )}
                  </Admonition.TextView>
                </>
              }}
            </NativeView>
            <NativeView style={Style.Array([Ui.flexRow, Ui.flexWrap, Ui.gapSm])}>
              {if isCurrentlyRunningNonStandardChannel {
                <Admonition.ButtonView
                  color=#secondary_inverted
                  label={translate(Lingui.msgTag`Restore the ${Text(defaultChannel)} deployment`)}
                  disabled=pending
                  onPress={_ => {
                    setActiveAction(Some(#restore))
                    restoreDefaultChannel()->ignore
                  }}
                >
                  {ReactElements.RenderChild.node(
                    <>
                      <Button.Text>{Lingui.trans(Lingui.msgTag`Restore default`)}</Button.Text>
                      {pending && activeAction === Some(#restore)
                        ? <Button.Icon icon=Loader.make />
                        : ReactElements.falseNode}
                    </>,
                  )}
                </Admonition.ButtonView>
              } else {
                ReactElements.falseNode
              }}
              {if showDevTools {
                <>
                  <Admonition.ButtonView
                    color=#secondary
                    label={translate(Lingui.msgTag`Check for OTA updates`)}
                    disabled=pending
                    onPress={_ => {
                      setActiveAction(Some(#check))
                      checkForUpdates()->ignore
                    }}
                  >
                    {ReactElements.RenderChild.node(
                      <>
                        <Button.Text>{Lingui.trans(Lingui.msgTag`Check for updates`)}</Button.Text>
                        {pending && activeAction === Some(#check)
                          ? <Button.Icon icon=Loader.make />
                          : ReactElements.falseNode}
                      </>,
                    )}
                  </Admonition.ButtonView>
                  <Admonition.ButtonView
                    color=#secondary
                    label={translate(Lingui.msgTag`Switch OTA channel`)}
                    disabled=pending
                    onPress={_ => DialogTypes.openControl(switchChannelControl)}
                  >
                    {ReactElements.RenderChild.node(
                      <Button.Text>{Lingui.trans(Lingui.msgTag`Switch channel`)}</Button.Text>,
                    )}
                  </Admonition.ButtonView>
                </>
              } else {
                ReactElements.falseNode
              }}
            </NativeView>
          </Admonition.ContentView>
        </Admonition.RowView>
      </Admonition.OuterView>
      {if showDevTools {
        <SwitchChannelDialog
          control=switchChannelControl
          defaultChannel={switch currentChannel {
          | Some(channel)
            if isCurrentlyRunningPullRequestDeployment->Option.getOr(false) &&
              channel != "" => channel
          | _ => "pull-request-"
          }}
          onSubmit={channel => tryApplyUpdate(channel, Nullable.undefined)->ignore}
        />
      } else {
        ReactElements.falseNode
      }}
    </>
  }
}

let \"OTAChannelNotice" = make
