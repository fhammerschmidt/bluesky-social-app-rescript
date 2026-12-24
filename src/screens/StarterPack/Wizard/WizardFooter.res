module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Lingui = Bindings.Lingui
module Profile = Bindings.ProfileModeration
module Feed = RescriptAtproto.FeedView

// Reuse the same display-name sanitation and UTF-16 limit as the original.
let limitedName = name => Helpers.enforceLen(Nullable.make(name), 28., Some(true), None)

let profileName = profile =>
  switch Profile.displayName(profile) {
  | Some(name) if typeof(name) == #string =>
    limitedName(DisplayNames.sanitizeDisplayName(name, Nullable.undefined))
  | _ if typeof(Profile.handle(profile)) == #string =>
    limitedName(Handles.sanitizeHandle(Profile.handle(profile), None, None))
  | _ => ""
  }

@get external feedHandle: Feed.t => Nullable.t<string> = "handle"

let feedName = feed =>
  if typeof(Feed.displayName(feed)) == #string {
    limitedName(DisplayNames.sanitizeDisplayName(Feed.displayName(feed), Nullable.undefined))
  } else {
    switch feedHandle(feed) {
    | Nullable.Value(handle) if typeof(handle) == #string =>
      limitedName(Handles.sanitizeHandle(handle, None, None))
    | _ => ""
    }
  }

let profileNameAt = (items, index) => items->Array.getUnsafe(index)->profileName
let feedNameAt = (items, index) => items->Array.getUnsafe(index)->feedName
let texts = Style.Array([Ui.textMd])

let bold = (~emoji=false, ()) =>
  <Ui.Text style={Style.Array([Ui.fontSemiBold, texts])} emoji=?{emoji ? Some(true) : None}>
    {React.null}
  </Ui.Text>

let space = () => <StarterPackWizardUi.PlainText>{React.null}</StarterPackWizardUi.PlainText>
let centered = Style.Array([Ui.textCenter, texts])

let profileSummary = (items, accountDid) =>
  <Ui.Text style=centered>
    {
      let length = items->Array.length
      if length < 2 {
        if accountDid == Some(Profile.did(items->Array.getUnsafe(0))) {
          Lingui.trans(
            Lingui.msgTag`It's just you right now! Add more people to your starter pack by searching above.`,
          )
        } else {
          Lingui.transWithComponents(
            Lingui.msg({
              message: Lingui.macroTemplate`It's just <0>${Lingui.Text(
                profileNameAt(items, 0),
              )} </0>right now! Add more people to your Starter Pack by searching above.`,
            }),
            dict{"0": bold(~emoji=true, ())},
          )
        }
      } else if length == 2 {
        if accountDid == Some(Profile.did(items->Array.getUnsafe(0))) {
          Lingui.transWithComponents(
            Lingui.msg({
              message: Lingui.macroTemplate`<0>You</0> and<1> </1><2>${Lingui.Text(
                profileNameAt(items, 1),
              )} </2>are included in your Starter Pack`,
            }),
            dict{"0": bold(), "1": space(), "2": bold(~emoji=true, ())},
          )
        } else {
          Lingui.transWithComponents(
            Lingui.msg({
              message: Lingui.macroTemplate`<0>${Lingui.Text(
                profileNameAt(items, 0),
              )}</0> and<1> </1><2>${Lingui.Text(
                profileNameAt(items, 1),
              )} </2>are included in your Starter Pack`,
            }),
            dict{"0": bold(), "1": space(), "2": bold(~emoji=true, ())},
          )
        }
      } else {
        Lingui.transWithComponents(
          Lingui.msg({
            context: "profiles",
            message: Lingui.macroTemplate`<0>${Lingui.Text(
              profileNameAt(items, 1),
            )}, </0><1>${Lingui.Text(profileNameAt(items, 2))}, </1>and ${Lingui.Text(
              Lingui.pluralText(Int.toFloat(length - 2), {one: "# other", other: "# others"}),
            )} are included in your Starter Pack`,
          }),
          dict{"0": bold(~emoji=true, ()), "1": bold(~emoji=true, ())},
        )
      }
    }
  </Ui.Text>

let feedSummary = items =>
  if items->Array.length == 0 {
    <Bindings.NativeView style={Style.Array([Ui.gapSm])}>
      <Ui.Text style={Style.Array([Ui.fontSemiBold, Ui.textCenter, texts])}>
        {Lingui.trans(Lingui.msgTag`Add some feeds to your Starter Pack!`)}
      </Ui.Text>
      <Ui.Text style=centered>
        {Lingui.trans(Lingui.msgTag`Search for feeds that you want to suggest to others.`)}
      </Ui.Text>
    </Bindings.NativeView>
  } else {
    <Ui.Text style=centered>
      {switch items->Array.length {
      | 1 =>
        Lingui.transWithComponents(
          Lingui.msg({
            message: Lingui.macroTemplate`<0>${Lingui.Text(
              feedNameAt(items, 0),
            )}</0> is included in your Starter Pack`,
          }),
          dict{"0": bold(~emoji=true, ())},
        )
      | 2 =>
        Lingui.transWithComponents(
          Lingui.msg({
            message: Lingui.macroTemplate`<0>${Lingui.Text(
              feedNameAt(items, 0),
            )}</0> and<1> </1><2>${Lingui.Text(
              feedNameAt(items, 1),
            )} </2>are included in your Starter Pack`,
          }),
          dict{"0": bold(~emoji=true, ()), "1": space(), "2": bold(~emoji=true, ())},
        )
      | length =>
        Lingui.transWithComponents(
          Lingui.msg({
            context: "feeds",
            message: Lingui.macroTemplate`<0>${Lingui.Text(
              feedNameAt(items, 0),
            )}, </0><1>${Lingui.Text(feedNameAt(items, 1))}, </1>and ${Lingui.Text(
              Lingui.pluralText(Int.toFloat(length - 2), {one: "# other", other: "# others"}),
            )} are included in your Starter Pack`,
          }),
          dict{"0": bold(~emoji=true, ()), "1": bold(~emoji=true, ())},
        )
      }}
    </Ui.Text>
  }

let avatarStrip = (items, avatar, kind, color) =>
  items
  ->Array.slice(~start=0, ~end=6)
  ->Array.mapWithIndex((item, index) =>
    <Bindings.NativeView
      key={Int.toString(index)}
      style={Style.Array([
        Ui.roundedFull,
        Style.Object(
          dict{
            "borderWidth": Bindings.JsValue.toUnknown(0.5),
            "borderColor": Bindings.JsValue.toUnknown(color),
          },
        ),
        kind == #user
          ? Style.Object(
              dict{
                "zIndex": Bindings.JsValue.toUnknown(1 - index),
                "marginLeft": Bindings.JsValue.toUnknown(index > 0 ? -8 : 0),
              },
            )
          : Style.Object(dict{"marginRight": Bindings.JsValue.toUnknown(4)}),
      ])}
    >
      <StarterPackWizardUi.FooterAvatar avatar={avatar(item)} size=32. kind />
    </Bindings.NativeView>
  )
  ->React.array

type props = {onNext: unit => unit, nextBtnText: string}

let \"Footer" = React.component(({onNext, nextBtnText}: props) => {
  let t = Ui.useTheme()
  let (state, _) = StarterPackWizardState.useWizardState()
  let {bottom: bottomInset} = Bindings.NativeSafeArea.useInsets()
  let {currentAccount} = ListQueryContext.useSession()
  let accountDid = currentAccount->Nullable.toOption->Option.map(account => account.did)
  let isProfiles = state.currentStep == #Profiles
  let length = isProfiles ? Array.length(state.profiles) : Array.length(state.feeds)
  let minimum = isProfiles ? 8 : 0
  let native = StarterPackWizardUi.isNative
  <Bindings.NativeView
    style={Style.Array([
      Ui.borderT,
      Ui.alignCenter,
      Ui.pxLg,
      Ui.ptXl,
      Ui.gapMd,
      Style.Object(t.atoms.bg),
      Style.Object(t.atoms.border_contrast_medium),
      Style.Object(
        dict{"paddingBottom": Bindings.JsValue.toUnknown(Ui.paddingBottom(Ui.pbLg) + bottomInset)},
      ),
      native
        ? Style.Array([
            Ui.borderL,
            Ui.borderR,
            Style.Object(Ui.shadowMd(t.atoms)),
            Style.Object(
              dict{
                "borderTopLeftRadius": Bindings.JsValue.toUnknown(14),
                "borderTopRightRadius": Bindings.JsValue.toUnknown(14),
              },
            ),
          ])
        : Style.False,
    ])}
  >
    {length > minimum
      ? <Bindings.NativeView
          style={Style.Array([
            Ui.absolute,
            Style.Object(
              dict{"right": Bindings.JsValue.toUnknown(14), "top": Bindings.JsValue.toUnknown(31)},
            ),
          ])}
        >
          <Ui.Text style={Style.Array([Ui.fontSemiBold])}>
            {React.int(length)}
            {React.string("/")}
            {React.float(isProfiles ? state.profileLimit : 3.)}
          </Ui.Text>
        </Bindings.NativeView>
      : React.null}
    <Bindings.NativeView style={Style.Array([Ui.flexRow])}>
      {isProfiles
        ? avatarStrip(state.profiles, Profile.avatar, #user, Ui.backgroundColor(t.atoms.bg))
        : avatarStrip(state.feeds, Feed.avatar, #algo, Ui.backgroundColor(t.atoms.bg))}
    </Bindings.NativeView>
    {switch state.currentStep {
    | #Profiles => profileSummary(state.profiles, accountDid)
    | #Feeds => feedSummary(state.feeds)
    | #Details => React.null
    }}
    <Bindings.NativeView
      style={Style.Array([Ui.wFull, Ui.alignCenter, Ui.gap2xl, native ? Ui.mtSm : Ui.mtMd])}
    >
      {isProfiles && length < 8
        ? <Ui.Text
            style={Style.Array([
              Ui.fontSemiBold,
              texts,
              Style.Object(t.atoms.text_contrast_medium),
            ])}
          >
            {Lingui.trans(
              Lingui.msg({
                message: Lingui.pluralText(
                  Int.toFloat(8 - length),
                  {one: "Add # more to continue", other: "Add # more to continue"},
                ),
              }),
            )}
          </Ui.Text>
        : React.null}
      <StarterPackWizardUi.FooterButton
        label=nextBtnText
        style={Style.Array([Ui.wFull, Ui.pyMd, Ui.px2xl])}
        color=#primary
        size=#large
        onPress=onNext
        disabled={!state.canNext || state.processing || (isProfiles && length < 8)}
      >
        <BadgeUi.ButtonText>{React.string(nextBtnText)}</BadgeUi.ButtonText>
        {state.processing
          ? <StarterPackWizardUi.LoaderIcon icon=StarterPackWizardUi.loaderIcon />
          : React.null}
      </StarterPackWizardUi.FooterButton>
    </Bindings.NativeView>
  </Bindings.NativeView>
})

let make = \"Footer"
