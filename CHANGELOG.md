# Changelog
All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## Version 3.0.1 - 2026-12-28
### FIXES:
- Fix issue #77: in `junit` and Sonar output, test cases in Swift Testing suites nested two or more levels deep are no longer dropped. Previously the suite counts included them, but no `<testcase>` entries were written, so the totals disagreed with the listed test cases. Each nested test case uses its own suite as `classname` (#81).
- Always write the `classname` attribute in `junit` output, including for test cases without a duration, so Swift Testing results can always be grouped by suite.

Thanks to [Candace Wrather](https://github.com/coder-candace) for the detailed report and analysis of the nested suite issue (#77)!

## Version 3.0.0 - 2026-11-22
### CHANGES:
- **Breaking change for Swift library clients:** The initialisers of `XCResultFormatter`, `JunitXML`, `IssuesJSON`, `CoberturaCoverageConverter` and `SonarCoverageConverter` are now `async`. For example, change `try JunitXML(with: url)` to `try await JunitXML(with: url)` in an async context.
- Run the `xcresulttool` calls concurrently for all output formats, and only run `xccov` when coverage data is needed. On large result bundles, `junit` and `xml` output, with or without `--coverage`, is about 30% faster.
- Run `xcresulttool` and `xccov` with [swift-subprocess](https://github.com/swiftlang/swift-subprocess). The package now depends on swift-subprocess and swift-system.
- Raise the minimum supported platform to macOS 15. Building from source now needs Xcode 26.2 or newer (swift-tools-version 6.2.3; swift-subprocess needs the Xcode 26.2 SDK).
- Build in the Swift 6 language mode with the remaining upcoming features, strict memory safety and warnings as errors enabled.
- `make install` now finds the built binary with `swift build --show-bin-path`, so it also works with Swift 6.4, which writes universal builds to `.build/out`.

Thanks to [Brett Best](https://github.com/Brett-Best) for the Swift 6.2 modernisation and the move to swift-subprocess (#73, #74)!

## Version 2.3.0 - 2026-11-18
### CHANGES:
- Speed up `cobertura` output on large result bundles: each package's line rate is now computed in one pass instead of rescanning every file per package.
- For `cobertura` output, the command line tool now runs the `xccov` and `xcresulttool` calls concurrently. If the coverage report fails to load or a requested coverage target doesn't exist, the calls still running are stopped.
- The command line tool now uses an async `@main` entry point, so `CommandlineTool/main.swift` is now `CommandlineTool/XcresultparserCommand.swift`.

Thanks to [Brett Best](https://github.com/Brett-Best) for the speed improvements to the Cobertura converter (#71)!

## Version 2.2.0 - 2026-07-18
### FIXES:
- Fix issue #69: use canonical Xcode test identifiers instead of Swift Testing suite display names when resolving SonarQube test file paths.
- Always emit the required millisecond `duration` attribute for SonarQube test cases, using `0` when Xcode omits a duration.

## Version 2.1.0 - 2026-06-24
### CHANGES:
- Detect flaky/mixed tests (failed on a first attempt but passed on retry) from the per-repetition results in the xcresult bundle, including repeated test cases, per-device runs, and parameterized test arguments.
- In `txt`, `cli`, `html`, and `md` output, flaky tests are shown with a distinct flaky icon (🟠 in markdown, ⚠︎ otherwise) instead of the failure icon.
- In `junit` output, a flaky test still counts as a failure but gains a `flaky="true"` attribute and a `[FLAKY]` prefix on each failure message.

## Version 2.0.0 - 2026-03-14
### CHANGES:
- Fix issue #65: 'Session-level issues' / 'Issues recorded without an associated test or suite' are now listed in test results

## Version 2.0.0-beta - 2026-02-21
### CHANGES:
- Replace XCResultKit usage with direct `xcresulttool` and `xccov` parsing using local `Codable` models.
- Remove XCResultKit as a package dependency from `Package.swift`.
- Migrate JUnit, summary/test formatting, coverage formatting, and issues JSON paths to the new model/tooling layer.
- Keep output compatibility where possible while aligning with modern `xcresulttool` payloads.
- Raise the minimum supported platform to macOS 12.
- Keep expected failures as a distinct state in human-readable outputs, while emitting them as passing test cases in JUnit/Sonar XML for compatibility.
- Treat unknown `--coverage-targets` values as an error instead of silently producing empty coverage output.

## Version 1.9.4 - 2025-12-19
### CHANGES:
Previously, we were only ever parsing the first failure for a test and passing that to the JUnit representation.
However, a test might contain multiple failures and this is fully supported by the JUnit spec.
To fix the issue, we'll collect all failures from the XCResult file and pass them to the JUnit result a list.
This will prevent us from losing important diagnostic information from the test result.
Credit for this change goes to Gordon Fontenot.

## Version 1.8.5 - 2025-03-18
### CHANGES:
- Fix incorrect JUnit failure message for merged & repeated test case (Merits go to John Szumski)
- Fix short message and type not populated for junit output (Merits go to Luis Padron)

## Version 1.8.4 - 2025-01-12
### CHANGES:
- Add 'configuration' property to test export
- Add support for sonarqube on sonarcloud.io (in order to verify, that this change doesn't break the sonarqube scan)

## Version 1.8.3 - 2024-12-15
### CHANGES:
- Add .mm files to grep filter to resolve junit class names to files

## Version 1.8.2 - 2024-12-06
### CHANGES:
- Fix performance of command to generate junit xml for xml with paths for the test classes.
xcresultparser -o xml <XCResultBundle> should be magnitudes faster now!

## Version 1.8.1 - 2024-10-16
### CHANGES:
- fixed bug which causes malformat of issues

## Version 1.8.0 - 2024-10-06
### CHANGES:
Add new parameter '--excluded-path' in order to exclude specified paths for coverage and warnings-and-errors
Add unit tests for the new feature
Read submission ID from notarization call in order to echo the entire command for 'notarytool' info and 'notarytool log', so we can copy and paste it into the terminal
Add new xcresult file to test xcresult with errors

## Version 1.7.2 - 2024-07-31
### CHANGES:
- Swift 5.9 is better choice over 5.10 in terms of compatibility

## Version 1.7.1 - 2024-07-30
### CHANGES:
- revert changes to Package.swift so we can build with Xcode 15 again

## Version 1.7.0 - 2024-07-28
### CHANGES:
- Use XcresultKit 1.1.0, which is Xcode 16 compatible by supporting the xcresulttool --legacy flag
- Make the package Swift 6 compatible, which just meant to eliminate an anyway not so nice global variable.
- Add a few more missing, not so important, tests.

## Version 1.6.5 - 2024-07-04
### CHANGES:
Changed the Junit xml slightly in order to be compatible with Jenkins plugin

It looks like the Jenkins plugin (https://plugins.jenkins.io/xunit/) expects:
only 3 decimal places after the . in the time attribute
an errors attribute, even if errors=0 on the testsuite

## Version 1.6.4 - 2024-06-16
### CHANGES:
removed swiftlint plugin from Package.swift file, as it seems to not work with commandline tools?

## Version 1.6.3 - 2024-06-16
### CHANGES:
Reverted swift package version back to 5.6
Fixed bug introduced in last version, which broke unit tests as well

## Version 1.6.2 - 2024-06-14
### CHANGES:
Fix crash for cobertura coverage converter

The DTD URL changed and the fallback file, which was supposed to be read from the bundle crashed the app.
No surprise, because the command line tool is not a bundle. DUH!
The fix is to include the DTD as string in the code. Also removed the online poll of the DTD, as it will probably never change!

## Version 1.6.1 - 2024-05-19
### CHANGES:
Adds support for configurying the coverage report format

## Version 1.6.0 - 2024-05-19
### CHANGES:
Updated the tool for Xcode 15 xccov tool. ATTENTION: use version 1.5.2 of this tool, if you are still using Xcode 14. Coverage won't work otherwise.
The big change is that now we can get all the coverage data at once from xccov command line. No tedious getting coverage data for each single file.
That defeats the original purpose of this tool to generate coverage data faster than the shel script, which was provided by sonar. Now this tool is not much faster at that task, as the shell script.
But meanwhile xcresultparser offers more than only converting coverage data to xml. The Readme has you covered on this.

## Version 1.5.2 - 2023-12-15
### CHANGES:
Add support for multiple testsuites in junit xml

## Version 1.5.1 - 2023-12-01
### CHANGES:
Adds support for Skipped and Expected Failure test statuses

## Version 1.5.0 - 2023-10-16
### CHANGES:
- Merged Pull Request to allow multiple run destinations to be processed correctly (Credits to Alex Deem https://github.com/alexdeem)

## Version 1.4.2 - 2023-05-25
### CHANGES:
- updated dependencies to their latest versions
- Added static local coverage-04.dtd file for cobertura coverage converter, for the case when http://cobertura.sourceforge.net/xml/coverage-04.dtd is not reachable
- fixed warnings for printing optionals

## Version 1.3.1 - 2023-02-12
### CHANGES:
Fixed bug where coverage would gather coverage for duplicate files

## Version 1.3 - 2023-02-11
### CHANGES:
Added support for the targets filter for the coverage functions as well
Added new method to just list all target names contained in the xcresult archive

## Version 1.2.2 - 2023-01-08
### CHANGES:
Fixes the junit output formatter, set cobertura timestamp to test execution time and improves the entire test suite.

## Version 1.2.1 - 2023-01-03
### CHANGES:
Make output test report format for xml output selectable.

## Version 1.2.0 - 2022-12-15
### CHANGES:
Added output format for coverage data: cobertura XML (this format is the only one supported by GitLab coverage visualizer). (Credits go to Eliot Lash)

## Version 1.1.6 - 2022-10-06
### CHANGES:
Fixed crash in coverage XML when output is concurrently modified. (Credits go to Björn Dahlgren)

## Version 1.1.5 - 2022-06-05
### CHANGES:
escaped quotes in markdown
changed formatting in markdown to better suit the needs for teams web hook

## Version 1.1.4 - 2022-06-01
### CHANGES:
Added simple markdown output (first implemented for use in Teams Webhook message).

## Version 1.1.3 - 2022-04-04
### CHANGES:
Changed format of test duration for sonar now from double to long

## Version 1.1.2 - 2022-04-04
### CHANGES:
Fixed format of test duration for sonar

## Version 1.1.1 - 2022-04-03
### CHANGES:
- added -v switch to output version of the tool

## Version 1.1.0 - 2022-04-03
### CHANGES:
(Kind of) Fixed the file paths in test results xml for sonarqube.
Unfortunately I didn't find the file paths for the tests in the xcresult archive.
Only the classnames of the test classes are exposed. So I use `grep` to find the
file in the directory provided with the '-p' parameter. That will only work on the machine
where the .xcresult file was created, because only there the files exist, which can be found by `grep`. 
