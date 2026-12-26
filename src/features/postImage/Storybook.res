module Style = NativeStyle

type permutation = {
  id: string,
  name: string,
  group: string,
  post: RescriptAtproto.PostView.t,
  postNumbering: Nullable.t<Const.numbering>,
}

@module("./storybookPermutations") external permutations: array<permutation> = "PERMUTATIONS"
@module("./storybookPermutations") external groups: array<string> = "PERMUTATION_GROUPS"
@module("#/env") external isWeb: bool = "IS_WEB"

let skies: array<Const.sky> = [#day, #night]
let captureFolder = "post-image-storybook"
let settleMs = 1200.0
let thumbScale = 0.42
let liveScale = 0.5
let storyWidth = Int.toFloat(Const.\"STORY_WIDTH")
let storyHeight = Int.toFloat(Const.\"STORY_HEIGHT")
let imageWidth = Int.toFloat(Const.\"IMAGE_WIDTH")
let imageHeight = Int.toFloat(Const.\"IMAGE_HEIGHT")

type job = {permutation: permutation, sky: Const.sky}

let jobs =
  permutations->JsArray.flatMap(permutation => skies->JsArray.map(sky => {permutation, sky}))

let fileName = ({permutation, sky}: job) => `${permutation.id}-${(sky :> string)}.png`

type outcome = {file?: string, error?: string}

type result = {
  id: string,
  name: string,
  group: string,
  sky: Const.sky,
  canShare: bool,
  file?: string,
  error?: string,
}

@get_index external resultAt: (dict<result>, string) => Nullable.t<result> = ""
@get_index external jobAt: (array<job>, float) => Nullable.t<job> = ""
@get external fileValue: result => Nullable.t<string> = "file"
@get external errorValue: result => Nullable.t<string> = "error"

module Capturer = {
  type props = {job: job, folder: ExpoFileSystem.directory, onCaptured: outcome => unit}

  let make = React.component(@directive("'use memo'") (props: props) => {
    let theme = RescriptUi.useTheme()
    let storyRef = React.useRef(Nullable.null)
    let timer = React.useRef(Nullable.undefined)
    let hasCaptured = React.useRef(false)
    React.useEffect0(() => Some(() => Timer.clearNullableTimeout(timer.current)))
    let capture = NativeControl.createConditionalAwaitChainGuard(
      _ => {
        if hasCaptured.current {
          false
        } else {
          hasCaptured.current = true
          true
        }
      },
      _ => Capture.captureView(storyRef, {width: imageWidth, height: imageHeight}),
      (_, uri) => {
        let saved = ExpoFileSystem.makeChildFile(props.folder, fileName(props.job))
        if ExpoFileSystem.exists(saved) {
          ExpoFileSystem.delete(saved)
        }
        Some({
          pending: ExpoFileSystem.copy(ExpoFileSystem.make(uri), saved),
          finish: _ => {
            Capture.releaseCapturedView(uri)
            props.onCaptured({file: ExpoFileSystem.uri(saved)})
          },
        })
      },
      () => (),
      error => props.onCaptured({error: JsValue.toString(error)}),
    )
    <NativeView
      style={Style.Array([
        RescriptUi.overflowHidden,
        RescriptUi.roundedMd,
        Style.Object(theme.atoms.bg_contrast_25),
        Style.Object(
          dict{
            "width": JsValue.toUnknown(storyWidth * liveScale),
            "height": JsValue.toUnknown(storyHeight * liveScale),
          },
        ),
      ])}
    >
      <NativeView
        pointerEvents=#none
        style={Style.Object(
          dict{
            "position": JsValue.toUnknown("absolute"),
            "top": JsValue.toUnknown(0.0),
            "left": JsValue.toUnknown(0.0),
            "transform": JsValue.toUnknown([
              dict{"translateX": (storyWidth * liveScale - storyWidth) / 2.0},
              dict{"translateY": (storyHeight * liveScale - storyHeight) / 2.0},
              dict{"scale": liveScale},
            ]),
          },
        )}
      >
        <StoryImage
          ref={ReactRef.Object(storyRef)}
          post=props.job.permutation.post
          postNumbering=props.job.permutation.postNumbering
          sky=props.job.sky
          onReady={() =>
            timer.current = Nullable.make(Timer.setTimeout(() => capture()->ignore, settleMs))}
        />
      </NativeView>
    </NativeView>
  })
}

module PermutationResults = {
  type props = {
    permutation: permutation,
    results: dict<result>,
    run: float,
    moderationOpts: Nullable.t<ProfileModeration.options>,
  }

  let make = React.component(@directive("'use memo'") (props: props) => {
    let theme = RescriptUi.useTheme()
    let permutation = props.permutation
    let canShare = switch props.moderationOpts {
    | Nullable.Value(options) =>
      Nullable.make(UseCanSharePostImage.canSharePostImage(permutation.post, options))
    | _ => Nullable.undefined
    }
    <NativeView
      style={Style.Array([RescriptUi.gapSm])} testID={`postImageStorybook-${permutation.id}`}
    >
      <RescriptUi.Text style={Style.Array([RescriptUi.textSm, RescriptUi.fontSemiBold])}>
        {React.string(permutation.name)}
        <RescriptUi.Text
          style={Style.Array([RescriptUi.textXs, Style.Object(theme.atoms.text_contrast_medium)])}
        >
          {React.string(`  ${permutation.id}`)}
          {React.string(canShare === Nullable.make(false) ? "  - not shareable" : "")}
        </RescriptUi.Text>
      </RescriptUi.Text>
      <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.gapSm])}>
        {skies
        ->JsArray.map(sky => {
          let result = resultAt(props.results, fileName({permutation, sky}))
          let file = switch result {
          | Nullable.Value(result) => fileValue(result)
          | _ => Nullable.undefined
          }
          <NativeView
            key={sky :> string}
            style={Style.Array([
              RescriptUi.roundedSm,
              RescriptUi.overflowHidden,
              RescriptUi.alignCenter,
              RescriptUi.justifyCenter,
              Style.Object(theme.atoms.bg_contrast_25),
              Style.Object(
                dict{
                  "width": JsValue.toUnknown(storyWidth * thumbScale),
                  "height": JsValue.toUnknown(storyHeight * thumbScale),
                },
              ),
            ])}
          >
            {JsValue.isTruthy(file)
              ? <ExpoImage.Uri
                  key={`${JsValue.toString(props.run)}-${Nullable.getUnsafe(file)}`}
                  source={{uri: Nullable.getUnsafe(file)}}
                  cachePolicy=#none
                  accessibilityIgnoresInvertColors=true
                  style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
                />
              : <RescriptUi.Text
                  style={Style.Array([
                    RescriptUi.textXs,
                    RescriptUi.pSm,
                    Style.Object(theme.atoms.text_contrast_medium),
                  ])}
                >
                  {React.string(
                    switch result {
                    | Nullable.Value(result) =>
                      switch errorValue(result) {
                      | Nullable.Value(error) => error
                      | _ => `${(sky :> string)}: waiting`
                      }
                    | _ => `${(sky :> string)}: waiting`
                    },
                  )}
                </RescriptUi.Text>}
          </NativeView>
        })
        ->React.array}
      </NativeView>
    </NativeView>
  })
}

module RestartButton = {
  type props = {
    label: string,
    size: [#small],
    color: [#secondary],
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

@obj external heading2Props: (~children: React.element) => RescriptUi.Heading2.props = ""
type props = {}

let \"PostImageStorybook" = React.component((_props: props) => {
  let theme = RescriptUi.useTheme()
  let moderationOpts = PostUi.useModerationOpts()
  let (run, setRun) = ReactState.FloatUpdate.useState(0.0)
  let (jobIndex, setJobIndex) = ReactState.FloatUpdate.useState(0.0)
  let (results, setResults) = ReactState.DictUpdate.useState(dict{})
  let (folder, setFolder) = ReactState.useNullRecordState(Null.null)
  let job = jobAt(jobs, jobIndex)
  let isDone = !JsValue.isTruthy(job)
  // Empty only the dedicated storybook cache folder for each run.
  React.useEffect1(() => {
    if !isWeb {
      let dir = ExpoFileSystem.makeDirectory(ExpoFileSystem.cache, captureFolder)
      if ExpoFileSystem.directoryExists(dir) {
        ExpoFileSystem.deleteDirectory(dir)
      }
      ExpoFileSystem.createEmptyDirectory(dir)
      setFolder(Null.make(dir))
    }
    None
  }, [run])
  React.useEffect3(() => {
    if isDone && JsValue.isTruthy(folder) {
      let manifest = ExpoFileSystem.makeChildFile(Null.getUnsafe(folder), "manifest.json")
      if ExpoFileSystem.exists(manifest) {
        ExpoFileSystem.delete(manifest)
      }
      ExpoFileSystem.createEmptyFile(manifest)
      ExpoFileSystem.writeDefault(
        manifest,
        JsObject.stringifyPretty(JsObject.values(results), 2),
      )->ignore
    }
    None
  }, (isDone, folder, results))
  let onCaptured = (doneJob, outcome) => {
    setResults(
      ReactState.DictUpdate.Modify(
        previous => {
          let prefix: result = {
            id: doneJob.permutation.id,
            name: doneJob.permutation.name,
            group: doneJob.permutation.group,
            sky: doneJob.sky,
            canShare: switch moderationOpts {
            | Nullable.Value(options) =>
              UseCanSharePostImage.canSharePostImage(doneJob.permutation.post, options)
            | _ => false
            },
          }
          let entry = JsObject.assignOne(prefix, outcome)
          let update = dict{}
          update->Dict.set(fileName(doneJob), entry)
          JsObject.assignTwo(dict{}, previous, update)
        },
      ),
    )
    setJobIndex(ReactState.FloatUpdate.Modify(index => index + 1.0))
  }
  let restart = () => {
    setFolder(Null.null)
    setResults(ReactState.DictUpdate.Set(dict{}))
    setJobIndex(ReactState.FloatUpdate.Set(0.0))
    setRun(ReactState.FloatUpdate.Modify(r => r + 1.0))
  }
  if isWeb {
    <RescriptUi.Text style={Style.Array([RescriptUi.textMd])}>
      {React.string("Sharing a post as an image is only on iOS and Android.")}
    </RescriptUi.Text>
  } else {
    <NativeView style={Style.Array([RescriptUi.gap2xl])} testID="postImageStorybook">
      <NativeView style={Style.Array([RescriptUi.gapSm])}>
        {React.jsx(RescriptUi.Heading2.make, heading2Props(~children=React.string("Post image")))}
        <RescriptUi.Text style={Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug])}>
          {React.string(
            "Every case in storybookPermutations.ts, drawn on both skies and captured one at a time, the way the share screen does. Captures are saved with a manifest.json in:",
          )}
        </RescriptUi.Text>
        <RescriptUi.Text
          selectable=true
          style={Style.Array([
            RescriptUi.textXs,
            RescriptUi.fontSemiBold,
            Style.Object(theme.atoms.text_contrast_medium),
          ])}
        >
          {switch folder {
          | Null.Value(folder) => React.string(ExpoFileSystem.directoryUri(folder))
          | _ => ReactElements.undefined
          }}
        </RescriptUi.Text>
      </NativeView>
      <NativeView
        style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapMd])}
      >
        <RescriptUi.Text
          testID={isDone ? "postImageStorybookDone" : "postImageStorybookBusy"}
          style={Style.Array([RescriptUi.flex1, RescriptUi.textMd, RescriptUi.fontSemiBold])}
        >
          {React.string(
            switch job {
            | Nullable.Value(job) =>
              `Capturing ${JsValue.toString(jobIndex + 1.0)} of ${JsValue.toString(
                  JsArray.rawLength(jobs),
                )}: ${job.permutation.name} (${(job.sky :> string)})`
            | _ => `Done: ${JsValue.toString(JsArray.rawLength(jobs))} captures`
            },
          )}
        </RescriptUi.Text>
        <RestartButton label="Capture again" size=#small color=#secondary onPress=restart>
          <BadgeUi.ButtonText>{React.string("Capture again")}</BadgeUi.ButtonText>
        </RestartButton>
      </NativeView>
      {switch (job, folder) {
      | (Nullable.Value(job), Null.Value(folder)) =>
        <Capturer
          key={`${JsValue.toString(run)}-${JsValue.toString(jobIndex)}`}
          job
          folder
          onCaptured={outcome => onCaptured(job, outcome)}
        />
      | (Nullable.Value(_), _) => React.null
      | _ => ReactElements.undefined
      }}
      {groups
      ->JsArray.map(group =>
        <NativeView key=group style={Style.Array([RescriptUi.gapLg])}>
          <RescriptUi.Heading3>{React.string(group)}</RescriptUi.Heading3>
          {permutations
          ->JsArray.filter(permutation => permutation.group === group)
          ->JsArray.map(
            permutation =>
              <PermutationResults key=permutation.id permutation results run moderationOpts />,
          )
          ->React.array}
        </NativeView>
      )
      ->React.array}
    </NativeView>
  }
})

let make = \"PostImageStorybook"
