module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView
module Lingui = Bindings.Lingui

type category = {
  id: string,
  icon: TEMPLATE.icon,
  label: Lingui.descriptor,
  searchterm: Null.t<string>,
}

let \"GIF_CATEGORIES" = [
  {
    id: "recents",
    icon: SvgIconClock.\"Clock_Stroke2_Corner0_Rounded",
    label: Lingui.msg({
      message: "Recent GIFs",
      comment: "Accessibility label for the icon-only pill that shows previously selected GIFs in the GIF picker.",
    }),
    searchterm: Null.null,
  },
  {
    id: "trending",
    icon: SvgIconTrending.\"Trending3_Stroke2_Corner1_Rounded",
    label: Lingui.msg({
      message: "Trending GIFs",
      comment: "Accessibility label for the icon-only pill that shows currently trending/featured GIFs in the GIF picker.",
    }),
    searchterm: Null.null,
  },
  {
    id: "love",
    icon: SvgIconHeart2.\"Heart2_Stroke2_Corner0_Rounded",
    label: Lingui.msg({
      message: "Love GIFs",
      comment: "Accessibility label for the icon-only pill that filters the GIF picker to GIFs about love/affection.",
    }),
    searchterm: Null.make("love"),
  },
  {
    id: "happy",
    icon: SvgIconEmoji.\"EmojiSmile_Stroke2_Corner0_Rounded",
    label: Lingui.msg({
      message: "Happy GIFs",
      comment: "Accessibility label for the icon-only pill that filters the GIF picker to happy/joyful GIFs.",
    }),
    searchterm: Null.make("happy"),
  },
  {
    id: "sad",
    icon: SvgIconEmoji.\"EmojiSad_Stroke2_Corner0_Rounded",
    label: Lingui.msg({
      message: "Sad GIFs",
      comment: "Accessibility label for the icon-only pill that filters the GIF picker to sad/crying GIFs.",
    }),
    searchterm: Null.make("cry"),
  },
  {
    id: "party",
    icon: SvgIconCelebrate.\"Celebrate_Stroke2_Corner0_Rounded",
    label: Lingui.msg({
      message: "Party GIFs",
      comment: "Accessibility label for the icon-only pill that filters the GIF picker to celebration/party GIFs.",
    }),
    searchterm: Null.make("congratulations"),
  },
  {
    id: "yes",
    icon: SvgIconShaka.\"Shaka_Stroke2_Corner0_Rounded",
    label: Lingui.msg({
      message: "Yes GIFs",
      comment: "Accessibility label for the icon-only pill that filters the GIF picker to affirmation/agreement GIFs.",
    }),
    searchterm: Null.make("yes"),
  },
]

module Button = {
  type props = {
    label: string,
    @as("aria-current") ariaCurrent: option<[#"true"]>,
    onPress: unit => unit,
    size: [#small],
    color: [#secondary_inverted | #secondary],
    shape: [#round],
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

type props = {activeId: string, onSelect: category => unit, hasRecents: bool}

let \"GifCategoryPills" = ({activeId, onSelect, hasRecents}: props) => {
  let {i18n} = Lingui.useLingui()
  let t = Ui.useTheme()
  <View
    style={Style.Array([
      Ui.flexRow,
      InviteTextButtonUi.justifyBetween,
      Ui.alignCenter,
      Ui.gapXs,
      Ui.pbMd,
      Style.Object(t.atoms.bg),
    ])}
  >
    {React.useMemo4(() =>
      React.array(
        \"GIF_CATEGORIES"->Array.map(category =>
          if category.id == "recents" && !hasRecents {
            React.null
          } else {
            let isActive = category.id == activeId
            <Button
              key={category.id}
              label={i18n->Lingui.translate(category.label)}
              ariaCurrent={isActive ? Some(#"true") : None}
              onPress={() => onSelect(category)}
              size=#small
              color={isActive ? #secondary_inverted : #secondary}
              shape=#round
            >
              <AddMembersFlowUi.ButtonIcon icon={category.icon} size=#md />
            </Button>
          }
        ),
      )
    , (activeId, hasRecents, i18n, onSelect))}
  </View>
}

let \"GifCategoryPills" = React.component(\"GifCategoryPills")
