type dialogOpen = {
  logContext: [#ProfileHeader | #Drawer | #FindContactsSettings | #NuxAnnouncement],
}

type themeChange = {themeKey: [#dawn | #sunlight | #day | #dusk | #twilight | #night]}

type scannerScanned = {result: [#profileFound | #invalidQr]}
