import {type PropsWithChildren} from 'react'
import {renderHookAsync} from '@testing-library/react-native'

import {logger} from '#/logger'
import {Alien_Stroke2_Corner0_Rounded as Alien} from '#/components/icons/SvgIconAlien'
import {Apple_Stroke2_Corner0_Rounded as Apple} from '#/components/icons/SvgIconApple'
import {At_Stroke2_Corner0_Rounded as At} from '#/components/icons/SvgIconAt'
import {Atom_Stroke2_Corner0_Rounded as Atom} from '#/components/icons/SvgIconAtom'
import {Celebrate_Stroke2_Corner0_Rounded as Celebrate} from '#/components/icons/SvgIconCelebrate'
import {
  EmojiArc_Stroke2_Corner0_Rounded as EmojiArc,
  EmojiHeartEyes_Stroke2_Corner0_Rounded as EmojiHeartEyes,
} from '#/components/icons/SvgIconEmoji'
import {Explosion_Stroke2_Corner0_Rounded as Explosion} from '#/components/icons/SvgIconExplosion'
import {GameController_Stroke2_Corner0_Rounded as GameController} from '#/components/icons/SvgIconGameController'
import {Lab_Stroke2_Corner0_Rounded as Lab} from '#/components/icons/SvgIconLab'
import {Leaf_Stroke2_Corner0_Rounded as Leaf} from '#/components/icons/SvgIconLeaf'
import {MusicNote_Stroke2_Corner0_Rounded as MusicNote} from '#/components/icons/SvgIconMusicNote'
import {Rose_Stroke2_Corner0_Rounded as Rose} from '#/components/icons/SvgIconRose'
import {Shaka_Stroke2_Corner0_Rounded as Shaka} from '#/components/icons/SvgIconShaka'
import {UFO_Stroke2_Corner0_Rounded as UFO} from '#/components/icons/SvgIconUFO'
import {Zap_Stroke2_Corner0_Rounded as Zap} from '#/components/icons/SvgIconZap'
import * as State from '../state'
import * as Avatar from '../StepProfile/OnboardingAvatarTypes'

const expectedIcons = {
  at: At,
  arc: EmojiArc,
  heartEyes: EmojiHeartEyes,
  alien: Alien,
  apple: Apple,
  atom: Atom,
  celebrate: Celebrate,
  gameController: GameController,
  leaf: Leaf,
  musicNote: MusicNote,
  rose: Rose,
  shaka: Shaka,
  ufo: UFO,
  zap: Zap,
  explosion: Explosion,
  lab: Lab,
} satisfies Record<Avatar.EmojiName, Avatar.Emoji['component']>

const avatarColors = [
  '#FE8311',
  '#FED811',
  '#73DF84',
  '#1185FE',
  '#EF75EA',
  '#F55454',
] as const

jest.mock('#/alf', () => ({
  tokens: {gradients: {}},
  useTheme: () => ({palette: {primary_500: '#0085ff'}}),
}))
jest.mock('#/components/icons/nano', () => ({
  withNanoGlyph: (Icon: unknown) => Icon,
}))
jest.mock('#/logger', () => ({logger: {debug: jest.fn()}}))
const debug = jest.mocked(logger.debug)
const activeSteps = [
  'profile',
  'interests',
  'suggested-accounts',
  'suggested-starterpacks',
  'find-contacts-intro',
  'find-contacts',
  'finished',
] as const
const contactOptions = [false, true] as const
const profile = {
  isCreatedAvatar: true,
  image: {
    path: '/avatar.png',
    mime: 'image/png',
    size: 12,
    width: 40,
    height: 50,
  },
  imageUri: '/avatar.png',
  imageMime: 'image/png',
  creatorState: {
    emoji: Avatar.emojiItems.arc,
    backgroundColor: Avatar.avatarColors[0],
  },
} as const
const actions: State.OnboardingAction[] = [
  {type: 'next'},
  {type: 'prev'},
  {type: 'skip-contacts'},
  {type: 'finish'},
  {type: 'setInterestsStepResults', selectedInterests: ['music', 'art']},
  {type: 'setProfileStepResults', ...profile},
  {
    type: 'setProfileStepResults',
    isCreatedAvatar: false,
    image: undefined,
    imageUri: undefined,
    imageMime: '',
    creatorState: undefined,
  },
]

afterEach(() => debug.mockClear())

test('initial state has exact flags and absent versus present undefined fields', () => {
  expect(State.createInitialOnboardingState()).toStrictEqual(
    State.createInitialOnboardingState({
      starterPacksStepEnabled: true,
      findContactsStepEnabled: false,
    }),
  )
  for (const starterPacksStepEnabled of contactOptions) {
    for (const findContactsStepEnabled of contactOptions) {
      const s = State.createInitialOnboardingState({
        starterPacksStepEnabled,
        findContactsStepEnabled,
      })
      expect(s).toStrictEqual({
        screens: {
          profile: true,
          interests: true,
          'suggested-accounts': true,
          'suggested-starterpacks': starterPacksStepEnabled,
          'find-contacts-intro': findContactsStepEnabled,
          'find-contacts': findContactsStepEnabled,
          finished: true,
        },
        activeStep: 'profile',
        stepTransitionDirection: 'Forward',
        interestsStepResults: {selectedInterests: []},
        profileStepResults: {
          isCreatedAvatar: false,
          image: undefined,
          imageUri: '',
          imageMime: '',
        },
      })
      expect(Object.hasOwn(s, 'hasPrev')).toBe(false)
      expect(Object.hasOwn(s.profileStepResults, 'creatorState')).toBe(false)
    }
  }
})

test('all navigation directions, disabled steps, reset and logging preserve original identities', () => {
  const marker = Symbol('marker')
  for (const starterPacksStepEnabled of contactOptions) {
    for (const findContactsStepEnabled of contactOptions) {
      const initial = State.createInitialOnboardingState({
        starterPacksStepEnabled,
        findContactsStepEnabled,
      })
      const order = activeSteps.filter(step => initial.screens[step])
      for (const activeStep of activeSteps) {
        const source = {...initial, activeStep, [marker]: 42, extra: 'retained'}
        for (const action of actions) {
          debug.mockClear()
          const result = State.reducer(source, action)
          const expected =
            action.type === 'next'
              ? (order[order.indexOf(activeStep) + 1] ?? activeStep)
              : action.type === 'prev'
                ? (order[order.indexOf(activeStep) - 1] ?? activeStep)
                : action.type === 'skip-contacts'
                  ? (order[order.indexOf('find-contacts') + 1] ?? 'finished')
                  : action.type === 'finish'
                    ? 'profile'
                    : activeStep
          expect(result.activeStep).toBe(expected)
          expect(result).not.toBe(source)
          expect(result.stepTransitionDirection).toBe(
            action.type === 'prev' ? 'Backward' : 'Forward',
          )
          expect(result).toHaveProperty('hasPrev', expected !== 'profile')
          if (action.type === 'finish') {
            expect(result.screens).not.toBe(source.screens)
            expect(Object.hasOwn(result, marker)).toBe(false)
            expect(result.profileStepResults).toStrictEqual(
              initial.profileStepResults,
            )
          } else {
            expect(result.screens).toBe(source.screens)
            expect(result).toHaveProperty('extra', 'retained')
            expect(Object.getOwnPropertyDescriptor(result, marker)?.value).toBe(
              42,
            )
          }
          if (action.type === 'setProfileStepResults') {
            expect(result.profileStepResults.image).toBe(action.image)
            expect(result.profileStepResults.creatorState).toBe(
              action.creatorState,
            )
            expect(result.profileStepResults).toStrictEqual({
              isCreatedAvatar: action.isCreatedAvatar,
              image: action.image,
              imageUri: action.imageUri,
              imageMime: action.imageMime,
              creatorState: action.creatorState,
            })
            expect(
              Object.hasOwn(result.profileStepResults, 'creatorState'),
            ).toBe(true)
          }
          if (action.type === 'setInterestsStepResults') {
            expect(result.interestsStepResults.selectedInterests).toBe(
              action.selectedInterests,
            )
            expect(result.profileStepResults).toBe(source.profileStepResults)
          }
          expect(debug).toHaveBeenNthCalledWith(1, 'onboarding', {
            hasPrev: expected !== 'profile',
            activeStep: expected,
            interestsStepResults: result.interestsStepResults,
            profileStepResults: result.profileStepResults,
          })
          expect(debug).toHaveBeenCalledTimes(expected === activeStep ? 1 : 2)
          if (expected !== activeStep)
            expect(debug).toHaveBeenNthCalledWith(
              2,
              'onboarding: step changed',
              {activeStep: expected},
            )
        }
      }
    }
  }
})

test('context display name, exact derived display progress, memo identity and dispatch', async () => {
  const initial = State.createInitialOnboardingState({
    starterPacksStepEnabled: true,
    findContactsStepEnabled: true,
  })
  const marker = Symbol('memo')
  let value = {state: {...initial, [marker]: 'retained'}, dispatch: jest.fn()}
  const wrapper = ({children}: PropsWithChildren) => (
    <State.Context.Provider value={value}>{children}</State.Context.Provider>
  )
  expect(State.Context.displayName).toBe('OnboardingContext')
  const {result, rerenderAsync} = await renderHookAsync(
    () => State.useOnboardingInternalState(),
    {wrapper},
  )
  expect(result.current.state).toMatchObject({
    canGoBack: false,
    activeStepIndex: 0,
    totalSteps: 5,
  })
  expect(Object.hasOwn(result.current.state, 'hasPrev')).toBe(false)
  expect(
    Object.getOwnPropertyDescriptor(result.current.state, marker)?.value,
  ).toBe('retained')
  const derived = result.current.state
  await rerenderAsync(undefined)
  expect(result.current.state).toBe(derived)
  expect(result.current.dispatch).toBe(value.dispatch)
  value = {...value, state: {...value.state, activeStep: 'find-contacts'}}
  await rerenderAsync(undefined)
  expect(result.current.state).toMatchObject({
    canGoBack: true,
    activeStepIndex: 4,
    totalSteps: 5,
  })
  expect(result.current.state).not.toBe(derived)
})

test('avatar catalog preserves every icon reference, object key and palette order', () => {
  expect(Avatar.emojiNames).toStrictEqual(Object.keys(expectedIcons))
  expect(Avatar.avatarColors).toStrictEqual(avatarColors)
  expect(Object.keys(Avatar.emojiItems)).toStrictEqual(
    Object.keys(expectedIcons),
  )
  for (const name of Avatar.emojiNames) {
    expect(Avatar.emojiItems[name].name).toBe(name)
    expect(Avatar.emojiItems[name].component).toBe(expectedIcons[name])
  }
})
