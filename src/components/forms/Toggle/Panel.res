module Style = NativeStyle

type context = {active: bool}
let panelContext = React.createContext({active: false})

type props = {children: React.element, active?: bool, adjacent?: [#leading | #trailing | #both]}
@get external panelChildren: props => React.element = "children"
@get external panelActive: props => option<bool> = "active"
@get external panelAdjacent: props => option<[#leading | #trailing | #both]> = "adjacent"

// The original production React Compiler retained the context value, style
// subobjects and child JSX independently. Its lowered-JSX pass otherwise
// recreates all of them when only the adjacent side or a child changes.
let \"Panel" = React.component(@directive("'use no memo'") (props: props) => {
  let children = panelChildren(props)
  let active = panelActive(props)
  let adjacent = panelAdjacent(props)
  let active = active->Option.getOr(false)
  let theme = RescriptUi.useTheme()
  let leading = adjacent === Some(#leading) || adjacent === Some(#both)
  let trailing = adjacent === Some(#trailing) || adjacent === Some(#both)
  let topLeft = leading ? RescriptUi.borderRadiusXs : RescriptUi.borderRadiusMd
  let topRight = leading ? RescriptUi.borderRadiusXs : RescriptUi.borderRadiusMd
  let bottomLeft = trailing ? RescriptUi.borderRadiusXs : RescriptUi.borderRadiusMd
  let bottomRight = trailing ? RescriptUi.borderRadiusXs : RescriptUi.borderRadiusMd
  let rounding = React.useMemo4(() => Style.Object(
    dict{
      "borderTopLeftRadius": JsValue.toUnknown(topLeft),
      "borderTopRightRadius": JsValue.toUnknown(topRight),
      "borderBottomLeftRadius": JsValue.toUnknown(bottomLeft),
      "borderBottomRightRadius": JsValue.toUnknown(bottomRight),
    },
  ), (topLeft, topRight, bottomLeft, bottomRight))
  let minHeight = React.useMemo0(() => Style.Object(
    dict{
      "minHeight": JsValue.toUnknown(RescriptUi.space2xl + RescriptUi.spaceMd * 2.0),
    },
  ))
  let background = React.useMemo3(
    () =>
      active
        ? Style.Object(dict{"backgroundColor": JsValue.toUnknown(theme.palette.primary_50)})
        : Style.Object(RescriptUi.bgContrast50(theme.atoms)),
    (active, theme.atoms, theme.palette),
  )
  let style = React.useMemo2(
    () => Style.Array([
      RescriptUi.wFull,
      RescriptUi.flexRow,
      RescriptUi.alignCenter,
      RescriptUi.gapSm,
      RescriptUi.pxMd,
      RescriptUi.pyMd,
      minHeight,
      rounding,
      background,
    ]),
    (rounding, background),
  )
  let contextValue = React.useMemo1((): context => {active: active}, [active])
  let content = React.useMemo2(() =>
    React.jsx(
      panelContext->React.Context.provider,
      {
        value: contextValue,
        children,
      },
    )
  , (children, contextValue))
  React.useMemo2(() => <NativeView style>{content}</NativeView>, (content, style))
})

let make = \"Panel"

module Icon = {
  type props = {icon: TEMPLATE.icon}

  let make = React.component(@directive("'use no memo'") ({icon}: props) => {
    let theme = RescriptUi.useTheme()
    let ctx = React.useContext(panelContext)
    let color = ctx.active ? theme.atoms.text : theme.atoms.text_contrast_medium
    let style = React.useMemo1(
      () => Style.Array([Style.Object(color), RescriptUi.flexShrink0]),
      [color],
    )
    React.useMemo2(() =>
      React.jsx(
        icon,
        dict{
          "style": JsValue.toUnknown(style),
          "size": JsValue.toUnknown("md"),
        },
      )
    , (icon, style))
  })
}

let \"PanelIcon" = Icon.make

module Text = {
  type props = {children: React.element, icon?: TEMPLATE.icon}
  @get external textChildren: props => React.element = "children"
  @get external textIcon: props => option<TEMPLATE.icon> = "icon"

  let make = React.component(@directive("'use no memo'") (props: props) => {
    let children = textChildren(props)
    let icon = textIcon(props)
    let theme = RescriptUi.useTheme()
    let ctx = React.useContext(panelContext)
    let style = React.useMemo3(
      () => Style.Array([
        RescriptUi.textMd,
        RescriptUi.flex1,
        ctx.active
          ? Style.Array([RescriptUi.fontMedium, Style.Object(theme.atoms.text)])
          : Style.Array([Style.Object(theme.atoms.text_contrast_medium)]),
      ]),
      (ctx.active, theme.atoms.text, theme.atoms.text_contrast_medium),
    )
    let text = React.useMemo2(
      () => <RescriptUi.Text style>{children}</RescriptUi.Text>,
      (children, style),
    )
    let wrapperStyle = React.useMemo0(() => Style.Array([
      RescriptUi.flexRow,
      RescriptUi.alignCenter,
      RescriptUi.gapXs,
      RescriptUi.flex1,
    ]))
    let iconNode = React.useMemo1(() =>
      switch icon {
      | Some(icon) if JsValue.isTruthy(icon) => Some(<Icon icon />)
      | _ => None
      }
    , [icon])
    React.useMemo2(() =>
      switch iconNode {
      | Some(iconNode) =>
        <NativeView style=wrapperStyle>
          {iconNode}
          {text}
        </NativeView>
      | None => text
      }
    , (iconNode, text))
  })
}

let \"PanelText" = Text.make

module Group = {
  type props = {children: React.element}

  let make = React.component(@directive("'use no memo'") ({children}: props) => {
    let style = React.useMemo0(() => Style.Array([RescriptUi.wFull, RescriptUi.gap2xs]))
    React.useMemo1(() => <NativeView style>{children}</NativeView>, [children])
  })
}

let \"PanelGroup" = Group.make
