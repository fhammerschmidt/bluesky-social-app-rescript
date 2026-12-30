import {type app} from '#/lexicons'
import {type AppLanguage, type Language} from './languages'

export function code2ToCode3(lang: string): string
export function code3ToCode2(lang: string): string
export function code3ToCode2Strict(lang: string): string | undefined
export function getPostLanguageTags(post: app.bsky.feed.defs.PostView): string[]
export function languageName(language: Language, appLang: string): string
export function codeToLanguageName(lang2or3: string, appLang: string): string
export function getPostLanguage(
  post: app.bsky.feed.defs.PostView,
): string | undefined
export function isPostInLanguage(
  post: app.bsky.feed.defs.PostView,
  targetLangs: string[],
): boolean
export function getTranslatorLink(
  text: string,
  targetLangCode: string,
  sourceLanguage?: string,
): string
export function sanitizeAppLanguageSetting(appLanguage: string): AppLanguage
export function fixLegacyLanguageCode(code: string | null): string | null
export function findSupportedAppLanguage(
  languageTags: (string | undefined)[],
): string
export function regionName(countryCode: string, appLang: string): string
