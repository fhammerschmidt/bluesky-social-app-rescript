import {type PropsWithChildren} from 'react'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderHookAsync} from '@testing-library/react-native'

import {useGetTimeAgo} from '#/lib/hooks/useTimeAgo'
import {useInterestsDisplayNames} from '#/lib/interests'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'

it('retains the translated hooks across locale switches and numeric interpolation', async () => {
  const previous = i18n.locale
  i18n.load('en', en)
  i18n.load('de', de)
  i18n.activate('en')
  const wrapper = ({children}: PropsWithChildren) => (
    <I18nProvider i18n={i18n}>{children}</I18nProvider>
  )
  const {result, rerenderAsync, unmountAsync} = await renderHookAsync(
    ({future}: {future: boolean}) => ({
      ago: useGetTimeAgo({future}),
      names: useInterestsDisplayNames(),
    }),
    {initialProps: {future: false}, wrapper},
  )
  try {
    expect(result.current.names.animals).toBe('Animals')
    expect(result.current.ago(0, 2000, {format: 'long'})).toBe('now')
    expect(result.current.ago(0, 7000, {format: 'long'})).toBe('7 seconds')
    expect(result.current.ago(0, 7000)).toBe('7s')
    const initial = result.current
    await rerenderAsync({future: false})
    expect(result.current.ago).toBe(initial.ago)
    expect(result.current.names).toBe(initial.names)
    act(() => i18n.activate('de'))
    expect(result.current.names.animals).toBe('Tiere')
    expect(result.current.ago).toBe(initial.ago)
    expect(result.current.ago(0, 7000, {format: 'long'})).toBe('7 Sekunden')
    expect(result.current.ago(0, 7000)).toBe('7 Sek.')
    await rerenderAsync({future: true})
    expect(result.current.ago).not.toBe(initial.ago)
  } finally {
    await unmountAsync()
    if (previous) i18n.activate(previous)
  }
})
