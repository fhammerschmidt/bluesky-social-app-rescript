module Ui = RescriptUi
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module View = Bindings.NativeView
module Elements = Bindings.ReactElements
module Lingui = Bindings.Lingui

type itemContext = {destructive: bool, withinGroup: bool}
let itemContext = React.createContext({destructive: false, withinGroup: false})
itemContext->Bindings.ReactState.setContextDisplayName("SettingsListItemContext")

module ItemProvider = {
  let make = React.Context.provider(itemContext)
}

let portal = PortalUi.createGroup()

module PortalProvider = {
  let make = portal.provider
}

module PortalOutlet = {
  let make = portal.outlet
}

module PortalContent = {
  let make = portal.portal
}

@module("#/alf") @scope("atoms") external pyMd: Style.t = "py_md"
@module("#/alf") @scope("atoms") external pb2xs: Style.t = "pb_2xs"
@module("#/alf") @scope("atoms") external pt2xs: Style.t = "pt_2xs"
@module("#/alf") @scope("atoms") external alignStart: Style.t = "align_start"
@module("#/alf") @scope("atoms") external gap0: Style.t = "gap_0"
@module("#/alf") @scope("atoms") external pxXl: Style.t = "px_xl"
@module("#/alf") @scope(("atoms", "pl_xl")) external paddingLeft: float = "paddingLeft"
@module("#/alf") @scope(("atoms", "gap_sm")) external gap: float = "gap"
@module("#/alf") @scope("atoms") external z20: Style.t = "z_20"
@module("#/alf") @scope("atoms") external fontNormal: Style.t = "font_normal"
@module("#/alf") @scope("atoms") external textLeft: Style.t = "text_left"
@module("#/alf") @scope("atoms") external textRight: Style.t = "text_right"
@module("#/alf") @scope("atoms") external borderT: Style.t = "border_t"
@module("#/alf") @scope("atoms") external mySm: Style.t = "my_sm"
@module("#/alf") @scope("atoms") external py2xs: Style.t = "py_2xs"
@module("#/alf") @scope("atoms") external pxXs: Style.t = "px_xs"
@get external negative500: Ui.palette => string = "negative_500"
@get external contrast500: Ui.palette => string = "contrast_500"
@get external contrast300: Ui.palette => string = "contrast_300"
@get external white: Ui.palette => string = "white"
@get external textContrastLow: Ui.themeAtoms => Ui.colorAtom = "text_contrast_low"
@module("#/lib/constants") external unreadNotificationCap: float = "UNREAD_NOTIFICATION_CAP"

module ButtonText = {
  type props = {style: Style.t, children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

@module("#/components/Button") external rawButton: React.component<dict<unknown>> = "Button"
@module("#/components/Button") external rawButtonText: React.component<dict<unknown>> = "ButtonText"
@module("#/components/Link") external rawLink: React.component<dict<unknown>> = "Link"

type itemTextProps = {
  children?: React.element,
  style?: Style.t,
  testID?: string,
  numberOfLines?: float,
}

@get external rawTextStyle: itemTextProps => Style.t = "style"

type childrenProps = {children: React.element}

module ContainerComponent = {
  let make = React.component(({children}: childrenProps) =>
    <View style={Style.Array([Ui.flex1, pyMd])}>{children}</View>
  )
}

type itemProps = {children: React.element, destructive?: bool, iconInset?: bool, style?: Style.t}
@get external itemStyle: itemProps => Style.t = "style"

module ItemComponent = {
  let make = React.component((props: itemProps) => {
    let {children, ?destructive, ?iconInset} = props
    let style = itemStyle(props)
    let context = React.useContext(itemContext)
    let childContext = React.useMemo2(() => {
      if typeof(destructive) != #boolean {
        context
      } else {
        {...context, destructive: destructive->Option.getOr(false)}
      }
    }, (context, destructive))
    <View
      style={Style.Array([
        pxXl,
        Ui.pySm,
        Ui.alignCenter,
        Ui.gapSm,
        Ui.wFull,
        Ui.flexRow,
        Style.Object(dict{"minHeight": V.toUnknown(48)}),
        iconInset->Option.getOr(false)
          ? Style.Object(dict{"paddingLeft": V.toUnknown(paddingLeft +. 24. +. gap)})
          : Style.False,
        style,
      ])}
    >
      <ItemProvider value=childContext>{children}</ItemProvider>
    </View>
  })
}

type groupProps = {
  children: React.element,
  destructive?: bool,
  iconInset?: bool,
  style?: Style.t,
  contentContainerStyle?: Style.t,
}

@get external groupStyle: groupProps => Style.t = "style"
@get external groupContentStyle: groupProps => Style.t = "contentContainerStyle"

module GroupComponent = {
  let make = React.component((props: groupProps) => {
    let {children, ?destructive, ?iconInset} = props
    let style = groupStyle(props)
    let contentContainerStyle = groupContentStyle(props)
    let destructive = destructive->Option.getOr(false)
    let context = React.useMemo1(() => {destructive, withinGroup: true}, [destructive])
    <View style={Style.Array([Ui.wFull, style])}>
      <PortalProvider>
        <ItemProvider value=context>
          <ItemComponent
            style={Style.Array([pb2xs, Style.Object(dict{"minHeight": V.toUnknown(42)})])}
          >
            <PortalOutlet />
          </ItemComponent>
          <ItemComponent
            style={Style.Array([Ui.flexCol, pt2xs, alignStart, gap0, contentContainerStyle])}
            iconInset={iconInset->Option.getOr(true)}
          >
            {children}
          </ItemComponent>
        </ItemProvider>
      </PortalProvider>
    </View>
  })
}

type iconSize = [#"2xs" | #xs | #sm | #md | #lg | #xl | #"2xl" | #"3xl" | #"4xl"]
type iconProps = {icon: TEMPLATE.icon, size?: iconSize, color?: string}
@get external iconColor: iconProps => Nullable.t<string> = "color"

let iconSize = (size: iconSize) =>
  dict{
    "2xs": 8.,
    "xs": 12.,
    "sm": 16.,
    "md": 18.,
    "lg": 24.,
    "xl": 28.,
    "2xl": 32.,
    "3xl": 40.,
    "4xl": 48.,
  }->Dict.getUnsafe(size :> string)

module ItemIconComponent = {
  let make = React.component((props: iconProps) => {
    let {icon, ?size} = props
    let colorProp = iconColor(props)
    let t = Ui.useTheme()
    let {destructive, withinGroup} = React.useContext(itemContext)
    let size = iconSize(size->Option.getOr(#lg))
    let color = switch colorProp {
    | Nullable.Value(color) => color
    | _ => destructive ? negative500(t.palette) : Ui.color(t.atoms.text)
    }
    let content =
      <View
        style={Style.Array([
          z20,
          Style.Object(dict{"width": V.toUnknown(size), "height": V.toUnknown(size)}),
        ])}
      >
        {React.jsx(
          icon,
          dict{
            "width": V.toUnknown(size),
            "style": V.toUnknown([dict{"color": V.toUnknown(color)}]),
          },
        )}
      </View>
    withinGroup ? <PortalContent>{content}</PortalContent> : content
  })
}

type chevronProps = {color?: string}
@get external chevronColor: chevronProps => Nullable.t<string> = "color"

module ChevronComponent = {
  let make = React.component((props: chevronProps) => {
    let colorProp = chevronColor(props)
    let {destructive} = React.useContext(itemContext)
    let t = Ui.useTheme()
    let color = switch colorProp {
    | Nullable.Value(color) => color
    | _ => destructive ? negative500(t.palette) : contrast500(t.palette)
    }
    <ItemIconComponent icon=SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded" size=#md color />
  })
}

type screenTarget = {screen: [#ActivityPrivacySettings | #ActivityNotificationSettings]}
@unboxed type linkTarget = Path(string) | Route(screenTarget)

type linkItemProps = {
  to: linkTarget,
  label: string,
  children: React.element,
  destructive?: bool,
  contentContainerStyle?: Style.t,
  chevronColor?: string,
  accessibilityHint?: string,
}

@get
external linkChildren: linkItemProps => Bindings.ReactElements.RenderChild.t<
  RescriptUi.interaction,
> = "children"

@get external linkContentStyle: linkItemProps => Style.t = "contentContainerStyle"
@get external linkChevronColor: linkItemProps => Nullable.t<string> = "chevronColor"

module LinkItemComponent = {
  let make = React.component((props: linkItemProps) => {
    let children = linkChildren(props)
    let destructive = props.destructive->Option.getOr(false)
    let contentStyle = linkContentStyle(props)
    let color = linkChevronColor(props)
    let rest = Bindings.JsObject.omitOwnEnumerable(
      props,
      ["children", "destructive", "contentContainerStyle", "chevronColor"],
    )
    let t = Ui.useTheme()
    let children = (args: Ui.interaction) =>
      <ItemComponent
        destructive
        style={Style.Array([
          args.hovered || args.pressed
            ? Style.Array([Style.Object(t.atoms.bg_contrast_25)])
            : Style.False,
          contentStyle,
        ])}
      >
        {Elements.RenderChild.render(children, args)}
        <ChevronComponent color=?{color->Nullable.toOption} />
      </ItemComponent>
    React.jsx(rawLink, dict{...rest, "children": V.toUnknown(children)})
  })
}

type pressableItemProps = {
  label: string,
  onPress: unit => unit,
  children: React.element,
  destructive?: bool,
  style?: Style.t,
  hoverStyle?: Style.t,
  contentContainerStyle?: Style.t,
  accessibilityHint?: string,
  onLongPress?: unit => unit,
  disabled?: bool,
}

@get
external pressableChildren: pressableItemProps => Bindings.ReactElements.RenderChild.t<
  RescriptUi.interaction,
> = "children"

@get external pressableContentStyle: pressableItemProps => Style.t = "contentContainerStyle"
@get external pressableHoverStyle: pressableItemProps => Style.t = "hoverStyle"

module PressableItemComponent = {
  let make = React.component((props: pressableItemProps) => {
    let children = pressableChildren(props)
    let destructive = props.destructive->Option.getOr(false)
    let contentStyle = pressableContentStyle(props)
    let hoverStyle = pressableHoverStyle(props)
    let rest = Bindings.JsObject.omitOwnEnumerable(
      props,
      ["children", "destructive", "contentContainerStyle", "hoverStyle"],
    )
    let t = Ui.useTheme()
    let children = (args: Ui.interaction) =>
      <ItemComponent
        destructive
        style={Style.Array([
          args.hovered || args.pressed
            ? Style.Array([Style.Object(t.atoms.bg_contrast_25), hoverStyle])
            : Style.False,
          contentStyle,
        ])}
      >
        {Elements.RenderChild.render(children, args)}
      </ItemComponent>
    React.jsx(rawButton, dict{...rest, "children": V.toUnknown(children)})
  })
}

module ItemTextComponent = {
  let make = React.component((props: itemTextProps) => {
    let style = rawTextStyle(props)
    let rest = Bindings.JsObject.omitOwnEnumerable(props, ["style"])
    let t = Ui.useTheme()
    let {destructive, withinGroup} = React.useContext(itemContext)
    let content = React.jsx(
      rawButtonText,
      dict{
        "style": V.toUnknown(
          Style.Array([
            Ui.textMd,
            fontNormal,
            textLeft,
            Ui.flex1,
            destructive
              ? Style.Object(dict{"color": V.toUnknown(negative500(t.palette))})
              : Style.Object(t.atoms.text),
            style,
          ]),
        ),
        ...rest,
      },
    )
    withinGroup ? <PortalContent>{content}</PortalContent> : content
  })
}

type dividerProps = {style?: Style.t}
@get external dividerStyle: dividerProps => Style.t = "style"

module DividerComponent = {
  let make = React.component((props: dividerProps) => {
    let style = dividerStyle(props)
    let t = Ui.useTheme()
    <View
      style={Style.Array([
        borderT,
        Style.Object(t.atoms.border_contrast_low),
        Ui.wFull,
        mySm,
        style,
      ])}
    />
  })
}

type badgeTextProps = {children: React.element, style?: Style.t}
@get external badgeStyle: badgeTextProps => Style.t = "style"

module BadgeTextComponent = {
  let make = React.component((props: badgeTextProps) => {
    let children = props.children
    let style = badgeStyle(props)
    let t = Ui.useTheme()
    <Ui.Text
      style={Style.Array([
        Style.Object(textContrastLow(t.atoms)),
        Ui.textMd,
        textRight,
        Ui.leadingSnug,
        style,
      ])}
      numberOfLines=1.
    >
      {children}
    </Ui.Text>
  })
}

type badgeCountProps = {count: float}

module BadgeCountComponent = {
  let make = React.component(({count}: badgeCountProps) => {
    let t = Ui.useTheme()
    let {i18n, translate: l} = Lingui.useLingui()
    if count < 1. {
      Elements.undefined
    } else {
      <View
        style={Style.Array([
          Ui.alignCenter,
          Ui.justifyCenter,
          Ui.roundedFull,
          pxXs,
          py2xs,
          Style.Object(
            dict{
              "minWidth": V.toUnknown(20),
              "minHeight": V.toUnknown(20),
              "backgroundColor": V.toUnknown(t.palette.primary_500),
            },
          ),
        ])}
      >
        <Ui.Text
          style={Style.Array([
            Ui.textXs,
            Ui.leadingTight,
            Ui.fontSemiBold,
            Style.Object(
              dict{
                "color": V.toUnknown(white(t.palette)),
                "fontVariant": V.toUnknown(["tabular-nums"]),
              },
            ),
          ])}
          numberOfLines=1.
        >
          {React.string(
            count >= unreadNotificationCap
              ? l(
                  Lingui.msg({
                    message: Lingui.macroTemplate`${Lingui.Text(
                      i18n->Lingui.number(unreadNotificationCap -. 1.),
                    )}+`,
                    comment: "Displayed when the number of notifications exceeds the cap – for example, 99+",
                  }),
                )
              : i18n->Lingui.number(count),
          )}
        </Ui.Text>
      </View>
    }
  })
}

type badgeButtonProps = {label: string, onPress: Ui.gestureEvent => unit}

module BadgeButtonHost = {
  type props = {
    label: string,
    onPress: Ui.gestureEvent => unit,
    hitSlop: Ui.hitSlop,
    children: Ui.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module BadgeButtonComponent = {
  let make = React.component(({label, onPress}: badgeButtonProps) => {
    let t = Ui.useTheme()
    <BadgeButtonHost label onPress hitSlop=Ui.hitSlop10>
      {({pressed}) =>
        <ButtonText
          style={Style.Array([
            Ui.textMd,
            fontNormal,
            textRight,
            Style.Object(
              dict{
                "color": V.toUnknown(
                  pressed ? contrast300(t.palette) : Ui.color(t.atoms.text_link),
                ),
              },
            ),
          ])}
        >
          {React.string(label)}
        </ButtonText>}
    </BadgeButtonHost>
  })
}

let \"Container" = ContainerComponent.make
let \"Item" = ItemComponent.make
let \"Group" = GroupComponent.make
let \"ItemIcon" = ItemIconComponent.make
let \"Chevron" = ChevronComponent.make
let \"LinkItem" = LinkItemComponent.make
let \"PressableItem" = PressableItemComponent.make
let \"ItemText" = ItemTextComponent.make
let \"Divider" = DividerComponent.make
let \"BadgeText" = BadgeTextComponent.make
let \"BadgeCount" = BadgeCountComponent.make
let \"BadgeButton" = BadgeButtonComponent.make
