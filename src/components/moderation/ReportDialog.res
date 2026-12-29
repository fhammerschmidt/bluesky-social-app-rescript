module Style = NativeStyle
module Ui = RescriptUi
module Steps = ReportDialogSteps

let useCopyForSubject = ReportCopy.useCopyForSubject
let useGetCopyForSubject = ReportCopy.useGetCopyForSubject
let getAssociatedReportSubjects = ParseReportSubject.getAssociatedReportSubjects
let parseReportSubject = ParseReportSubject.parseReportSubject
let useReportDialogControl = Dialog.useDialogControl

let useGlobalReportDialogControl = () =>
  GlobalDialogControls.useGlobalDialogsControlContext().reportDialogControl

type props = {
  control: DialogTypes.control,
  subject?: ReportSubject.source,
  showSuccessToast?: bool,
  onAfterSubmit?: GlobalDialogControls.submitted => unit,
  onClose?: unit => unit,
}

type innerProps = {
  control: DialogTypes.control,
  subject: ReportSubject.parsed,
  showSuccessToast?: bool,
  onAfterSubmit?: GlobalDialogControls.submitted => unit,
  onClose?: unit => unit,
  videoTimestampSeconds?: float,
}

module Invalid = {
  @react.component
  let make = () => {
    let {translate: l} = Lingui.useLingui()
    <Dialog.ScrollableInnerView label={l(Lingui.msgTag`Report dialog`)}>
      <Typography style={Style.Array([Ui.fontBold, Ui.textXl, Ui.leadingSnug, Ui.pbXs])}>
        {React.string(l(Lingui.msgTag`Invalid report subject`))}
      </Typography>
      <Typography style={Style.Array([Ui.textMd, Ui.leadingSnug])}>
        {React.string(
          l(
            Lingui.msgTag`Something wasn't quite right with the data you're trying to report. Please contact support.`,
          ),
        )}
      </Typography>
      <Dialog.CloseView />
    </Dialog.ScrollableInnerView>
  }
}

type loggerContext
@get external context: PostUi.logger => loggerContext = "Context"
@get external reportDialogContext: loggerContext => string = "ReportDialog"
@send external useChild: (PostUi.logger, string) => PostUi.logger = "useChild"
@send external info: (PostUi.logger, string) => unit = "info"

type reportTagFields = {
  report_subject_type: string,
  report_labeler: option<string>,
  report_reason: option<string>,
}

type errorTags = {...ReportErrors.tags, ...reportTagFields}

@val @scope("Object")
external reportTags: (@as(json`{}`) _, ReportErrors.tags, reportTagFields) => errorTags = "assign"

type errorInfo = {source: string, fingerprint: array<string>, tags: errorTags}
@send external logError: (PostUi.logger, JsError.t, errorInfo) => unit = "error"
@send external logWarn: (PostUi.logger, string, {tags: errorTags}) => unit = "warn"

let labelerHandle = (state: ReportState.state) =>
  state.selectedLabeler->Option.map(labeler =>
    ProfileModeration.handle(ProfileModeration.labelerCreator(labeler))
  )

let labelerDid = (state: ReportState.state) =>
  state.selectedLabeler->Option.map(labeler =>
    ProfileModeration.did(ProfileModeration.labelerCreator(labeler))
  )

// Keep the conditional display-name projection outside the literal Lingui tag.
@inline(never)
let labelerDisplayName = (state: ReportState.state) =>
  state.selectedLabeler
  ->Option.flatMap(labeler =>
    ProfileModeration.displayName(ProfileModeration.labelerCreator(labeler))
  )
  ->Option.mapOr(React.null, React.string)

let selectedReason = (state: ReportState.state) =>
  state.selectedOption->Option.map(option => option.UseReportOptions.reason)

let supportsSubject = (subject: ReportSubject.parsed, labeler) =>
  switch ProfileModeration.labelerSubjectTypes(labeler) {
  | None => true
  | Some(types) =>
    types->Array.includes(
      switch subject {
      | Account(_) => "account"
      | Convo(_) | ConvoMessage(_) => "chat"
      | _ => "record"
      },
    )
  }

let supportsCollection = (subject, labeler) =>
  switch (ProfileModeration.labelerSubjectCollections(labeler), ReportSubject.nsid(subject)) {
  | (None, _) | (_, None) => true
  | (Some(collections), Some(nsid)) => collections->Array.includes(nsid)
  }

let supportsReason = (selectedOption: option<UseReportOptions.reportOption>, bskyOnly, labeler) =>
  switch selectedOption {
  | None => false
  | Some(_) if bskyOnly =>
    ProfileModeration.did(ProfileModeration.labelerCreator(labeler)) === BskyModeration.did
  | Some(option) =>
    switch ProfileModeration.labelerReasonTypes(labeler) {
    | Nullable.Undefined => true
    | reasons =>
      let reasons = Nullable.getUnsafe(reasons)
      reasons->Array.includes(option.reason) ||
        ReportConstants.\"NEW_TO_OLD_REASONS_MAP"
        ->Dict.get(option.reason)
        ->Option.mapOr(false, legacy => reasons->Array.includes(legacy))
    }
  }

type labelerPhase = LoadingLabelers | LabelersUnavailable | LabelersReady

type availability =
  NoService | Single(ProfileModeration.labeler) | Multiple(array<ProfileModeration.labeler>)

type submission = Idle | Submitting | Succeeded

let clearButton = (~testID=?, ~label, ~onPress, ()) =>
  <Button
    ?testID label size=#tiny variant=#solid color=#secondary shape=#round onPress={_ => onPress()}
  >
    <Button.Icon icon={SvgIconTimesLarge.\"TimesLarge_Stroke2_Corner0_Rounded"} />
  </Button>

let supportLink = (theme: Ui.theme, l) => {
  let label = l(
    Lingui.msgTag`Need to report a copyright violation, legal request, or regulatory compliance issue?`,
  )
  <Link.Render to={Link.Path(ReportConstants.\"SUPPORT_PAGE")} label>
    {ReactElements.RenderChild.renderer(({hovered, pressed}: Button.context) =>
      <NativeView
        style={Style.Array([
          Ui.flexRow,
          Ui.alignCenter,
          Ui.wFull,
          Ui.pxMd,
          Ui.pySm,
          Ui.roundedSm,
          Ui.border,
          Steps.borderForInteraction(theme, hovered, pressed),
        ])}
      >
        <Typography style={Style.Array([Ui.flex1, Ui.italic, Ui.leadingSnug])}>
          {React.string(label)}
        </Typography>
        {React.jsx(
          SvgIconSquare.\"SquareArrowTopRight_Stroke2_Corner0_Rounded",
          dict{
            "size": JsValue.toUnknown("sm"),
            "fill": JsValue.toUnknown(theme.atoms.text->Ui.color),
          },
        )}
      </NativeView>
    )}
  </Link.Render>
}

module Inner = {
  @react.componentWithProps
  let make = (props: innerProps) => {
    let {control, subject, ?showSuccessToast, ?onAfterSubmit, ?videoTimestampSeconds} = props
    let analytics = PostUi.useAnalytics()
    let parentLogger = PostUi.logger(analytics)
    let logger = useChild(parentLogger, parentLogger->context->reportDialogContext)
    let theme = Ui.useTheme()
    let {translate: l} = Lingui.useLingui()
    let ref = React.useRef(Nullable.null)
    let {
      data: allLabelers,
      isLoading: isLabelerLoading,
      error: labelersLoadError,
      refetch: refetchLabelers,
    } = PreferenceModeration.useMyLabelersQuery(Some({excludeNonConfigurableLabelers: true}))
    let loading = UseDelayedLoading.useDelayedLoading(500., isLabelerLoading)
    let phase = if loading {
      LoadingLabelers
    } else if JsValue.isTruthy(labelersLoadError) || !JsValue.isTruthy(allLabelers) {
      LabelersUnavailable
    } else {
      LabelersReady
    }
    let copy = ReportCopy.useCopyForSubject(subject)
    let {categories, getCategory} = UseReportOptions.useReportOptions()
    let (state, dispatch) = React.useReducer(ReportState.reducer, ReportState.initialState)
    let {mutateAsync: submitReport} = ReportSubmission.useSubmitReportMutation()
    let (submission, setSubmission) = React.useState(() => Idle)

    let subjectType = ReportSubject.kind(subject)
    let isBskyOnlyReason =
      selectedReason(state)->Option.mapOr(false, reason =>
        ReportConstants.\"BSKY_LABELER_ONLY_REPORT_REASONS"->Set.has(reason)
      )
    let isBskyOnlySubject =
      ReportConstants.\"BSKY_LABELER_ONLY_SUBJECT_TYPES"->Set.has(subjectType :> string)
    let supportedLabelers = React.useMemo5(() =>
      allLabelers
      ->Nullable.toOption
      ->Option.getOr([])
      ->Array.filter(labeler => supportsSubject(subject, labeler))
      ->Array.filter(labeler => supportsCollection(subject, labeler))
      ->Array.filter(labeler =>
        supportsReason(state.selectedOption, isBskyOnlyReason || isBskyOnlySubject, labeler)
      )
    , (subject, allLabelers, state.selectedOption, isBskyOnlyReason, isBskyOnlySubject))
    let availability = switch supportedLabelers->Array.length {
    | 0 => NoService
    | 1 => Single(supportedLabelers->Array.getUnsafe(0))
    | _ => Multiple(supportedLabelers)
    }
    let skipLabelerStep = switch availability {
    | Single(_) => isBskyOnlyReason || isBskyOnlySubject
    | _ => false
    }
    let activeStep = ReportState.stepNumber(state.activeStepIndex1)

    let onSubmit = React.useCallback7(() =>
      NativeControl.createPreparedAwaitRecovery(
        () => {
          dispatch(ReportState.ClearError({}))
          info(logger, "submitting")
        },
        _ => None,
        (_, _) => (),
        _ => {
          setSubmission(previous =>
            switch previous {
            | Succeeded => Succeeded
            | _ => Submitting
            }
          )
          Wait.wait(
            1000.,
            submitReport({
              subject,
              state,
              videoTimestampSeconds: videoTimestampSeconds->Nullable.fromOption,
            }),
          )
        },
        (_, _) => {
          setSubmission(_ => Succeeded)
          PostUi.metric(
            analytics,
            "reportDialog:success",
            dict{
              "subjectType": JsValue.toUnknown(subjectType),
              "reason": JsValue.toUnknown(selectedReason(state)->Option.getOr("")),
              "labeler": JsValue.toUnknown(labelerHandle(state)->Option.getOr("")),
              "details": JsValue.toUnknown(JsValue.isTruthy(state.details)),
              "videoTimestamp": JsValue.toUnknown(state.includeVideoTimestamp),
            },
          )
          Timer.setTimeout(() =>
            control.close(
              Some(
                () => {
                  if showSuccessToast->Option.getOr(false) {
                    Ui.Toast.showText(l(Lingui.msgTag`Report submitted`), {kind: #success})
                  }
                  onAfterSubmit->Option.forEach(
                    callback => callback({reason: selectedReason(state)}),
                  )
                },
              ),
            )
          , 1000.)->ignore
        },
        (_, raw) => {
          let error = switch raw {
          | JsPromise.Error(error) => error
          | _ => JsError.make(JsPromise.stringify(raw))
          }
          let classification = ReportErrors.classifyReportError(JsValue.toUnknown(error))
          let tags = reportTags(
            classification.tags,
            {
              report_subject_type: (subjectType :> string),
              report_labeler: labelerDid(state),
              report_reason: selectedReason(state),
            },
          )
          PostUi.metric(analytics, "reportDialog:failure", dict{})
          if classification.shouldReport {
            logError(
              logger,
              error,
              {source: "ReportDialog", fingerprint: classification.fingerprint, tags},
            )
          } else {
            logWarn(logger, "Report rejected for taken down account", {tags: tags})
          }
          let message = switch classification.kind {
          | #"account-takedown" =>
            l(Lingui.msgTag`Your account cannot submit reports while it is suspended.`)
          | #"invalid-reason-type" =>
            l(
              Lingui.msgTag`This moderation service does not support that report reason. Please choose a different reason or moderation service.`,
            )
          | #"service-unavailable" =>
            l(
              Lingui.msgTag`The moderation service is temporarily unavailable. Please try again later.`,
            )
          | #unexpected => l(Lingui.msgTag`Something went wrong. Please try again.`)
          }
          dispatch(ReportState.SetError({error: message}))
          // If a later success-side metric threw, the original successful state
          // remains visible even while the error is displayed.
          setSubmission(previous =>
            switch previous {
            | Succeeded => Succeeded
            | _ => Idle
            }
          )
        },
      )()
    , (logger, submitReport, props, state, analytics, l, videoTimestampSeconds))

    Once.useCallOnce(
      Some(
        () =>
          PostUi.metric(
            analytics,
            "reportDialog:open",
            dict{"subjectType": JsValue.toUnknown(subjectType)},
          ),
      ),
    )(None)

    <Dialog.ScrollableInnerView
      testID="report:dialog"
      label={l(Lingui.msgTag`Report dialog`)}
      ref={ReactRef.Object(ref)}
      style={Style.Array([
        Ui.wFull,
        Ui.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(500)})),
      ])}
    >
      <NativeView style={Style.Array([Ui.gap2xl, AppEnv.isNative ? Ui.ptMd : Style.False])}>
        <Steps.StepOuterView>
          <Steps.StepTitleView index=1 title=copy.subtitle activeIndex1=activeStep />
          {switch phase {
          | LoadingLabelers =>
            <NativeView style={Style.Array([Ui.gapSm])}>
              <Steps.OptionCardSkeletonView />
              <Steps.OptionCardSkeletonView />
              <Steps.OptionCardSkeletonView />
              <Steps.OptionCardSkeletonView />
              <Steps.OptionCardSkeletonView />
              <NativePressable.FocusCapture accessible=false />
            </NativeView>
          | LabelersUnavailable =>
            <Admonition.OuterView kind=#error>
              <Admonition.RowView>
                <Admonition.IconView />
                <Admonition.ContentView>
                  <Admonition.TextView>
                    {React.string(l(Lingui.msgTag`Something went wrong, please try again`))}
                  </Admonition.TextView>
                </Admonition.ContentView>
                {React.jsxs(
                  Admonition.ButtonView.make,
                  {
                    color: #negative_subtle,
                    label: l(Lingui.msgTag`Retry loading report options`),
                    onPress: _ => refetchLabelers()->ignore,
                    children: ReactElements.RenderChild.node(
                      React.array([
                        <Button.Text>{React.string(l(Lingui.msgTag`Retry`))}</Button.Text>,
                        <Button.Icon
                          icon={SvgIconArrow.\"ArrowRotateCounterClockwise_Stroke2_Corner0_Rounded"}
                        />,
                      ]),
                    ),
                  },
                )}
              </Admonition.RowView>
            </Admonition.OuterView>
          | LabelersReady =>
            switch state.selectedCategory {
            | Some(category) =>
              <NativeView style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapMd])}>
                <NativeView style={Style.Array([Ui.flex1])}>
                  <Steps.CategoryCardView option=category />
                </NativeView>
                {clearButton(
                  ~testID="report:clearCategory",
                  ~label=l(Lingui.msgTag`Change report category`),
                  ~onPress=() => dispatch(ClearCategory({})),
                  (),
                )}
              </NativeView>
            | None =>
              <NativeView style={Style.Array([Ui.gapSm])}>
                {React.array(
                  categories->Array.map(category =>
                    <Steps.CategoryCardView
                      key={category.key :> string}
                      option=category
                      onSelect={_ =>
                        dispatch(
                          SelectCategory({
                            option: category,
                            otherOption: getCategory(#other).options->Array.getUnsafe(0),
                          }),
                        )}
                    />
                  ),
                )}
                {switch subject {
                | Post(_) | Account(_) => supportLink(theme, l)
                | _ => React.null
                }}
              </NativeView>
            }
          }}
        </Steps.StepOuterView>

        <Steps.StepOuterView>
          <Steps.StepTitleView
            index=2 title={l(Lingui.msgTag`Select a reason`)} activeIndex1=activeStep
          />
          {switch (state.selectedOption, state.selectedCategory) {
          | (Some(option), _) =>
            <>
              <NativeView style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapMd])}>
                <NativeView style={Style.Array([Ui.flex1])}>
                  <Steps.OptionCardView option />
                </NativeView>
                {clearButton(
                  ~testID="report:clearReportOption",
                  ~label=l(Lingui.msgTag`Change report reason`),
                  ~onPress=() => dispatch(ClearOption({})),
                  (),
                )}
              </NativeView>
              {switch state.ncii {
              | Some(ncii) => <Steps.NciiQualificationView ncii dispatch />
              | None => React.null
              }}
            </>
          | (None, Some(category)) =>
            <NativeView style={Style.Array([Ui.gapSm])}>
              {React.array(
                getCategory(category.key).options->Array.map(option =>
                  <Steps.OptionCardView
                    key=option.reason
                    option
                    onSelect={_ => dispatch(SelectOption({option: option}))}
                  />
                ),
              )}
            </NativeView>
          | _ => React.null
          }}
        </Steps.StepOuterView>

        {switch (skipLabelerStep, availability) {
        | (true, Single(labeler)) =>
          <Steps.ActionOnceView
            check={() => Option.isNone(state.selectedLabeler)}
            callback={() => dispatch(SelectLabeler({labeler: labeler}))}
          />
        | _ =>
          <Steps.StepOuterView>
            <Steps.StepTitleView
              index=3 title={l(Lingui.msgTag`Select moderation service`)} activeIndex1=activeStep
            />
            {if activeStep >= 3 {
              switch (state.selectedLabeler, availability) {
              | (Some(labeler), Single(_)) => <Steps.LabelerCardView labeler />
              | (Some(labeler), _) =>
                <NativeView style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapMd])}>
                  <NativeView style={Style.Array([Ui.flex1])}>
                    <Steps.LabelerCardView labeler />
                  </NativeView>
                  {clearButton(
                    ~label=l(Lingui.msgTag`Change moderation service`),
                    ~onPress=() => dispatch(ClearLabeler({})),
                    (),
                  )}
                </NativeView>
              | (None, Single(labeler)) =>
                <NativeView style={Style.Array([Ui.gapSm])}>
                  <Steps.LabelerCardView labeler />
                  <Steps.ActionOnceView
                    check={() => Option.isNone(state.selectedLabeler)}
                    callback={() => dispatch(SelectLabeler({labeler: labeler}))}
                  />
                </NativeView>
              | (None, Multiple(labelers)) =>
                <NativeView style={Style.Array([Ui.gapSm])}>
                  {React.array(
                    labelers->Array.map(labeler =>
                      <Steps.LabelerCardView
                        key={ProfileModeration.did(ProfileModeration.labelerCreator(labeler))}
                        labeler
                        onSelect={_ => dispatch(SelectLabeler({labeler: labeler}))}
                      />
                    ),
                  )}
                </NativeView>
              | (None, NoService) =>
                <Admonition kind=#warning>
                  {React.string(
                    l(
                      Lingui.msgTag`Unfortunately, none of your subscribed labelers supports this report type.`,
                    ),
                  )}
                </Admonition>
              }
            } else {
              React.null
            }}
          </Steps.StepOuterView>
        }}

        <Steps.StepOuterView>
          <Steps.StepTitleView
            index={skipLabelerStep ? 3 : 4}
            title={l(Lingui.msgTag`Submit report`)}
            activeIndex1={skipLabelerStep ? activeStep - 1 : activeStep}
          />
          {if state.activeStepIndex1 === ReportState.Review {
            <>
              <NativeView style={Style.Array([Ui.pbXs, Ui.gapXs])}>
                <Typography style={Style.Array([Ui.leadingSnug, Ui.pbXs])}>
                  {Lingui.transWithComponents(
                    Lingui.msg({
                      message: Lingui.macroElementTemplate`Your report will be sent to <0>${Lingui.Element(
                        labelerDisplayName(state),
                      )}</0>.`,
                    }),
                    dict{
                      "0": <Typography style={Style.Array([Ui.fontSemiBold, Ui.leadingSnug])}>
                        {React.null}
                      </Typography>,
                    },
                  )}
                  {React.string(" ")}
                  {if !state.detailsOpen {
                    let click = Link.createStaticClick(_ => {
                      dispatch(ShowDetails({}))
                      NativeEvents.Void
                    })
                    let label = l(Lingui.msgTag`Add more details (optional)`)
                    <Link.InlineText label to={Link.Path(click.to)} onPress=click.onPress>
                      {React.string(label)}
                    </Link.InlineText>
                  } else {
                    React.null
                  }}
                </Typography>
                {if state.detailsOpen {
                  <NativeView>
                    <Dialog.InputView
                      testID="report:details"
                      multiline=true
                      value=?state.details
                      onChangeText={details => dispatch(SetDetails({details: details}))}
                      label={l(Lingui.msgTag`Additional details (limit 300 characters)`)}
                      style={Style.Object(dict{"paddingRight": JsValue.toUnknown(60)})}
                      numberOfLines=4.
                    />
                    <NativeView
                      style={Style.Array([
                        Ui.absolute,
                        Ui.flexRow,
                        Ui.alignCenter,
                        Ui.prMd,
                        Ui.pbSm,
                        Style.Object(
                          dict{"bottom": JsValue.toUnknown(0), "right": JsValue.toUnknown(0)},
                        ),
                      ])}
                    >
                      <CharProgress
                        count={state.details->Option.mapOr(0, String.length) :> float}
                      />
                    </NativeView>
                  </NativeView>
                } else {
                  React.null
                }}
              </NativeView>
              {switch videoTimestampSeconds {
              | Some(seconds) if labelerDid(state) === Some(BskyModeration.did) =>
                <Steps.VideoTimestampToggle
                  seconds
                  selected=state.includeVideoTimestamp
                  onChange={include_ => dispatch(SetIncludeVideoTimestamp({include_: include_}))}
                />
              | _ => React.null
              }}
              <Button
                testID="report:submit"
                label={l(Lingui.msgTag`Submit report`)}
                size=#large
                variant=#solid
                color=#primary
                disabled={submission !== Idle}
                onPress={_ => onSubmit()->ignore}
              >
                <Button.Text>{React.string(l(Lingui.msgTag`Submit report`))}</Button.Text>
                <Button.Icon
                  icon={switch submission {
                  | Succeeded => SvgIconCheck.\"Check_Stroke2_Corner0_Rounded"
                  | Submitting => PostMenuUi.loaderIcon
                  | Idle => SvgIconPaperPlane.\"PaperPlane_Stroke2_Corner0_Rounded"
                  }}
                />
              </Button>
              {switch state.error {
              | Some(error) if error !== "" =>
                <Admonition kind=#error>{React.string(error)}</Admonition>
              | _ => React.null
              }}
            </>
          } else {
            React.null
          }}
        </Steps.StepOuterView>
      </NativeView>
      <Dialog.CloseView />
    </Dialog.ScrollableInnerView>
  }
}

type presentation = {openCount: int, videoTimestampSeconds?: float}

module DialogView = {
  @react.componentWithProps
  let make = (
    {control, ?subject, ?showSuccessToast, ?onAfterSubmit, onClose: ?propsOnClose}: props,
  ) => {
    let analytics = PostUi.useAnalytics()
    let metadata = ReportDialogMetadataContext.useReportDialogMetadataContext()
    let parsed = React.useMemo1(
      () => subject->Option.flatMap(ParseReportSubject.parseReportSubject),
      [subject],
    )
    let (presentation, setPresentation) = React.useState((): presentation => {openCount: 0})
    let onOpen = () => {
      let seconds = switch (parsed, metadata) {
      | (Some(ReportSubject.Post({attributes: {video: true}})), Null.Value(metadata)) =>
        metadata.current.videoTimestampSeconds
      | _ => None
      }
      setPresentation(current => {
        openCount: current.openCount + 1,
        videoTimestampSeconds: ?{
          seconds->Option.flatMap(seconds => seconds >= 1. ? Some(Math.floor(seconds)) : None)
        },
      })
    }
    let onClose = React.useCallback2(() => {
      PostUi.metric(analytics, "reportDialog:close", dict{})
      propsOnClose->Option.forEach(callback => callback())
    }, (analytics, propsOnClose))
    <Dialog.OuterView control onOpen onClose>
      <Dialog.HandleView />
      {switch parsed {
      | Some(subject) =>
        <Inner
          key={presentation.openCount->Int.toString}
          control
          subject
          ?showSuccessToast
          ?onAfterSubmit
          onClose=?propsOnClose
          videoTimestampSeconds=?presentation.videoTimestampSeconds
        />
      | None => <Invalid />
      }}
    </Dialog.OuterView>
  }
}

let make = DialogView.make
let \"ReportDialog" = make

module GlobalView = {
  @react.component
  let make = () => {
    let {value, control} = useGlobalReportDialogControl()
    <DialogView
      control
      subject=?{value->Option.map(value => value.subject)}
      showSuccessToast=true
      onAfterSubmit=?{value->Option.flatMap(value => value.onAfterSubmit)}
    />
  }
}

let \"GlobalReportDialog" = GlobalView.make
