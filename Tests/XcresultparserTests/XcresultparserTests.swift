// swiftlint:disable file_length
import Foundation
import Testing
@testable import XcresultparserLib

// swiftlint:disable:next type_body_length
struct XcresultparserTests {
    @Test
    func testTextResultFormatter() async throws {
        let xcresultFile = try TestFixtures.xcresult("test")
        let durationValue = await executionTimeValue(for: xcresultFile)
        let dateValue = await executionDateValue(for: xcresultFile)

        let resultParser = try await XCResultFormatter(
            with: xcresultFile,
            formatter: TextResultFormatter(),
            coverageTargets: []
        )
        #expect(resultParser.documentPrefix(title: "XCResults") == "")

        let expectedSummary = """
        Summary
          Number of errors = 0
          Number of warnings = 3
          Number of analyzer warnings = 0
          Number of tests = 7
          Number of failed tests = 1
          Number of skipped tests = 0
          Execution time = \(durationValue)s
          Execution date = \(dateValue)
        """
        #expect(resultParser.summary == expectedSummary)
        #expect(resultParser.divider == "---------------------\n")
        #expect(resultParser.testDetails.starts(with: "Test Scheme Action"))

        #expect(resultParser.coverageDetails.starts(with: "Coverage report"))
        #expect(resultParser.documentSuffix == "")
    }

    @Test
    func testTextResultFormatterTotalCoverageReportFormat() async throws {
        let xcresultFile = try TestFixtures.xcresult("test")
        let durationValue = await executionTimeValue(for: xcresultFile)
        let dateValue = await executionDateValue(for: xcresultFile)

        let resultParser = try await XCResultFormatter(
            with: xcresultFile,
            formatter: TextResultFormatter(),
            coverageTargets: [],
            coverageReportFormat: .totals
        )
        #expect(resultParser.documentPrefix(title: "XCResults") == "")

        let expectedSummary = """
        Summary
          Number of errors = 0
          Number of warnings = 3
          Number of analyzer warnings = 0
          Number of tests = 7
          Number of failed tests = 1
          Number of skipped tests = 0
          Execution time = \(durationValue)s
          Execution date = \(dateValue)
        """
        #expect(expectedSummary == resultParser.summary)
        #expect(resultParser.divider == "---------------------\n")
        #expect(resultParser.testDetails.starts(with: "Test Scheme Action"))

        let lines = resultParser.coverageDetails.components(separatedBy: "\n")
        #expect(lines.count == 2)
        #expect(lines.first == "Coverage report")
        #expect(lines.last?.starts(with: "Total coverage:") == true)
    }

    @Test
    func testTextResultFormatterMethodsCoverageReportFormat() async throws {
        let xcresultFile = try TestFixtures.xcresult("test")
        let durationValue = await executionTimeValue(for: xcresultFile)
        let dateValue = await executionDateValue(for: xcresultFile)

        let resultParser = try await XCResultFormatter(
            with: xcresultFile,
            formatter: TextResultFormatter(),
            coverageTargets: [],
            coverageReportFormat: .methods
        )
        #expect(resultParser.documentPrefix(title: "XCResults") == "")

        let expectedSummary = """
        Summary
          Number of errors = 0
          Number of warnings = 3
          Number of analyzer warnings = 0
          Number of tests = 7
          Number of failed tests = 1
          Number of skipped tests = 0
          Execution time = \(durationValue)s
          Execution date = \(dateValue)
        """
        #expect(resultParser.summary == expectedSummary)
        #expect(resultParser.divider == "---------------------\n")
        #expect(resultParser.testDetails.starts(with: "Test Scheme Action"))

        let lines = resultParser.coverageDetails.components(separatedBy: "\n")
        #expect(lines.count == 473)
        #expect(lines.first == "Coverage report")
        #expect(lines[1].starts(with: "Total coverage:") == true)
        #expect(lines[2].starts(with: "XcresultparserLib:") == true)
        #expect(lines[3].contains("CLIResultFormatter.swift:") == true)
    }

    @Test
    func testTextResultFormatterCanExcludeDateAndDurationFromSummary() async throws {
        let xcresultFile = try TestFixtures.xcresult("test")

        let resultParser = try await XCResultFormatter(
            with: xcresultFile,
            formatter: TextResultFormatter(),
            coverageTargets: [],
            summaryFields: "errors|warnings|analyzerWarnings|tests|failed|skipped"
        )

        #expect(resultParser.summary.contains("Number of tests = 7"))
        #expect(!resultParser.summary.contains("Execution time = "))
        #expect(!resultParser.summary.contains("Execution date = "))
    }

    @Test
    func testCLIResultFormatter() async throws {
        let xcresultFile = try TestFixtures.xcresult("test")
        let durationValue = await executionTimeValue(for: xcresultFile)
        let dateValue = await executionDateValue(for: xcresultFile)

        let resultParser = try await XCResultFormatter(
            with: xcresultFile,
            formatter: CLIResultFormatter(),
            coverageTargets: []
        )
        #expect(resultParser.documentPrefix(title: "XCResults") == "")

        let expectedSummary = """
        \u{001B}[1mSummary\u{001B}[0m
          Number of errors = 0\u{001B}[0m
        \u{001B}[33m  Number of warnings = 3\u{001B}[0m
          Number of analyzer warnings = 0\u{001B}[0m
          Number of tests = 7\u{001B}[0m
        \u{001B}[31m  Number of failed tests = 1\u{001B}[0m
          Number of skipped tests = 0\u{001B}[0m
          Execution time = \(durationValue)s\u{001B}[0m
          Execution date = \(dateValue)\u{001B}[0m
        """
        #expect(resultParser.summary == expectedSummary)
        #expect(resultParser.divider == "-----------------\n")

        #expect(resultParser.testDetails.starts(with: "\u{001B}[1mTest Scheme Action\u{001B}[0m"))

        #expect(resultParser.coverageDetails.starts(with: "\u{001B}[1mCoverage report\u{001B}[0m"))

        #expect(resultParser.documentSuffix == "")
    }

    @Test
    func testHTMLResultFormatter() async throws {
        let xcresultFile = try TestFixtures.xcresult("test")
        let durationValue = await executionTimeValue(for: xcresultFile)
        let dateValue = await executionDateValue(for: xcresultFile)

        let resultParser = try await XCResultFormatter(
            with: xcresultFile,
            formatter: HTMLResultFormatter(),
            coverageTargets: []
        )
        let documentPrefix = """
        <!DOCTYPE html>
        <html lang="en">
        <head>
            <meta charset="utf-8">
            <title>XCResults</title>
        """
        #expect(resultParser.documentPrefix(title: "XCResults").starts(with: documentPrefix))

        let expectedSummary = """
        <h2>Summary</h2>
        <p class="resultSummaryLineSuccess">Number of errors = 0</p>
        <p class="resultSummaryLineWarning">Number of warnings = 3</p>
        <p class="resultSummaryLineSuccess">Number of analyzer warnings = 0</p>
        <p class="resultSummaryLineSuccess">Number of tests = 7</p>
        <p class="resultSummaryLineFailed">Number of failed tests = 1</p>
        <p class="resultSummaryLineSuccess">Number of skipped tests = 0</p>
        <p class="resultSummaryLineSuccess">Execution time = \(durationValue)s</p>
        <p class="resultSummaryLineSuccess">Execution date = \(dateValue)</p>
        """
        #expect(resultParser.summary == expectedSummary)
        #expect(resultParser.divider == "<hr>")
        #expect(resultParser.testDetails.starts(with: "<h2>Test Scheme Action</h2>"))
        #expect(resultParser.coverageDetails.starts(with: "<h2>Coverage report</h2>"))
        #expect(resultParser.documentSuffix.hasSuffix("</html>"))
    }

    @Test
    func testHTMLResultFormatterParameterizedArguments() async throws {
        let xcresultFile = try TestFixtures.xcresult("parametrized")

        let resultParser = try await XCResultFormatter(
            with: xcresultFile,
            formatter: HTMLResultFormatter(),
            coverageTargets: []
        )

        #expect(
            resultParser.testDetails.contains(
                "testCoverageConverterPathnames(strictPathnames: false, projectRoot: \"/Users/fhaser/code/\")"
            )
        )
    }

    @Test
    func testMDResultFormatter() async throws {
        let xcresultFile = try TestFixtures.xcresult("test")
        let durationValue = await executionTimeValue(for: xcresultFile)
        let dateValue = await executionDateValue(for: xcresultFile)

        let resultParser = try await XCResultFormatter(
            with: xcresultFile,
            formatter: MDResultFormatter(),
            coverageTargets: []
        )
        #expect(resultParser.documentPrefix(title: "XCResults") == "")

        let expectedSummary = "Errors: 0; Warnings: 3; Analyzer Warnings: 0; Tests: 7; Failed: 1; Skipped: 0; Execution time = \(durationValue)s; Execution date = \(dateValue)"
        #expect(resultParser.summary == expectedSummary)
        #expect(resultParser.divider == "\n---------------------\n")

        let lines = resultParser.testDetails.components(separatedBy: .newlines)
        #expect(lines[2].starts(with: "### XcresultparserTests.xctest"))
        #expect(lines[3].starts(with: "### XcresultparserTests"))
        #expect(lines[4].starts(with: "* <span"))

        let cLines = resultParser.coverageDetails.components(separatedBy: .newlines)
        #expect(cLines[1].starts(with: "Total coverage:"))
        #expect(cLines[2].starts(with: "XcresultparserLib:"))
        #expect(cLines[3].starts(with: "## CLIResultFormatter.swift:"))

        #expect(resultParser.documentSuffix == "")
    }

    @Test
    func testMDResultFormatterParameterizedArguments() async throws {
        let xcresultFile = try TestFixtures.xcresult("parametrized")

        let resultParser = try await XCResultFormatter(
            with: xcresultFile,
            formatter: MDResultFormatter(),
            coverageTargets: []
        )

        #expect(
            resultParser.testDetails.contains(
                "testCoverageConverterPathnames(strictPathnames: false, projectRoot: \\\"/Users/fhaser/code/\\\")"
            )
        )
    }

    @Test
    func testTextResultFormatterParameterizedArguments() async throws {
        let xcresultFile = try TestFixtures.xcresult("parametrized")

        let resultParser = try await XCResultFormatter(
            with: xcresultFile,
            formatter: TextResultFormatter(),
            coverageTargets: []
        )

        #expect(
            resultParser.testDetails.contains(
                "testCoverageConverterPathnames(strictPathnames: false, projectRoot: \"/Users/fhaser/code/\")"
            )
        )
    }

    @Test(arguments: [true, false])
    func testCoverageConverter(strictPathnames: Bool) async throws {
        let xcresultFile = try TestFixtures.xcresult("test")
        let projectRoot = ""

        let converter = try await CoverageConverter(
            with: xcresultFile,
            projectRoot: projectRoot,
            strictPathnames: strictPathnames
        )
        let info = converter.targetsInfo
        #expect(info == "\nXcresultparserLib\nXcresultparserTests")

        let fileCoverage = converter.getCoverageDataAsJSON()
        #expect(fileCoverage.files.count == 13)
        let firstKey = try #require(fileCoverage.files.keys.sorted().first)
        #expect(
            firstKey ==
                "/Users/fhaeser/code/xcresultparser/Sources/xcresultparser/CoberturaCoverageConverter.swift"
        )
        let firstItem = try #require(fileCoverage.files[firstKey])
        #expect(firstItem.count == 199)
        let firstLineDetail = try #require(firstItem.first)
        #expect(firstLineDetail.isExecutable == false)
        #expect(firstLineDetail.line == 1)
        #expect(firstLineDetail.executionCount == nil)
        #expect(firstLineDetail.subranges == nil)

        let otherLineDetail = firstItem[50]
        #expect(otherLineDetail.isExecutable)
        #expect(otherLineDetail.line == 51)
        #expect(otherLineDetail.executionCount == 0)
        #expect(otherLineDetail.subranges == nil)

        // Deprecated methods

        let fileList = try await converter.coverageFileList()
        #expect(fileList.count == 14)
        let firstFile = "/Users/fhaeser/code/xcresultparser/Sources/xcresultparser/CoberturaCoverageConverter.swift"
        #expect(fileList.first == firstFile)
        let coverageForFile = try await converter.coverageForFile(path: firstFile)
        #expect(coverageForFile.starts(with: "  1: *\n  2: *\n  3: *"))
        #expect(coverageForFile.contains(" 35: 0"))
    }

    @Test(arguments: [true, false], ["/Users/notexistant/code/xcresultparser", "/Users/fhaser/code/"])
    func testCoverageConverterPathnames(strictPathnames: Bool, projectRoot: String) async throws {
        let xcresultFile = try TestFixtures.xcresult("test")

        let converter = try await SonarCoverageConverter(
            with: xcresultFile,
            projectRoot: projectRoot,
            strictPathnames: strictPathnames
        )

        let xml = try converter.xmlString(quiet: true)

        if strictPathnames {
            #expect(xml == "<coverage version=\"1\"/>")
        } else {
            #expect(xml.contains("/Users/fhaeser/code/xcresultparser/Sources/xcresultparser/OutputFormatting/Formatters/CLI/CLIResultFormatter.swift"))
        }
    }

    @Test(arguments: [true, false])
    func testSonarCoverageConverter(strictPathnames: Bool) async throws {
        let xcresultFile = try TestFixtures.xcresult("test")
        let projectRoot = ""
        let quiet = 1

        let converter = try await SonarCoverageConverter(
            with: xcresultFile,
            projectRoot: projectRoot,
            strictPathnames: strictPathnames
        )
        let rslt = try converter.xmlString(quiet: quiet == 1)
        #expect(rslt.starts(with: "<coverage version=\"1\">"))
        let lines = rslt.components(separatedBy: .newlines)
        #expect(lines.count == 1492)
        let pos = try #require(lines.firstIndex(of: "<file path=\"/Users/fhaeser/code/xcresultparser/Sources/xcresultparser/OutputFormatting/Formatters/XCResultFormatting.swift\">"))
        #expect(lines[pos + 1] == "    <lineToCover lineNumber=\"36\" covered=\"true\"/>")
        #expect(lines[pos + 2] == "    <lineToCover lineNumber=\"37\" covered=\"true\"/>")

        let pos2 = try #require(lines.firstIndex(of: "<file path=\"/Users/fhaeser/code/xcresultparser/Sources/xcresultparser/Shell.swift\">"))
        #expect(lines[pos2 + 1] == "    <lineToCover lineNumber=\"15\" covered=\"false\"/>")
        #expect(lines[pos2 + 2] == "    <lineToCover lineNumber=\"16\" covered=\"false\"/>")
    }

    @Test
    func testCoverageTargetFilterWithNoMatchesThrowsError() async throws {
        let xcresultFile = try TestFixtures.xcresult("test")

        do {
            _ = try await SonarCoverageConverter(
                with: xcresultFile,
                projectRoot: "",
                coverageTargets: ["NonExistingTarget"],
                strictPathnames: false
            )
            Issue.record("Expected unknown coverage target error")
        } catch let error as CoverageConverterError {
            switch error {
            case let .unknownCoverageTargets(requested, available):
                #expect(requested == ["NonExistingTarget"])
                #expect(!available.isEmpty)
            case .couldNotLoadCoverageReport:
                Issue.record("Unexpected coverage report loading error")
            case .notImplemented:
                Issue.record("Unexpected notImplemented case.")
            }
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test
    func testCoverageTargetFilterWithPartialUnknownThrowsError() async throws {
        let xcresultFile = try TestFixtures.xcresult("test")

        do {
            _ = try await SonarCoverageConverter(
                with: xcresultFile,
                projectRoot: "",
                coverageTargets: ["XcresultparserLib", "MissingTarget"],
                strictPathnames: false
            )
            Issue.record("Expected unknown coverage target error")
        } catch let error as CoverageConverterError {
            switch error {
            case let .unknownCoverageTargets(requested, _):
                #expect(requested == ["MissingTarget"])
            case .couldNotLoadCoverageReport:
                Issue.record("Unexpected coverage report loading error")
            case .notImplemented:
                Issue.record("Unexpected notImplemented case.")
            }
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test
    func testFormatterInitFailsForUnknownCoverageTarget() async throws {
        let xcresultFile = try TestFixtures.xcresult("test")

        await #expect(throws: CoverageConverterError.self) {
            try await XCResultFormatter(
                with: xcresultFile,
                formatter: TextResultFormatter(),
                coverageTargets: ["NonExistingTarget"]
            )
        }
    }

    @Test
    func testSonarCoverageConverterExcludeFiles() async throws {
        let xcresultFile = try TestFixtures.xcresult("test")
        let projectRoot = ""
        let quiet = 1

        let converter = try await SonarCoverageConverter(
            with: xcresultFile,
            projectRoot: projectRoot,
            excludedPaths: ["OutputFormatting/Formatters"],
            strictPathnames: false
        )
        let rslt = try converter.xmlString(quiet: quiet == 1)
        #expect(rslt.starts(with: "<coverage version=\"1\">"))
        let lines = rslt.components(separatedBy: .newlines)
        #expect(lines.count == 1082)
        let pos = lines.firstIndex(of: "<file path=\"/Users/fhaeser/code/xcresultparser/Sources/xcresultparser/OutputFormatting/Formatters/XCResultFormatting.swift\">")
        #expect(pos == nil)

        let pos2 = try #require(lines.firstIndex(of: "<file path=\"/Users/fhaeser/code/xcresultparser/Sources/xcresultparser/Shell.swift\">"))
        #expect(lines[pos2 + 1] == "    <lineToCover lineNumber=\"15\" covered=\"false\"/>")
        #expect(lines[pos2 + 2] == "    <lineToCover lineNumber=\"16\" covered=\"false\"/>")
    }

    @Test
    func testCoberturaConverter() async throws {
        let xcresultFile = try TestFixtures.xcresult("test")
        let projectRoot = ""

        let converter = try await CoberturaCoverageConverter(
            with: xcresultFile,
            projectRoot: projectRoot,
            strictPathnames: false
        )
        try assertXmlTestReportsAreEqual(expectedFileName: "cobertura", actual: converter)
    }

    @Test
    func testCoberturaConverterExcludeFiles() async throws {
        let xcresultFile = try TestFixtures.xcresult("test")
        let projectRoot = ""

        let converter = try await CoberturaCoverageConverter(
            with: xcresultFile,
            projectRoot: projectRoot,
            excludedPaths: ["OutputFormatting/Formatters"],
            strictPathnames: false
        )
        try assertXmlTestReportsAreEqual(expectedFileName: "coberturaExcludingDirectory", actual: converter)
    }

    @Test
    func testCoberturaCoverageTargetFilterWithNoMatchesThrowsError() async throws {
        let xcresultFile = try TestFixtures.xcresult("test")

        do {
            _ = try await CoberturaCoverageConverter(
                with: xcresultFile,
                projectRoot: "",
                coverageTargets: ["NonExistingTarget"],
                strictPathnames: false
            )
            Issue.record("Expected unknown coverage target error")
        } catch let error as CoverageConverterError {
            switch error {
            case let .unknownCoverageTargets(requested, _):
                #expect(requested == ["NonExistingTarget"])
            case .couldNotLoadCoverageReport:
                Issue.record("Unexpected coverage report loading error")
            case .notImplemented:
                Issue.record("Unexpected notImplemented case.")
            }
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    // Catches the async initialiser dropping an argument or the concurrently fetched start time.
    @Test
    func testCoberturaConverterLoadingConcurrently() async throws {
        let xcresultFile = try TestFixtures.xcresult("test")

        let converter = try await CoberturaCoverageConverter(
            with: xcresultFile,
            projectRoot: "",
            excludedPaths: ["OutputFormatting/Formatters"],
            strictPathnames: false
        )
        try assertXmlTestReportsAreEqual(expectedFileName: "coberturaExcludingDirectory", actual: converter)
    }

    // Catches the async initialiser reporting an unknown target as a report loading failure.
    @Test
    func testCoberturaConverterLoadingConcurrentlyRejectsUnknownTargets() async throws {
        let xcresultFile = try TestFixtures.xcresult("test")

        do {
            _ = try await CoberturaCoverageConverter(
                with: xcresultFile,
                projectRoot: "",
                coverageTargets: ["NonExistingTarget"],
                strictPathnames: false
            )
            Issue.record("Expected unknown coverage target error")
        } catch let error as CoverageConverterError {
            switch error {
            case let .unknownCoverageTargets(requested, _):
                #expect(requested == ["NonExistingTarget"])
            case .couldNotLoadCoverageReport, .notImplemented:
                Issue.record("Unexpected error: \(error)")
            }
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test
    func testCoverageConverterNormalizesTargetFilePaths() {
        let projectRoot = "/Users/demo/project"
        let paths = [
            "/Users/demo/project/Sources/Foo.swift",
            "Sources/Bar.swift"
        ]

        let normalized = CoverageConverter.normalizedFilePaths(for: paths, projectRoot: projectRoot)

        #expect(normalized.contains("/Users/demo/project/Sources/Foo.swift"))
        #expect(normalized.contains("Sources/Foo.swift"))
        #expect(normalized.contains("Sources/Bar.swift"))
        #expect(normalized.contains("/Users/demo/project/Sources/Bar.swift"))
    }

    @Test
    func testJunitXMLSonar() async throws {
        let xcresultFile = try TestFixtures.xcresult("test")
        let projectRoot = ""
        let junitXML = try await JunitXML(
            with: xcresultFile,
            projectRoot: projectRoot,
            format: .sonar
        )
        try assertXmlTestReportsAreEqual(expectedFileName: "sonarTestExecution", actual: junitXML)
    }

    // The project root only has to be an existing directory: the mocked grep output supplies the paths.
    // Don't mock SharedInstances.fileManager for this: it is global, and tests running in parallel
    // would then treat "" as an existing project root and grep the real working directory.
    @Test
    func testJunitXMLSonarRelativePaths() async throws {
        let cliResult = """
        ./Tests/XcresultparserTests.swift:class XcresultparserTests
        """

        let xcresultFile = try TestFixtures.xcresult("test")
        let projectRoot = FileManager.default.temporaryDirectory.path
        let dataProvider = try await XCResultToolJunitXMLDataProvider(url: xcresultFile)
        let mockedShell = MockedShell(response: Data(cliResult.utf8)) { arguments in
            arguments.last == "."
        }
        let junitXML = try await JunitXML(
            dataProvider: dataProvider,
            projectRoot: projectRoot,
            format: .sonar,
            relativePathNames: true,
            shell: mockedShell
        )
        try assertXmlTestReportsAreEqual(expectedFileName: "sonarTestExecutionWithProjectRootRelative", actual: junitXML)
    }

    @Test
    func testJunitXMLSonarAbsolutePaths() async throws {
        let cliResult = """
        /Users/actual/project/Tests/XcresultparserTests.swift:class XcresultparserTests
        """

        let xcresultFile = try TestFixtures.xcresult("test")
        let projectRoot = FileManager.default.temporaryDirectory.path
        let dataProvider = try await XCResultToolJunitXMLDataProvider(url: xcresultFile)
        let mockedShell = MockedShell(response: Data(cliResult.utf8)) { arguments in
            arguments.last != "."
        }
        let junitXML = try await JunitXML(
            dataProvider: dataProvider,
            projectRoot: projectRoot,
            format: .sonar,
            relativePathNames: false,
            shell: mockedShell
        )
        try assertXmlTestReportsAreEqual(expectedFileName: "sonarTestExecutionWithProjectRootAbsolute", actual: junitXML)
    }

    @Test
    func testJunitXMLJunit() async throws {
        let xcresultFile = try TestFixtures.xcresult("test")
        let projectRoot = ""
        let junitXML = try await JunitXML(
            with: xcresultFile,
            projectRoot: projectRoot,
            format: .junit
        )
        try assertXmlTestReportsAreEqual(expectedFileName: "junit", actual: junitXML)
    }

    @Test
    func testJunitXMLMergedJunit() async throws {
        let xcresultFile = try TestFixtures.xcresult("test_merged")
        let projectRoot = ""
        let junitXML = try await JunitXML(
            with: xcresultFile,
            projectRoot: projectRoot,
            format: .junit
        )
        try assertXmlTestReportsAreEqual(expectedFileName: "junit_merged", actual: junitXML)
    }

    @Test
    func testJunitXMLRepeated() async throws {
        let xcresultFile = try TestFixtures.xcresult("test_repeated")
        let projectRoot = ""
        let junitXML = try await JunitXML(
            with: xcresultFile,
            projectRoot: projectRoot,
            format: .junit
        )
        try assertXmlTestReportsAreEqual(expectedFileName: "junit_repeated", actual: junitXML)
    }

    @Test
    func testJunitXMLIncludesParameterizedArguments() async throws {
        let xcresultFile = try TestFixtures.xcresult("parametrized")
        let projectRoot = ""
        let junitXML = try await JunitXML(
            with: xcresultFile,
            projectRoot: projectRoot,
            format: .junit
        )

        let xmlString = junitXML.xmlString
        #expect(xmlString.contains("testCoverageConverter(strictPathnames: false)"))
        #expect(xmlString.contains("testCoverageConverter(strictPathnames: true)"))
        #expect(
            xmlString.contains(
                "testCoverageConverterPathnames(strictPathnames: false, projectRoot: &quot;/Users/fhaser/code/&quot;)"
            )
        )
        #expect(
            xmlString.contains(
                "testCoverageConverterPathnames(strictPathnames: true, projectRoot: &quot;/Users/notexistant/code/xcresultparser&quot;)"
            )
        )
    }

    @Test
    func testJunitXMLSessionLevelFailure() async throws {
        let xcresultFile = try TestFixtures.xcresult("session_level_failure")
        let projectRoot = ""
        let junitXML = try await JunitXML(
            with: xcresultFile,
            projectRoot: projectRoot,
            format: .junit
        )
        try assertXmlTestReportsAreEqual(expectedFileName: "junit_session_level_failure", actual: junitXML)
    }

    // Issue #77: test cases in suites nested two or more levels deep were missing, while the
    // suite counts included them. Checking the counts alone could pass if both dropped the same
    // tests, so the nested tests are also checked by name.
    @Test
    func testJunitXMLIncludesTestsInNestedSuites() async throws {
        let xcresultFile = try TestFixtures.xcresult("nested_suites")
        let junitXML = try await JunitXML(
            with: xcresultFile,
            projectRoot: "",
            format: .junit
        )
        let document = try XMLDocument(xmlString: junitXML.xmlString)

        let testsuite = try #require(try document.nodes(forXPath: "//testsuite").first as? XMLElement)
        let testCases = try document.nodes(forXPath: "//testcase")
        let failures = try document.nodes(forXPath: "//testcase/failure")
        // directPass, fails, both param runs, skipped and deepPass
        #expect(testCases.count == 6)
        #expect(testsuite.attribute(forName: "tests")?.stringValue == String(testCases.count))
        #expect(testsuite.attribute(forName: "failures")?.stringValue == String(failures.count))
        #expect(failures.count == 1)
        #expect(try document.nodes(forXPath: "//testcase/skipped").count == 1)

        func classname(of testName: String) throws -> String? {
            let node = try document.nodes(forXPath: "//testcase[@name='\(testName)']").first as? XMLElement
            return node?.attribute(forName: "classname")?.stringValue
        }
        #expect(try classname(of: "directPass()") == "Outer")
        #expect(try classname(of: "fails()") == "Inner")
        #expect(try classname(of: "deepPass()") == "Innermost")
        // skipped() has no duration; it still needs a classname to be grouped by suite.
        #expect(try classname(of: "skipped()") == "Inner")
        #expect(try document.nodes(forXPath: "//testcase[@name='fails()']/failure").count == 1)
        #expect(try document.nodes(forXPath: "//testcase[starts-with(@name, 'param(')]").count == 2)
    }

    @Test
    func testSonarXMLIncludesTestsInNestedSuites() async throws {
        let xcresultFile = try TestFixtures.xcresult("nested_suites")
        let junitXML = try await JunitXML(
            with: xcresultFile,
            projectRoot: "",
            format: .sonar
        )
        let document = try XMLDocument(xmlString: junitXML.xmlString)

        #expect(try document.nodes(forXPath: "//testCase").count == 6)
        #expect(try document.nodes(forXPath: "//testCase[@name='fails()']/failure").count == 1)
        #expect(try document.nodes(forXPath: "//testCase[@name='deepPass()']").count == 1)
    }

    @Test
    func testSonarXMLOmitsSessionLevelFailures() async throws {
        let xcresultFile = try TestFixtures.xcresult("session_level_failure")
        let projectRoot = ""
        let junitXML = try await JunitXML(
            with: xcresultFile,
            projectRoot: projectRoot,
            format: .sonar
        )
        let xmlString = junitXML.xmlString
        #expect(!xmlString.contains("Session-level issues"))
        #expect(!xmlString.contains("Issues recorded without an associated test or suite"))
        #expect(xmlString.contains("path=\"SessionLevelFailureTests\""))
        #expect(!xmlString.contains("path=\"Session-level failure demo\""))

        let document = try XMLDocument(xmlString: xmlString)
        let testCases = try document.nodes(forXPath: "//testCase")
        #expect(testCases.count == 2)
        // Durations recorded in the fixture, in milliseconds. passingTest() ran for less than
        // a millisecond, which Sonar output rounds up to 1 ms.
        // Missing durations (reported as "0") are covered in XCResultToolJunitXMLDataProviderTests.
        let durations = Dictionary(uniqueKeysWithValues: testCases.compactMap { node -> (String, String)? in
            guard let element = node as? XMLElement,
                  let name = element.attribute(forName: "name")?.stringValue,
                  let duration = element.attribute(forName: "duration")?.stringValue else {
                return nil
            }
            return (name, duration)
        })
        #expect(durations == ["passingTest()": "1", "triggerSessionLevelFailure()": "2"])
    }

    @Test
    func testFailureSummariesReturnsAllMatchingFailures() {
        let test = makeJunitTest()

        let matchingFailure1 = makeJunitFailureSummary(
            testCaseName: "TestClass.testMethod",
            message: "First assertion failed"
        )
        let matchingFailure2 = makeJunitFailureSummary(
            testCaseName: "TestClass.testMethod",
            message: "Second assertion failed"
        )
        let nonMatchingFailure = makeJunitFailureSummary(
            testCaseName: "OtherClass.otherMethod",
            message: "Unrelated failure"
        )

        let result = test.failureSummaries(in: [matchingFailure1, nonMatchingFailure, matchingFailure2])

        #expect(result.count == 2)
        #expect(result[0].message == "First assertion failed")
        #expect(result[1].message == "Second assertion failed")
    }

    @Test
    func testFailureSummariesWithBracketNotation() {
        let test = makeJunitTest()

        // Objective-C bracket notation: -[TestClass testMethod]
        let bracketFailure1 = makeJunitFailureSummary(
            testCaseName: "-[TestClass testMethod]",
            message: "Bracket notation failure 1"
        )
        let bracketFailure2 = makeJunitFailureSummary(
            testCaseName: "-[TestClass testMethod]",
            message: "Bracket notation failure 2"
        )

        let result = test.failureSummaries(in: [bracketFailure1, bracketFailure2])

        #expect(result.count == 2)
        #expect(result[0].message == "Bracket notation failure 1")
        #expect(result[1].message == "Bracket notation failure 2")
    }

    @Test
    func testFailureSummariesReturnsEmptyForNoMatches() {
        let test = makeJunitTest()
        let nonMatchingFailure = makeJunitFailureSummary(
            testCaseName: "OtherClass.otherMethod",
            message: "Unrelated failure"
        )

        let result = test.failureSummaries(in: [nonMatchingFailure])

        #expect(result.isEmpty)
    }

    @Test
    func testFailureSummariesWithEmptyArray() {
        let test = makeJunitTest()

        let result = test.failureSummaries(in: [])

        #expect(result.isEmpty)
    }

    @Test
    func testCleanCodeWarnings() async throws {
        let xcresultFile = try TestFixtures.xcresult("test")
        let converter = try await IssuesJSON(with: xcresultFile)
        let rslt = try converter.jsonString(format: .warnings, quiet: true)
        let result = try JSONDecoder().decode([XcresultparserLib.Issue].self, from: Data(rslt.utf8))

        let expectedFile = try #require(Bundle.module.url(forResource: "warnings", withExtension: "json"))
        let expectedData = try Data(contentsOf: expectedFile)
        let expectedObject = try JSONDecoder().decode([XcresultparserLib.Issue].self, from: expectedData)

        #expect(expectedObject.count == result.count)
        let first = try #require(result.first)
        let last = try #require(result.last)
        #expect(expectedObject.first(where: { $0.checkName == first.checkName && $0.location == first.location }) != nil)
        #expect(expectedObject.first(where: { $0.checkName == last.checkName && $0.location == last.location }) != nil)
    }

    @Test
    func testCleanCodeWarningsWithRelativePath() async throws {
        let xcresultFile = try TestFixtures.xcresult("test")
        let converter = try await IssuesJSON(with: xcresultFile, projectRoot: "xcresultparser/")
        let rslt = try converter.jsonString(format: .warnings, quiet: true)
        let result = try JSONDecoder().decode([XcresultparserLib.Issue].self, from: Data(rslt.utf8))
            .sorted { lhs, rhs in
                lhs.location.path > rhs.location.path
            }
        #expect(result.first?.location.path == "Tests/XcresultparserTests/XcresultparserTests.swift")
    }

    func testCleanCodeWarningsExcludingFiles() async throws {
        let xcresultFile = try TestFixtures.xcresult("test")
        let converter = try await IssuesJSON(with: xcresultFile, excludedPaths: ["Tests/XcresultparserTests"])
        let rslt = try converter.jsonString(format: .warnings, quiet: true)
        let result = try JSONDecoder().decode([XcresultparserLib.Issue].self, from: Data(rslt.utf8))
        #expect(result.isEmpty)
    }

    @Test
    func testCleanCodeNoErrors() async throws {
        let xcresultFile = try TestFixtures.xcresult("test")
        let converter = try await IssuesJSON(with: xcresultFile)
        let rslt = try converter.jsonString(format: .errors, quiet: true)
        #expect(rslt == "[\n\n]")
    }

    @Test
    func testCleanCodeErrors() async throws {
        let xcresultFile = try TestFixtures.xcresult("resultWithCompileError")
        let converter = try await IssuesJSON(with: xcresultFile)
        let rslt = try converter.jsonString(format: .errors, quiet: true)
        let result = try JSONDecoder().decode([XcresultparserLib.Issue].self, from: Data(rslt.utf8))
            .sorted { lhs, rhs in
                lhs.location.path > rhs.location.path
            }
        #expect(result.count == 2)
        let compileError = try #require(result.first)
        #expect(compileError.description == "Swift Compiler Error • Cannot find 'xmlString1' in scope")
        #expect(compileError.severity == .blocker)
        #expect(compileError.location.path.contains("Sources/xcresultparser/CoberturaCoverageConverter.swift"))
        #expect(compileError.type == .issue)
        #expect(compileError.content.body == "Swift Compiler Error • Cannot find 'xmlString1' in scope")
        #expect(compileError.categories.isEmpty)
    }

    @Test
    func testOutputFormat() {
        var sut = OutputFormat(string: "txt")
        #expect(sut == OutputFormat.txt)

        sut = OutputFormat(string: "xml")
        #expect(sut == OutputFormat.xml)

        sut = OutputFormat(string: "html")
        #expect(sut == OutputFormat.html)

        sut = OutputFormat(string: "cli")
        #expect(sut == OutputFormat.cli)

        sut = OutputFormat(string: "cobertura")
        #expect(sut == OutputFormat.cobertura)

        sut = OutputFormat(string: "junit")
        #expect(sut == OutputFormat.junit)

        sut = OutputFormat(string: "md")
        #expect(sut == OutputFormat.md)

        sut = OutputFormat(string: "warnings")
        #expect(sut == OutputFormat.warnings)

        sut = OutputFormat(string: "errors")
        #expect(sut == OutputFormat.errors)

        sut = OutputFormat(string: "warnings-and-errors")
        #expect(sut == OutputFormat.warningsAndErrors)

        sut = OutputFormat(string: "")
        #expect(sut == OutputFormat.cli)

        sut = OutputFormat(string: "xyz")
        #expect(sut == OutputFormat.cli)
    }

    @Test
    func testCoverageReportFormat() {
        var sut = CoverageReportFormat(string: "methods")
        #expect(sut == CoverageReportFormat.methods)

        sut = CoverageReportFormat(string: "classes")
        #expect(sut == CoverageReportFormat.classes)

        sut = CoverageReportFormat(string: "targets")
        #expect(sut == CoverageReportFormat.targets)

        sut = CoverageReportFormat(string: "totals")
        #expect(sut == CoverageReportFormat.totals)

        sut = CoverageReportFormat(string: "not existing")
        #expect(sut == CoverageReportFormat.methods)

        sut = CoverageReportFormat(string: "")
        #expect(sut == CoverageReportFormat.methods)

        sut = CoverageReportFormat(string: "Classes")
        #expect(sut == CoverageReportFormat.classes)

        sut = CoverageReportFormat(string: "CLASSES")
        #expect(sut == CoverageReportFormat.classes)

        sut = CoverageReportFormat(string: "clASSeS")
        #expect(sut == CoverageReportFormat.classes)
    }

    @Test
    func testXCResultToolSummaryModelDecoding() throws {
        let json = """
        {
          "devicesAndConfigurations": [
            {
              "device": {
                "architecture": "arm64",
                "deviceId": "00006000-001869EC3623801E",
                "deviceName": "My Mac",
                "modelName": "MacBook Pro",
                "osBuildNumber": "22C65",
                "osVersion": "13.1",
                "platform": "macOS"
              },
              "expectedFailures": 0,
              "failedTests": 1,
              "passedTests": 6,
              "skippedTests": 0,
              "testPlanConfiguration": {
                "configurationId": "1",
                "configurationName": "Test Scheme Action"
              }
            }
          ],
          "environmentDescription": "Xcresultparser-Package · Built with macOS 13.1",
          "expectedFailures": 0,
          "failedTests": 1,
          "finishTime": 1672825230.228,
          "passedTests": 6,
          "result": "Failed",
          "skippedTests": 0,
          "startTime": 1672825221.218,
          "statistics": [],
          "testFailures": [
            {
              "failureText": "failed - example",
              "targetName": "XcresultparserTests",
              "testIdentifier": 2,
              "testIdentifierString": "XcresultparserTests/testCoverageConverter()",
              "testIdentifierURL": "test://com.apple.xcode/Xcresultparser/XcresultparserTests/XcresultparserTests/testCoverageConverter",
              "testName": "testCoverageConverter()"
            }
          ],
          "title": "Test - Xcresultparser-Package",
          "topInsights": [],
          "totalTestCount": 7
        }
        """
        let summary = try JSONDecoder().decode(XCSummary.self, from: Data(json.utf8))
        #expect(summary.failedTests == 1)
        #expect(summary.devicesAndConfigurations.count == 1)
        #expect(summary.testFailures.count == 1)
    }

    @Test
    func testXCResultToolTestsModelDecoding() throws {
        let json = """
        {
          "devices": [
            {
              "architecture": "arm64",
              "deviceId": "00006000-001869EC3623801E",
              "deviceName": "My Mac",
              "modelName": "MacBook Pro",
              "osBuildNumber": "22C65",
              "osVersion": "13.1",
              "platform": "macOS"
            }
          ],
          "testNodes": [
            {
              "children": [
                {
                  "children": [],
                  "duration": "0,31s",
                  "durationInSeconds": 0.30731201171875,
                  "name": "testCLIResultFormatter()",
                  "nodeType": "Test Case",
                  "result": "Passed"
                }
              ],
              "name": "Test Plan",
              "nodeType": "Test Plan",
              "result": "Failed"
            }
          ],
          "testPlanConfigurations": [
            {
              "configurationId": "1",
              "configurationName": "Test Scheme Action"
            }
          ]
        }
        """
        let testResults = try JSONDecoder().decode(XCTests.self, from: Data(json.utf8))
        #expect(testResults.devices.count == 1)
        #expect(testResults.testNodes.count == 1)
        let firstNode = try #require(testResults.testNodes.first)
        let children = firstNode.children ?? []
        #expect(children.count == 1)
        #expect(children.first?.nodeType == .testCase)
    }

    @Test
    func testXCResultToolInsightsModelDecoding() throws {
        let json = """
        {
          "commonFailureInsights": [],
          "failureDistributionInsights": [],
          "longestTestRunsInsights": []
        }
        """
        let insights = try JSONDecoder().decode(XCInsights.self, from: Data(json.utf8))
        #expect(insights.commonFailureInsights.isEmpty)
        #expect(insights.failureDistributionInsights.isEmpty)
        #expect(insights.longestTestRunsInsights.isEmpty)
    }

    @Test
    func testXCResultToolBuildResultsModelDecoding() throws {
        let json = """
        {
          "analyzerWarningCount": 0,
          "analyzerWarnings": [],
          "destination": {
            "architecture": "arm64",
            "deviceId": "00006000-001869EC3623801E",
            "deviceName": "My Mac",
            "modelName": "MacBook Pro",
            "osBuildNumber": "22C65",
            "osVersion": "13.1",
            "platform": "macOS"
          },
          "endTime": 1672825230.228,
          "errorCount": 0,
          "errors": [],
          "startTime": 1672825221.218,
          "status": "succeeded",
          "warningCount": 3,
          "warnings": [
            {
              "className": "DVTTextDocumentLocation",
              "issueType": "No-usage",
              "message": "Initialization warning",
              "sourceURL": "file:///tmp/example.swift#L1"
            }
          ]
        }
        """
        let buildResults = try JSONDecoder().decode(XCBuildResults.self, from: Data(json.utf8))
        #expect(buildResults.warningCount == 3)
        #expect(buildResults.warnings.count == 1)
        #expect(buildResults.destination.deviceName == "My Mac")
    }

    @Test
    func testXCResultToolTestDetailsModelDecoding() throws {
        let json = """
        {
          "devices": [
            {
              "architecture": "arm64",
              "deviceId": "00006000-001869EC3623801E",
              "deviceName": "My Mac",
              "modelName": "MacBook Pro",
              "osBuildNumber": "22C65",
              "osVersion": "13.1",
              "platform": "macOS"
            }
          ],
          "duration": "Ran for 2,8 seconds",
          "durationInSeconds": 2.8180439472198486,
          "hasMediaAttachments": false,
          "hasPerformanceMetrics": false,
          "testDescription": "Test case with 1 run",
          "testIdentifier": "XcresultparserTests/testCoverageConverter()",
          "testIdentifierURL": "test://com.apple.xcode/Xcresultparser/XcresultparserTests/XcresultparserTests/testCoverageConverter",
          "testName": "testCoverageConverter()",
          "testPlanConfigurations": [
            {
              "configurationId": "1",
              "configurationName": "Test Scheme Action"
            }
          ],
          "testResult": "Failed",
          "testRuns": [
            {
              "details": "macOS 13.1",
              "duration": "2s",
              "durationInSeconds": 2.8180439472198486,
              "name": "MacBook Pro",
              "nodeIdentifier": "00006000-001869EC3623801E",
              "nodeType": "Device",
              "result": "Failed"
            }
          ]
        }
        """
        let details = try JSONDecoder().decode(XCTestDetails.self, from: Data(json.utf8))
        #expect(details.testIdentifier == "XcresultparserTests/testCoverageConverter()")
        #expect(details.testRuns.count == 1)
        #expect(details.hasMediaAttachments == false)
    }

    @Test
    func testXCResultToolActivitiesModelDecoding() throws {
        let json = """
        {
          "testIdentifier": "XcresultparserTests/testCoverageConverter()",
          "testIdentifierURL": "test://com.apple.xcode/Xcresultparser/XcresultparserTests/XcresultparserTests/testCoverageConverter",
          "testName": "testCoverageConverter()",
          "testRuns": [
            {
              "activities": [
                {
                  "attachments": [
                    {
                      "lifetime": "",
                      "name": "Complete Issue Description.txt",
                      "uuid": "AB4FA017-B76D-490D-87D3-F55A5B9BE79E"
                    }
                  ],
                  "childActivities": [
                    {
                      "isAssociatedWithFailure": false,
                      "title": "Complete Issue Description"
                    }
                  ],
                  "isAssociatedWithFailure": true,
                  "startTime": 1672825226.088,
                  "title": "failed - Unable to create CoverageConverter"
                }
              ],
              "device": {
                "architecture": "arm64",
                "deviceId": "00006000-001869EC3623801E",
                "deviceName": "My Mac",
                "modelName": "MacBook Pro",
                "osBuildNumber": "22C65",
                "osVersion": "13.1",
                "platform": "macOS"
              },
              "testPlanConfiguration": {
                "configurationId": "1",
                "configurationName": "Test Scheme Action"
              }
            }
          ]
        }
        """
        let activities = try JSONDecoder().decode(XCActivities.self, from: Data(json.utf8))
        #expect(activities.testRuns.count == 1)
        #expect(activities.testRuns[0].activities.count == 1)
        #expect(activities.testRuns[0].device.deviceName == "My Mac")
    }

    @Test
    func testXCResultToolMetricsModelDecoding() throws {
        let json = """
        {
          "testIdentifier": "PerfTests/testExample()",
          "testIdentifierURL": "test://com.apple.xcode/PerfTests/testExample",
          "testRuns": [
            {
              "testPlanConfiguration": {
                "configurationId": "1",
                "configurationName": "Test Scheme Action"
              },
              "device": {
                "deviceId": "00006000-001869EC3623801E",
                "deviceName": "My Mac"
              },
              "metrics": [
                {
                  "displayName": "Clock Time",
                  "unitOfMeasurement": "s",
                  "measurements": [1.2, 1.3]
                }
              ]
            }
          ]
        }
        """
        let metrics = try JSONDecoder().decode(XCTestWithMetrics.self, from: Data(json.utf8))
        #expect(metrics.testRuns.count == 1)
        #expect(metrics.testRuns[0].metrics.count == 1)
        #expect(metrics.testRuns[0].metrics[0].displayName == "Clock Time")

        let emptyMetrics = try JSONDecoder().decode([XCTestWithMetrics].self, from: Data("[]".utf8))
        #expect(emptyMetrics.isEmpty)
    }

    // MARK: helper functions

    private func executionTimeValue(for xcresultFile: URL) async -> String {
        guard let summary = try? await XCResultToolClient().getTestSummary(path: xcresultFile),
              let start = summary.startTime,
              let finish = summary.finishTime else {
            return ""
        }
        let duration = max(0, finish - start)
        let formatter = NumberFormatter()
        formatter.maximumFractionDigits = 4
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.unwrappedString(for: duration)
    }

    private func executionDateValue(for xcresultFile: URL) async -> String {
        guard let summary = try? await XCResultToolClient().getTestSummary(path: xcresultFile),
              let start = summary.startTime else {
            return ""
        }
        let date = Date(timeIntervalSince1970: start)
        let formatter = ISO8601DateFormatter()
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.string(from: date)
    }

    private func makeJunitTest(
        identifier: String = "TestClass/testMethod",
        name: String = "testMethod",
        duration: Double = 0.5
    ) -> JunitTest {
        JunitTest(
            identifier: identifier,
            name: name,
            duration: duration,
            isFailed: true,
            isSkipped: false
        )
    }

    private func makeJunitFailureSummary(
        testCaseName: String,
        message: String = "Assertion failed",
        issueType: String = "Assertion Failure"
    ) -> JunitFailureSummary {
        JunitFailureSummary(
            message: message,
            testCaseName: testCaseName,
            issueType: issueType,
            producingTarget: nil,
            documentLocation: nil
        )
    }

    func assertXmlTestReportsAreEqual(
        expectedFileName: String,
        actual: any XmlSerializable,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws {
        let expectedResultFile = try #require(Bundle.module.url(forResource: expectedFileName, withExtension: "xml"))

        let actualXMLDocument = try XMLDocument(data: Data("\(actual.xmlString)\n".utf8), options: [])
        let expectedXMLDocument = try XMLDocument(contentsOf: expectedResultFile, options: [])

        // Use consistent formatting options for comparison
        let formatOptions: XMLDocument.Options = [.nodePrettyPrint, .nodeCompactEmptyElement]
        let expectedXMLString = normalizedFailureText(expectedXMLDocument.xmlString(options: formatOptions))
        let actualXMLString = normalizedFailureText(actualXMLDocument.xmlString(options: formatOptions))

        #expect(expectedXMLString == actualXMLString)
    }

    /// xcresulttool up to Xcode 26 appends the source location (e.g. " (File.swift:12)")
    /// to failure texts; Xcode 27 no longer does. Strip the suffix so the fixtures
    /// match the output of either version.
    private func normalizedFailureText(_ xml: String) -> String {
        xml.replacingOccurrences(
            of: #" \([^()\s]+:\d+\)</failure>"#,
            with: "</failure>",
            options: .regularExpression
        )
    }
}

struct MockedShell: Commandline {
    let response: Data
    var error: (any Error)?
    var argumentValidation: @Sendable ([String]) -> Bool = { _ in true }

    init(
        response: Data,
        error: (any Error)? = nil,
        argumentValidation: @escaping @Sendable ([String]) -> Bool = { _ in true }
    ) {
        self.response = response
        self.error = error
        self.argumentValidation = argumentValidation
    }

    func execute(program: String, with arguments: [String], at executionPath: URL?) async throws -> Data {
        if !argumentValidation(arguments) {
            throw NSError(domain: "error", code: 17)
        }
        if let error {
            throw error
        } else {
            return response
        }
    }
}
