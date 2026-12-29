module Compose = ExpoComposeMenu
module Ui = RescriptUi

type materialTheme = {colorScheme: [#light | #dark], colorOverrides: dict<string>}
@module("#/alf/material") external useMaterialTheme: unit => materialTheme = "useMaterialTheme"
@get external fontSize: dict<unknown> => option<float> = "fontSize"
@get external fontFamily: dict<unknown> => option<string> = "fontFamily"
@get external fontWeight: dict<unknown> => option<string> = "fontWeight"

let drawable = glyph =>
  switch glyph {
  | Some(glyph) if glyph !== "" =>
    switch NanoSymbols.nativeSymbol(glyph) {
    | Image({source}) => Some(source)
    | SfSymbol(_) => None
    }
  | _ => None
  }

let check = drawable(TEMPLATE.glyph(SvgIconCheck.\"Check_Stroke3_Corner0_Rounded"))
let iconSize = 18.
let checkSize = 16.
let checkInset = (iconSize - checkSize) / 2.
let minWidth = 200.
let anchorGap = 4.
let popupModifiers = [Compose.padding(0., anchorGap, 0., anchorGap)]
let dividerModifiers = [Compose.padding(12., 2., 12., 2.)]
let labelModifiers = [Compose.padding(12., 8., 12., 4.)]
let spacerModifiers = [Compose.size(iconSize, iconSize)]

let checkModifiers = [
  Compose.padding(checkInset, checkInset, checkInset, checkInset),
  Compose.size(checkSize, checkSize),
]

let popupProperties: Compose.DropdownMenuPopup.properties = {clippingEnabled: false}

let useComposeTextStyle = styles => {
  let {fonts, flags} = Ui.useAlf()
  let style = TypographyStyles.normalizeTextStyles(
    NativeStyle.Array(styles),
    {
      fontScale: fonts.scaleMultiplier,
      fontFamily: fonts.family,
      flags,
    },
  )
  {Compose.fontSize: fontSize(style), fontFamily: fontFamily(style), fontWeight: fontWeight(style)}
}

module RootView = {
  @react.componentWithProps
  let make = ({control, trigger, ?children}: InlineMenuTypes.nativeRootProps) => {
    let {colorScheme, colorOverrides} = useMaterialTheme()
    let (expanded, setExpanded) = ReactState.useBoolState(false)
    React.useImperativeHandle0(Nullable.make(control.ref), () =>
      Nullable.make({
        DialogTypes.open_: _ => setExpanded(true),
        close: callback => {
          setExpanded(false)
          callback->Option.forEach(f => f())
        },
      })
    )
    <Compose.Host matchContents=true colorScheme colorOverrides>
      <Compose.Box>
        <Compose.RNHostView matchContents=true>{trigger}</Compose.RNHostView>
        <Compose.DropdownMenuPopup
          expanded
          onDismissRequest={() => setExpanded(false)}
          properties=popupProperties
          modifiers=popupModifiers
        >
          <Compose.DropdownMenuGroup ?children />
        </Compose.DropdownMenuPopup>
      </Compose.Box>
    </Compose.Host>
  }
}

module SectionView = {
  @react.componentWithProps
  let make = ({?title, ?divider, ?children}: InlineMenuTypes.nativeSectionProps) => {
    let theme = Ui.useTheme()
    let labelStyle = useComposeTextStyle([Ui.textSm, Ui.fontSemiBold])
    <>
      {divider->Option.getOr(false)
        ? <Compose.HorizontalDivider modifiers=dividerModifiers />
        : ReactElements.falseNode}
      {switch title {
      | Some(title) if title !== "" =>
        <Compose.Text style=labelStyle color={Ui.color(theme.atoms.text)} modifiers=labelModifiers>
          {React.string(title)}
        </Compose.Text>
      | _ => ReactElements.undefined
      }}
      {MenuTypes.children(children)}
    </>
  }
}

module ItemView = {
  @react.componentWithProps
  let make = (
    {
      title,
      ?glyph,
      ?selected,
      destructive,
      disabled,
      ?testID,
      onPress,
    }: InlineMenuTypes.nativeItemProps,
  ) => {
    let theme = Ui.useTheme()
    let (control, _) = InlineMenuContext.useNativeMenuContext()
    let position = React.useContext(InlineMenuContext.itemPositionContext)
    let textStyle = useComposeTextStyle([Ui.textMd, Ui.fontMedium])
    let icon = drawable(glyph)
    let destructiveColor = destructive ? Some(Ui.negative500(theme.palette)) : None
    let dark = theme.scheme === #dark
    let selectedPill = dark ? theme.palette.primary_100 : theme.palette.primary_50
    let selectedContent = dark ? theme.palette.primary_600 : theme.palette.primary_500
    let modifiers = React.useMemo1(() =>
      Array.concat(
        [Compose.defaultMinSize({minWidth: minWidth})],
        switch testID {
        | Some(testID) if testID !== "" => [Compose.testID(testID)]
        | _ => []
        },
      )
    , [testID])
    let onClick = () => {
      DialogTypes.closeControl(control)
      onPress()
    }
    let text = <Compose.Text style=textStyle>{React.string(title)}</Compose.Text>
    let itemIcon = icon->Option.map(source => <Compose.Icon source size=iconSize />)
    switch selected {
    | Some(selected) =>
      <Compose.SelectableDropdownMenuItem
        selected
        shapes=position
        enabled={!disabled}
        colors={{
          textColor: destructiveColor,
          trailingContentColor: destructiveColor->Option.getOr(Ui.color(theme.atoms.text)),
          selectedContainerColor: selectedPill,
          selectedTextColor: destructiveColor->Option.getOr(selectedContent),
          selectedTrailingContentColor: destructiveColor->Option.getOr(selectedContent),
        }}
        modifiers
        onClick
      >
        <Compose.SelectableDropdownMenuItem.Text>{text}</Compose.SelectableDropdownMenuItem.Text>
        <Compose.SelectableDropdownMenuItem.LeadingIcon>
          <Compose.Spacer modifiers=spacerModifiers />
        </Compose.SelectableDropdownMenuItem.LeadingIcon>
        {switch check {
        | Some(source) =>
          <Compose.SelectableDropdownMenuItem.SelectedLeadingIcon>
            <Compose.Icon source tint=selectedContent modifiers=checkModifiers />
          </Compose.SelectableDropdownMenuItem.SelectedLeadingIcon>
        | None => ReactElements.undefined
        }}
        {switch itemIcon {
        | Some(itemIcon) =>
          <Compose.SelectableDropdownMenuItem.TrailingContent>
            {itemIcon}
          </Compose.SelectableDropdownMenuItem.TrailingContent>
        | None => ReactElements.undefined
        }}
      </Compose.SelectableDropdownMenuItem>
    | None =>
      <Compose.DropdownMenuItem
        shape=position
        enabled={!disabled}
        elementColors={{
          textColor: destructiveColor,
          leadingIconColor: destructiveColor->Option.getOr(Ui.color(theme.atoms.text)),
        }}
        modifiers
        onClick
      >
        <Compose.DropdownMenuItem.Text>{text}</Compose.DropdownMenuItem.Text>
        {switch itemIcon {
        | Some(itemIcon) =>
          <Compose.DropdownMenuItem.LeadingIcon>{itemIcon}</Compose.DropdownMenuItem.LeadingIcon>
        | None => ReactElements.undefined
        }}
      </Compose.DropdownMenuItem>
    }
  }
}

let \"NativeRoot" = RootView.make
let \"NativeSection" = SectionView.make
let \"NativeItem" = ItemView.make
