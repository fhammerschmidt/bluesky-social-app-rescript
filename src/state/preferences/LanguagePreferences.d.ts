import {type ReactNode} from 'react'

import {type AppLanguage} from '#/locale/languages'
import {type Schema} from '#/state/persisted/PersistedStore'
export function Provider(props: {children?: ReactNode}): ReactNode
export function useLanguagePrefs(): Schema['languagePrefs']
export function useLanguagePrefsApi(): {
  setPrimaryLanguage(code2: string): void
  setPostLanguage(commaSeparatedLangCodes: string): void
  setContentLanguages(code2s: string[]): void
  savePostLanguageToHistory(postLanguage: string): void
  setAppLanguage(code2: AppLanguage): void
}
export function getContentLanguages(): string[]
export function getAppLanguageAsContentLanguage(): string
export function toPostLanguages(postLanguage: string): string[]
export function fromPostLanguages(languages: string[]): string
export function hasPostLanguage(postLanguage: string, code2: string): boolean
