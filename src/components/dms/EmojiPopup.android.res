module Lingui = Bindings.Lingui
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module View = Bindings.NativeView

type props = DmEmojiUi.popupProps

module Pressable = {
  type props = {
    accessibilityLabel: string,
    accessibilityHint: string,
    accessibilityRole: [#button],
    onPress: unit => unit,
    children: option<React.element>,
  }

  @module("react-native") external make: React.component<props> = "Pressable"
}

module Modal = {
  type props = {
    animationType: [#slide],
    visible: bool,
    onRequestClose: unit => unit,
    transparent: bool,
    statusBarTranslucent: bool,
    navigationBarTranslucent: bool,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "Modal"
}

module SafeAreaView = {
  type props = {style: Style.t, children: React.element}
  @module("react-native-safe-area-context") external make: React.component<props> = "SafeAreaView"
}

module Button = {
  type props = {
    label: string,
    onPress: unit => unit,
    size: [#small],
    variant: [#ghost],
    color: [#secondary],
    shape: [#round],
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module Picker = {
  type props = {onEmojiSelected: string => unit}
  @module("@bsky.app/expo-emoji-picker") external make: React.component<props> = "EmojiPicker"
}

let \"EmojiPopup" = (props: props) => {
  let (modalVisible, setModalVisible) = BadgeUi.useBoolState(false)
  let l = Lingui.useLingui().translate
  let t = Ui.useTheme()
  <>
    {React.jsx(
      Pressable.make,
      {
        accessibilityLabel: l(Lingui.msg({message: "Open full emoji list"})),
        accessibilityHint: "",
        accessibilityRole: #button,
        onPress: () => setModalVisible(Value(true)),
        children: props.children,
      },
    )}
    <Modal
      animationType=#slide
      visible=modalVisible
      onRequestClose={() => setModalVisible(Value(false))}
      transparent=true
      statusBarTranslucent=true
      navigationBarTranslucent=true
    >
      <SafeAreaView style={Style.Array([Ui.flex1, Style.Object(t.atoms.bg)])}>
        <View
          style={Style.Array([
            DmEmojiUi.plLg,
            DmEmojiUi.prMd,
            Ui.pySm,
            Ui.wFull,
            Ui.alignCenter,
            Ui.flexRow,
            DmEmojiUi.justifyBetween,
            DmEmojiUi.borderB,
            Style.Object(t.atoms.border_contrast_low),
          ])}
        >
          <Ui.Text style={Style.Array([Ui.fontSemiBold, Ui.textMd])}>
            {Lingui.trans(Lingui.msg({message: "Add Reaction"}))}
          </Ui.Text>
          <Button
            label={l(Lingui.msg({message: "Close"}))}
            onPress={() => setModalVisible(Value(false))}
            size=#small
            variant=#ghost
            color=#secondary
            shape=#round
          >
            <ButtonIcon icon={SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"} />
          </Button>
        </View>
        <Picker
          onEmojiSelected={emoji => {
            setModalVisible(Value(false))
            props.onEmojiSelected(emoji)
          }}
        />
      </SafeAreaView>
    </Modal>
  </>
}

let \"EmojiPopup" = React.component(\"EmojiPopup")
