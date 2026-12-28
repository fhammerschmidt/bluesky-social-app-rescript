module Style = NativeStyle
module Welcome = AtmosphereWelcomeState

module DocumentPreview = {
  type props = {view: AtmosphereContent.articleView, variant: [#compact]}

  @module("#/components/atmosphere/standardSite/Document")
  external make: React.component<props> = "Document"
}

module PublicationPreview = {
  type props = {view: AtmosphereContent.publicationView}

  @module("#/components/atmosphere/standardSite/PublicationCard")
  external make: React.component<props> = "PublicationCard"
}

let getDomain = uri =>
  try {
    let host = Url.make(uri)->Url.host
    host === "" ? None : Some(host)
  } catch {
  | _ => None
  }

let bold = () => <RescriptUi.Text style=RescriptUi.fontBold>{React.null}</RescriptUi.Text>
let rich = descriptor => Lingui.transWithComponents(descriptor, dict{"0": bold(), "1": bold()})
let richOne = descriptor => Lingui.transWithComponents(descriptor, dict{"0": bold()})

type copy = {intro: string, details: React.element}

@inline(never)
let articleDetails = (app, domain) =>
  switch (app, domain) {
  | (Some(app), _) =>
    rich(
      Lingui.msg({
        message: Lingui.macroTemplate`This article is from <0>${Lingui.Text(
          app,
        )}</0>. Your recommendation is saved to your account, so you can sign in to <1>${Lingui.Text(
          app,
        )}</1> with your Bluesky handle to see it, and write your own articles.`,
        comment: "{app} is the name of the app the article was made on.",
      }),
    )
  | (None, Some(domain)) =>
    richOne(
      Lingui.msg({
        message: Lingui.macroTemplate`This article lives on <0>${Lingui.Text(
          domain,
        )}</0>. Your recommendation is saved to your account, so other apps can use it too.`,
        comment: "{domain} is the article’s website, e.g. example.com.",
      }),
    )
  | _ =>
    Lingui.trans(
      Lingui.msg({
        message: "This article lives on its own website. Your recommendation is saved to your account, so other apps can use it too.",
      }),
    )
  }

@inline(never)
let galleryDetails = (app, domain) =>
  switch (app, domain) {
  | (Some(app), _) =>
    rich(
      Lingui.msg({
        message: Lingui.macroTemplate`This gallery is from <0>${Lingui.Text(
          app,
        )}</0>. Your favorite is saved to your account, so you can sign in to <1>${Lingui.Text(
          app,
        )}</1> with your Bluesky handle to see it, and share your own photos.`,
        comment: "{app} is the name of the app the gallery was shared on.",
      }),
    )
  | (None, Some(domain)) =>
    richOne(
      Lingui.msg({
        message: Lingui.macroTemplate`This gallery lives on <0>${Lingui.Text(
          domain,
        )}</0>. Your favorite is saved to your account, so other apps can use it too.`,
        comment: "{domain} is the gallery’s website, e.g. example.com.",
      }),
    )
  | _ =>
    Lingui.trans(
      Lingui.msg({
        message: "This gallery lives on its own website. Your favorite is saved to your account, so other apps can use it too.",
      }),
    )
  }

@inline(never)
let publicationDetails = (app, domain) =>
  switch (app, domain) {
  | (Some(app), _) =>
    rich(
      Lingui.msg({
        message: Lingui.macroTemplate`This publication is from <0>${Lingui.Text(
          app,
        )}</0>. Your subscription is saved to your account, so you can sign in to <1>${Lingui.Text(
          app,
        )}</1> with your Bluesky handle to see it, and create your own publication.`,
        comment: "{app} is the name of the app the publication was created on.",
      }),
    )
  | (None, Some(domain)) =>
    richOne(
      Lingui.msg({
        message: Lingui.macroTemplate`This publication lives on <0>${Lingui.Text(
          domain,
        )}</0>. Your subscription is saved to your account, so other apps can use it too.`,
        comment: "{domain} is the publication’s website, e.g. example.com.",
      }),
    )
  | _ =>
    Lingui.trans(
      Lingui.msg({
        message: "This publication lives on its own website. Your subscription is saved to your account, so other apps can use it too.",
      }),
    )
  }

let useWelcomeText = subject => {
  let {translate: l} = Lingui.useLingui()
  let (providerId, uri) = switch subject {
  | Welcome.Recommend({view}) => (
      AtmosphereContent.articleProviderId(view),
      AtmosphereContent.articleUri(view),
    )
  | Favorite({view}) => (
      AtmosphereContent.galleryProviderId(view),
      AtmosphereContent.galleryUri(view),
    )
  | Subscribe({view}) => (
      AtmosphereContent.publicationProviderId(view),
      AtmosphereContent.publicationUri(view),
    )
  }
  let app =
    AtmosphereProviders.getAtmosphereProvider(providerId)->Option.map(provider => provider.name)
  let domain = getDomain(uri)
  switch subject {
  | Welcome.Recommend(_) => {
      intro: l(
        Lingui.msgTag`You just recommended an article made outside of Bluesky. That’s because Bluesky is just one of hundreds of apps in a network known as the Atmosphere.`,
      ),
      details: articleDetails(app, domain),
    }
  | Favorite(_) => {
      intro: l(
        Lingui.msgTag`You just favorited a gallery made outside of Bluesky. That’s because Bluesky is just one of hundreds of apps in a network known as the Atmosphere.`,
      ),
      details: galleryDetails(app, domain),
    }
  | Subscribe(_) => {
      intro: l(
        Lingui.msgTag`You just subscribed to a publication made outside of Bluesky. That’s because Bluesky is just one of hundreds of apps in a network known as the Atmosphere.`,
      ),
      details: publicationDetails(app, domain),
    }
  }
}

// These selectors are called only in their corresponding subject branch;
// preserve the original Lingui expression descriptions and placeholder IDs.
@get external articleView: Welcome.subject => AtmosphereContent.articleView = "view"
@get external publicationView: Welcome.subject => AtmosphereContent.publicationView = "view"

@inline(never)
let articleLabel = (l, subject) =>
  l(
    Lingui.msg({
      message: `Article: ${AtmosphereContent.articleTitle(articleView(subject))}`,
      comment: "Accessibility label for a preview of the article the viewer just recommended. {title} is its title, written by its author.",
    }),
  )

@inline(never)
let publicationLabel = (l, subject) =>
  l(
    Lingui.msg({
      message: `Publication: ${publicationView(subject).title}`,
      comment: "Accessibility label for a preview of the publication the viewer just subscribed to. {title} is its name, written by its author.",
    }),
  )

@inline(never)
let galleryLabel = (l, view) =>
  l(
    Lingui.msg({
      message: `Gallery: ${AtmosphereContent.galleryTitle(view)}`,
      comment: "Accessibility label for a preview of the photo gallery the viewer just favorited. {title} is its title, written by its author.",
    }),
  )

module Preview = {
  @react.component
  let make = (~subject) => {
    let {translate: l} = Lingui.useLingui()
    let theme = RescriptUi.useTheme()
    let bg = RescriptUi.backgroundColor(theme.atoms.bg)
    let preview = switch subject {
    | Welcome.Recommend({view}) =>
      Some((<DocumentPreview view variant=#compact />, articleLabel(l, subject)))
    | Favorite({view}) =>
      if (
        Array.length(AtmosphereContent.getGalleryImages(view)) === 0 ||
          Option.isNone(AtmosphereContent.getAssociatedProfile(view.associatedProfiles))
      ) {
        None
      } else {
        Some((<PhotoCard view />, galleryLabel(l, view)))
      }
    | Subscribe({view}) => Some((<PublicationPreview view />, publicationLabel(l, subject)))
    }
    switch preview {
    | None => React.null
    | Some((card, label)) =>
      <NativeView
        accessible=true
        accessibilityLabel=label
        accessibilityHint=""
        role=#group
        style={Style.Array([
          RescriptUi.overflowHidden,
          RescriptUi.justifyEnd,
          Style.Object(dict{"maxHeight": JsValue.toUnknown(100.0)}),
        ])}
      >
        <NativeView
          pointerEvents=#none
          style={Style.Array([RescriptUi.flexShrink0])}
          accessibilityElementsHidden=true
          importantForAccessibility=#"no-hide-descendants"
          ref={node =>
            if AppEnv.isWeb {
              node
              ->Nullable.toOption
              ->Option.forEach(node => NativeView.setAttribute(node, "inert", ""))
            }}
        >
          {card}
        </NativeView>
        <ExpoLinearGradient.Background
          key={RescriptUi.themeName(theme)}
          colors={[bg, bg, RescriptUi.alpha(bg, 0.75), RescriptUi.alpha(bg, 0.0)]}
          locations={[0.0, 0.15, 0.5, 1.0]}
          style={Style.Array([
            RescriptUi.absolute,
            RescriptUi.top0,
            RescriptUi.left0,
            RescriptUi.right0,
            RescriptUi.pointerEventsNone,
            Style.Object(dict{"height": JsValue.toUnknown(60.0)}),
          ])}
        />
      </NativeView>
    }
  }
}

module Content = {
  @react.component
  let make = (~control, ~subject) => {
    let {translate: l} = Lingui.useLingui()
    let theme = RescriptUi.useTheme()
    let {intro, details} = useWelcomeText(subject)
    <BadgeUi.DialogScrollableInner
      label={l(Lingui.msgTag`Welcome to the Atmosphere!`)}
      style={Style.Array([
        RescriptUi.overflowHidden,
        RescriptUi.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(500.0)})),
      ])}
      contentContainerStyle={Style.Array([RescriptUi.px0, RescriptUi.pt0, RescriptUi.pbSm])}
    >
      <NativeView
        style={Style.Array([
          RescriptUi.px2xl,
          RescriptUi.pbXs,
          RescriptUi.gapMd,
          Style.Object(dict{"paddingTop": JsValue.toUnknown(AppEnv.isWeb ? 34.0 : 40.0)}),
        ])}
      >
        <AtmosphereBackground />
        <RescriptUi.Text
          role=#heading
          style={Style.Array([
            RescriptUi.text3xl,
            RescriptUi.fontBold,
            RescriptUi.leadingTight,
            RescriptUi.web(RescriptUi.pr4xl),
          ])}
        >
          {Lingui.trans(Lingui.msg({message: "Welcome to the Atmosphere!"}))}
        </RescriptUi.Text>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textMd,
            RescriptUi.leadingSnug,
            Style.Object(theme.atoms.text_contrast_high),
          ])}
        >
          {React.string(intro)}
        </RescriptUi.Text>
      </NativeView>
      <NativeView style={Style.Array([RescriptUi.px2xl, RescriptUi.pbXl, RescriptUi.gapXl])}>
        <Preview subject />
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textSm,
            RescriptUi.leadingSnug,
            Style.Object(theme.atoms.text_contrast_high),
          ])}
        >
          {details}
        </RescriptUi.Text>
      </NativeView>
      <NativeView style={Style.Array([RescriptUi.px2xl, RescriptUi.pbXl, RescriptUi.gapSm])}>
        <BadgeUi.DialogButton
          label={l(Lingui.msgTag`Got it`)}
          color=#primary
          size=#large
          testID="atmosphereFirstActionWelcomeDialogOkay"
          onPress={() => BadgeUi.close(control)}
        >
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msg({message: "Got it"}))}</BadgeUi.ButtonText>
        </BadgeUi.DialogButton>
        <BlogPostButton testID="atmosphereFirstActionWelcomeDialogBlogPost" />
      </NativeView>
      <BadgeUi.Close />
    </BadgeUi.DialogScrollableInner>
  }
}

module Dialog = {
  @react.component
  let make = (~control, ~subject: option<Welcome.subject>) =>
    <BadgeUi.DialogOuter control testID="atmosphereFirstActionWelcomeDialog">
      <BadgeUi.Handle />
      {switch subject {
      | Some(subject) => <Content control subject />
      | None => ReactElements.undefined
      }}
    </BadgeUi.DialogOuter>
}

let make = Dialog.make
let \"AtmosphereFirstActionWelcomeDialog" = make
let useAtmosphereFirstActionWelcome = Welcome.useAtmosphereFirstActionWelcome

module Global = {
  @react.component
  let make = () => {
    let {
      atmosphereFirstActionWelcomeDialogControl: {control, value},
    } = Welcome.useGlobalDialogsControlContext()
    <Dialog control subject=value />
  }
}

let \"GlobalAtmosphereFirstActionWelcomeDialog" = Global.make
