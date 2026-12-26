import {type ReactNode} from 'react'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {renderHook} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {useCleanError} from './useCleanError'

const i18n = setupI18n({locale: 'de', messages: {en, de}})
const wrapper = ({children}: {children: ReactNode}) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)

test('cleans actual network and server errors with the injected locale', () => {
  const screen = renderHook(useCleanError, {wrapper})
  const clean = screen.result.current
  expect(clean(new Error('network request failed'))).toEqual({
    raw: 'network request failed',
    clean: expect.any(String),
  })
  expect(clean(new Error('network request failed')).clean).not.toBe(
    'Unable to connect. Please check your internet connection and try again.',
  )
  expect(clean('Error: other')).toEqual({raw: 'other', clean: undefined})
  expect(clean(undefined)).toEqual({raw: undefined, clean: undefined})
  screen.rerender(undefined)
  expect(screen.result.current).toBe(clean)
  screen.unmount()
})

test('does not normalize or replace a failure while reading the raw error', () => {
  const {result, unmount} = renderHook(useCleanError, {wrapper})
  const raw = new Error('getter failure')
  const error = new Error('wrapped')
  Object.defineProperty(error, 'message', {
    get() {
      throw raw
    },
  })
  let received: unknown
  try {
    result.current(error)
  } catch (e) {
    received = e
  }
  expect(received).toBe(raw)
  expect(() => result.current(Symbol('not serializable'))).toThrow(TypeError)
  unmount()
})
