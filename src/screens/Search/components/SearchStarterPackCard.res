module U = SearchStarterPackUi
module Shared = StarterPackCardUi
module Pack = RescriptAtproto.StarterPackView
module Profile = ProfileModeration
module View = NativeView
module Ui = RescriptUi
module Style = NativeStyle
module V = JsValue
module Lingui = Bindings.Lingui

type stackProps = {profiles: array<Profile.view>, numPending: float, total: Nullable.t<float>}
type avatarItem = Pending(int) | Profile({profile: Profile.view, moderation: Profile.decision})
let percentage = value => Float.toString(value) ++ "%"

let \"AvatarStack" = React.component((props: stackProps) => {
  let {profiles, numPending, total} = props
  let t = Ui.useTheme()
  let {gtPhone} = DraftUi.useBreakpoints()
  let moderationOpts = PostUi.useModerationOpts()
  let computedTotal = total->Nullable.toOption->Option.getOr(numPending) -. numPending
  let circlesCount = numPending +. 1.
  let widthPerc = 100. /. circlesCount
  let (size, setSize) = ReactState.useNullFloatState(Null.null)
  let items = switch moderationOpts {
  | Nullable.Value(opts) if !(V.isTruthy(numPending) && profiles->Array.length === 0) =>
    profiles->Array.map(profile => Profile({profile, moderation: Profile.moderate(profile, opts)}))
  | _ => JsArray.fromLength({length: numPending})->Array.mapWithIndex((_, index) => Pending(index))
  }
  <View
    style={Style.Array([
      Ui.wFull,
      Ui.flexRow,
      Ui.alignCenter,
      Ui.relative,
      Style.Object(dict{"width": V.toUnknown(percentage(100. -. widthPerc *. 0.2))}),
    ])}
  >
    {items
    ->Array.mapWithIndex((item, index) => {
      let key = switch item {
      | Pending(index) => Int.toString(index)
      | Profile({profile}) => Profile.did(profile)
      }
      <View
        key
        style={Style.Array([
          Style.Object(
            dict{"width": V.toUnknown(percentage(widthPerc)), "zIndex": V.toUnknown(100 - index)},
          ),
        ])}
      >
        <View style={Style.Array([Ui.relative, Style.Object(dict{"width": V.toUnknown("120%")})])}>
          <View.LayoutWithStyle
            onLayout={e => setSize(Null.make(e.nativeEvent["layout"].width))}
            style={Style.Array([
              Ui.roundedFull,
              Style.Object(t.atoms.bg_contrast_25),
              Style.Object(dict{"paddingTop": V.toUnknown("100%")}),
            ])}
          >
            {switch (size, item) {
            | (Null.Value(size), Profile({profile, moderation})) if V.isTruthy(size) =>
              <U.Avatar
                size
                avatar={Profile.avatar(profile)}
                kind={Profile.associated(profile)->Option.mapOr(
                  false,
                  associated => V.isTruthy(associated.labeler),
                )
                  ? #labeler
                  : #user}
                moderation={Profile.ui(moderation, "avatar")}
                style={Style.Array([Ui.absolute, SearchInputUi.inset0])}
              />
            | _ => <U.MediaInsetBorder style={Style.Array([Ui.roundedFull])} />
            }}
          </View.LayoutWithStyle>
        </View>
      </View>
    })
    ->React.array}
    <View
      style={Style.Array([
        Style.Object(dict{"width": V.toUnknown(percentage(widthPerc)), "zIndex": V.toUnknown(1)}),
      ])}
    >
      <View style={Style.Array([Ui.relative, Style.Object(dict{"width": V.toUnknown("120%")})])}>
        <View style={Style.Array([Style.Object(dict{"paddingTop": V.toUnknown("100%")})])}>
          <View
            style={Style.Array([
              Ui.absolute,
              SearchInputUi.inset0,
              Ui.roundedFull,
              Ui.alignCenter,
              Ui.justifyCenter,
              Style.Object(
                dict{"backgroundColor": V.toUnknown(t.atoms->U.textContrastLowColor->Ui.color)},
              ),
            ])}
          >
            {computedTotal > 0.
              ? <Ui.Text
                  style={Style.Array([
                    gtPhone ? Ui.textMd : Ui.textXs,
                    Ui.fontSemiBold,
                    Ui.leadingSnug,
                    Style.Object(dict{"color": V.toUnknown("white")}),
                  ])}
                >
                  {Lingui.trans(
                    Lingui.msg({
                      message: Lingui.macroTemplate`+${Lingui.Number(computedTotal)}`,
                      comment: "Indicates the number of additional profiles are in the Starter Pack e.g. +12",
                    }),
                  )}
                </Ui.Text>
              : React.jsx(
                  SvgIconPlus.\"PlusSmall_Stroke2_Corner0_Rounded",
                  dict{"fill": V.toUnknown("white")},
                )}
          </View>
        </View>
      </View>
    </View>
  </View>
})

module Avatars = {
  let make = \"AvatarStack"
}

type cardProps = {view: Shared.pack, onPress: Nullable.t<unit => unit>}

let \"StarterPackCard" = React.component((props: cardProps) => {
  let {view, onPress} = props
  let t = Ui.useTheme()
  let {translate: l} = Lingui.useLingui()
  let {currentAccount} = Shared.useSession()
  let {gtPhone} = DraftUi.useBreakpoints()
  let link = StarterPackCard.useStarterPackLink({view: view})
  let openPack = U.useLink({
    to: link.to,
    displayText: link.label,
    onPress: () => {
      link.precache()
      onPress->Nullable.toOption->Option.forEach(invoke => invoke())
    },
  })
  let record = Pack.record(view)
  let isOwnStarterPack =
    Pack.optionalCreator(view)->Nullable.toOption->Option.map(Profile.did) ===
      currentAccount->Nullable.toOption->Option.map(account => account.did)
  switch LexiconBindings.asType(LexiconBindings.starterPack, record) {
  | Nullable.Value(record) =>
    let profileCount = gtPhone ? 11 : 8
    let profiles =
      Pack.listItemsSample(view)
      ->Nullable.toOption
      ->Option.mapOr([], items =>
        items->Array.slice(~start=0, ~end=profileCount)->Array.map(item => item.subject)
      )
    <U.Link
      to=link.to
      label=link.label
      onHoverIn=link.precache
      onPress={() => {
        link.precache()
        onPress->Nullable.toOption->Option.forEach(invoke => invoke())
      }}
    >
      {state => <>
        <ConversationSettingsUi.SubtleHover hover={state.hovered || state.pressed} />
        <View
          style={Style.Array([
            Ui.wFull,
            DmStatusUi.pLg,
            Ui.gapMd,
            Ui.border,
            Shared.roundedSm,
            Ui.overflowHidden,
            Style.Object(t.atoms.border_contrast_low),
          ])}
        >
          <Avatars
            profiles
            numPending={profileCount->Int.toFloat}
            total={Pack.list(view)
            ->Nullable.toOption
            ->Option.flatMap(list => list.listItemCount->Nullable.toOption)
            ->Nullable.fromOption}
          />
          <View
            style={Style.Array([
              Ui.wFull,
              Ui.flexRow,
              Shared.alignStart,
              Ui.gapLg,
              Ui.web(
                Style.Object(
                  dict{"position": V.toUnknown("static"), "zIndex": V.toUnknown("unset")},
                ),
              ),
            ])}
          >
            <View style={Style.Array([Ui.flex1])}>
              <Ui.Text
                emoji=true
                style={Style.Array([Ui.textMd, Ui.fontSemiBold, Ui.leadingSnug])}
                numberOfLines=1.
              >
                {React.string(record.name)}
              </Ui.Text>
              <Ui.Text
                emoji=true
                style={Style.Array([
                  Ui.textSm,
                  Ui.leadingSnug,
                  Style.Object(t.atoms.text_contrast_medium),
                ])}
                numberOfLines=1.
              >
                {React.string(
                  isOwnStarterPack
                    ? l(Lingui.msg({message: "By you"}))
                    : l(
                        Lingui.msgTag`By ${Lingui.Text(
                          Handles.sanitizeHandle(
                            view->Pack.creator->Profile.handle,
                            Some("@"),
                            None,
                          ),
                        )}`,
                      ),
                )}
              </Ui.Text>
            </View>
            <U.OpenButton
              label=link.label
              onHoverIn=link.precache
              onPress={event => {
                event->Ui.stopPropagation
                openPack.onPress(event)
              }}
              variant=#solid
              color=#secondary
              size=#small
              style={Style.Array([U.z50])}
            >
              <LanguagePickerUi.ButtonText>
                {Lingui.trans(Lingui.msg({message: "Open pack"}))}
              </LanguagePickerUi.ButtonText>
            </U.OpenButton>
          </View>
        </View>
      </>}
    </U.Link>
  | _ => React.null
  }
})

type skeletonProps = {}

let \"StarterPackCardSkeleton" = React.component((_: skeletonProps) => {
  let t = Ui.useTheme()
  let {gtPhone} = DraftUi.useBreakpoints()
  let profileCount = gtPhone ? 11. : 8.
  <View
    style={Style.Array([
      Ui.wFull,
      DmStatusUi.pLg,
      Ui.gapMd,
      Ui.border,
      Shared.roundedSm,
      Ui.overflowHidden,
      Style.Object(t.atoms.border_contrast_low),
    ])}
  >
    <Avatars profiles=[] numPending=profileCount total=Nullable.undefined />
    <View
      style={Style.Array([
        Ui.wFull,
        Ui.flexRow,
        Shared.alignStart,
        Ui.gapLg,
        Ui.web(
          Style.Object(dict{"position": V.toUnknown("static"), "zIndex": V.toUnknown("unset")}),
        ),
      ])}
    >
      <View style={Style.Array([Ui.flex1, Ui.gapXs])}>
        <ExploreTrendingUi.Placeholder width=180. height=18. />
        <ExploreTrendingUi.Placeholder width=120. height=14. />
      </View>
      <ExploreTrendingUi.Placeholder width=100. height=33. />
    </View>
  </View>
})

let make = \"StarterPackCard"

module Skeleton = {
  let make = \"StarterPackCardSkeleton"
}
