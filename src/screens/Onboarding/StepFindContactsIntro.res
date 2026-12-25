module U = OnboardingContactsUi
module Ui = RescriptUi
module View = Bindings.NativeView
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Button = U.Button
module ButtonText = U.ButtonText

type props = {key?: string}

let \"StepFindContactsIntro" = React.component((_props: props) => {
  let ax = PostUi.useAnalytics()
  let {translate: l} = Lingui.useLingui()
  let {dispatch} = State.useOnboardingInternalState()
  Once.useCallOnce(Some(() => PostUi.metric(ax, "onboarding:contacts:presented", dict{})))(None)
  let {data, isSuccess} = Bindings.ReactQuery.useQuery({
    queryKey: ["contacts-available"],
    queryFn: async () => await Bindings.ExpoContacts.isAvailableAsync(),
  })
  let isAvailable = data->Option.getOr(false)
  <View style={Style.Array([Ui.wFull, Ui.gapSm])}>
    <U.Position />
    <HeroImage />
    <U.Title style={Style.Array([U.mtSm])}>
      {Lingui.trans(Lingui.msg({message: "Bluesky is more fun with friends"}))}
    </U.Title>
    <U.Description>
      {Lingui.transWithComponents(
        Lingui.msg({
          message: "Find your friends on Bluesky by verifying your phone number and matching with your contacts. We protect your information and you control what happens next. <0>Learn more</0>",
        }),
        dict{
          "0": <Ui.InlineLinkText
            to=U.findFriendsAnnouncement
            label={l(
              Lingui.msg({
                message: "Learn more about importing contacts",
                context: "english-only-resource",
              }),
            )}
            style={Style.Array([Ui.textMd, Ui.leadingSnug])}
          >
            {React.null}
          </Ui.InlineLinkText>,
        },
      )}
    </U.Description>
    {if !isAvailable && isSuccess {
      <U.Admonition kind=#error>
        {Lingui.trans(
          Lingui.msg({
            message: "Contact sync is not available on this device, as the app is unable to access your contacts.",
          }),
        )}
      </U.Admonition>
    } else {
      React.null
    }}
    <U.Controls>
      <View style={Style.Array([Ui.gapMd])}>
        <Button
          onPress={() => dispatch(State.Next({}))}
          label={l(Lingui.msgTag`Import contacts`)}
          size=#large
          color=#primary
          disabled={!isAvailable}
        >
          <ButtonText>{Lingui.trans(Lingui.msg({message: "Import contacts"}))}</ButtonText>
        </Button>
        <Button
          onPress={() => dispatch(State.SkipContacts({}))}
          label={l(Lingui.msgTag`Skip`)}
          size=#large
          color=#secondary
        >
          <ButtonText>{Lingui.trans(Lingui.msg({message: "Skip"}))}</ButtonText>
        </Button>
      </View>
    </U.Controls>
  </View>
})

let make = \"StepFindContactsIntro"
