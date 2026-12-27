import {type PropsWithChildren} from 'react'
import {api} from '@bsky/sdk'
import {interpretLabelValueDefinition, LABELS} from '@bsky/sdk/moderation'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderHookAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type AppModerationCause} from '#/components/Pills'
import {type com} from '#/lexicons'
import {useGlobalLabelStrings} from './useGlobalLabelStrings'
import {
  useLabelBehaviorDescription,
  useLabelLongBehaviorDescription,
} from './useLabelBehaviorDescription'
import {getDefinition, getLabelStrings, useLabelInfo} from './useLabelInfo'
import {useModerationCauseDescription} from './useModerationCauseDescription'

const owner = 'did:plc:owner'
const labeler = 'did:plc:labeler'
const makeLabel = (
  val: string,
  src: com.atproto.label.defs.Label['src'] = labeler,
): com.atproto.label.defs.Label => ({
  val,
  src,
  uri: owner,
  cts: '2026-01-01T00:00:00Z',
})
const custom = interpretLabelValueDefinition(
  {
    identifier: 'sample',
    severity: 'inform',
    blurs: 'none',
    defaultSetting: 'ignore',
    locales: [
      {lang: 'en', name: 'Sample', description: 'English description'},
      {lang: 'de', name: 'Beispiel', description: 'Deutsche Beschreibung'},
    ],
  },
  labeler,
)
const mockDefs = {[labeler]: [custom]}
const mockLabeler = {
  creator: {did: labeler, handle: 'LABELER.test', displayName: 'Labeler'},
}
const mockLabelers = [mockLabeler]
let mockAccount: {did: string} | undefined
const local = setupI18n({locale: 'en', messages: {en, de}})
const wrapper = ({children}: PropsWithChildren) => (
  <I18nProvider i18n={local}>{children}</I18nProvider>
)
jest.mock('#/alf', () => ({}))
jest.mock('#/env', () => ({IS_INTERNAL: false}))
jest.mock('#/components/icons/nano', () => ({
  withNanoGlyph: (icon: unknown) => icon,
}))
jest.mock('#/state/preferences/PreferenceProviders', () => ({
  useLabelDefinitions: () => ({labelDefs: mockDefs, labelers: mockLabelers}),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
}))

beforeEach(() => {
  local.activate('en')
  mockAccount = undefined
})

it('preserves local definitions, locale fallback and the returned SDK references', () => {
  const unrelated = {...custom, definedBy: owner}
  expect(
    getDefinition({[labeler]: [unrelated, custom]}, makeLabel('sample')),
  ).toBe(custom)
  expect(getDefinition(mockDefs, makeLabel('sample', owner))).not.toBe(custom)
  const fakeSystem = {...custom, identifier: '!hide'}
  expect(getDefinition({[labeler]: [fakeSystem]}, makeLabel('!hide'))).toBe(
    LABELS['!hide'],
  )
  expect(getLabelStrings('de-DE', {}, custom)).toBe(custom.locales[1])
  expect(getLabelStrings('es', {}, custom)).toBe(custom.locales[0])
  const missing = getDefinition({}, makeLabel('unrecognized'))
  expect(getLabelStrings('es', {}, missing)).toStrictEqual({
    lang: 'es',
    name: 'unrecognized',
    description: 'Labeled "unrecognized"',
  })
  const strings = {name: 'Local name', description: 'Local description'}
  expect(getLabelStrings('en', {porn: strings}, LABELS.porn)).toBe(strings)
})

it('retains the translated label memo, original SDK identity and locale updates', async () => {
  const label = makeLabel('sample')
  const h = await renderHookAsync(
    () => ({
      globals: useGlobalLabelStrings(),
      info: useLabelInfo(label),
      short: useLabelBehaviorDescription(custom, 'warn'),
      long: useLabelLongBehaviorDescription(custom, 'hide'),
    }),
    {wrapper},
  )
  try {
    expect(h.result.current.info.label).toBe(label)
    expect(h.result.current.info.def).toBe(custom)
    expect(h.result.current.info.labeler).toBe(mockLabeler)
    expect(h.result.current.info.strings).toBe(custom.locales[0])
    expect(h.result.current.short).toBe('Show badge')
    expect(h.result.current.long).toBe('Show badge and filter from feeds')
    const globals = h.result.current.globals
    await h.rerenderAsync(undefined)
    expect(h.result.current.globals).toBe(globals)
    act(() => local.activate('de'))
    expect(h.result.current.globals).not.toBe(globals)
    expect(h.result.current.info.strings).toBe(custom.locales[1])
    expect(h.result.current.globals['!hide'].name).not.toBe(
      globals['!hide'].name,
    )
  } finally {
    await h.unmountAsync()
  }
})

const labelCause = (
  val: string,
  src: com.atproto.label.defs.Label['src'] = labeler,
) =>
  ({
    type: 'label',
    source: {type: 'labeler', did: src},
    label: makeLabel(val, src),
    labelDef: val === 'sample' ? custom : undefined,
  }) as AppModerationCause

it('preserves the label description source, missing keys and memoized reference', async () => {
  const cause = labelCause('sample')
  const h = await renderHookAsync(
    ({cause}: {cause: AppModerationCause | undefined}) =>
      useModerationCauseDescription(cause),
    {wrapper, initialProps: {cause}},
  )
  try {
    const initial = h.result.current
    expect(initial).toMatchObject({
      name: 'Sample',
      description: 'English description',
      sourceDisplayName: 'Labeler',
      sourceDid: labeler,
      sourceType: 'labeler',
      isSubjectAccount: true,
    })
    expect(Object.keys(initial)).toEqual([
      'icon',
      'name',
      'description',
      'source',
      'sourceDisplayName',
      'sourceType',
      'sourceAvi',
      'sourceDid',
      'isSubjectAccount',
    ])
    expect(initial.sourceAvi).toBeUndefined()
    await h.rerenderAsync({cause})
    expect(h.result.current).toBe(initial)
    await h.rerenderAsync({cause: labelCause('porn', api.moderation.did)})
    expect(h.result.current).toMatchObject({
      name: 'Adult Content',
      source: 'moderation.bsky.app',
      sourceDisplayName: 'Bluesky Moderation Service',
    })
    await h.rerenderAsync({cause: undefined})
    expect(h.result.current.name).toBe('Content Warning')
    expect(Object.keys(h.result.current)).toEqual([
      'icon',
      'name',
      'description',
    ])
  } finally {
    await h.unmountAsync()
  }
})

it('distinguishes hidden replies by the current account and interpolates list names', async () => {
  const reply = {
    type: 'reply-hidden',
    source: {type: 'user', did: owner},
    priority: 6,
  } as const
  const h = await renderHookAsync(
    ({cause}: {cause: AppModerationCause}) =>
      useModerationCauseDescription(cause),
    {wrapper, initialProps: {cause: reply}},
  )
  try {
    expect(h.result.current.name).toBe('Reply Hidden by Thread Author')
    mockAccount = {did: owner}
    await h.rerenderAsync({cause: reply})
    expect(h.result.current.name).toBe('Reply Hidden by You')
    const byList = {
      type: 'blocking',
      source: {type: 'list', list: {name: 'List name'}},
    } as AppModerationCause
    await h.rerenderAsync({cause: byList})
    expect(h.result.current.name).toBe('User Blocked by "List name"')
  } finally {
    await h.unmountAsync()
  }
})
