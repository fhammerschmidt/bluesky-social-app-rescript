module Style = NativeStyle
module Ui = RescriptUi

type props = {children: React.element, label: string}
let gutter = 24.0

@react.componentWithProps
let make = ({children, label}: props) => {
  let theme = Ui.useTheme()
  let {gtPhone} = Ui.useBreakpoints()
  let {reduceMotionEnabled} = A11y.useA11y()
  let insets = NativeSafeArea.useInsets()
  let frame = NativeSafeArea.useFrame()
  let backgroundColor = theme.atoms.bg->Ui.backgroundColor
  let fade = if reduceMotionEnabled {
    Style.False
  } else {
    Ui.fadeIn
  }
  let gradientStart = (0.5, 0.0)
  let gradientEnd = (0.5, 1.0)
  let clear = Ui.alpha(backgroundColor, 0.0)
  let padding = Ui.p2xl->Ui.padding
  <>
    <LockScroll />
    <NativeView style={Style.Array([Ui.fixed, Ui.inset0, fade])}>
      {if gtPhone {
        <NativeView
          style={Style.Array([
            Ui.absolute,
            Ui.inset0,
            Style.Object(dict{"opacity": JsValue.toUnknown(0.8)}),
          ])}
        >
          <NativeView
            style={Style.Array([
              Ui.fixed,
              Ui.inset0,
              Style.Object(dict{"backgroundColor": JsValue.toUnknown(theme.palette->Ui.black)}),
              fade,
            ])}
          />
        </NativeView>
      } else {
        <ExpoLinearGradient.TupleBackground
          colors={[clear, backgroundColor, backgroundColor]}
          start=gradientStart
          end=gradientEnd
          style={Style.Array([Ui.absolute, Ui.inset0])}
        />
      }}
    </NativeView>
    <NativeControls.ScrollView
      showsVerticalScrollIndicator=false
      style={Style.Array([
        Ui.z10,
        if gtPhone {
          Ui.web(
            Style.Object(
              dict{
                "paddingHorizontal": JsValue.toUnknown(gutter),
                "paddingVertical": JsValue.toUnknown("10vh"),
              },
            ),
          )
        } else {
          Style.False
        },
      ])}
      contentContainerStyle={Style.Array([
        Ui.alignCenter,
        if AppEnv.isNative && gtPhone {
          Style.Array([
            Ui.flexGrow,
            Ui.justifyCenter,
            Ui.px2xl,
            Style.Object(dict{"paddingTop": JsValue.toUnknown(Math.max(insets.top, gutter))}),
          ])
        } else {
          Style.False
        },
      ])}
    >
      <NativeView
        style={Style.Array([
          Ui.wFull,
          Ui.z20,
          Ui.alignCenter,
          if !gtPhone {
            Style.Array([
              Ui.justifyEnd,
              Style.Object(dict{"minHeight": JsValue.toUnknown(frame.height)}),
            ])
          } else {
            Style.False
          },
          if AppEnv.isNative {
            Style.Array([
              Style.Object(
                dict{"paddingBottom": JsValue.toUnknown(Math.max(insets.bottom, padding))},
              ),
            ])
          } else {
            Style.False
          },
        ])}
      >
        {if !gtPhone {
          <NativeView
            style={Style.Array([
              Ui.flex1,
              Ui.wFull,
              Style.Object(dict{"minHeight": JsValue.toUnknown(Math.max(insets.top, padding))}),
            ])}
          >
            <ExpoLinearGradient.TupleBackground
              colors={[clear, backgroundColor]}
              start=gradientStart
              end=gradientEnd
              style={Style.Array([Ui.absolute, Ui.inset0])}
            />
          </NativeView>
        } else {
          ReactElements.falseNode
        }}
        <FocusScope>
          <NativeView.DialogRole
            accessible=AppEnv.isAndroid
            role=#dialog
            ariaRole=#dialog
            ariaLabel=label
            style={Style.Array([
              Ui.relative,
              Ui.wFull,
              Ui.p2xl,
              Style.Object(theme.atoms.bg),
              if reduceMotionEnabled {
                Style.False
              } else {
                Ui.zoomFadeIn
              },
              if gtPhone {
                Style.Array([
                  Ui.roundedMd,
                  Ui.border,
                  Ui.themeShadowLg(theme.atoms),
                  Style.Object(theme.atoms.border_contrast_low),
                  Style.Object(dict{"maxWidth": JsValue.toUnknown(420.0)}),
                ])
              } else {
                Style.False
              },
            ])}
          >
            {children}
          </NativeView.DialogRole>
        </FocusScope>
      </NativeView>
    </NativeControls.ScrollView>
  </>
}
