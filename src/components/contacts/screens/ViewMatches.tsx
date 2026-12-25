import {useCallback, useMemo, useRef, useState} from 'react'
import {View} from 'react-native'
import {useSafeAreaInsets} from 'react-native-safe-area-context'
import {type DidString} from '@atproto/syntax'
import {msg} from '@lingui/core/macro'
import {useLingui} from '@lingui/react'
import {Plural, Trans} from '@lingui/react/macro'
import {useMutation, useQueryClient} from '@tanstack/react-query'

import {wait} from '#/lib/async/wait'
import {cleanError, isNetworkError} from '#/lib/strings/errors'
import {logger} from '#/logger'
import {updateProfileShadow} from '#/state/cache/profile-shadow'
import {useModerationOpts} from '#/state/preferences/moderation-opts'
import {
  optimisticRemoveMatch,
  useMatchesPassthroughQuery,
} from '#/state/queries/findContactsQueries'
import {useAppviewClient, usePdsClient} from '#/state/session'
import {List, type ListMethods} from '#/view/com/util/List'
import {OnboardingPosition} from '#/screens/Onboarding/Layout'
import {bulkWriteFollows} from '#/screens/Onboarding/util'
import {atoms as a, tokens, useGutters, useTheme} from '#/alf'
import {Button, ButtonIcon, ButtonText} from '#/components/Button'
import {SearchInput} from '#/components/forms/SearchInput'
import {useInteractionState} from '#/components/hooks/useInteractionState'
import {Check_Stroke2_Corner0_Rounded as CheckIcon} from '#/components/icons/SvgIconCheck'
import {PlusLarge_Stroke2_Corner0_Rounded as PlusIcon} from '#/components/icons/SvgIconPlus'
import * as Layout from '#/components/Layout'
import {ListFooter} from '#/components/Lists'
import {Loader} from '#/components/Loader'
import * as Toast from '#/components/Toast'
import {useAnalytics} from '#/analytics'
import {app} from '#/lexicons'
import {InviteInfo} from '../components/InviteInfo'
import {
  type Action,
  type Contact,
  type Match,
  type State,
} from '../contactsFlowState'
import {
  Header,
  SearchEmptyState,
  TotallyEmptyState,
} from './ContactMatchesPresentation'
import {ContactItem} from './ContactsContactItem'
import {MatchItem} from './ContactsMatchItem'

type Item =
  | {
      type: 'matches header'
      count: number
    }
  | {
      type: 'match'
      match: Match
    }
  | {
      type: 'contacts header'
    }
  | {
      type: 'contact'
      contact: Contact
    }
  | {
      type: 'no matches header'
    }
  | {
      type: 'search empty state'
      query: string
    }
  | {
      type: 'totally empty state'
    }

export function ViewMatches({
  state,
  dispatch,
  context,
  onNext,
}: {
  state: Extract<State, {step: '4: view matches'}>
  dispatch: React.ActionDispatch<[Action]>
  context: 'Onboarding' | 'Standalone'
  onNext: () => void
}) {
  const t = useTheme()
  const {_} = useLingui()
  const ax = useAnalytics()
  const gutter = useGutters([0, 'wide'])
  const moderationOpts = useModerationOpts()
  const queryClient = useQueryClient()
  const pdsClient = usePdsClient()
  const client = useAppviewClient()
  const insets = useSafeAreaInsets()
  const listRef = useRef<ListMethods>(null)

  const [search, setSearch] = useState('')
  const {
    state: searchFocused,
    onIn: onFocus,
    onOut: onBlur,
  } = useInteractionState()

  // HACK: Although we already have the match data, we need to pass it through
  // a query to get it into the shadow state
  const allMatches = useMatchesPassthroughQuery(state.matches)
  const matches = allMatches.filter(
    match => !state.dismissedMatches.includes(match.profile.did),
  )

  const followableDids = matches.map(match => match.profile.did)
  const [didFollowAll, setDidFollowAll] = useState(followableDids.length === 0)

  const cumulativeFollowCount = useRef(0)
  const onFollow = useCallback(() => {
    ax.metric('contacts:matches:follow', {entryPoint: context})
    cumulativeFollowCount.current += 1
  }, [ax, context])

  const {mutate: followAll, isPending: isFollowingAll} = useMutation({
    mutationFn: async () => {
      for (const did of followableDids) {
        updateProfileShadow(queryClient, did, {
          followingUri: 'pending',
        })
      }

      const uris = await wait(
        500,
        bulkWriteFollows(pdsClient, client, followableDids),
      )

      for (const did of followableDids) {
        const uri = uris.get(did)
        updateProfileShadow(queryClient, did, {
          followingUri: uri,
        })
      }
      return followableDids
    },
    onMutate: () =>
      ax.metric('contacts:matches:followAll', {
        followCount: followableDids.length,
        entryPoint: context,
      }),
    onSuccess: () => {
      setDidFollowAll(true)
      Toast.show(_(msg`All friends followed!`), {type: 'success'})
      cumulativeFollowCount.current += followableDids.length
    },
    onError: _err => {
      Toast.show(_(msg`Failed to follow all your friends, please try again`), {
        type: 'error',
      })
      for (const did of followableDids) {
        updateProfileShadow(queryClient, did, {
          followingUri: undefined,
        })
      }
    },
  })

  const items = useMemo(() => {
    const all: Item[] = []

    if (searchFocused || search.length > 0) {
      for (const match of matches) {
        if (
          search.length === 0 ||
          (match.profile.displayName ?? '')
            .toLocaleLowerCase()
            .includes(search.toLocaleLowerCase()) ||
          match.profile.handle
            .toLocaleLowerCase()
            .includes(search.toLocaleLowerCase())
        ) {
          all.push({type: 'match', match})
        }
      }

      for (const contact of state.contacts) {
        if (
          search.length === 0 ||
          [contact.firstName, contact.lastName]
            .filter(Boolean)
            .join(' ')
            .toLocaleLowerCase()
            .includes(search.toLocaleLowerCase())
        ) {
          all.push({type: 'contact', contact})
        }
      }

      if (all.length === 0) {
        all.push({type: 'search empty state', query: search})
      }
    } else {
      if (matches.length > 0) {
        all.push({type: 'matches header', count: matches.length})
        for (const match of matches) {
          all.push({type: 'match', match})
        }

        if (state.contacts.length > 0) {
          all.push({type: 'contacts header'})
        }
      } else if (state.contacts.length > 0) {
        all.push({type: 'no matches header'})
      }

      for (const contact of state.contacts) {
        all.push({type: 'contact', contact})
      }

      if (all.length === 0) {
        all.push({type: 'totally empty state'})
      }
    }

    return all
  }, [matches, state.contacts, search, searchFocused])

  const {mutate: dismissMatch} = useMutation({
    mutationFn: async (did: string) => {
      await client.call(app.bsky.contact.dismissMatch, {
        subject: did as DidString,
      })
    },
    onMutate: did => {
      ax.metric('contacts:matches:dismiss', {entryPoint: context})
      dispatch({type: 'DISMISS_MATCH', payload: {did}})
    },
    onSuccess: (_res, did) => {
      // for the other screen
      optimisticRemoveMatch(queryClient, did)
    },
    onError: (err, did) => {
      dispatch({type: 'DISMISS_MATCH_FAILED', payload: {did}})
      if (isNetworkError(err)) {
        Toast.show(
          _(
            msg`Failed to hide suggestion, please check your internet connection`,
          ),
          {type: 'error'},
        )
      } else {
        logger.error('Dismissing match failed', {safeMessage: err})
        Toast.show(
          _(msg`An error occurred while hiding suggestion. ${cleanError(err)}`),
          {type: 'error'},
        )
      }
    },
  })

  const renderItem = ({item}: {item: Item}) => {
    switch (item.type) {
      case 'match':
        return (
          <MatchItem
            profile={item.match.profile}
            contact={item.match.contact}
            moderationOpts={moderationOpts}
            onRemoveSuggestion={dismissMatch}
            onFollow={onFollow}
          />
        )
      case 'contact':
        return <ContactItem contact={item.contact} context={context} />
      case 'matches header':
        return (
          <Header
            titleText={
              <Plural
                value={item.count}
                one="# friend found!"
                other="# friends found!"
              />
            }>
            {item.count > 1 && (
              <Button
                label={_(msg`Follow all`)}
                size="small"
                color="primary_subtle"
                onPress={() => followAll()}
                disabled={isFollowingAll || didFollowAll}>
                <ButtonIcon
                  icon={
                    isFollowingAll
                      ? Loader
                      : !didFollowAll
                        ? PlusIcon
                        : CheckIcon
                  }
                />
                <ButtonText>
                  <Trans>Follow all</Trans>
                </ButtonText>
              </Button>
            )}
          </Header>
        )
      case 'contacts header':
        return (
          <Header
            titleText={
              <Trans>
                Invite friends{' '}
                <InviteInfo iconStyle={t.atoms.text} iconOffset={1} />
              </Trans>
            }
            hasContentAbove
          />
        )
      case 'no matches header':
        return (
          <Header
            titleText={_(msg`You got here first`)}
            largeTitle
            subtitleText={
              <Trans>
                Bluesky is more fun with friends. Do you want to invite some of
                yours?{' '}
                <InviteInfo
                  iconStyle={t.atoms.text_contrast_medium}
                  iconOffset={2}
                />
              </Trans>
            }
          />
        )
      case 'search empty state':
        return <SearchEmptyState query={item.query} />
      case 'totally empty state':
        return <TotallyEmptyState />
    }
  }

  const isSearchEmpty = items?.[0]?.type === 'search empty state'
  const isTotallyEmpty = items?.[0]?.type === 'totally empty state'

  const isEmpty = isSearchEmpty || isTotallyEmpty

  return (
    <View style={[a.h_full]}>
      {context === 'Standalone' && (
        <Layout.Header.Outer noBottomBorder>
          <Layout.Header.BackButton />
          <Layout.Header.Content />
          <Layout.Header.Slot />
        </Layout.Header.Outer>
      )}
      {!isTotallyEmpty && (
        <View
          style={[
            gutter,
            a.mb_md,
            context === 'Onboarding' && [a.mt_sm, a.gap_sm],
          ]}>
          {context === 'Onboarding' && <OnboardingPosition />}
          <SearchInput
            placeholder={_(msg`Search contacts`)}
            value={search}
            onFocus={() => {
              onFocus()
              listRef.current?.scrollToOffset({offset: 0, animated: false})
            }}
            onBlur={() => {
              onBlur()
              listRef.current?.scrollToOffset({offset: 0, animated: false})
            }}
            onChangeText={text => {
              setSearch(text)
              listRef.current?.scrollToOffset({offset: 0, animated: false})
            }}
            onClearText={() => setSearch('')}
          />
        </View>
      )}
      <List
        ref={listRef}
        data={items}
        renderItem={renderItem}
        ListFooterComponent={!isEmpty ? <ListFooter height={20} /> : undefined}
        keyExtractor={keyExtractor}
        keyboardDismissMode="interactive"
        automaticallyAdjustKeyboardInsets
      />
      <View
        style={[
          t.atoms.bg,
          t.atoms.border_contrast_low,
          a.border_t,
          a.align_center,
          a.align_stretch,
          gutter,
          a.pt_md,
          {paddingBottom: insets.bottom + tokens.space.md},
        ]}>
        <Button
          label={context === 'Onboarding' ? _(msg`Next`) : _(msg`Done`)}
          onPress={() => {
            if (context === 'Onboarding') {
              ax.metric('onboarding:contacts:nextPressed', {
                matchCount: allMatches.length,
                followCount: cumulativeFollowCount.current,
                dismissedMatchCount: state.dismissedMatches.length,
              })
            }
            onNext()
          }}
          size="large"
          color="primary">
          <ButtonText>
            {context === 'Onboarding' ? (
              <Trans>Next</Trans>
            ) : (
              <Trans>Done</Trans>
            )}
          </ButtonText>
        </Button>
      </View>
    </View>
  )
}

function keyExtractor(item: Item) {
  switch (item.type) {
    case 'contact':
      return item.contact.id
    case 'match':
      return item.match.profile.did
    default:
      return item.type
  }
}
