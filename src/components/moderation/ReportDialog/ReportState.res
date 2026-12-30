type nciiQualification = {isDepicted?: bool}

type step = | @as(1) Category | @as(2) Reason | @as(3) Labeler | @as(4) Review

type state = {
  selectedCategory: option<UseReportOptions.category>,
  selectedOption: option<UseReportOptions.reportOption>,
  selectedLabeler: option<ProfileModeration.labeler>,
  details: option<string>,
  detailsOpen: bool,
  activeStepIndex1: step,
  error?: string,
  // Consent is scoped to the currently selected moderation service.
  includeVideoTimestamp: bool,
  ncii?: nciiQualification,
}

type qualificationOutcome = [#pending | #externalForm | #inApp]

let getNciiQualificationOutcome = (qualification: option<nciiQualification>): option<
  qualificationOutcome,
> =>
  switch qualification {
  | None => None
  | Some({isDepicted: true}) => Some(#externalForm)
  | Some({isDepicted: false}) => Some(#inApp)
  | Some(_) => Some(#pending)
  }

@tag("type")
type action =
  | @as("selectCategory")
  SelectCategory({option: UseReportOptions.category, otherOption: UseReportOptions.reportOption})
  | @as("clearCategory") ClearCategory({})
  | @as("selectOption") SelectOption({option: UseReportOptions.reportOption})
  | @as("clearOption") ClearOption({})
  | @as("answerNciiQuestion") AnswerNciiQuestion({question: [#isDepicted], answer: bool})
  | @as("selectLabeler") SelectLabeler({labeler: ProfileModeration.labeler})
  | @as("clearLabeler") ClearLabeler({})
  | @as("setDetails") SetDetails({details: string})
  | @as("setError") SetError({error: string})
  | @as("clearError") ClearError({})
  | @as("showDetails") ShowDetails({})
  | @as("setIncludeVideoTimestamp") SetIncludeVideoTimestamp({@as("include") include_: bool})

let initialState: state = {
  selectedCategory: None,
  selectedOption: None,
  selectedLabeler: None,
  details: None,
  detailsOpen: false,
  activeStepIndex1: Category,
  includeVideoTimestamp: false,
}

let includesDetails = (option: UseReportOptions.reportOption) =>
  ReportConstants.\"OTHER_REPORT_REASONS"->Set.has(option.reason)

let reducer = (state: state, action: action): state =>
  switch action {
  | SelectCategory({option, otherOption}) =>
    let other = option.key === #other
    {
      ...state,
      selectedCategory: Some(option),
      activeStepIndex1: other ? Labeler : Reason,
      selectedOption: other ? Some(otherOption) : None,
    }
  | ClearCategory(_) => {
      ...state,
      selectedCategory: None,
      selectedOption: None,
      selectedLabeler: None,
      activeStepIndex1: Category,
      detailsOpen: false,
      ncii: ?None,
      includeVideoTimestamp: false,
    }
  | SelectOption({option}) =>
    let isNcii = option.reason === UseReportOptions.reasonValue(#reasonSexualNCII)
    {
      ...state,
      selectedOption: Some(option),
      activeStepIndex1: isNcii ? Reason : Labeler,
      detailsOpen: includesDetails(option),
      ncii: ?{isNcii ? Some({}) : None},
    }
  | ClearOption(_) => {
      ...state,
      selectedOption: None,
      selectedLabeler: None,
      activeStepIndex1: Reason,
      detailsOpen: false,
      ncii: ?None,
      includeVideoTimestamp: false,
    }
  | AnswerNciiQuestion({answer}) =>
    let ncii = {isDepicted: answer}
    let activeStepIndex1 = switch (getNciiQualificationOutcome(Some(ncii)), state.selectedLabeler) {
    | (Some(#inApp), Some(_)) => Review
    | (Some(#inApp), None) => Labeler
    | _ => Reason
    }
    {...state, ncii, activeStepIndex1}
  | SelectLabeler({labeler}) =>
    // Auto-selected labelers must not bypass the qualifying question.
    let activeStepIndex1 = switch getNciiQualificationOutcome(state.ncii) {
    | None | Some(#inApp) => Review
    | Some(#pending | #externalForm) => Reason
    }
    {
      ...state,
      selectedLabeler: Some(labeler),
      activeStepIndex1,
      detailsOpen: state.selectedOption->Option.mapOr(false, includesDetails),
      includeVideoTimestamp: false,
    }
  | ClearLabeler(_) => {
      ...state,
      selectedLabeler: None,
      activeStepIndex1: Labeler,
      includeVideoTimestamp: false,
    }
  | SetDetails({details}) => {...state, details: Some(details)}
  | SetError({error}) => {...state, error}
  | ClearError(_) => {...state, error: ?None}
  | ShowDetails(_) => {...state, detailsOpen: true}
  | SetIncludeVideoTimestamp({include_}) => {...state, includeVideoTimestamp: include_}
  }

let stepNumber = (step: step) =>
  switch step {
  | Category => 1
  | Reason => 2
  | Labeler => 3
  | Review => 4
  }
