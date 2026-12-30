type initDialogOpen = {hasInitiatedPreviously: bool}

type apiBegin = {platform: string, countryCode: string, regionCode?: string}

type initDialogError = {code: string}

type noAccessScreenShown = {
  accountCreatedAt: string,
  isAARegion: bool,
  hasDeclaredAge: bool,
  canUpdateBirthday: bool,
}
