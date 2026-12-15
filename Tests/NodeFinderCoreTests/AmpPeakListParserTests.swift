import XCTest
@testable import NodeFinderCore

final class AmpPeakListParserTests: XCTestCase {
    func testCommaAndSpaceSeparators() {
        let result = AmpPeakListParser.parse("96, 71.5 72")
        XCTAssertEqual(result.peaks, [96, 71.5, 72])
        XCTAssertEqual(result.badTokens, [])
    }

    func testNewlineAndSemicolonSeparators() {
        let result = AmpPeakListParser.parse("80\n81;82")
        XCTAssertEqual(result.peaks, [80, 81, 82])
        XCTAssertEqual(result.badTokens, [])
    }

    func testLbfSuffixAnyCase() {
        let result = AmpPeakListParser.parse("96lbf 70 LBF")
        XCTAssertEqual(result.peaks, [96, 70])
        XCTAssertEqual(result.badTokens, [])
    }

    func testRejectedTokensKeepOneAndFiveFromAComma() {
        let result = AmpPeakListParser.parse("0, -3, abc, 1,5, nan, inf")
        XCTAssertEqual(result.peaks, [1, 5])
        XCTAssertEqual(result.badTokens, ["0", "-3", "abc", "nan", "inf"])
    }

    func testEmptyAndWhitespaceOnly() {
        XCTAssertEqual(
            AmpPeakListParser.parse(""),
            AmpPeakParseResult(peaks: [], badTokens: [])
        )
        XCTAssertEqual(
            AmpPeakListParser.parse(" \n\t  "),
            AmpPeakParseResult(peaks: [], badTokens: [])
        )
    }
}
