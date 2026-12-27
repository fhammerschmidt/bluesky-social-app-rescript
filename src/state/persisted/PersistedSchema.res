type colorMode = [#system | #light | #dark]
type darkTheme = [#dim | #dark]
type embedPreference = [#show | #hide]

type account = {
  service: string,
  did: string,
  handle: string,
  email?: string,
  emailConfirmed?: bool,
  emailAuthFactor?: bool,
  refreshJwt?: string,
  accessJwt?: string,
  signupQueued?: bool,
  active?: bool,
  status?: string,
  pdsUrl?: string,
  isSelfHosted?: bool,
}

type currentAccount = {
  did: string,
  service?: string,
  handle?: string,
  email?: string,
  emailConfirmed?: bool,
  emailAuthFactor?: bool,
  refreshJwt?: string,
  accessJwt?: string,
  signupQueued?: bool,
  active?: bool,
  status?: string,
  pdsUrl?: string,
  isSelfHosted?: bool,
}

type session = {accounts: array<account>, currentAccount: option<currentAccount>}
type reminders = {lastEmailConfirm: option<string>}

type languagePrefs = {
  primaryLanguage: string,
  contentLanguages: array<string>,
  postLanguage: string,
  postLanguageHistory: array<string>,
  appLanguage: string,
}

type invites = {copiedInvites: array<string>}
type onboarding = {step: string}

type t = {
  colorMode: colorMode,
  darkTheme: option<darkTheme>,
  session: session,
  reminders: reminders,
  languagePrefs: languagePrefs,
  requireAltTextEnabled: bool,
  largeAltBadgeEnabled: option<bool>,
  externalEmbeds: option<dict<embedPreference>>,
  mutedThreads: array<string>,
  invites: invites,
  onboarding: onboarding,
  hiddenPosts: option<array<string>>,
  useInAppBrowser: option<bool>,
  lastSelectedHomeFeed: option<string>,
  pdsAddressHistory: option<array<string>>,
  disableHaptics: option<bool>,
  disableAutoplay: option<bool>,
  kawaii: option<bool>,
  hasCheckedForStarterPack: option<bool>,
  subtitlesEnabled: option<bool>,
  trendingDisabled: option<bool>,
  trendingVideoDisabled: option<bool>,
}

module Key: {
  type t<'a>
  let name: t<'a> => string
  let colorMode: t<colorMode>
  let darkTheme: t<option<darkTheme>>
  let session: t<session>
  let reminders: t<reminders>
  let languagePrefs: t<languagePrefs>
  let requireAltTextEnabled: t<bool>
  let largeAltBadgeEnabled: t<option<bool>>
  let externalEmbeds: t<option<dict<embedPreference>>>
  let invites: t<invites>
  let onboarding: t<onboarding>
  let hiddenPosts: t<option<array<string>>>
  let useInAppBrowser: t<option<bool>>
  let lastSelectedHomeFeed: t<option<string>>
  let pdsAddressHistory: t<option<array<string>>>
  let disableHaptics: t<option<bool>>
  let disableAutoplay: t<option<bool>>
  let kawaii: t<option<bool>>
  let hasCheckedForStarterPack: t<option<bool>>
  let subtitlesEnabled: t<option<bool>>
  let mutedThreads: t<array<string>>
  let trendingDisabled: t<option<bool>>
  let trendingVideoDisabled: t<option<bool>>
} = {
  type t<'a> = string
  let name = key => key
  let colorMode = "colorMode"
  let darkTheme = "darkTheme"
  let session = "session"
  let reminders = "reminders"
  let languagePrefs = "languagePrefs"
  let requireAltTextEnabled = "requireAltTextEnabled"
  let largeAltBadgeEnabled = "largeAltBadgeEnabled"
  let externalEmbeds = "externalEmbeds"
  let invites = "invites"
  let onboarding = "onboarding"
  let hiddenPosts = "hiddenPosts"
  let useInAppBrowser = "useInAppBrowser"
  let lastSelectedHomeFeed = "lastSelectedHomeFeed"
  let pdsAddressHistory = "pdsAddressHistory"
  let disableHaptics = "disableHaptics"
  let disableAutoplay = "disableAutoplay"
  let kawaii = "kawaii"
  let hasCheckedForStarterPack = "hasCheckedForStarterPack"
  let subtitlesEnabled = "subtitlesEnabled"
  let mutedThreads = "mutedThreads"
  let trendingDisabled = "trendingDisabled"
  let trendingVideoDisabled = "trendingVideoDisabled"
}

@get_index external get: (t, Key.t<'a>) => 'a = ""
@get_index external getNullable: (t, Key.t<'a>) => Nullable.t<'a> = ""
@set_index external set: (t, Key.t<'a>, 'a) => unit = ""

module Zod = ZodSchema

let accountSchema = Zod.object_(
  dict{
    "service": Zod.string(),
    "did": Zod.RefinedString.make(RescriptAtproto.Identifiers.isDidString),
    "handle": Zod.string(),
    "email": Zod.string()->Zod.optional,
    "emailConfirmed": Zod.boolean()->Zod.optional,
    "emailAuthFactor": Zod.boolean()->Zod.optional,
    "refreshJwt": Zod.string()->Zod.optional,
    "accessJwt": Zod.string()->Zod.optional,
    "signupQueued": Zod.boolean()->Zod.optional,
    "active": Zod.boolean()->Zod.optional,
    "status": Zod.string()->Zod.optional,
    "pdsUrl": Zod.string()->Zod.optional,
    "isSelfHosted": Zod.boolean()->Zod.optional,
  },
)

let currentAccountSchema = accountSchema->Zod.extend(
  dict{
    "service": Zod.string()->Zod.optional,
    "handle": Zod.string()->Zod.optional,
  },
)

let externalEmbedOptions = ["show", "hide"]

let schema = Zod.object_(
  dict{
    "colorMode": Zod.enum_(["system", "light", "dark"]),
    "darkTheme": Zod.enum_(["dim", "dark"])->Zod.optional,
    "session": Zod.object_(
      dict{
        "accounts": Zod.array(accountSchema),
        "currentAccount": currentAccountSchema->Zod.optional,
      },
    ),
    "reminders": Zod.object_(dict{"lastEmailConfirm": Zod.string()->Zod.optional}),
    "languagePrefs": Zod.object_(
      dict{
        "primaryLanguage": Zod.string(),
        "contentLanguages": Zod.array(Zod.string()),
        "postLanguage": Zod.string(),
        "postLanguageHistory": Zod.array(Zod.string()),
        "appLanguage": Zod.string(),
      },
    ),
    "requireAltTextEnabled": Zod.boolean(),
    "largeAltBadgeEnabled": Zod.boolean()->Zod.optional,
    "externalEmbeds": Zod.object_(
      dict{
        "giphy": Zod.enum_(externalEmbedOptions)->Zod.optional,
        "tenor": Zod.enum_(externalEmbedOptions)->Zod.optional,
        "klipy": Zod.enum_(externalEmbedOptions)->Zod.optional,
        "youtube": Zod.enum_(externalEmbedOptions)->Zod.optional,
        "youtubeShorts": Zod.enum_(externalEmbedOptions)->Zod.optional,
        "twitch": Zod.enum_(externalEmbedOptions)->Zod.optional,
        "vimeo": Zod.enum_(externalEmbedOptions)->Zod.optional,
        "spotify": Zod.enum_(externalEmbedOptions)->Zod.optional,
        "appleMusic": Zod.enum_(externalEmbedOptions)->Zod.optional,
        "soundcloud": Zod.enum_(externalEmbedOptions)->Zod.optional,
        "flickr": Zod.enum_(externalEmbedOptions)->Zod.optional,
        "bandcamp": Zod.enum_(externalEmbedOptions)->Zod.optional,
        "freemix": Zod.enum_(externalEmbedOptions)->Zod.optional,
      },
    )->Zod.optional,
    "invites": Zod.object_(dict{"copiedInvites": Zod.array(Zod.string())}),
    "onboarding": Zod.object_(dict{"step": Zod.string()}),
    "hiddenPosts": Zod.array(Zod.string())->Zod.optional,
    "useInAppBrowser": Zod.boolean()->Zod.optional,
    "lastSelectedHomeFeed": Zod.string()->Zod.optional,
    "pdsAddressHistory": Zod.array(Zod.string())->Zod.optional,
    "disableHaptics": Zod.boolean()->Zod.optional,
    "disableAutoplay": Zod.boolean()->Zod.optional,
    "kawaii": Zod.boolean()->Zod.optional,
    "hasCheckedForStarterPack": Zod.boolean()->Zod.optional,
    "subtitlesEnabled": Zod.boolean()->Zod.optional,
    "mutedThreads": Zod.array(Zod.string()),
    "trendingDisabled": Zod.boolean()->Zod.optional,
    "trendingVideoDisabled": Zod.boolean()->Zod.optional,
  },
)

type deviceLocale = {languageTag?: string}

@module("#/locale/deviceLocales")
external deviceLanguageCodes: array<string> = "deviceLanguageCodes"

@module("#/locale/deviceLocales") external deviceLocales: array<deviceLocale> = "deviceLocales"

@module("#/locale/helpers")
external findSupportedAppLanguage: array<option<string>> => string = "findSupportedAppLanguage"

let primaryLanguage = switch deviceLanguageCodes->Array.get(0) {
| Some(code) if code !== "" => code
| _ => "en"
}

let defaults: t = {
  colorMode: #system,
  darkTheme: Some(#dim),
  session: {accounts: [], currentAccount: None},
  reminders: {lastEmailConfirm: None},
  languagePrefs: {
    primaryLanguage,
    contentLanguages: deviceLanguageCodes,
    postLanguage: primaryLanguage,
    postLanguageHistory: deviceLanguageCodes
    ->Array.concat(["en", "ja", "pt", "de"])
    ->Array.slice(~start=0, ~end=6),
    appLanguage: findSupportedAppLanguage([
      deviceLocales->Array.get(0)->Option.flatMap(locale => locale.languageTag),
      deviceLanguageCodes->Array.get(0),
    ]),
  },
  requireAltTextEnabled: false,
  largeAltBadgeEnabled: Some(false),
  externalEmbeds: Some(dict{}),
  mutedThreads: [],
  invites: {copiedInvites: []},
  onboarding: {step: "Home"},
  hiddenPosts: Some([]),
  useInAppBrowser: None,
  lastSelectedHomeFeed: None,
  pdsAddressHistory: Some([]),
  disableHaptics: Some(false),
  disableAutoplay: Some(NativeSystemUi.getIsReducedMotionEnabled()),
  kawaii: Some(false),
  hasCheckedForStarterPack: Some(false),
  subtitlesEnabled: Some(true),
  trendingDisabled: Some(false),
  trendingVideoDisabled: Some(false),
}

type logReason = {message: JsPromise.reason}
type validationMessage = {code: string, expected: unknown, path: option<string>}
type validationDetails = {errors: array<validationMessage>}
@module("#/logger") @scope("logger") external logReason: (string, logReason) => unit = "error"

@module("#/logger") @scope("logger")
external logValidation: (string, validationDetails) => unit = "error"

module Validated: {
  let parse: string => option<t>
} = {
  // safeParse validates the raw object. Keep the unstripped original, as the
  // persisted store may contain fields written by a newer app version.
  external fromValidated: unknown => t = "%identity"

  let parse = rawData => {
    let value = NativeControl.tryCatchSync(
      () => Some(JsObject.parseUnknown(rawData)),
      reason => {
        logReason("persisted state: failed to parse root state from storage", {message: reason})
        None
      },
    )
    let? Some(value) = value
    if !JsValue.isTruthy(value) {
      None
    } else {
      switch Zod.safeParseDetailed(schema, value) {
      | Valid(_) => Some(fromValidated(value))
      | Invalid({error}) =>
        let errors =
          error
          ->Option.flatMap(error => error.errors)
          ->Option.mapOr([], errors =>
            errors->Array.map(issue => {
              code: issue.code,
              expected: issue.expected,
              path: issue.path->Option.map(path => path->Array.joinUnsafe(".")),
            })
          )
        logValidation("persisted store: data failed validation on read", {errors: errors})
        None
      }
    }
  }
}

let tryParse = Validated.parse

let tryStringify = value =>
  NativeControl.tryCatchSync(
    () => {
      Zod.parse(schema, value)->ignore
      Some(JsObject.stringify(JsValue.toUnknown(value)))
    },
    reason => {
      logReason("persisted state: failed stringifying root state", {message: reason})
      None
    },
  )
