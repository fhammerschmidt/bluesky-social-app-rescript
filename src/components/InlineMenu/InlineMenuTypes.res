type rootProps = MenuTypes.rootProps
type triggerProps = MenuTypes.triggerProps
type outerProps = MenuTypes.outerProps

type itemProps = {
  children?: React.element,
  label: string,
  onPress: unit => unit,
  destructive?: bool,
  disabled?: bool,
  accessibilityState?: NativeEvents.accessibilityState,
  testID?: string,
}

type itemTextProps = {children: string}
type itemIconProps = {icon: TEMPLATE.icon}
type itemRadioProps = MenuTypes.itemRadioProps
type labelProps = {children: string}

type position = ExpoComposeMenu.position

type nativeRootProps = {
  control: DialogTypes.control,
  trigger: React.element,
  onOpen?: unit => unit,
  children?: React.element,
}

type nativeSectionProps = {
  title?: string,
  divider?: bool,
  children?: React.element,
}

type nativeItemProps = {
  title: string,
  glyph?: string,
  selected?: bool,
  destructive: bool,
  disabled: bool,
  testID?: string,
  onPress: unit => unit,
}
