import XCTest
@testable import UmrahGuide

final class UmrahGuideContentTests: XCTestCase {

    func testGuideHasTwelveSequentialStepsWithUniqueIds() {
        let steps = UmrahGuideContent.steps
        XCTAssertEqual(steps.count, 12)
        XCTAssertEqual(steps.map(\.stepNumber), Array(1...12))
        XCTAssertEqual(Set(steps.map(\.id)).count, steps.count)
    }

    func testContainsAllEssentialArabicDuas() {
        let allArabic = UmrahGuideContent.steps.flatMap(\.duas).map(\.arabic).joined(separator: "\n")
        XCTAssertTrue(allArabic.contains("لَبَّيْكَ اللَّهُمَّ لَبَّيْكَ"))
        XCTAssertTrue(allArabic.contains("اللَّهُمَّ هَذَا حَرَمُكَ وَأَمْنُكَ"))
        XCTAssertTrue(allArabic.contains("أَبْوَابَ رَحْمَتِكَ"))
        XCTAssertTrue(allArabic.contains("زِدْ هَذَا الْبَيْتَ تَشْرِيفًا"))
        XCTAssertTrue(allArabic.contains("بِسْمِ اللَّهِ وَاللَّهُ أَكْبَرُ"))
        XCTAssertTrue(allArabic.contains("رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً"))
        XCTAssertTrue(allArabic.contains("وَاتَّخِذُوا مِنْ مَقَامِ إِبْرَاهِيمَ مُصَلًّى"))
        XCTAssertTrue(allArabic.contains("عِلْمًا نَافِعًا"))
        XCTAssertTrue(allArabic.contains("إِنَّ الصَّفَا وَالْمَرْوَةَ مِنْ شَعَائِرِ اللَّهِ"))
        XCTAssertTrue(allArabic.contains("أَنْجَزَ وَعْدَهُ وَنَصَرَ عَبْدَهُ"))
        XCTAssertTrue(allArabic.contains("أَسْأَلُكَ مِنْ فَضْلِكَ"))
    }

    func testExtraSupplicationsCoverAllCategoriesWithAuthenticArabicAndSources() {
        let all = ExtraSupplications.all
        XCTAssertGreaterThanOrEqual(all.count, 20)
        XCTAssertEqual(Set(all.map(\.dua.id)).count, all.count)
        for cat in SupplicationCategory.allCases {
            XCTAssertTrue(all.contains(where: { $0.category == cat }), "Missing supplications in \(cat)")
        }
        for entry in all {
            XCTAssertFalse(entry.dua.title.isEmpty)
            XCTAssertFalse(entry.dua.arabic.isEmpty)
            XCTAssertFalse(entry.dua.transliteration.isEmpty)
            XCTAssertFalse(entry.dua.translation.isEmpty)
            XCTAssertFalse((entry.dua.source ?? "").isEmpty)
        }
        XCTAssertTrue(all.contains(where: { $0.dua.id == "sup_sayyidul_istighfar" && $0.dua.arabic.contains("اللَّهُمَّ أَنْتَ رَبِّي") }))
    }
}
