type category = TabPills.tabItem

let useAtmosphereAppCategories = (): array<category> => {
  let {translate} = Lingui.useLingui()
  [
    {key: "writing", label: translate(Lingui.msgTag`Blogging`)},
    {key: "photography", label: translate(Lingui.msgTag`Photo`)},
    {key: "video", label: translate(Lingui.msgTag`Video`)},
    {key: "games", label: translate(Lingui.msgTag`Games`)},
    {key: "feeds", label: translate(Lingui.msgTag`Feeds`)},
    {key: "social", label: translate(Lingui.msgTag`Social`)},
    {key: "dev", label: translate(Lingui.msgTag`Dev`)},
    {key: "audio", label: translate(Lingui.msgTag`Audio`)},
    {key: "events", label: translate(Lingui.msgTag`Events`)},
    {key: "utils", label: translate(Lingui.msgTag`Utils`)},
  ]
}
