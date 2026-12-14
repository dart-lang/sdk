# Diagnosing and Fixing Performance Issues

This tutorial explains how to diagnose, experiment on, and fix a
hard-to-reproduce Dart Analysis Server (DAS) performance problem in your IDE.
It is primarily suited for diagnosing slow performance during client/server
requests (where the IDE sends a request and waits for a slow response from the
server) by combining:

1. A **session communications log** captured during the slow IDE interaction,
2. The **log player** in [`pkg/analysis_server/tool/log_player`][log-player],
3. A **local checkout** of the Dart SDK, and
4. A **coding agent** guided by the SDK's performance-debugging skill.

## Why use this workflow?

IDE performance issues, such as slow code completion, delayed quick fixes,
delayed File Save, or sluggish syntax/color updates, are often tied to a
specific project structure, large dependency graph, or sequence of unsaved
edits. Such cases are hard to minimize into a standalone bug report, and you
may not be able to share proprietary code publicly.

Replaying a local session log against your own workspace outside the IDE,
creates a repeatable command-line benchmark. A coding agent can then inspect
the log, read the `analysis_server` and `analyzer` codebases, run timed
experiments across SDK rebuilds, verify that server output remains unchanged,
and help produce a tested fix.

Note: You can of course perform the diagnosis and fix-experimentation without a
coding agent. This document is written for someone who is not familiar with the
Dart SDK source code, and wishes to leverage a coding agent to diagnose (and
perhaps fix) a performance problem they are experiencing, so that a diagnosis
(and perhaps a fix) can be communicated back to the Dart team.

## Prerequisites

To use this workflow, you need:

1. A functional Dart SDK checkout managed with `depot_tools`. A plain
   `git clone` or zip download of the GitHub repository will not build; follow
   the setup instructions in [Building the Dart SDK][building-sdk]. You do not
   need to compile the SDK yourself beforehand; your coding agent can build and
   rebuild it as needed when running experiments. (If not using an agent, the
   Building the Dart SDK doc explains how to compile the SDK.)
2. Your target workspace (the project exhibiting the slowdown, in a state
   that triggers the issue). **This part about the project state is
   important.** The log player replays exact requests sent from the IDE client,
   and the Dart Analysis Server will process them, using your codebase.
   Therefore, your codebase needs to be available in the exact state that is
   used to record the session log. Otherwise the requests will be nonsensical
   to the server.
3. A coding agent with access to the Dart SDK repository, your target
   workspace, and your recorded log file. The repository already includes an
   agent skill and helper scripts at
   [`pkg/analysis_server/.agents/skills/improve-performance-with-session-log/SKILL.md`][perf-skill].

## Step 1: Capture a session communications log

Follow [Recording a session communications log][session-log] to capture
the slow IDE interaction (see
[Open the analyzer insights (diagnostics) pages][open-insights]
for instructions on opening the Analyzer Insights pages from your IDE).

Keep these details in mind when recording for performance analysis:

1. Wait for steady state (unless debugging startup): If the slowdown occurs
   while editing an open project, wait until initial background analysis
   (`Analyzing...`) finishes before clicking **Start capturing entries** in the
   Analyzer Insights web UI, then trigger the slow operation a few times and
   click **Stop capturing entries**. If the problem happens during workspace
   startup or initial analysis, pass `--session-log=/path/to/session_log.json`
   at server startup instead.
2. Save the _unsanitized_ log for local replay: On the Analyzer Insights
   **Session communications log** page, click **Download log** (or **Copy log
   to clipboard**), *not* the sanitized log buttons. The sanitized log rewrites
   file paths and Dart identifiers so logs can be shared publicly, which
   prevents the log player from matching the real files in your local
   workspace.

## Step 2: Diagnose and experiment with a coding agent

Open your coding agent in the Dart SDK repository (referred to as `<sdk-root>`
in commands below) and give it:

* A pointer to
  [`pkg/analysis_server/.agents/skills/improve-performance-with-session-log/SKILL.md`][perf-skill],
* The path to your recorded session log,
* The path to your target workspace (in the state used when recording), and
* A brief description of what felt slow in the IDE.

For example:

```text
Please follow `pkg/analysis_server/.agents/skills/improve-performance-with-session-log/SKILL.md`
to investigate a performance problem in /path/to/your/project using the session
log at /path/to/session_log.json.

While <describe the action, e.g. triggering completion or saving a file>, the
IDE felt sluggish. Inspect the log to identify the slow request(s), build the
SDK in release mode if needed, and reproduce the baseline latency locally using
the log player. Then diagnose the cause, run timed experiments to test
candidate fixes (rebuilding the SDK as needed), verify the response payload
stays equivalent, and add unit tests for the fix.
```

Guided by the skill and
[`pkg/analysis_server/tool/log_player`][log-player], the agent handles the
technical investigation loop:

1. Isolate the slow request: Parse the session log to distinguish slow request
   handlers from requests merely waiting behind initial workspace analysis, and
   check for logged exceptions.
2. Build and measure a baseline: Compile a release SDK and replay the recorded
   session against your workspace to establish a repeatable timing baseline.
3. Diagnose and experiment: Trace the request in `pkg/analysis_server` or
   `pkg/analyzer`, profile or instrument suspected bottlenecks, test candidate
   fixes across SDK rebuilds, and verify that server responses stay unchanged.
4. Produce a tested fix: Clean up temporary instrumentation, add unit tests for
   the fix, and verify static analysis, formatting, and tests pass.

If you are investigating without a coding agent, see the
[log player documentation][log-player], [`SKILL.md`][perf-skill], and
[Profiling the analysis server hosted by VS Code][profiling-vscode]
for the underlying replay scripts and profiling instructions.

> [!NOTE]
> If the slowdown depends on external file-watcher events, analyzer plugins, or
> Dart Tooling Daemon (DTD) interactions, the log player cannot replay those
> events directly. Mention that to your coding agent, or capture a live CPU
> profile from your editor using
> [Profiling the analysis server hosted by VS Code][profiling-vscode].

## Step 3: Verify the fix in your IDE

If the agent produced a fix and built the SDK, you can verify the real-world
editing experience in your IDE:

* **Dart projects in VS Code**: Set `dart.sdkPath` in your VS Code settings to
  `<sdk-root>/xcodebuild/ReleaseARM64/dart-sdk` (ARM macOS),
  `<sdk-root>/out/ReleaseX64/dart-sdk` (Linux/Windows), or wherever your local
  SDK was compiled to.
* **Flutter projects in VS Code**: Setting `dart.sdkPath` does not override the
  SDK in a Flutter workspace because VS Code uses the Dart SDK bundled inside
  your Flutter SDK (`<flutter-sdk>/bin/cache/dart-sdk`). Instead, you can set
  `dart.analyzerPath` (see the [Dart-Code settings documentation][dartcode-settings])
  to `<sdk-root>/pkg/analysis_server/bin/server.dart`, as described in
  [Running/Debugging the Analysis Server from Source in VS Code][running-in-vscode].
  Keep two caveats in mind for Flutter projects:
  1. VS Code launches `server.dart` using your Flutter SDK's bundled `dart`
     executable, so your Flutter SDK's Dart version must satisfy
     `pkg/analysis_server`'s SDK constraint (for example, using Flutter's
     `main` channel, or checking out `<sdk-root>` at a commit matching your
     Flutter SDK).
  2. Running `server.dart` from source uses the JIT VM rather than the compiled
     AOT snapshot, so startup and initial analysis will be slower than the
     release SDK build used by the log player in Step 2.

## Step 4: Share your diagnosis or fix with the Dart team

* Share a diagnosis: Even if you do not submit a code change yourself, you can
  file an issue (or update an existing one) on the
  [Dart SDK issue tracker][issue-tracker] with the agent's findings and
  before/after measurements, all without sharing any proprietary code.
* Contribute a fix (optional): If you want to submit your fix to the Dart SDK,
  follow [`CONTRIBUTING.md`][contributing]. The SDK repository accepts changes
  through Gerrit, not GitHub pull requests.

  > [!IMPORTANT]
  > Review Dart's [AI contribution guidelines][ai-guidelines] before uploading
  > a change. You must personally review all agent-generated code, understand
  > how the fix works so you can discuss it during code review, verify that all
  > tests compile and pass, and confirm that your CL description accurately
  > describes the change.

[ai-guidelines]: ../../../../CONTRIBUTING.md#ai-contribution-guidelines
[building-sdk]: ../../../../docs/Building.md
[contributing]: ../../../../CONTRIBUTING.md
[dartcode-settings]: https://dartcode.org/docs/settings/#dartanalyzerpath
[issue-tracker]: https://github.com/dart-lang/sdk/issues
[log-player]: ../../tool/log_player/README.md
[open-insights]: instrumentation.md#open-the-analyzer-insights-diagnostics-pages
[perf-skill]: ../../.agents/skills/improve-performance-with-session-log/SKILL.md
[profiling-vscode]: ../process/profiling_for_vs_code.md
[running-in-vscode]: ../process/running_in_vs_code.md
[session-log]: session_log.md
