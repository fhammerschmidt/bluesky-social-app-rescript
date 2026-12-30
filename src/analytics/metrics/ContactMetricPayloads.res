type entryPoint = [#Onboarding | #Standalone]

type entryPointMetric = {entryPoint: entryPoint}

type permissionRequest = {status: [#granted | #denied], accessLevelIOS?: [#all | #limited | #none]}

type importSuccess = {contactCount: float, matchCount: float, entryPoint: entryPoint}

type importFailure = {reason: [#noValidNumbers | #networkError | #unknown], entryPoint: entryPoint}

type matchesFollowAll = {followCount: float, entryPoint: entryPoint}

type settingsPresented = {hasPreviouslySynced: bool, matchCount?: float}

type settingsFollowAll = {followCount: float}

type settingsResync = {daysSinceLastSync: float}
