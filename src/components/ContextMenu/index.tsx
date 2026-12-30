import {
  cloneElement,
  Fragment,
  isValidElement,
  useCallback,
  useEffect,
  useId,
  useMemo,
  useRef,
  useState,
} from 'react'
import {
  Keyboard,
  type LayoutChangeEvent,
  type LayoutRectangle,
  Pressable,
  type StyleProp,
  useWindowDimensions,
  View,
  type ViewStyle,
} from 'react-native'
import {
  GestureDetector,
  type PanGestureActiveEvent,
  useCompetingGestures,
  useExclusiveGestures,
  usePanGesture,
  useTapGesture,
} from 'react-native-gesture-handler'
import {KeyboardEvents} from 'react-native-keyboard-controller'
import Animated, {
  clamp,
  interpolate,
  type SharedValue,
  useAnimatedReaction,
  useAnimatedStyle,
  useSharedValue,
} from 'react-native-reanimated'
import {
  useSafeAreaFrame,
  useSafeAreaInsets,
} from 'react-native-safe-area-context'
import {captureRef} from 'react-native-view-shot'
import {scheduleOnRN} from 'react-native-worklets'
import {Image, type ImageErrorEventData} from 'expo-image'
import {msg} from '@lingui/core/macro'
import {useLingui} from '@lingui/react'
import {useIsFocused} from '@react-navigation/native'
import flattenReactChildren from 'react-keyed-flatten-children'

import {HITSLOP_10} from '#/lib/constants'
import {useHaptics} from '#/lib/haptics/Haptics'
import {useNonReactiveCallback} from '#/lib/hooks/useNonReactiveCallback'
import {logger} from '#/logger'
import {atoms as a, flatten, platform, tokens, useTheme} from '#/alf'
import {
  Context,
  ItemContext,
  MenuContext,
  useContextMenuContext,
  useContextMenuMenuContext,
} from '#/components/ContextMenu/ContextMenuContext'
import {
  type AuxiliaryViewProps,
  type ItemProps,
  type Measurement,
  type TriggerProps,
} from '#/components/ContextMenu/types'
import {useInteractionState} from '#/components/hooks/useInteractionState'
import {Text} from '#/components/Typography'
import {Backdrop} from './ContextMenuBackdrop'
import {Divider} from './ContextMenuItems'
import {Portal} from './ContextMenuPortal'

export {
  Divider,
  ItemIcon,
  ItemRadio,
  ItemText,
  LabelText,
} from './ContextMenuItems'
export {Provider} from './ContextMenuProvider'
export {Root} from './ContextMenuRoot'
export {
  type DialogControlProps as ContextMenuControlProps,
  useDialogControl as useContextMenuControl,
} from '#/components/Dialog'

const HOVER_ACTIVATION_DISTANCE = 10

export function Trigger({
  children,
  label,
  contentLabel,
  style,
  onTap,
  swipeGesture,
}: TriggerProps) {
  const context = useContextMenuContext()
  const haptics = useHaptics()
  const ref = useRef<React.ComponentRef<typeof View>>(null)
  const isFocused = useIsFocused()
  const [image, setImage] = useState<string | null>(null)
  const [pendingMeasurement, setPendingMeasurement] = useState<{
    measurement: Measurement
    mode: 'full' | 'auxiliary-only'
  } | null>(null)

  const open = useNonReactiveCallback(
    async (mode: 'full' | 'auxiliary-only') => {
      haptics.longPress()
      const [measurement, capture] = await Promise.all([
        measureView(ref.current),
        captureRef(ref, {result: 'data-uri'}).catch(err => {
          logger.error(err instanceof Error ? err : String(err), {
            message: 'Failed to capture image of context menu trigger',
          })
          // will cause the image to fail to load, but it will get handled gracefully
          return '<failed capture>'
        }),
      ])
      Keyboard.dismiss()
      setImage(capture)
      if (measurement) {
        setPendingMeasurement({measurement, mode})
      }
    },
  )

  // after keyboard hides, the position might change - set a return location
  useEffect(() => {
    if (context.isOpen && context.measurement) {
      const hide = KeyboardEvents.addListener('keyboardDidHide', () => {
        measureView(ref.current)
          .then(newMeasurement => {
            if (!newMeasurement || !context.measurement) return
            if (
              newMeasurement.x !== context.measurement.x ||
              newMeasurement.y !== context.measurement.y
            ) {
              context.returnLocationSV.set({
                x: newMeasurement.x,
                y: newMeasurement.y,
              })
            }
          })
          .catch(() => {})
      })

      return () => {
        hide.remove()
      }
    }
  }, [context])

  const tapGesture = useTapGesture({
    numberOfTaps: 1,
    cancelsTouchesInView: false,
    runOnJS: true,
    onDeactivate: onTap ? () => void onTap() : undefined,
  })

  const doubleTapGesture = useTapGesture({
    numberOfTaps: 2,
    hitSlop: HITSLOP_10,
    runOnJS: true,
    onDeactivate: () => void open('auxiliary-only'),
  })

  const {
    hoverablesSV,
    setHoveredMenuItem,
    onTouchUpMenuItem,
    translationSV,
    animationSV,
  } = context
  const hoveredItemSV = useSharedValue<string | null>(null)
  // cleared once the finger has moved far enough to start hovering items
  const activationPointSV = useSharedValue<{x: number; y: number} | null>(null)

  useAnimatedReaction(
    () => hoveredItemSV.get(),
    (hovered, prev) => {
      if (hovered !== prev) {
        scheduleOnRN(setHoveredMenuItem, hovered)
      }
    },
  )

  const pressAndHoldGesture = usePanGesture({
    activateAfterLongPress: 500,
    cancelsTouchesInView: false,
    averageTouches: true,
    onActivate: evt => {
      'worklet'
      hoveredItemSV.set(null)
      activationPointSV.set({x: evt.absoluteX, y: evt.absoluteY})
      scheduleOnRN(open, 'full')
    },
    onUpdate: evt => {
      'worklet'
      /*
       * The menu can open underneath the finger, so ignore small movements -
       * otherwise lifting the finger selects whatever is under it.
       */
      const activationPoint = activationPointSV.get()
      if (activationPoint) {
        const distance = Math.hypot(
          evt.absoluteX - activationPoint.x,
          evt.absoluteY - activationPoint.y,
        )
        if (distance < HOVER_ACTIVATION_DISTANCE) return
        activationPointSV.set(null)
      }
      const item = getHoveredHoverable(evt, hoverablesSV, translationSV)
      hoveredItemSV.set(item)
    },
    onDeactivate: () => {
      'worklet'
      // don't recalculate hovered item - if they haven't moved their finger from
      // the initial press, it's jarring to then select the item underneath
      // as the menu may have slid into place beneath their finger
      const item = hoveredItemSV.get()
      if (item) {
        scheduleOnRN(onTouchUpMenuItem, item)
      }
    },
  })

  // Order matters here: doubleTapGesture must come before tapGesture.
  const tapAndHoldGestures = useExclusiveGestures(
    doubleTapGesture,
    tapGesture,
    pressAndHoldGesture,
  )

  // An optional swipe gesture (e.g. swipe-to-reply) races against the tap/hold
  // group: whichever activates first wins and cancels the rest, so they're
  // mutually exclusive. Competing (not Exclusive) avoids a held-but-not-yet-moved
  // swipe Pan blocking the long-press from firing.
  const composedGestures = useCompetingGestures(
    ...(swipeGesture
      ? [swipeGesture, tapAndHoldGestures]
      : [tapAndHoldGestures]),
  )

  const measurement = context.measurement || pendingMeasurement?.measurement

  return (
    <>
      <GestureDetector gesture={composedGestures}>
        <View ref={ref} style={[{opacity: context.isOpen ? 0 : 1}, style]}>
          {children({
            IS_NATIVE: true,
            control: {
              isOpen: context.isOpen,
              open: mode => void open(mode),
            },
            state: {
              pressed: false,
              hovered: false,
              focused: false,
            },
            props: {
              ref: null,
              onPress: null,
              onFocus: null,
              onBlur: null,
              onPressIn: null,
              onPressOut: null,
              accessibilityHint: null,
              accessibilityLabel: label,
              accessibilityRole: null,
            },
          })}
        </View>
      </GestureDetector>
      {isFocused && image && measurement && (
        <Portal>
          <TriggerClone
            label={contentLabel}
            translation={translationSV}
            animation={animationSV}
            image={image}
            measurement={measurement}
            returnLocation={context.returnLocationSV}
            onDisplay={() => {
              if (pendingMeasurement) {
                context.open(
                  pendingMeasurement.measurement,
                  pendingMeasurement.mode,
                )
                setPendingMeasurement(null)
              }
            }}
          />
        </Portal>
      )}
    </>
  )
}

/**
 * an image of the underlying trigger with a grow animation
 */
function TriggerClone({
  translation,
  animation,
  image,
  measurement,
  returnLocation,
  onDisplay,
  label,
}: {
  translation: SharedValue<number>
  animation: SharedValue<number>
  image: string
  measurement: Measurement
  returnLocation: SharedValue<{x: number; y: number} | null>
  onDisplay: () => void
  label: string
}) {
  const {_} = useLingui()

  const animatedStyles = useAnimatedStyle(() => {
    const anim = animation.get()
    const ret = returnLocation.get()
    const returnOffsetX = ret
      ? interpolate(anim, [0, 1], [ret.x - measurement.x, 0])
      : 0
    const returnOffsetY = ret
      ? interpolate(anim, [0, 1], [ret.y - measurement.y, 0])
      : 0

    return {
      transform: [
        {translateX: returnOffsetX},
        {translateY: translation.get() * anim + returnOffsetY},
      ],
    }
  })

  const handleError = useCallback(
    (evt: ImageErrorEventData) => {
      logger.error('Context menu image load error', {message: evt.error})
      onDisplay()
    },
    [onDisplay],
  )

  return (
    <Animated.View
      style={[
        a.absolute,
        {
          top: measurement.y,
          left: measurement.x,
          width: measurement.width,
          height: measurement.height,
        },
        a.z_10,
        a.pointer_events_none,
        animatedStyles,
      ]}>
      <Image
        onDisplay={onDisplay}
        onError={handleError}
        source={image}
        style={{
          width: measurement.width,
          height: measurement.height,
        }}
        accessibilityLabel={label}
        accessibilityHint={_(msg`The subject of the context menu`)}
        accessibilityIgnoresInvertColors={false}
        cachePolicy="none"
      />
    </Animated.View>
  )
}

export function AuxiliaryView({
  children,
  align = 'left',
  style,
}: AuxiliaryViewProps) {
  const context = useContextMenuContext()
  const {width: screenWidth} = useWindowDimensions()
  const {top: topInset} = useSafeAreaInsets()
  const ensureOnScreenTranslationSV = useSharedValue(0)

  const {isOpen, mode, measurement, translationSV, animationSV} = context

  const animatedStyle = useAnimatedStyle(() => {
    return {
      opacity: clamp(animationSV.get(), 0, 1),
      transform: [
        {
          translateY:
            Math.max(ensureOnScreenTranslationSV.get(), translationSV.get()) *
            animationSV.get(),
        },
        {scale: interpolate(animationSV.get(), [0, 1], [0.2, 1])},
      ],
    }
  })

  const xOffset = (flatten(style)?.marginLeft as number) ?? 0
  const menuContext = useMemo(() => ({align, xOffset}), [align, xOffset])

  const onLayout = useCallback(() => {
    if (!measurement) return

    // vibes based, just assuming it'll fit within this space. revisit if we use
    // AuxiliaryView for something tall
    const TOP_INSET = topInset + 80

    const distanceMessageFromTop = measurement.y - TOP_INSET
    const minimumTranslation = -distanceMessageFromTop

    // normally, the context menu is responsible for measuring itself and moving everything into the right place
    // however, in auxiliary-only mode, that doesn't happen, so we need to do it ourselves here
    if (mode === 'auxiliary-only') {
      translationSV.set(Math.max(minimumTranslation, 0))
      ensureOnScreenTranslationSV.set(0)
    }
    // however, we also need to make sure that for super tall triggers, we don't go off the screen
    // so we have an additional cap on the standard transform every other element has
    // note: this breaks the press-and-hold gesture for the reaction items. unfortunately I think
    // we'll just have to live with it for now, fixing it would be possible but be a large complexity
    // increase for an edge case
    else {
      ensureOnScreenTranslationSV.set(minimumTranslation)
    }
  }, [mode, measurement, translationSV, topInset, ensureOnScreenTranslationSV])

  if (!isOpen || !measurement) return null

  return (
    <Portal>
      <Context.Provider value={context}>
        <MenuContext.Provider value={menuContext}>
          <Animated.View
            onLayout={onLayout}
            style={[
              a.absolute,
              {
                top: measurement.y,
                transformOrigin:
                  align === 'left' ? 'bottom left' : 'bottom right',
              },
              align === 'left'
                ? {left: measurement.x}
                : {right: screenWidth - measurement.x - measurement.width},
              animatedStyle,
              a.z_20,
              style,
            ]}>
            {children}
          </Animated.View>
        </MenuContext.Provider>
      </Context.Provider>
    </Portal>
  )
}

const MENU_WIDTH = 240

export function Outer({
  children,
  label,
  style,
  align = 'left',
}: {
  children: React.ReactNode
  label?: string
  style?: StyleProp<ViewStyle>
  align?: 'left' | 'right'
  /** Web only. Native restores focus differently. */
  onCloseAutoFocus?: (event: Event) => void
}) {
  const t = useTheme()
  const context = useContextMenuContext()
  const insets = useSafeAreaInsets()
  const frame = useSafeAreaFrame()
  const {width: screenWidth} = useWindowDimensions()

  const {animationSV, translationSV} = context

  const animatedContainerStyle = useAnimatedStyle(() => ({
    transform: [{translateY: translationSV.get() * animationSV.get()}],
  }))

  const animatedStyle = useAnimatedStyle(() => ({
    opacity: clamp(animationSV.get(), 0, 1),
    transform: [{scale: interpolate(animationSV.get(), [0, 1], [0.2, 1])}],
  }))

  const onLayout = useCallback(
    (evt: LayoutChangeEvent) => {
      if (!context.measurement) return // should not happen
      let translation = 0

      // pure vibes based
      const TOP_INSET = insets.top + 80
      const BOTTOM_INSET_IOS = insets.bottom + 20
      const BOTTOM_INSET_ANDROID = insets.bottom + 12

      const {height} = evt.nativeEvent.layout
      const topPosition =
        context.measurement.y + context.measurement.height + tokens.space.xs
      const bottomPosition = topPosition + height
      const safeAreaBottomLimit =
        frame.height -
        platform({
          ios: BOTTOM_INSET_IOS,
          android: BOTTOM_INSET_ANDROID,
          default: 0,
        })
      const diff = bottomPosition - safeAreaBottomLimit
      if (diff > 0) {
        translation = -diff
      } else {
        const distanceMessageFromTop = context.measurement.y - TOP_INSET
        if (distanceMessageFromTop < 0) {
          translation = -Math.max(distanceMessageFromTop, diff)
        }
      }

      if (translation !== 0) {
        translationSV.set(translation)
      }
    },
    [context.measurement, frame.height, insets, translationSV],
  )

  const xOffset = (flatten(style)?.marginLeft as number) ?? 0
  const menuContext = useMemo(() => ({align, xOffset}), [align, xOffset])

  if (!context.isOpen || !context.measurement) return null

  return (
    <Portal>
      <Context.Provider value={context}>
        <MenuContext.Provider value={menuContext}>
          <Backdrop animation={animationSV} onPress={context.close} />
          {context.mode === 'full' && (
            /* containing element - stays the same size, so we measure it
           to determine if a translation is necessary. also has the positioning */
            <Animated.View
              onLayout={onLayout}
              style={[
                a.absolute,
                a.z_10,
                a.mt_xs,
                {
                  width: MENU_WIDTH,
                  top: context.measurement.y + context.measurement.height,
                },
                align === 'left'
                  ? {left: context.measurement.x}
                  : {
                      right:
                        screenWidth -
                        context.measurement.x -
                        context.measurement.width,
                    },
                animatedContainerStyle,
              ]}>
              {/* scaling element - has the scale/fade animation on it */}
              <Animated.View
                style={[
                  a.rounded_md,
                  a.shadow_md,
                  t.atoms.bg_contrast_25,
                  a.w_full,
                  // @ts-ignore react-native-web expects string, and this file is platform-split -sfn
                  // note: above @ts-ignore cannot be a @ts-expect-error because this does not cause an error
                  // in the typecheck CI - presumably because of RNW overriding the types
                  {
                    transformOrigin:
                      // "top right" doesn't seem to work on android, so set explicitly in pixels
                      align === 'left' ? [0, 0, 0] : [MENU_WIDTH, 0, 0],
                  },
                  animatedStyle,
                  style,
                ]}>
                {/* innermost element - needs an overflow: hidden for children, but we also need a shadow,
                so put the shadow on the scaling element and the overflow on the innermost element */}
                <View style={[a.flex_1, a.rounded_md, a.overflow_hidden]}>
                  {label ? (
                    <Text
                      numberOfLines={1}
                      style={[
                        a.pl_md,
                        a.pt_md,
                        a.pr_lg,
                        a.pb_md,
                        a.text_xs,
                        t.atoms.text_contrast_medium,
                      ]}>
                      {label}
                    </Text>
                  ) : null}
                  {flattenReactChildren(children).map((child, i) => {
                    return isValidElement(child) &&
                      (child.type === Item || child.type === Divider) ? (
                      <Fragment key={i}>
                        {cloneElement(child, {
                          // @ts-expect-error not typed
                          style: {
                            borderRadius: 0,
                            borderWidth: 0,
                          },
                        })}
                      </Fragment>
                    ) : null
                  })}
                  {label ? <View style={[a.pb_md]} /> : null}
                </View>
              </Animated.View>
            </Animated.View>
          )}
        </MenuContext.Provider>
      </Context.Provider>
    </Portal>
  )
}

export function Item({
  children,
  label,
  unstyled,
  style,
  onPress,
  position,
  destructive = false,
  ...rest
}: ItemProps) {
  const t = useTheme()
  const context = useContextMenuContext()
  const haptics = useHaptics()
  const {state: focused, onIn: onFocus, onOut: onBlur} = useInteractionState()
  const {
    state: pressed,
    onIn: onPressIn,
    onOut: onPressOut,
  } = useInteractionState()
  const id = useId()
  const {align, xOffset: menuXOffset} = useContextMenuMenuContext()

  const {close, measurement, registerHoverable} = context

  const [layout, setLayout] = useState<LayoutRectangle | null>(null)
  const onTouchUp = useNonReactiveCallback(() => {
    close()
    onPress()
  })

  /*
   * An effect rather than onLayout, because `position` can change after this
   * item's layout - EmojiReactionPicker only knows its position once the whole
   * bar has laid out, and the item's onLayout won't fire again.
   */
  useEffect(() => {
    if (!measurement || !layout) return

    const yOffset = position
      ? position.y
      : measurement.y + measurement.height + tokens.space.xs
    const xOffset = position
      ? position.x
      : align === 'left'
        ? measurement.x + menuXOffset
        : measurement.x + measurement.width - layout.width - menuXOffset

    registerHoverable(
      id,
      {
        width: layout.width,
        height: layout.height,
        y: yOffset + layout.y,
        x: xOffset + layout.x,
      },
      onTouchUp,
    )
  }, [
    id,
    layout,
    measurement,
    registerHoverable,
    onTouchUp,
    align,
    menuXOffset,
    position,
  ])

  const itemContext = useMemo(
    () => ({disabled: Boolean(rest.disabled), destructive}),
    [rest.disabled, destructive],
  )

  return (
    <Pressable
      {...rest}
      onLayout={evt => setLayout(evt.nativeEvent.layout)}
      accessibilityHint=""
      accessibilityLabel={label}
      onFocus={onFocus}
      onBlur={onBlur}
      onPress={e => {
        close()
        onPress?.(e)
      }}
      onPressIn={e => {
        onPressIn()
        rest.onPressIn?.(e)
        haptics.selection()
      }}
      onPressOut={e => {
        onPressOut()
        rest.onPressOut?.(e)
      }}
      style={[
        !unstyled && [
          a.flex_row,
          a.align_center,
          a.px_lg,
          a.gap_sm,
          a.rounded_md,
          t.atoms.bg_contrast_25,
          {minHeight: 44, paddingVertical: 10},
          (focused || pressed || context.hoveredMenuItem === id) &&
            !rest.disabled &&
            t.atoms.bg_contrast_50,
        ],
        style,
      ]}>
      <ItemContext.Provider value={itemContext}>
        {typeof children === 'function'
          ? children(
              (focused || pressed || context.hoveredMenuItem === id) &&
                !rest.disabled,
            )
          : children}
      </ItemContext.Provider>
    </Pressable>
  )
}

function measureView(view: React.ComponentRef<typeof View> | null) {
  if (!view) return Promise.resolve(null)
  return new Promise<Measurement>(resolve => {
    view.measureInWindow((x, y, width, height) =>
      resolve({x, y, width, height}),
    )
  })
}

function getHoveredHoverable(
  evt: PanGestureActiveEvent,
  hoverables: SharedValue<Record<string, {id: string; rect: Measurement}>>,
  translation: SharedValue<number>,
) {
  'worklet'

  const x = evt.absoluteX
  const y = evt.absoluteY
  const yOffset = translation.get()

  const rects = Object.values(hoverables.get())

  for (const {id, rect} of rects) {
    const isWithinLeftBound = x >= rect.x
    const isWithinRightBound = x <= rect.x + rect.width
    const isWithinTopBound = y >= rect.y + yOffset
    const isWithinBottomBound = y <= rect.y + rect.height + yOffset

    if (
      isWithinLeftBound &&
      isWithinRightBound &&
      isWithinTopBound &&
      isWithinBottomBound
    ) {
      return id
    }
  }

  return null
}
