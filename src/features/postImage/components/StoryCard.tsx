import {StyleSheet, View} from 'react-native'
import {moderatePost} from '@bsky/sdk/moderation'
import {RichText as RichTextAPI} from '@bsky/sdk/richtext'
import {Trans, useLingui} from '@lingui/react/macro'

import {createSanitizedDisplayName} from '#/lib/moderation/createSanitizedDisplayName'
import {sanitizeHandle} from '#/lib/strings/handles'
import {isRTLText} from '#/lib/strings/textDirection'
import {toShortUrl} from '#/lib/strings/urlHelpers'
import {useModerationOpts} from '#/state/preferences/moderation-opts'
import {formatCount} from '#/view/com/util/numeric/format'
import {UserAvatar} from '#/view/com/util/UserAvatar'
import {Logomark} from '#/view/icons/Logomark'
import {
  POST_NUMBER_INLINE_OFFSET,
  ThreadItemPostNumber,
  type ThreadItemPostNumbering,
  useHasThreadItemPostNumber,
} from '#/screens/PostThread/components/ThreadItemPostNumber'
import {android, atoms as a, flatten, useTheme} from '#/alf'
import {isOnlyEmoji} from '#/alf/typography'
import {Bubble_Stroke2_Corner2_Rounded as ReplyIcon} from '#/components/icons/SvgIconBubble'
import {CircleInfo_Stroke2_Corner0_Rounded as InfoIcon} from '#/components/icons/SvgIconCircleInfo'
import {Heart2_Stroke2_Corner0_Rounded as LikeIcon} from '#/components/icons/SvgIconHeart2'
import {Repost_Stroke2_Corner2_Rounded as RepostIcon} from '#/components/icons/SvgIconRepost'
import {Text} from '#/components/Typography'
import {VerificationCheck} from '#/components/verification/VerificationCheck'
import {useSimpleVerificationState} from '#/components/verification/verificationState'
import {app} from '#/lexicons'
import * as bsky from '#/types/bsky'
import {type StorySky} from '../const'
import {cardWidth as CARD_WIDTH} from './StoryGeometry'
import {StoryMedia} from './StoryMedia'
import {
  getStoryEmbed,
  type QuotedPost,
  type UnavailableQuote,
} from './StoryMediaModel'

/** The card's colors on the day sky. */
const DAY_CARD = {
  background: '#FFFFFF',
  text: '#232E3E',
  muted: '#8492A6',
  hairline: '#EBEEF2',
  /** Links, mentions and hashtags in the post's text. */
  link: '#0560FF',
  /** Edge around the card. The white card needs none on the blue sky. */
  outline: 'transparent',
}

type CardColors = typeof DAY_CARD

/**
 * The card's colors: fixed ones on the day sky, the app's Dim theme at
 * night.
 * Must be called inside the card's ThemeProvider.
 */
function useCardColors(sky: StorySky): CardColors {
  const t = useTheme()
  if (sky === 'day') return DAY_CARD
  return {
    background: t.atoms.bg.backgroundColor,
    text: t.atoms.text.color,
    muted: t.atoms.text_contrast_medium.color,
    hairline: t.atoms.border_contrast_low.borderColor,
    link: t.atoms.text_link.color,
    // A light edge so the dark card separates from the night sky
    outline: 'rgba(255,255,255,0.16)',
  }
}
const BLUE = '#0560FF'

/** Lines of text kept when the post also has media or a quote. */
const MAX_LINES_WITH_EMBED = 6
/** Lines of a quoted post's text. */
const MAX_QUOTE_LINES = 4
/** How much bigger a post of only emoji draws them, as the app's RichText. */
const EMOJI_ONLY_SCALE = 1.85

export function StoryCard({
  post,
  postNumbering,
  text,
  record,
  sky,
  mediaScale,
  onMediaLayout,
}: {
  post: app.bsky.feed.defs.PostView
  postNumbering: ThreadItemPostNumbering | undefined
  text: string
  record: app.bsky.feed.post.Main | undefined
  sky: StorySky
  /** How wide the media is drawn, as a share of the card's width. */
  mediaScale: number
  /** Called with the media's height whenever it's laid out. */
  onMediaLayout: (height: number) => void
}) {
  const c = useCardColors(sky)
  const {i18n} = useLingui()
  const moderationOpts = useModerationOpts()
  const moderation = moderationOpts
    ? moderatePost(post, moderationOpts)
    : undefined
  const displayName = createSanitizedDisplayName(
    post.author,
    false,
    moderation?.ui('displayName'),
  )
  const verification = useSimpleVerificationState({profile: post.author})
  const richText = new RichTextAPI({text, facets: record?.facets})
  const {media, quoted, unavailable} = getStoryEmbed(post)
  // Short posts get bigger type
  const textSize = text.length < 160 ? a.text_md : a.text_sm
  const showPostNumber = useHasThreadItemPostNumber(postNumbering)
  const isTextCapped = !!(media || quoted || unavailable)

  const stats = [
    {key: 'like', icon: LikeIcon, count: post.likeCount ?? 0},
    {key: 'reply', icon: ReplyIcon, count: post.replyCount ?? 0},
    {key: 'repost', icon: RepostIcon, count: post.repostCount ?? 0},
  ].filter(stat => stat.count > 0)

  return (
    <View
      style={{
        width: CARD_WIDTH,
        paddingTop: 44 / 3,
        paddingHorizontal: 16,
        paddingBottom: 14,
        borderRadius: 80 / 3,
        borderCurve: 'continuous',
        backgroundColor: c.background,
        borderWidth: StyleSheet.hairlineWidth * 2,
        borderColor: c.outline,
        /*
         * A box shadow, not the shadow props: Android ignores those and leaves
         * elevation shadows out of captures. Small enough to fade out within
         * the card-only image's margin.
         */
        boxShadow: '0 4px 16px rgba(0, 40, 120, 0.1)',
      }}>
      <Butterfly />
      <View
        style={[
          a.flex_row,
          a.align_center,
          a.gap_sm,
          a.mb_sm,
          {paddingRight: 88 / 3},
        ]}>
        <UserAvatar
          avatar={post.author.avatar}
          size={92 / 3}
          type={post.author.associated?.labeler ? 'labeler' : 'user'}
          moderation={moderation?.ui('avatar')}
        />
        <View style={[a.flex_1]}>
          <View style={[a.flex_row, a.align_center]}>
            <Text
              emoji
              numberOfLines={1}
              style={[a.flex_shrink, a.text_sm, a.font_bold, {color: c.text}]}>
              {displayName}
            </Text>
            {/*
             * Just the checkmark: other badges (like beta) only mean something
             * inside the app.
             */}
            {verification.showBadge && (
              <View style={[a.pl_2xs]}>
                <VerificationCheck
                  verifier={verification.role === 'verifier'}
                  width={10}
                />
              </View>
            )}
          </View>
          <Text numberOfLines={1} style={[a.text_xs, {color: c.muted}]}>
            {sanitizeHandle(post.author.handle, '@')}
          </Text>
        </View>
      </View>

      {text.trim() ? (
        <StoryRichText
          value={richText}
          colors={c}
          numberOfLines={isTextCapped ? MAX_LINES_WITH_EMBED : undefined}
          style={[textSize, a.leading_snug]}
          suffix={
            showPostNumber && !isTextCapped ? (
              <ThreadItemPostNumber value={postNumbering} />
            ) : undefined
          }
        />
      ) : null}
      {/*
       * As in the thread, the number gets its own line when there's no text.
       * So does capped text, which would cut off a number at its end.
       */}
      {showPostNumber && (!text.trim() || isTextCapped) ? (
        <View style={[!!text.trim() && a.mt_xs]}>
          <ThreadItemPostNumber inline={false} value={postNumbering} />
        </View>
      ) : null}

      {media ? (
        <View
          // Narrowed media sits on the left, like media in the feed
          style={[a.mt_sm, a.align_start]}
          onLayout={e => onMediaLayout(e.nativeEvent.layout.height)}>
          <View style={{width: `${mediaScale * 100}%`}}>
            <StoryMedia embed={media} moderation={moderation} colors={c} />
          </View>
        </View>
      ) : null}
      {quoted ? <StoryQuote quoted={quoted} colors={c} /> : null}
      {unavailable ? (
        <StoryUnavailableQuote reason={unavailable} colors={c} />
      ) : null}

      <Text style={[a.mt_sm, a.text_2xs, {color: c.muted}]}>
        {i18n.date(new Date(post.indexedAt), {dateStyle: 'long'})}
      </Text>

      {/* Counts on the left, the site the post lives on at the right */}
      <View
        style={[
          a.flex_row,
          a.align_center,
          a.gap_md,
          a.mt_xs,
          {
            paddingTop: 6,
            borderTopWidth: 1,
            borderTopColor: c.hairline,
          },
        ]}>
        {stats.map(({key, icon: Icon, count}) => (
          <View key={key} style={[a.flex_row, a.align_center, a.gap_xs]}>
            <Icon width={44 / 3} fill={c.text} />
            <Text style={[a.text_2xs, a.font_semi_bold, {color: c.text}]}>
              {formatCount(i18n, count)}
            </Text>
          </View>
        ))}
        <Text
          style={[
            a.text_2xs,
            a.font_medium,
            // The date's size, the counts' color
            {marginLeft: 'auto', color: c.text},
          ]}>
          bsky.app
        </Text>
      </View>
    </View>
  )
}

/**
 * The post's text with its links, mentions and hashtags in the link color, as
 * in the app. They're plain text, not links, since this ends up as a picture.
 */
function StoryRichText({
  value,
  colors: c,
  numberOfLines,
  style,
  suffix,
}: {
  value: RichTextAPI
  colors: CardColors
  numberOfLines?: number
  style: React.ComponentProps<typeof Text>['style']
  /** Drawn inline after the text, like the thread's post number. */
  suffix?: React.ReactNode
}) {
  const text = value.text
  /*
   * As the app's RichText: right-to-left text aligns right, and a post of
   * only emoji draws them bigger.
   */
  const isEmojiOnly = !value.facets?.length && isOnlyEmoji(text)
  const fontSize = flatten(style)?.fontSize ?? a.text_sm.fontSize
  const baseStyle = [
    style,
    isRTLText(text) ? {textAlign: 'right' as const} : null,
    isEmojiOnly ? {fontSize: fontSize * EMOJI_ONLY_SCALE} : null,
  ]
  const textStyle = [baseStyle, {color: c.text}]
  const linkStyle = [baseStyle, {color: c.link}]
  const segments: React.ReactNode[] = []
  let key = 0
  for (const segment of value.segments()) {
    const {link, mention, tag} = segment
    if (link && bsky.matches(app.bsky.richtext.facet.link, link)) {
      segments.push(
        <Text key={key} emoji style={linkStyle}>
          {toShortUrl(segment.text)}
        </Text>,
      )
    } else if (
      (mention && bsky.matches(app.bsky.richtext.facet.mention, mention)) ||
      (tag && bsky.matches(app.bsky.richtext.facet.tag, tag))
    ) {
      segments.push(
        <Text key={key} emoji style={linkStyle}>
          {segment.text}
        </Text>,
      )
    } else {
      segments.push(segment.text)
    }
    key++
  }
  return (
    <Text
      emoji
      numberOfLines={numberOfLines}
      style={[
        textStyle,
        // Room for the suffix, which Android draws below the baseline
        suffix
          ? android({
              paddingBottom: POST_NUMBER_INLINE_OFFSET,
              marginBottom: -POST_NUMBER_INLINE_OFFSET,
            })
          : null,
      ]}>
      {segments}
      {suffix ? ' ' : null}
      {suffix}
    </Text>
  )
}

/**
 * In place of a quoted post that's gone, as the feed shows it, but in the
 * card's colors. The feed's version takes the app's own theme, which can be
 * the opposite of the card's.
 */
function StoryUnavailableQuote({
  reason,
  colors: c,
}: {
  reason: UnavailableQuote
  colors: CardColors
}) {
  return (
    <View
      style={[
        a.mt_sm,
        a.flex_row,
        a.align_center,
        a.gap_xs,
        a.p_md,
        a.rounded_sm,
        {borderWidth: 1, borderColor: c.hairline},
      ]}>
      <InfoIcon size="sm" fill={c.muted} />
      <Text style={[a.text_sm, {color: c.muted}]}>
        {reason === 'deleted' ? (
          <Trans>Deleted</Trans>
        ) : reason === 'blocked' ? (
          <Trans>Blocked</Trans>
        ) : (
          <Trans>Removed by author</Trans>
        )}
      </Text>
    </View>
  )
}

function StoryQuote({
  quoted,
  colors: c,
}: {
  quoted: QuotedPost
  colors: CardColors
}) {
  const moderationOpts = useModerationOpts()
  // Its own moderation: the quoting post's would only downgrade these labels
  const moderation = moderationOpts
    ? moderatePost(quoted.view, moderationOpts)
    : undefined
  const name = createSanitizedDisplayName(
    quoted.author,
    false,
    moderation?.ui('displayName'),
  )
  const showPostNumber = useHasThreadItemPostNumber(quoted.numbering)
  return (
    <View
      style={[
        a.mt_sm,
        a.py_sm,
        a.px_sm,
        {
          borderWidth: 1,
          borderColor: c.hairline,
          borderRadius: 14,
          borderCurve: 'continuous',
        },
      ]}>
      <View style={[a.flex_row, a.align_center, a.gap_xs, a.mb_xs]}>
        <UserAvatar
          avatar={quoted.author.avatar}
          size={40 / 3}
          moderation={moderation?.ui('avatar')}
          type={quoted.author.associated?.labeler ? 'labeler' : 'user'}
        />
        <Text
          emoji
          numberOfLines={1}
          style={[a.flex_shrink, a.text_2xs, a.font_bold, {color: c.text}]}>
          {name}
        </Text>
        <Text
          numberOfLines={1}
          style={[a.flex_shrink, a.text_2xs, {color: c.muted}]}>
          {sanitizeHandle(quoted.author.handle, '@')}
        </Text>
      </View>
      {quoted.richText.text.trim() ? (
        <StoryRichText
          value={quoted.richText}
          colors={c}
          numberOfLines={MAX_QUOTE_LINES}
          style={[a.text_sm, a.leading_snug]}
        />
      ) : null}
      {/* On its own line, since the capped text would cut it off */}
      {showPostNumber ? (
        <View style={[!!quoted.richText.text.trim() && a.mt_xs]}>
          <ThreadItemPostNumber inline={false} value={quoted.numbering} />
        </View>
      ) : null}
    </View>
  )
}

/** The blue butterfly in the card's top right. */
function Butterfly() {
  return (
    <View style={[a.absolute, {top: 18, right: 18, zIndex: 2}]}>
      <Logomark width={64 / 3} fill={BLUE} />
    </View>
  )
}
