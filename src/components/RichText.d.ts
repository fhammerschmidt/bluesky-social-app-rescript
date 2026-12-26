import {type StyleProp, type TextStyle} from 'react-native'
import {type RichText as RichTextAPI} from '@bsky/sdk/richtext'

import {type TextStyleProp} from '#/alf'
import {type LinkProps} from '#/components/Link'
import {type TextProps} from '#/components/Typography'

export type RichTextProps = TextStyleProp &
  Pick<TextProps, 'selectable' | 'onLayout' | 'onTextLayout'> & {
    value: RichTextAPI | string
    testID?: string
    numberOfLines?: number
    disableLinks?: boolean
    enableTags?: boolean
    authorHandle?: string
    onLinkPress?: LinkProps['onPress']
    interactiveStyle?: StyleProp<TextStyle>
    emojiMultiplier?: number
    shouldProxyLinks?: boolean
    /**
     * Inline view rendered after the text, joined to the last word with a
     * no-break space. On iOS, a line holding only an inline view takes its
     * baseline from the view's height instead of the font, which drops a
     * baseline-aligned suffix out of the clipped text bounds.
     */
    suffix?: React.ReactNode
    /**
     * How far below the text baseline `suffix` extends, in px.
     *
     * Android clips inline views that are translated below the measured text
     * bounds. Reserve matching room there and cancel it with a negative margin
     * so content following the text does not move. iOS does not need this
     * compensation, since a suffix that shares a line with text stays within
     * the text bounds.
     *
     * Overrides any `paddingBottom`/`marginBottom` set via `style` on Android.
     */
    suffixOffset?: number
    /**
     * DANGEROUS: Disable facet lexicon validation
     *
     * `detectFacetsWithoutResolution()` generates technically invalid facets,
     * with a handle in place of the DID. This means that RichText that uses it
     * won't be able to render links.
     *
     * Use with care - only use if you're rendering facets you're generating yourself.
     */
    disableMentionFacetValidation?: true
  }

export function RichText(props: RichTextProps): React.JSX.Element
export const make: typeof RichText
