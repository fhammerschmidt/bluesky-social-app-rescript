import {Dimensions} from 'react-native'

import {
  type EmbedPlayerType,
  exemptExternalEmbedSources,
  getEmbedPlayerMediaType,
  getPlayerAspect,
  parseEmbedPlayerFromUrl,
} from '#/lib/strings/embedPlayer'

describe.each([
  'https://youtu.be/videoId',
  'https://www.youtube.com/watch?v=videoId',
])('YouTube start time for %s', videoUrl => {
  it.each([
    ['1h', 3600],
    ['2m', 120],
    ['1h3s', 3603],
    ['90', 90],
    ['90s', 90],
  ])('converts t=%s to %i seconds', (timestamp, seconds) => {
    const url = new URL(videoUrl)
    url.searchParams.set('t', timestamp)

    expect(parseEmbedPlayerFromUrl(url.href)?.playerUri).toBe(
      `https://bsky.app/iframe/youtube.html?videoId=videoId&start=${seconds}`,
    )
  })

  it.each([null, '', 'invalid', '-30', '1m30sfoo'])(
    'defaults to zero for missing or invalid t=%s',
    timestamp => {
      const url = new URL(videoUrl)
      if (timestamp !== null) url.searchParams.set('t', timestamp)

      expect(parseEmbedPlayerFromUrl(url.href)?.playerUri).toBe(
        'https://bsky.app/iframe/youtube.html?videoId=videoId&start=0',
      )
    },
  )
})

describe.each(['staging.freemix.fm', 'app.freemix.fm'])(
  'FreeMix tracks on %s',
  host => {
    const actor = 'remixer.pds.staging.freemix.fm'
    const rkey = '3mx5yed3u7m2u'

    it.each(['', '/', '?ref=share#player'])(
      'embeds an actor-qualified track with suffix %s',
      suffix => {
        expect(
          parseEmbedPlayerFromUrl(
            `https://${host}/track/${actor}/${rkey}${suffix}`,
          ),
        ).toEqual({
          type: 'freemix_track',
          source: 'freemix',
          playerUri: `https://${host}/embed/${actor}/${rkey}`,
        })
      },
    )

    it.each([
      `/track/${actor}/${rkey}/tree`,
      `/track/${actor}/invalid`,
      `/track/${actor}/3mx5yed3u7m21`,
      `/track/${actor}`,
      `/track/${rkey}`,
      `/track//${rkey}`,
      `/profile/${actor}/${rkey}`,
    ])('does not embed unsupported path %s', path => {
      expect(parseEmbedPlayerFromUrl(`https://${host}${path}`)).toBeUndefined()
    })
  },
)

it.each(['freemix.fm', 'www.freemix.fm', 'staging.freemix.fm.example.com'])(
  'does not embed FreeMix tracks on unsupported host %s',
  host => {
    expect(
      parseEmbedPlayerFromUrl(
        `https://${host}/track/remixer.pds.staging.freemix.fm/3mx5yed3u7m2u`,
      ),
    ).toBeUndefined()
  },
)

describe('getEmbedPlayerMediaType', () => {
  it.each<
    readonly [EmbedPlayerType, ReturnType<typeof getEmbedPlayerMediaType>]
  >([
    ['youtube_video', 'video'],
    ['youtube_short', 'video'],
    ['twitch_video', 'video'],
    ['vimeo_video', 'video'],
    ['spotify_song', 'audio'],
    ['soundcloud_set', 'audio'],
    ['apple_music_album', 'audio'],
    ['bandcamp_track', 'audio'],
    ['freemix_track', 'audio'],
    ['giphy_gif', 'gif'],
    ['flickr_album', 'other'],
  ])('classifies %s as %s', (type, expected) => {
    expect(getEmbedPlayerMediaType(type)).toBe(expected)
  })
})

describe('getPlayerAspect', () => {
  afterEach(() => jest.restoreAllMocks())

  it('updates portrait video sizing when the app window is resized', () => {
    const dimensions = jest.spyOn(Dimensions, 'get')
    const params = {type: 'youtube_short', hasThumb: true, width: 600} as const

    dimensions.mockReturnValue({
      width: 1024,
      height: 1366,
      scale: 2,
      fontScale: 1,
    })
    expect(getPlayerAspect(params)).toEqual({aspectRatio: (9 / 16) * 1.5})

    dimensions.mockReturnValue({
      width: 1024,
      height: 599,
      scale: 2,
      fontScale: 1,
    })
    expect(getPlayerAspect(params)).toEqual({aspectRatio: (9 / 16) * 1.75})
    expect(dimensions).toHaveBeenLastCalledWith('window')

    dimensions.mockReturnValue({
      width: 744,
      height: 1133,
      scale: 2,
      fontScale: 1,
    })
    expect(getPlayerAspect(params)).toEqual({aspectRatio: (9 / 16) * 1.5})
  })

  it('preserves the placeholder aspect without a thumbnail', () => {
    expect(
      getPlayerAspect({type: 'youtube_short', hasThumb: false, width: 600}),
    ).toEqual({aspectRatio: 16 / 9})
  })
})

describe('embed provider compatibility', () => {
  it('keeps the existing consent exemption list exact', () => {
    expect([...exemptExternalEmbedSources]).toEqual(['tenor', 'klipy'])
  })

  it('keeps explicit undefined fields in provider results', () => {
    expect(
      parseEmbedPlayerFromUrl('https://www.youtube.com/watch?v=example'),
    ).toStrictEqual({
      type: 'youtube_video',
      source: 'youtube',
      hideDetails: undefined,
      playerUri: 'https://bsky.app/iframe/youtube.html?videoId=example&start=0',
    })
    expect(
      parseEmbedPlayerFromUrl(
        'https://media.tenor.com/abcAAAAC/f.gif?hh=200&ww=300',
      ),
    ).toStrictEqual({
      type: 'tenor_gif',
      source: 'tenor',
      isGif: true,
      hideDetails: true,
      playerUri: 'https://t.gifs.bsky.app/abcAAAAM/f.gif',
      playerSources: undefined,
      dimensions: {height: 200, width: 300},
    })
  })

  it.each([
    'youtube.com.example.test',
    'tenor.com.example.test',
    'static.klipy.example.test',
  ])('does not embed unrelated host %s', host => {
    expect(
      parseEmbedPlayerFromUrl(`https://${host}/watch?v=example`),
    ).toBeUndefined()
  })
})

it('keeps Spotify type precedence even when both URL path segments look like recognized types', () => {
  const precedence = ['playlist', 'album', 'track', 'episode', 'show'] as const
  for (const [firstIndex, first] of precedence.entries())
    for (const [secondIndex, second] of precedence.entries()) {
      const kind = precedence[Math.min(firstIndex, secondIndex)]
      const parsed = parseEmbedPlayerFromUrl(
        `https://open.spotify.com/${first}/${second}/an-example-id`,
      )
      expect(parsed?.playerUri).toBe(
        `https://open.spotify.com/embed/${kind}/an-example-id`,
      )
      expect(parsed?.type).toBe(
        kind === 'playlist'
          ? 'spotify_playlist'
          : kind === 'album'
            ? 'spotify_album'
            : 'spotify_song',
      )
    }
})
