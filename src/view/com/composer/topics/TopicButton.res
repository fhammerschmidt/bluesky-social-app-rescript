module U = TopicPickerUi
module Ui = RescriptUi
module Style = NativeStyle
module V = JsValue
module View = NativeView
module T = RecentTopics

let arrow = SvgIconArrow.\"ArrowCornerDownRight_Stroke2_Corner3_Rounded"
let plus = SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded"

let icon = (~component: TEMPLATE.icon, ~size, ~style) =>
  React.jsx(
    component,
    dict{
      "aria-hidden": V.toUnknown(true),
      "size": V.toUnknown(size),
      "style": V.toUnknown(style),
    },
  )

module TopicSectionHeading = {
  @react.component
  let make = (~icon as headingIcon, ~label, ~separated=false) => {
    let t = Ui.useTheme()
    <View
      style={Style.Array([
        Ui.flexRow,
        Ui.alignCenter,
        Ui.gap2xs,
        U.pxLg,
        Ui.pySm,
        separated ? Ui.mtMd : Style.False,
        U.borderB,
        Style.Object(t.atoms.border_contrast_low),
      ])}
    >
      {icon(~component=headingIcon, ~size=#xs, ~style=Style.Object(t.atoms.text_contrast_high))}
      <Ui.Text
        emoji=true
        style={Style.Array([Ui.textXs, Style.Object(t.atoms.text_contrast_high)])}
        numberOfLines=1.
      >
        {React.string(label)}
      </Ui.Text>
    </View>
  }
}

module TopicRow = {
  @react.component
  let make = (~value, ~detail=?, ~icon as rowIcon=?, ~onPress) => {
    let t = Ui.useTheme()
    let l = Lingui.useLingui().translate
    <U.Pressable
      accessibilityRole=#button
      accessibilityLabel={switch detail {
      | Some(detail) if V.isTruthy(detail) =>
        l(Lingui.msgTag`${Lingui.Text(value)}, ${Lingui.Text(detail)}`)
      | _ => value
      }}
      accessibilityHint=None
      style={interaction => Style.Array([
        Ui.flexCol,
        U.alignStart,
        Ui.gap2xs,
        U.pxLg,
        U.pyMd,
        U.borderB,
        Style.Object(t.atoms.border_contrast_low),
        Style.Object(
          interaction.pressed || interaction.hovered ? t.atoms->U.bgContrast50 : t.atoms.bg,
        ),
      ])}
      onPress
    >
      <Ui.Text emoji=true style={Style.Array([Ui.textMd, Ui.fontMedium])} numberOfLines=1.>
        {React.string(value)}
      </Ui.Text>
      {switch detail {
      | Some(detail) if V.isTruthy(detail) =>
        <View style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gap2xs])}>
          {switch rowIcon {
          | Some(component) =>
            icon(~component, ~size=#"2xs", ~style=Style.Object(t.atoms->U.textContrastLow))
          | None => React.null
          }}
          <Ui.Text
            style={Style.Array([
              Ui.flexShrink,
              Ui.textXs,
              Style.Object(t.atoms->U.textContrastLow),
            ])}
            numberOfLines=1.
          >
            {React.string(detail)}
          </Ui.Text>
        </View>
      | _ => React.null
      }}
    </U.Pressable>
  }
}

module RecentTopicRow = {
  @react.component
  let make = (~value, ~formatPostCount, ~onSelect) => {
    let topic = T.useRecentTopic(value)
    let displayValue = topic->Option.mapOr(value, topic => topic.SearchTopics.value)
    <TopicRow
      value=displayValue
      detail=?{topic->Option.map(formatPostCount)}
      onPress={() => onSelect(displayValue)}
    />
  }
}

module TopicPicker = {
  @react.component
  let make = (~did, ~value=?, ~onSelect) => {
    let t = Ui.useTheme()
    let {translate: l, i18n} = Lingui.useLingui()
    let (input, setInput) = U.useStringState("")
    let (recentTopics, _) = React.useState(() => T.getRecentTopics(did))
    let hasRecentTopics = recentTopics->Array.length > 0
    let q = input->String.trim
    let debounced = U.useDebouncedValue(q, 250.)
    let validLength = q == "" || U.matches({value: q})
    let waiting = q != "" && q != debounced
    let {data, isPending, isError, refetch} = SearchTopics.useSearchTopicsQuery(
      q,
      validLength && !waiting,
      None,
    )
    let topics = validLength && !waiting ? data->Nullable.toOption->Option.getOr([]) : []
    let recentKeys = recentTopics->Array.map(Topics.topicKey)->Set.fromArray
    let visibleTopics =
      q != ""
        ? topics
        : topics->Array.filter(topic => !(recentKeys->Set.has(Topics.topicKey(topic.value))))
    let canCreate =
      q != "" &&
      validLength &&
      !waiting &&
      V.isTruthy(data) &&
      !(topics->Array.some(topic => Topics.topicKey(topic.value) == Topics.topicKey(q)))
    let searchLabel = l(Lingui.msg({message: "Search topics"}))
    let formatPostCount = ({postCount, postCountWindow}: SearchTopics.topic) => {
      let recent = postCountWindow > 0.
      let count = recent ? postCountWindow : postCount
      let formatted = Format.formatCount(i18n, count)
      recent
        ? Lingui.pluralText(
            count,
            {one: `${formatted} recent post`, other: `${formatted} recent posts`},
          )
        : Lingui.pluralText(count, {one: `${formatted} post`, other: `${formatted} posts`})
    }
    <>
      {React.jsx(U.handle, dict{})}
      {React.jsx(U.close, dict{})}
      <U.ScrollableInner
        label={l(Lingui.msg({message: "Add a topic"}))}
        contentContainerStyle={Style.Array([U.px0, Ui.web(U.pt0)])}
        header={<View
          style={Style.Array([
            Ui.web(Ui.gapMd),
            U.pxLg,
            U.ptLg,
            U.pbSm,
            Ui.native(Style.Object(t.atoms.bg)),
          ])}
        >
          <U.H2 style={Style.Array([U.textLg, ComposerSettingsUi.fontBold])}>
            {Lingui.trans(Lingui.msg({message: "Add a topic"}))}
          </U.H2>
          <U.FieldRoot
            isInvalid={!validLength}
            style={Ui.native(Style.Object(dict{"marginTop": V.toUnknown(18.)}))}
          >
            <U.FieldIcon icon=SvgIconMagnifyingGlass.\"MagnifyingGlass_Stroke2_Corner0_Rounded" />
            <U.Input
              testID="composerTopicSearchInput"
              label=searchLabel
              placeholder=searchLabel
              value=input
              onChangeText=setInput
              autoFocus=true
              autoCapitalize=#none
              autoCorrect=false
            />
          </U.FieldRoot>
          {switch value {
          | Some(value) if V.isTruthy(value) =>
            <U.Button
              testID="removeComposerTopicButton"
              label={l(Lingui.msgTag`Remove topic ${Lingui.Text(value)}`)}
              color=#secondary
              size=#small
              style={Style.Array([
                Ui.selfStart,
                Ui.gapSm,
                U.plMd,
                Ui.prSm,
                U.pyXs,
                Ui.native(U.mtLg),
                Style.Object(dict{"minHeight": V.toUnknown(36.), "maxWidth": V.toUnknown("100%")}),
              ])}
              onPress={() => onSelect(None)}
            >
              <U.ButtonText
                numberOfLines=1. style={Style.Array([Ui.flexShrink, Ui.textMd, Ui.fontSemiBold])}
              >
                {React.string(value)}
              </U.ButtonText>
              {React.jsx(
                SvgIconTimesLarge.\"TimesLarge_Stroke2_Corner0_Rounded",
                dict{
                  "aria-hidden": V.toUnknown(true),
                  "width": V.toUnknown(14.),
                  "style": V.toUnknown(Style.Array([Ui.flexShrink0, Style.Object(t.atoms.text)])),
                },
              )}
            </U.Button>
          | _ => React.null
          }}
        </View>}
      >
        {q == "" && hasRecentTopics
          ? <>
              <TopicSectionHeading
                icon=SvgIconClock.\"Clock_Stroke2_Corner0_Rounded"
                label={l(Lingui.msg({message: "Recent topics"}))}
              />
              {recentTopics
              ->Array.map(recent =>
                <RecentTopicRow
                  key=recent value=recent formatPostCount onSelect={v => onSelect(Some(v))}
                />
              )
              ->React.array}
            </>
          : React.null}
        {q == "" && visibleTopics->Array.length > 0
          ? <TopicSectionHeading
              icon=arrow
              label={l(Lingui.msg({message: "Suggested topics"}))}
              separated=hasRecentTopics
            />
          : React.null}
        {canCreate
          ? <TopicRow
              value=q
              detail={l(Lingui.msg({message: "Create new topic"}))}
              icon=plus
              onPress={() => onSelect(Some(q))}
            />
          : React.null}
        {visibleTopics
        ->Array.map(topic =>
          <TopicRow
            key={topic.value}
            value={topic.value}
            detail={formatPostCount(topic)}
            onPress={() => onSelect(Some(topic.value))}
          />
        )
        ->React.array}
        {!validLength
          ? <U.Text accessibilityLiveRegion=#polite style={Style.Array([U.pxLg, U.pyMd])}>
              {Lingui.trans(Lingui.msg({message: "Enter a shorter topic name."}))}
            </U.Text>
          : waiting || isPending
          ? <U.Spinner
            accessibilityLabel={l(Lingui.msg({message: "Loading topics"}))}
            accessibilityHint=None
            style=U.pyMd
          />
          : q != "" && isError
          ? <View style={Style.Array([U.alignStart, Ui.gapSm, U.pxLg, U.pyMd])}>
            <U.Text accessibilityLiveRegion=#polite>
              {Lingui.trans(Lingui.msg({message: "Couldn’t load topics."}))}
            </U.Text>
            <U.Button
              label={l(Lingui.msg({message: "Try again"}))}
              color=#secondary
              size=#small
              onPress={() => refetch()->ignore}
            >
              <U.ButtonText>{Lingui.trans(Lingui.msg({message: "Try again"}))}</U.ButtonText>
            </U.Button>
          </View>
          : React.null}
      </U.ScrollableInner>
    </>
  }
}

type props = {did: string, value?: string, disabled: bool, onSelect: option<string> => unit}
@module("react") external useBoolState: bool => (bool, bool => unit) = "useState"

let \"TopicButton" = ({did, ?value, disabled, onSelect}: props) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let control = BadgeUi.useDialogControl()
  let (isOpen, setIsOpen) = useBoolState(false)
  <>
    <View style=Ui.flexRow>
      <U.HeaderButton
        testID="composerTopicButton"
        label={switch value {
        | Some(value) if V.isTruthy(value) => l(Lingui.msgTag`Change topic: ${Lingui.Text(value)}`)
        | _ => l(Lingui.msg({message: "Add topic"}))
        }}
        accessibilityHint={l(Lingui.msg({message: "Opens the topic picker"}))}
        disabled
        variant=#ghost
        color=#secondary
        size=#tiny
        style={Style.Array([Ui.flexShrink, U.px0, U.bgTransparent])}
        hoverStyle=U.bgTransparent
        onPress={() => {
          if AppEnv.isNative {
            NativeApi.Keyboard.dismiss()
          }
          control->BadgeUi.openDialog
        }}
      >
        {({hovered, pressed}) => {
          let interacting = (hovered || pressed) && !disabled
          let hasValue = value->Option.mapOr(false, V.isTruthy)
          let color = hasValue
            ? (
                interacting
                  ? t.atoms.text_contrast_medium->Ui.color
                  : t.atoms.text_contrast_high->Ui.color
              )
            : interacting
            ? t.atoms.text_contrast_high->Ui.color
            : t.palette->U.contrast500
          <View style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gap2xs, Ui.flexShrink])}>
            {hasValue
              ? React.jsx(
                  arrow,
                  dict{
                    "aria-hidden": V.toUnknown(true),
                    "width": V.toUnknown(15.),
                    "fill": V.toUnknown(t.atoms.text_contrast_medium->Ui.color),
                    "style": V.toUnknown(
                      Style.Array([
                        Ui.flexShrink0,
                        Style.Object(dict{"transform": V.toUnknown([{"translateY": -2.}])}),
                      ]),
                    ),
                  },
                )
              : React.jsx(
                  SvgIconPlus.\"PlusSmall_Stroke2_Corner0_Rounded",
                  dict{
                    "aria-hidden": V.toUnknown(true),
                    "size": V.toUnknown("sm"),
                    "fill": V.toUnknown(color),
                    "style": V.toUnknown(
                      Style.Array([
                        Ui.flexShrink0,
                        Style.Object(dict{"marginRight": V.toUnknown(-2.)}),
                      ]),
                    ),
                  },
                )}
            <U.ButtonText
              numberOfLines=1.
              style={Style.Array([
                Ui.flexShrink,
                Ui.textMd,
                Ui.fontMedium,
                Ui.leadingSnug,
                Style.Object(dict{"color": V.toUnknown(color)}),
              ])}
            >
              {React.string(
                switch value {
                | Some(value) => value
                | None => l(Lingui.msg({message: "Add topic"}))
                },
              )}
            </U.ButtonText>
          </View>
        }}
      </U.HeaderButton>
    </View>
    <U.DialogOuter
      control
      testID="composerTopicDialog"
      nativeOptions={{"fullHeight": true}}
      onOpen={() => setIsOpen(true)}
      onClose={() => setIsOpen(false)}
    >
      {isOpen
        ? <TopicPicker
            did value=?value onSelect={next => control->BadgeUi.closeThen(() => onSelect(next))}
          />
        : React.null}
    </U.DialogOuter>
  </>
}

let \"TopicButton" = React.component(\"TopicButton")
