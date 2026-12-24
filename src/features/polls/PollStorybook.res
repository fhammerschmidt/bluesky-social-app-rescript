module Style = Bindings.NativeStyle

let hour = 60. *. 60. *. 1000.
// Keeps fixture end times clear of the countdown's rounding down.
let margin = 30. *. 60. *. 1000.
let fromNow = ms => Date.fromTime(Date.now() +. ms)->Date.toISOString

type fixture = {
  options?: array<(string, float)>,
  viewer?: PollViewTypes.viewer,
  uri?: string,
  endsAt?: string,
  closedAt?: string,
  theme?: string,
}

// Preserve omitted optional properties in the original appview fixtures.
@obj
external pollFixture: (
  ~uri: string,
  ~options: array<PollViewTypes.optionView>,
  ~totalVotes: float,
  ~endsAt: string,
  ~closedAt: string=?,
  ~theme: string=?,
  ~viewer: PollViewTypes.viewer,
  unit,
) => PollViewTypes.t = ""

@obj
external viewerFixture: (~isCreator: bool, ~votedOption: float=?, unit) => PollViewTypes.viewer = ""

let makePoll = (
  {?options, ?viewer, ?uri, ?endsAt, ?closedAt, ?theme}: fixture,
): PollViewTypes.t => {
  let options = switch options {
  | Some(options) => options
  | None => [("Cats", 512.), ("Dogs", 389.), ("Both", 201.), ("Neither", 132.)]
  }
  let optionsView = options->Array.mapWithIndex((
    (text, voteCount),
    index,
  ): PollViewTypes.optionView => {
    index: Int.toFloat(index),
    text,
    voteCount,
  })
  let totalVotes = options->Array.reduce(0., (sum, (_, count)) => sum +. count)
  // The original creates the default timestamp even when a fixture overrides it.
  let defaultEndsAt = fromNow(2. *. 24. *. hour +. margin)
  pollFixture(
    ~uri=uri->Option.getOr("at://did:plc:storybook/poll/1"),
    ~options=optionsView,
    ~totalVotes,
    ~endsAt=endsAt->Option.getOr(defaultEndsAt),
    ~closedAt?,
    ~theme?,
    ~viewer=switch viewer {
    | None => viewerFixture(~isCreator=false, ())
    | Some(viewer) =>
      viewerFixture(~isCreator=viewer.isCreator, ~votedOption=?viewer.votedOption, ())
    },
    (),
  )
}

let longOptions = [
  ("A much longer option that wraps onto a second line 🎉", 48.),
  ("Yes", 21.),
  ("مرحبا بالعالم", 13.),
  ("Another very long option that has to be cut off after two lines of text so it fits", 9.),
  ("No", 6.),
  ("Maybe", 3.),
]

type state = {name: string, description: string, poll: PollViewTypes.t}

let states: array<state> = [
  {
    name: "Before vote",
    description: "A viewer who hasn’t voted, on an open poll. Results are hidden.",
    poll: makePoll({}),
  },
  {
    name: "Voted",
    description: "A viewer who voted for “Dogs”, seeing the results while the poll is open.",
    poll: makePoll({viewer: {isCreator: false, votedOption: 1.}}),
  },
  {
    name: "Ended",
    description: "Voting has closed, for a viewer who didn’t vote. Everyone sees the final results.",
    poll: makePoll({
      options: [("Cats", 18934.), ("Dogs", 15211.), ("Both", 7402.), ("Neither", 4131.)],
      endsAt: fromNow(-.hour),
    }),
  },
  {
    name: "Ended, voted",
    description: "Voting has closed, for a viewer who voted for “Cats”.",
    poll: makePoll({endsAt: fromNow(-.hour), viewer: {isCreator: false, votedOption: 0.}}),
  },
  {
    name: "Creator, open",
    description: "The creator viewing their own open poll. Creators can’t vote, see the results, and can close the poll early.",
    poll: makePoll({
      options: [("Cats", 41.), ("Dogs", 27.), ("Both", 12.), ("Neither", 7.)],
      endsAt: fromNow(5. *. hour +. margin),
      viewer: {isCreator: true},
    }),
  },
  {
    name: "Creator, no votes yet",
    description: "The creator’s open poll before anyone has voted.",
    poll: makePoll({
      options: [("Cats", 0.), ("Dogs", 0.), ("Both", 0.), ("Neither", 0.)],
      viewer: {isCreator: true},
    }),
  },
  {
    name: "Rounding",
    description: "A three-way tie shows 34%, 33% and 33%, so the results always total 100%.",
    poll: makePoll({options: [("Cats", 1.), ("Dogs", 1.), ("Both", 1.)], endsAt: fromNow(-.hour)}),
  },
  {
    name: "Long options",
    description: "Wrapping, emoji and right-to-left text, before vote.",
    poll: makePoll({options: longOptions}),
  },
  {
    name: "Long options, results",
    description: "Wrapping, emoji and right-to-left text in results, for a viewer who voted for the first option.",
    poll: makePoll({options: longOptions, viewer: {isCreator: false, votedOption: 0.}}),
  },
]

module H3 = {
  type props = {children: React.element}
  @module("#/components/Typography") external make: React.component<props> = "H3"
}

module ResetButton = {
  type props = {
    label: string,
    size: [#small],
    color: [#secondary],
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module State = {
  type props = {
    key?: string,
    name: string,
    description: string,
    poll: PollViewTypes.t,
    onVote?: float => unit,
    children?: React.element,
  }

  let make = React.component(({name, description, poll, ?onVote, ?children}: props) => {
    let t = RescriptUi.useTheme()
    let onVote = onVote->Option.getOr(_ => ())
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.gapMd,
        RescriptUi.pLg,
        RescriptUi.border,
        RescriptUi.roundedMd,
        Style.Object(t.atoms.border_contrast_low),
      ])}
    >
      <Bindings.NativeView style={Style.Array([RescriptUi.gapXs])}>
        <H3>{React.string(name)}</H3>
        <RescriptUi.Text style={Style.Array([Style.Object(t.atoms.text_contrast_medium)])}>
          {React.string(description)}
        </RescriptUi.Text>
      </Bindings.NativeView>
      <PollCard poll onVote onClosePoll={() => ()} />
      {children->Option.getOr(Bindings.ReactElements.undefined)}
    </Bindings.NativeView>
  })
}

module ThemeState = {
  type props = {key?: string, theme: string}

  let make = React.component(({theme}: props) => {
    let t = RescriptUi.useTheme()
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.gapMd,
        RescriptUi.pLg,
        RescriptUi.border,
        RescriptUi.roundedMd,
        Style.Object(t.atoms.border_contrast_low),
      ])}
    >
      <Bindings.NativeView style={Style.Array([RescriptUi.gapXs])}>
        <H3>{React.string(`Theme: ${theme}`)}</H3>
        <RescriptUi.Text style={Style.Array([Style.Object(t.atoms.text_contrast_medium)])}>
          {React.string("Before vote, then for a viewer who voted for “Dogs”.")}
        </RescriptUi.Text>
      </Bindings.NativeView>
      <PollCard poll={makePoll({theme: theme})} onVote={_ => ()} />
      <PollCard
        poll={makePoll({theme, viewer: {isCreator: false, votedOption: 1.}})} onVote={_ => ()}
      />
    </Bindings.NativeView>
  })
}

module LiveVote = {
  let make = React.component((_props: SettingsScreenUi.emptyProps) => {
    let (poll, setPoll) = React.useState(() => makePoll({}))
    let (round, setRound) = React.useState(() => 0)
    let onVote = option =>
      setPoll(p => {
        ...p,
        options: p.options->Array.map(
          o => o.index === option ? {...o, voteCount: o.voteCount +. 1.} : o,
        ),
        totalVotes: p.totalVotes +. 1.,
        viewer: {...p.viewer, votedOption: option},
      })
    <State
      key={Int.toString(round)}
      name="Live: vote"
      description="Tap an option to vote. The results fill in from empty, or appear at once with reduced motion."
      poll
      onVote
    >
      <ResetButton
        label="Reset"
        size=#small
        color=#secondary
        onPress={() => {
          let next = makePoll({})
          setPoll(_ => next)
          setRound(round => round + 1)
        }}
      >
        <BadgeUi.ButtonText>{React.string("Reset")}</BadgeUi.ButtonText>
      </ResetButton>
    </State>
  })
}

// Every fixed fixture retains its label; only the live cases change.
let \"PollCardStorybook" = React.component((_props: SettingsScreenUi.emptyProps) => {
  let (endingSoon, _) = React.useState(() =>
    makePoll({
      options: [("Cats", 2.), ("Dogs", 1.), ("Both", 0.), ("Neither", 0.)],
      endsAt: fromNow(60. *. 1000.),
    })
  )
  <Bindings.NativeView style={Style.Array([RescriptUi.gapXl])}>
    {states
    ->Array.map(state =>
      <State key=state.name name=state.name description=state.description poll=state.poll />
    )
    ->React.array}
    {PollThemes.pollThemes
    ->Array.map(theme => <ThemeState key={theme :> string} theme={theme :> string} />)
    ->React.array}
    <State
      name="Theme: unknown"
      description="A theme name this client doesn’t know, e.g. from a newer client. It shows the default look."
      poll={makePoll({theme: "teal", viewer: {isCreator: false, votedOption: 1.}})}
    />
    <LiveVote />
    <State
      name="Live: ends a minute after opening"
      description="Starts as “Less than an hour left” and switches to the final results within a minute of the poll ending, without a refresh."
      poll=endingSoon
    />
  </Bindings.NativeView>
})
