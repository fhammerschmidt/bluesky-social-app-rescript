import {useEffect, useState} from 'react'
import {StyleSheet, View} from 'react-native'
import {Image as ExpoImage} from 'expo-image'
import {moderatePost, type ModerationDecision} from '@bsky/sdk/moderation'
import {RichText as RichTextAPI} from '@bsky/sdk/richtext'
import {Trans, useLingui} from '@lingui/react/macro'

import {convertCdnPreset} from '#/lib/media/mediaUtil'
import {createSanitizedDisplayName} from '#/lib/moderation/createSanitizedDisplayName'
import {
  getEmbedPlayerMediaType,
  getPlayerAspect,
  parseEmbedPlayerFromUrl,
} from '#/lib/strings/embedPlayer'
import {sanitizeHandle} from '#/lib/strings/handles'
import {isRTLText} from '#/lib/strings/textDirection'
import {toNiceDomain, toShortUrl} from '#/lib/strings/urlHelpers'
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
import {android, atoms as a, flatten, useTheme, utils} from '#/alf'
import {isOnlyEmoji} from '#/alf/typography'
import {Fill} from '#/components/Fill'
import {Bubble_Stroke2_Corner2_Rounded as ReplyIcon} from '#/components/icons/SvgIconBubble'
import {CircleInfo_Stroke2_Corner0_Rounded as InfoIcon} from '#/components/icons/SvgIconCircleInfo'
import {Earth_Stroke2_Corner0_Rounded as GlobeIcon} from '#/components/icons/SvgIconGlobe'
import {Heart2_Stroke2_Corner0_Rounded as LikeIcon} from '#/components/icons/SvgIconHeart2'
import {Play_Filled_Corner0_Rounded as PlayIcon} from '#/components/icons/SvgIconPlay'
import {Repost_Stroke2_Corner2_Rounded as RepostIcon} from '#/components/icons/SvgIconRepost'
import {ConstrainedImage} from '#/components/images/AutoSizedImage'
import {Embed, PostEmbedViewContext} from '#/components/Post/Embed/PostEmbed'
import {Text} from '#/components/Typography'
import {VerificationCheck} from '#/components/verification/VerificationCheck'
import {useSimpleVerificationState} from '#/components/verification/verificationState'
import {app} from '#/lexicons'
import * as bsky from '#/types/bsky'
import {type StorySky} from '../const'
import {getQuotedPostView, getQuotedRecord} from '../useCanSharePostImage'
import {cardWidth as CARD_WIDTH} from './StoryGeometry'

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

/**
 * How long to wait for the post's photos and avatars before showing the story
 * anyway, so a slow or broken image can't hold the screen up for good.
 */
const IMAGE_WAIT_MS = 8000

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
 * The post's photos, video, link card or embedded record. Photos and records
 * use the app's own pieces. Videos, GIFs and link cards are drawn here as
 * stills, since the app's versions are players that start, stop and change on
 * their own, which a picture can't show.
 */
function StoryMedia({
  embed,
  moderation,
  colors,
}: {
  embed: NonNullable<app.bsky.feed.defs.PostView['embed']>
  moderation: ModerationDecision | undefined
  colors: CardColors
}) {
  const photos = getStoryPhotos(embed)
  if (photos) {
    return <StoryPhotos photos={photos} />
  }
  if (bsky.isType(app.bsky.embed.video.view, embed)) {
    return <StoryVideo video={embed} />
  }
  if (bsky.isType(app.bsky.embed.external.view, embed)) {
    return <StoryLinkCard link={embed.external} colors={colors} />
  }
  return (
    <Embed
      embed={embed}
      moderation={moderation}
      viewContext={PostEmbedViewContext.Feed}
      allowNestedQuotes={false}
    />
  )
}

/** The most photos the story draws, as the feed's grid holds. */
const MAX_PHOTOS = 4

/**
 * The photos of an image or gallery embed, ready for the story: alt text
 * cleared, so they don't show the ALT badge in the picture (the text stays on
 * the original post), the full-size versions, since the feed's smaller ones
 * look soft at 1080x1920, and at most `MAX_PHOTOS` of them.
 */
function getStoryPhotos(
  embed: unknown,
): app.bsky.embed.images.ViewImage[] | undefined {
  let photos: app.bsky.embed.images.ViewImage[] | undefined
  if (bsky.isType(app.bsky.embed.images.view, embed)) {
    photos = embed.images
  } else if (bsky.isType(app.bsky.embed.gallery.view, embed)) {
    photos = embed.items
      .filter(item => bsky.isType(app.bsky.embed.gallery.viewImage, item))
      .map(item => ({
        thumb: item.fullsize,
        fullsize: item.fullsize,
        alt: '',
        aspectRatio: item.aspectRatio,
      }))
  }
  if (!photos?.length) return undefined
  return photos
    .slice(0, MAX_PHOTOS)
    .map(img => ({...img, alt: '', thumb: img.fullsize}))
}

/**
 * Photos as the feed lays them out: one on its own, more in a grid. Never the
 * feed's sideways-scrolling gallery, which a picture would cut off.
 */
function StoryPhotos({photos}: {photos: app.bsky.embed.images.ViewImage[]}) {
  if (photos.length === 1) {
    const dims = photos[0].aspectRatio
    const ratio = dims && dims.height > 0 ? dims.width / dims.height : NaN
    return (
      <View style={[a.mt_sm]}>
        <ConstrainedImage
          // At most 1:2, like the feed
          aspectRatio={
            Number.isFinite(ratio) && ratio > 0 ? Math.max(ratio, 1 / 2) : 1
          }>
          <StoryPhoto photo={photos[0]} />
        </ConstrainedImage>
      </View>
    )
  }

  /*
   * The feed's grid (`ImageLayoutGrid`) in its proportions, but drawn here:
   * its two- and three-photo rows stretch with `flex: 1`, which comes out
   * zero high on this card, and its photos carry the feed's tap targets.
   */
  const square = {flex: 1, aspectRatio: 1}
  return (
    <View style={[a.mt_sm, a.gap_xs, a.rounded_md, a.overflow_hidden]}>
      {photos.length === 2 ? (
        <View style={[a.flex_row, a.gap_xs]}>
          <StoryPhoto photo={photos[0]} style={square} />
          <StoryPhoto photo={photos[1]} style={square} />
        </View>
      ) : photos.length === 3 ? (
        <View style={[a.flex_row, a.gap_xs]}>
          <StoryPhoto photo={photos[0]} style={square} />
          <View style={[square, a.gap_xs]}>
            <StoryPhoto photo={photos[1]} style={a.flex_1} />
            <StoryPhoto photo={photos[2]} style={a.flex_1} />
          </View>
        </View>
      ) : (
        <>
          <View style={[a.flex_row, a.gap_xs]}>
            <StoryPhoto photo={photos[0]} style={{flex: 1, aspectRatio: 1.5}} />
            <StoryPhoto photo={photos[1]} style={{flex: 1, aspectRatio: 1.5}} />
          </View>
          <View style={[a.flex_row, a.gap_xs]}>
            <StoryPhoto photo={photos[2]} style={{flex: 1, aspectRatio: 1.5}} />
            <StoryPhoto photo={photos[3]} style={{flex: 1, aspectRatio: 1.5}} />
          </View>
        </>
      )}
    </View>
  )
}

/** One photo, filling the space it's given. */
function StoryPhoto({
  photo,
  style,
}: {
  photo: app.bsky.embed.images.ViewImage
  style?: React.ComponentProps<typeof View>['style']
}) {
  const t = useTheme()
  return (
    <View style={[a.flex_1, t.atoms.bg_contrast_25, style]}>
      <ExpoImage
        source={{uri: photo.fullsize}}
        contentFit="cover"
        accessibilityIgnoresInvertColors
        style={[a.flex_1]}
      />
    </View>
  )
}

/** A video as its thumbnail, sized like the feed's player. */
function StoryVideo({video}: {video: app.bsky.embed.video.View}) {
  const dims = video.aspectRatio
  const ratio = dims ? dims.width / dims.height : NaN
  return (
    <StoryStill
      uri={video.thumbnail}
      // At most 1:2, like the feed
      aspectRatio={
        Number.isFinite(ratio) && ratio > 0 ? Math.max(ratio, 1 / 2) : 1
      }
      minMobileAspectRatio={14 / 9}
      isGif={video.presentation === 'gif'}
    />
  )
}

/**
 * A still of a video or GIF with a play button over it, as the feed shows one
 * that isn't playing. GIFs also get the feed's dimming and GIF badge.
 */
function StoryStill({
  uri,
  aspectRatio,
  minMobileAspectRatio,
  isGif = false,
}: {
  uri: string | undefined
  aspectRatio: number
  minMobileAspectRatio?: number
  isGif?: boolean
}) {
  const t = useTheme()
  return (
    <ConstrainedImage
      aspectRatio={aspectRatio}
      minMobileAspectRatio={minMobileAspectRatio}>
      {uri ? (
        <ExpoImage
          source={{uri}}
          contentFit="cover"
          accessibilityIgnoresInvertColors
          style={[a.flex_1]}
        />
      ) : null}
      {isGif && (
        <Fill
          style={[
            t.name === 'light' ? t.atoms.bg_contrast_975 : t.atoms.bg,
            {opacity: 0.2},
          ]}
        />
      )}
      <View style={[a.absolute, a.inset_0, a.align_center, a.justify_center]}>
        <StoryPlayButton />
      </View>
      {isGif && (
        <View
          style={[
            a.absolute,
            a.rounded_sm,
            a.p_xs,
            t.atoms.bg_contrast_25,
            {bottom: a.p_xs.padding, right: a.p_xs.padding, opacity: 0.8},
          ]}>
          <Text style={[a.font_bold, {fontSize: 8}]}>
            <Trans>GIF</Trans>
          </Text>
        </View>
      )}
    </ConstrainedImage>
  )
}

/**
 * The feed's play button (`PlayButtonIcon`), redrawn for capture. Android left
 * that one out of the captured image, though it showed in the live story. Its
 * circle is the only part of the story with an `elevation` shadow, and other
 * faded views (the GIF badge) capture fine, so this one has no elevation and
 * fades through its color.
 */
function StoryPlayButton({size = 32}: {size?: number}) {
  const t = useTheme()
  const bg = t.name === 'light' ? t.palette.contrast_25 : t.palette.contrast_975
  const fg = t.name === 'light' ? t.palette.contrast_975 : t.palette.contrast_25
  return (
    <View
      style={[
        a.rounded_full,
        a.align_center,
        a.justify_center,
        {
          width: size + size / 1.5,
          height: size + size / 1.5,
          backgroundColor: utils.alpha(bg, 0.7),
        },
      ]}>
      <PlayIcon width={size} fill={fg} />
    </View>
  )
}

/**
 * A link card like the feed's: its image, title, description and site. GIF
 * links are drawn as the GIF, and video links (YouTube and the like) get a
 * play button on their image.
 */
function StoryLinkCard({
  link,
  colors: c,
}: {
  link: app.bsky.embed.external.ViewExternal
  colors: CardColors
}) {
  const player = parseEmbedPlayerFromUrl(link.uri)
  const playerKind = player ? getEmbedPlayerMediaType(player.type) : undefined

  if (player && playerKind === 'gif' && link.thumb) {
    const ratio = player.dimensions
      ? player.dimensions.width / player.dimensions.height
      : NaN
    return (
      <StoryStill
        uri={link.thumb}
        aspectRatio={
          Number.isFinite(ratio) && ratio > 0 ? Math.max(ratio, 1 / 2) : 1
        }
        isGif
      />
    )
  }

  const isVideo = !!player && playerKind === 'video'
  const imageAspect =
    player && isVideo
      ? (getPlayerAspect({type: player.type, hasThumb: true, width: CARD_WIDTH})
          .aspectRatio ?? 16 / 9)
      : a.aspect_card.aspectRatio
  return (
    <View
      style={[
        a.w_full,
        a.rounded_md,
        a.overflow_hidden,
        a.border,
        {borderColor: c.hairline},
      ]}>
      {link.thumb ? (
        <View
          style={[
            a.border_b,
            {aspectRatio: imageAspect, borderColor: c.hairline},
          ]}>
          <ExpoImage
            source={{uri: link.thumb}}
            contentFit="cover"
            accessibilityIgnoresInvertColors
            style={[a.flex_1]}
          />
          {isVideo && (
            <View
              style={[a.absolute, a.inset_0, a.align_center, a.justify_center]}>
              <StoryPlayButton />
            </View>
          )}
        </View>
      ) : null}
      <View style={[a.px_sm, a.pt_sm, a.pb_xs, {gap: 3}]}>
        <Text
          emoji
          numberOfLines={2}
          style={[
            a.text_sm,
            a.font_semi_bold,
            a.leading_snug,
            {color: c.text},
          ]}>
          {link.title || link.uri}
        </Text>
        {link.description ? (
          <Text
            emoji
            numberOfLines={2}
            style={[a.text_xs, a.leading_snug, {color: c.text}]}>
            {link.description}
          </Text>
        ) : null}
      </View>
      <View
        style={[
          a.flex_row,
          a.align_center,
          a.gap_2xs,
          a.mx_sm,
          a.pb_sm,
          {paddingTop: 6, borderTopWidth: 1, borderTopColor: c.hairline},
        ]}>
        <GlobeIcon size="xs" fill={c.muted} />
        <Text numberOfLines={1} style={[a.text_2xs, {color: c.muted}]}>
          {toNiceDomain(link.uri)}
        </Text>
      </View>
    </View>
  )
}

/**
 * Downloads the post's photos and avatars ahead of time, and says when
 * they're in (or `IMAGE_WAIT_MS` has passed), so they're drawn into the image
 * rather than left blank.
 */
export function usePrefetchedImages(post: app.bsky.feed.defs.PostView) {
  const [isDone, setIsDone] = useState(() => getImageUrls(post).length === 0)
  useEffect(() => {
    const urls = getImageUrls(post)
    if (!urls.length) return
    let cancelled = false
    const done = () => {
      if (!cancelled) setIsDone(true)
    }
    const timer = setTimeout(done, IMAGE_WAIT_MS)
    ExpoImage.prefetch(urls, 'memory-disk').then(done, done)
    return () => {
      cancelled = true
      clearTimeout(timer)
    }
  }, [post])
  return isDone
}

/**
 * The URLs the story draws: avatars at the size `UserAvatar` asks for, the
 * full-size photos `getStoryPhotos` picks, and the link card's image or the
 * video's thumbnail.
 */
function getImageUrls(post: app.bsky.feed.defs.PostView): string[] {
  const urls: string[] = []
  const addAvatar = (avatar?: string) => {
    if (avatar) urls.push(convertCdnPreset(avatar, 'avatar_thumbnail'))
  }
  const addMedia = (embed: unknown) => {
    const photos = getStoryPhotos(embed)
    if (photos) {
      urls.push(...photos.map(img => img.fullsize))
    } else if (bsky.isType(app.bsky.embed.video.view, embed)) {
      if (embed.thumbnail) urls.push(embed.thumbnail)
    } else if (bsky.isType(app.bsky.embed.external.view, embed)) {
      if (embed.external.thumb) urls.push(embed.external.thumb)
    }
  }
  addAvatar(post.author.avatar)
  const {media, quoted} = getStoryEmbed(post)
  addMedia(media)
  // A quote is drawn as its author and text, without its own media
  addAvatar(quoted?.author.avatar)
  return urls
}

type QuotedPost = {
  author: app.bsky.actor.defs.ProfileViewBasic
  richText: RichTextAPI
  /** Where the quote sits in its author's thread, drawn as "3/5". */
  numbering: ThreadItemPostNumbering
  /** The quote as a post view, to moderate its author's avatar and name. */
  view: app.bsky.feed.defs.PostView
}

/** Why a quoted post can't be shown. */
type UnavailableQuote = 'deleted' | 'blocked' | 'removed'

/**
 * Splits the post's embed into what the story draws: its media (photos,
 * video, link card), drawn by `StoryMedia`, and a quoted post, drawn as a
 * small quote card, or a note if it can't be shown. Anything else quoted,
 * like a feed, counts as media.
 */
function getStoryEmbed(post: app.bsky.feed.defs.PostView): {
  media?: NonNullable<app.bsky.feed.defs.PostView['embed']>
  quoted?: QuotedPost
  unavailable?: UnavailableQuote
} {
  const embed = post.embed
  if (!embed) return {}
  const unavailable = getUnavailableQuote(embed)
  const record = getQuotedRecord(post)
  const view = getQuotedPostView(post)
  const value = bsky.isType(app.bsky.feed.post, view?.record)
    ? view.record
    : undefined
  const quoted =
    record && view
      ? {
          author: view.author,
          richText: new RichTextAPI({
            text: value?.text ?? '',
            facets: value?.facets,
          }),
          numbering: {
            opThreadPostIndex: record.opThreadPostIndex,
            opThreadPostCount: record.opThreadPostCount,
          },
          view,
        }
      : undefined
  if (bsky.isType(app.bsky.embed.recordWithMedia.view, embed)) {
    return {media: embed.media, quoted, unavailable}
  }
  if (bsky.isType(app.bsky.embed.record.view, embed)) {
    if (quoted) return {quoted}
    if (unavailable) return {unavailable}
    return {media: embed}
  }
  return {media: embed}
}

function getUnavailableQuote(embed: unknown): UnavailableQuote | undefined {
  const record = bsky.isType(app.bsky.embed.record.view, embed)
    ? embed.record
    : bsky.isType(app.bsky.embed.recordWithMedia.view, embed)
      ? embed.record.record
      : undefined
  if (bsky.isType(app.bsky.embed.record.viewNotFound, record)) return 'deleted'
  if (bsky.isType(app.bsky.embed.record.viewBlocked, record)) return 'blocked'
  if (bsky.isType(app.bsky.embed.record.viewDetached, record)) return 'removed'
  return undefined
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
