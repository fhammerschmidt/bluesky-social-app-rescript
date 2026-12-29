import {type StyleProp, type ViewStyle} from 'react-native'
import {type atoms as baseAtoms} from '@bsky.app/alf'

type Transition = ViewStyle &
  React.CSSProperties & {
    transitionProperty: string
    transitionTimingFunction: string
    transitionDuration: string
  }
type Animation = ViewStyle & React.CSSProperties & {animation: string}
type AnimationForwards = Animation & {animationFillMode: string}
export const atoms: typeof baseAtoms & {
  readonly h_full_vh: {height: string} | undefined
  readonly util_screen_outer: StyleProp<ViewStyle>
  readonly bg_transparent: {backgroundColor: 'transparent'}
  readonly aspect_square: {aspectRatio: 1}
  readonly aspect_card: {aspectRatio: number}
  readonly transition_none: {transitionProperty: string} | undefined
  readonly transition_timing_default:
    Omit<Transition, 'transitionProperty'> | undefined
  readonly transition_all: Transition | undefined
  readonly transition_color: Transition | undefined
  readonly transition_opacity: Transition | undefined
  readonly transition_transform: Transition | undefined
  readonly transition_delay_50ms: {transitionDelay: string} | undefined
  readonly fade_in: Animation | undefined
  readonly fade_out: AnimationForwards | undefined
  readonly zoom_in: Animation | undefined
  readonly zoom_out: Animation | undefined
  readonly slide_in_left: Animation | undefined
  readonly slide_out_left: AnimationForwards | undefined
  readonly zoom_fade_in: Animation | undefined
  readonly sr_only:
    | {
        position: string
        width: number
        height: number
        padding: number
        margin: number
        overflow: string
        clip: string
        whiteSpace: string
        borderWidth: number
      }
    | undefined
  readonly scrollbar_offset: {
    transform: Exclude<ViewStyle['transform'], string | undefined>
  }
}
