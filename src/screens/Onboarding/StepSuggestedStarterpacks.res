module U = OnboardingContactsUi
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module Lingui = Bindings.Lingui
module View = Bindings.NativeView
module Pack = RescriptAtproto.StarterPackView
module Profile = Bindings.ProfileModeration
module Loader = AddMembersFlowUi.Loader
module ButtonText = BadgeUi.ButtonText

module Card = {
  type props = {view: Pack.t<Profile.view>, recId: option<string>, position: int}

  @module("#/screens/Onboarding/StepSuggestedStarterpacks/StarterPackCard")
  external make: React.component<props> = "StarterPackCard"
}

type packs = {starterPacks: array<Pack.t<Profile.view>>, recId: option<string>}
type queryOptions = {enabled: bool, overrideInterests: array<string>}

type query = {
  data: Nullable.t<packs>,
  isLoading: bool,
  isError: bool,
  isRefetching: bool,
  refetch: unit => promise<unknown>,
}

@module("#/state/queries/useOnboardingSuggestedStarterPacksQuery")
external useQuery: queryOptions => query = "useOnboardingSuggestedStarterPacksQuery"

type breakpoints = {gtMobile: bool}
@module("#/alf") external useBreakpoints: unit => breakpoints = "useBreakpoints"
@module("#/alf") @scope("atoms") external pxXl: Style.t = "px_xl"
@module("#/alf") @scope("atoms") external pt5xl: Style.t = "pt_5xl"
@module("#/alf") @scope("atoms") external alignStart: Style.t = "align_start"

module Title = {
  type props = {children: React.element}

  @module("#/screens/Onboarding/Layout")
  external make: React.component<props> = "OnboardingTitleText"
}

module Button = {
  type props = {
    disabled?: bool,
    color: [#secondary | #primary],
    size: [#large],
    label: string,
    onPress: unit => unknown,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = InterestTabsUi.ButtonIcon

type props = {key?: string}

let make = React.component((_props: props) => {
  let {translate: l} = Lingui.useLingui()
  let {gtMobile} = useBreakpoints()
  let moderationOpts = PostUi.useModerationOpts()
  let {state, dispatch} = State.useOnboardingInternalState()
  let {data, isLoading, isError, isRefetching, refetch} = useQuery({
    enabled: true,
    overrideInterests: state.interestsStepResults.selectedInterests,
  })
  <View style={Style.Array([alignStart, Ui.gapSm])} testID="onboardingInterests">
    <U.Position />
    <Title>
      {Lingui.trans(
        Lingui.msg({
          message: "Find people to follow",
          comment: "Starter Packs suggested to the user for them to follow",
        }),
      )}
    </Title>
    <View style={Style.Array([Ui.overflowHidden, Ui.flex1, Ui.justifyStart, Ui.wFull, U.mtSm])}>
      {if isLoading || !V.isTruthy(moderationOpts) {
        <View
          style={Style.Array([
            Ui.flex1,
            Ui.alignCenter,
            Ui.justifyCenter,
            Style.Object(dict{"minHeight": V.toUnknown(400)}),
          ])}
        >
          <Loader size=#xl />
        </View>
      } else if isError {
        <View style={Style.Array([Ui.flex1, pxXl, pt5xl])}>
          <U.Admonition kind=#error>
            {Lingui.trans(
              Lingui.msg({message: "An error occurred while fetching suggested accounts."}),
            )}
          </U.Admonition>
        </View>
      } else {
        <View style={Style.Array([Ui.flex1])}>
          {switch data {
          | Nullable.Value(data) =>
            React.array(
              data.starterPacks->Array.mapWithIndex((starterPack, position) =>
                <View style={Style.Array([Ui.pbLg])} key={Pack.uri(starterPack)}>
                  <Card view=starterPack recId=data.recId position />
                </View>
              ),
            )
          | _ => React.null
          }}
        </View>
      }}
    </View>
    <U.Controls>
      {if isError {
        <View style={Style.Array([Ui.gapMd, gtMobile ? Ui.flexRow : Ui.flexCol])}>
          <Button
            disabled=isRefetching
            color=#secondary
            size=#large
            label={l(Lingui.msgTag`Retry`)}
            onPress={() => V.toUnknown(refetch())}
          >
            <ButtonText>{Lingui.trans(Lingui.msg({message: "Retry"}))}</ButtonText>
            <ButtonIcon
              icon=SvgIconArrowRotate.\"ArrowRotateCounterClockwise_Stroke2_Corner0_Rounded"
            />
          </Button>
          <Button
            color=#secondary
            size=#large
            label={l(Lingui.msgTag`Skip to next step`)}
            onPress={() => {
              dispatch(State.Next({}))
              V.toUnknown()
            }}
          >
            <ButtonText>{Lingui.trans(Lingui.msg({message: "Skip"}))}</ButtonText>
          </Button>
        </View>
      } else {
        <View style={Style.Array([Ui.gapMd, gtMobile ? Ui.flexRow : Ui.flexCol])}>
          <Button
            color=#primary
            size=#large
            label={l(Lingui.msgTag`Continue to next step`)}
            onPress={() => {
              dispatch(State.Next({}))
              V.toUnknown()
            }}
          >
            <ButtonText>{Lingui.trans(Lingui.msg({message: "Continue"}))}</ButtonText>
          </Button>
        </View>
      }}
    </U.Controls>
  </View>
})

let \"StepSuggestedStarterpacks" = make
