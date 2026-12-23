module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module Lingui = Bindings.Lingui
module V = Bindings.JsValue

type interests = {tags: Nullable.t<array<string>>}
type preferences = {interests: Nullable.t<interests>}
type query = {data: Nullable.t<preferences>}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => query = "usePreferencesQuery"

type nux = {id: string, completed: bool, data: option<unknown>}
type mutation = {mutateAsync: nux => promise<unknown>}
@module("#/state/queries/nuxs") external useSaveNux: unit => mutation = "useSaveNux"

@module("#/state/queries/nuxs") @scope("Nux")
external exploreInterestsCard: string = "ExploreInterestsCard"

module Link = {
  type props = {
    label: string,
    to: string,
    size: [#small],
    variant: [#solid],
    color: [#primary],
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module Button = {
  type props = {
    label: string,
    size: [#small],
    variant: [#ghost],
    color: [#secondary],
    shape: [#round],
    onPress: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Icon = {
  type props = {icon: TEMPLATE.icon, size: [#md]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

let getTags = data => {
  let? Some(data) = data->Nullable.toOption
  let? Some(interests) = data.interests->Nullable.toOption
  interests.tags->Nullable.toOption
}

let \"ExploreInterestsCard" = React.component(() => {
  let t = Ui.useTheme()
  let {translate: l} = Lingui.useLingui()
  let {data: preferences} = usePreferencesQuery()
  let interestsDisplayNames = Interests.useInterestsDisplayNames()
  let {mutateAsync: saveNux} = useSaveNux()
  let trendingPrompt = DraftUi.usePromptControl()
  let (closing, setClosing) = Bindings.ReactState.useBoolState(false)
  let onClose = () => trendingPrompt->BadgeUi.openDialog
  let onConfirmClose = () => {
    setClosing(true)
    // Failed persistence leaves the user free to try again on a later visit.
    saveNux({id: exploreInterestsCard, completed: true, data: None})
    ->Bindings.JsPromise.catchRaw(_ => ())
    ->ignore
  }
  if closing {
    React.null
  } else {
    <>
      <DraftUi.Prompt.Basic
        control=trendingPrompt
        title={l(Lingui.msg({message: "Dismiss interests"}))}
        description={l(
          Lingui.msg({
            message: "You can adjust your interests at any time from \"Content and media\" settings.",
          }),
        )}
        confirmButtonCta={l(Lingui.msg({message: "OK", comment: "Confirm button text."}))}
        onConfirm=onConfirmClose
      />
      <View style={Style.Array([DmRequestListUi.pb2xs])}>
        <View
          style={Style.Array([
            DmStatusUi.pLg,
            SearchResultsUi.borderB,
            Ui.gapMd,
            Style.Object(t.atoms->DraftUi.borderContrastMedium),
          ])}
        >
          <View style={Style.Array([Ui.flexRow, Ui.gapSm, Ui.alignCenter])}>
            {React.jsx(
              SvgIconShapes.\"Shapes_Stroke2_Corner0_Rounded",
              dict{"fill": V.toUnknown(t.atoms.text->Ui.color)},
            )}
            <Ui.Text style={Style.Array([ModuleHeaderUi.textLg, Ui.fontSemiBold])}>
              {Lingui.trans(Lingui.msg({message: "Your interests"}))}
            </Ui.Text>
          </View>
          {switch getTags(preferences) {
          | Some(tags) if tags->Array.length > 0 =>
            <View
              style={Style.Array([
                Ui.flexRow,
                SearchResultsUi.flexWrap,
                Style.Object(dict{"gap": V.toUnknown(6)}),
              ])}
            >
              {tags
              ->Array.map(tag =>
                <View
                  key=tag
                  style={Style.Array([
                    Ui.justifyCenter,
                    Ui.alignCenter,
                    Ui.roundedFull,
                    Style.Object(t.atoms.bg_contrast_25),
                    TopicPickerUi.pxLg,
                    Style.Object(dict{"height": V.toUnknown(32)}),
                  ])}
                >
                  <Ui.Text
                    style={Style.Array([Ui.textSm, Style.Object(t.atoms.text_contrast_high)])}
                  >
                    {interestsDisplayNames->Dict.get(tag)->Option.mapOr(React.null, React.string)}
                  </Ui.Text>
                </View>
              )
              ->React.array}
            </View>
          | _ => React.null
          }}
          <Ui.Text style={Style.Array([Ui.textSm, Ui.leadingSnug])}>
            {Lingui.trans(Lingui.msg({message: "Your interests help us find what you like!"}))}
          </Ui.Text>
          <Link
            label={l(Lingui.msg({message: "Edit interests"}))}
            to="/settings/interests"
            size=#small
            variant=#solid
            color=#primary
            style={Style.Array([Ui.justifyCenter])}
          >
            <LanguagePickerUi.ButtonText>
              {Lingui.trans(Lingui.msg({message: "Edit interests"}))}
            </LanguagePickerUi.ButtonText>
          </Link>
          <Button
            label={l(Lingui.msg({message: "Hide this card"}))}
            size=#small
            variant=#ghost
            color=#secondary
            shape=#round
            onPress=onClose
            style={Style.Array([
              Ui.absolute,
              Style.Object(
                dict{
                  "top": V.toUnknown(DraftUi.ptSm->DraftUi.paddingTop),
                  "right": V.toUnknown(Ui.prSm->DraftUi.paddingRight),
                },
              ),
            ])}
          >
            <Icon icon={SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"} size=#md />
          </Button>
        </View>
      </View>
    </>
  }
})
