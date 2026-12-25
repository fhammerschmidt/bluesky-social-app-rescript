module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Ui = InterestsSettingsUi
module Header = LayoutHeaderUi
module Q = Bindings.ReactQuery
type buttonProps = {interest: Interests.interest}

module InterestButtonComponent = {
  let \"InterestButton" = React.component(({interest}: buttonProps) => {
    let t = RescriptUi.useTheme()
    let names = Interests.useInterestsDisplayNames()
    let ctx = Ui.useItemContext()
    let (hovered, selected, selectedHover, textSelected) = React.useMemo1(
      () => (
        Style.Array([Style.Object(t.atoms.bg_contrast_100)]),
        Style.Array([Style.Object(RescriptUi.bgContrast900(t.atoms))]),
        Style.Array([Style.Object(RescriptUi.bgContrast975(t.atoms))]),
        Style.Array([Style.Object(RescriptUi.textInverted(t.atoms))]),
      ),
      [t],
    )
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.roundedFull,
        RescriptUi.pyMd,
        RescriptUi.pxXl,
        Style.Object(RescriptUi.bgContrast50(t.atoms)),
        ctx.hovered ? hovered : Style.Object(dict{}),
        ctx.focused ? hovered : Style.Object(dict{}),
        ctx.pressed ? hovered : Style.Object(dict{}),
        ctx.selected ? selected : Style.Object(dict{}),
        ctx.selected && (ctx.hovered || ctx.focused || ctx.pressed)
          ? selectedHover
          : Style.Object(dict{}),
      ])}
    >
      <RescriptUi.Text
        selectable=false
        style={Style.Array([
          Style.Object(
            dict{"color": Bindings.JsValue.toUnknown(RescriptUi.contrast900(t.palette))},
          ),
          RescriptUi.fontSemiBold,
          ctx.selected ? textSelected : Style.Object(dict{}),
        ])}
      >
        {names
        ->Dict.get(interest :> string)
        ->Option.map(React.string)
        ->Option.getOr(Bindings.ReactElements.undefined)}
      </RescriptUi.Text>
    </Bindings.NativeView>
  })

  let make = \"InterestButton"
}

let \"InterestButton" = InterestButtonComponent.make

module Inner = {
  type props = {preferences: Ui.preferences, setIsSaving: bool => unit}

  let \"Inner" = React.component(({preferences, setIsSaving}: props) => {
    let {translate: l} = Lingui.useLingui()
    let pdsClient = Ui.usePdsClient()
    let qc = Q.useQueryClient()
    let names = Interests.useInterestsDisplayNames()
    let preselectedInterests = React.useMemo1(
      () => preferences.interests.tags->Nullable.toOption->Option.getOr([]),
      [preferences.interests.tags],
    )
    let (interests, setInterests) = Bindings.ReactState.useStringArrayState(preselectedInterests)
    let saveInterests = React.useMemo5(() =>
      Bindings.Debounce.unary(
        interests => {
          let noEdits =
            interests->Array.length == preselectedInterests->Array.length &&
              preselectedInterests->Array.every(
                pre => interests->Array.find(value => value == pre)->Bindings.JsValue.isTruthy,
              )
          if noEdits {
            Promise.resolve()
          } else {
            Bindings.NativeControl.createAwaitTransformGuard(
              interests => {
                setIsSaving(true)
                interests
              },
              interests =>
                RescriptAtproto.Client.call(
                  pdsClient,
                  Bindings.BskyPreferences.setInterestsPref,
                  {tags: interests},
                ),
              (interests, _) => {
                let updatedAt = RescriptAtproto.Identifiers.currentDatetimeString()
                Q.setQueriesData(
                  qc,
                  {queryKey: Ui.preferencesKey},
                  old => Ui.patch(old, interests, updatedAt),
                )->ignore
                {
                  Bindings.NativeControl.pending: Promise.all([
                    Q.resetQueries(qc, {queryKey: Ui.starterPacksKey()}),
                    Q.resetQueries(qc, {queryKey: Ui.feedsKey()}),
                    Q.resetQueries(qc, {queryKey: Ui.discoverKey({})}),
                    Q.resetQueries(qc, {queryKey: Ui.exploreKey({})}),
                    Q.resetQueries(qc, {queryKey: Ui.seeMoreKey({})}),
                  ]),
                  value: (),
                }
              },
              (_, _) =>
                SettingsUtilityUi.showToast(
                  l(Lingui.msg({message: "Your interests have been updated!", context: "toast"})),
                ),
              (_, _) =>
                Ui.showError(
                  l(Lingui.msg({message: "Failed to save your interests.", context: "toast"})),
                  {kind: #error},
                ),
              _ => setIsSaving(false),
            )(interests)
          }
        },
        1500,
      )
    , (l, pdsClient, setIsSaving, qc, preselectedInterests))
    let onChangeInterests = async interests => {
      setInterests(interests)
      saveInterests(interests)->ignore
    }
    <>
      {interests->Array.length == 0
        ? <Ui.Tip kind=#tip>
            {Lingui.trans(Lingui.msgTag`We recommend selecting at least two interests.`)}
          </Ui.Tip>
        : Bindings.ReactElements.falseNode}
      <Ui.Group
        values=interests
        onChange=onChangeInterests
        label={l(Lingui.msgTag`Select your interests from the options below`)}
      >
        <Bindings.NativeView
          style={Style.Array([RescriptUi.flexRow, RescriptUi.flexWrap, RescriptUi.gapSm])}
        >
          {Interests.interests
          ->Array.map(interest =>
            switch names->Dict.get(interest :> string) {
            | Some(name) if Bindings.JsValue.isTruthy(name) =>
              <Ui.GroupItem key={interest :> string} name=interest label=name>
                <InterestButtonComponent interest />
              </Ui.GroupItem>
            | _ => React.null
            }
          )
          ->React.array}
        </Bindings.NativeView>
      </Ui.Group>
    </>
  })

  let make = \"Inner"
}

@react.component
let make = () => {
  let t = RescriptUi.useTheme()
  let gutters = Ui.useGutters([#base])
  let {data: preferences} = Ui.usePreferencesQuery()
  let (isSaving, setIsSaving) = Bindings.ReactState.useBoolState(false)
  <Header.Screen>
    <Header.Outer>
      <Header.BackButton />
      <Header.Content>
        <Header.TitleText>{Lingui.trans(Lingui.msgTag`Your interests`)}</Header.TitleText>
      </Header.Content>
      <Header.Slot>{isSaving ? <Ui.Loader /> : Bindings.ReactElements.falseNode}</Header.Slot>
    </Header.Outer>
    <SettingsScreenUi.Content>
      <Bindings.NativeView style={Style.Array([gutters, RescriptUi.gapLg])}>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.textSm,
            RescriptUi.leadingSnug,
            Style.Object(t.atoms.text_contrast_medium),
          ])}
        >
          {Lingui.trans(
            Lingui.msgTag`Your selected interests help us serve you content you care about.`,
          )}
        </RescriptUi.Text>
        <Ui.Divider />
        {switch preferences {
        | Nullable.Value(preferences) if Bindings.JsValue.isTruthy(preferences) =>
          <Inner preferences setIsSaving />
        | _ =>
          <Bindings.NativeView
            style={Style.Array([RescriptUi.flexRow, RescriptUi.justifyCenter, RescriptUi.pLg])}
          >
            <Ui.Loader size=#xl />
          </Bindings.NativeView>
        }}
      </Bindings.NativeView>
    </SettingsScreenUi.Content>
  </Header.Screen>
}

let \"InterestsSettingsScreen" = make
