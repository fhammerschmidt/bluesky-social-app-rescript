module Style = NativeStyle

type props = Sift.row<AutocompleteItemTypes.t>
let atom = name => Alf.atoms->Dict.getUnsafe(name)

type suggestionProps = {
  topic: TopicAutocomplete.topic,
  children: (string, React.element) => React.element,
}

module Suggestion = {
  @react.componentWithProps
  let make = ({topic: {value, postCount, trending}, children}: suggestionProps) => {
    let theme = Alf.useTheme(None)
    let {translate, i18n} = Lingui.useLingui()
    let icon = trending
      ? SvgIconTrending.\"Trending3_Stroke2_Corner1_Rounded"
      : SvgIconArrow.\"ArrowCornerDownRight_Stroke2_Corner3_Rounded"
    let color = trending
      ? theme.palette.primary_500
      : RescriptUi.color(theme.atoms.text_contrast_high)
    let count = Format.formatCount(i18n, postCount)
    let countLabel = Lingui.pluralText(postCount, {one: "# post", other: `${count} posts`})
    let label = if trending {
      translate(
        Lingui.msgTag`View trending topic ${Lingui.Text(value)}, ${Lingui.Text(countLabel)}`,
      )
    } else {
      translate(Lingui.msgTag`View topic ${Lingui.Text(value)}, ${Lingui.Text(countLabel)}`)
    }
    children(
      label,
      <>
        {React.jsx(
          icon,
          dict{
            "aria-hidden": JsValue.toUnknown(true),
            "width": JsValue.toUnknown(14),
            "fill": JsValue.toUnknown(color),
            "style": JsValue.toUnknown(atom("flex_shrink_0")),
          },
        )}
        <Typography
          numberOfLines=1.
          style={Style.Array([
            atom("flex_shrink"),
            atom("text_sm"),
            atom("font_medium"),
            Style.Object(dict{"color": JsValue.toUnknown(color)}),
          ])}
        >
          {React.string(value)}
        </Typography>
        <Typography
          style={Style.Array([atom("text_xs"), Style.Object(theme.atoms.text_contrast_medium)])}
        >
          {React.string(count)}
        </Typography>
      </>,
    )
  }
}

let \"TopicSuggestion" = Suggestion.make

@react.componentWithProps
let make = ({active, item, props: controls}: props) => {
  let theme = Alf.useTheme(None)
  switch item {
  | AutocompleteItemTypes.Topic({key, value, postCount, trending, startsSection, endsSection}) =>
    <NativeView
      style={Style.Array([
        startsSection ? atom("border_t") : Style.False,
        endsSection ? atom("border_b") : Style.False,
        Style.Object(dict{"borderColor": JsValue.toUnknown(theme.palette.contrast_50)}),
      ])}
    >
      <Suggestion
        topic={{key, kind: #topic, value, postCount, trending, startsSection, endsSection}}
      >
        {(label, content) =>
          <Sift.Item
            role=controls.role
            ariaSelected=controls.ariaSelected
            onPress=controls.onPress
            accessibilityLabel=label
            style={({hovered, pressed}) => Style.Array([
              atom("flex_row"),
              atom("align_center"),
              atom("gap_xs"),
              atom("px_md"),
              atom("py_sm"),
              active || hovered || pressed ? Style.Object(theme.atoms.bg_contrast_25) : Style.False,
            ])}
          >
            {content}
          </Sift.Item>}
      </Suggestion>
    </NativeView>
  | _ => React.null
  }
}

let \"AutocompleteItemTopic" = make
