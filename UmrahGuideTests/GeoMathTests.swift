import XCTest
@testable import UmrahGuide

final class GeoMathTests: XCTestCase {

    func testDistanceZeroForSamePoint() {
        let d = GeoMath.distanceMeters(
            lat1: GeoMath.kaabaLat, lon1: GeoMath.kaabaLon,
            lat2: GeoMath.kaabaLat, lon2: GeoMath.kaabaLon
        )
        XCTAssertEqual(d, 0.0, accuracy: 0.001)
    }

    func testSafaToMarwaDistanceIsRealistic() {
        let d = GeoMath.distanceMeters(
            lat1: GeoMath.safaLat, lon1: GeoMath.safaLon,
            lat2: GeoMath.marwaLat, lon2: GeoMath.marwaLon
        )
        XCTAssertTrue(d >= 350.0 && d <= 430.0, "Expected 350..430m, got \(d)")
    }

    func testDestinationPointRoundTripsDistanceAndBearing() {
        for b in stride(from: 0.0, to: 360.0, by: 45.0) {
            let (lat, lon) = GeoMath.destinationPoint(
                lat: GeoMath.kaabaLat, lon: GeoMath.kaabaLon,
                bearingDeg: b, distanceMeters: 35.0
            )
            let dist = GeoMath.distanceMeters(
                lat1: GeoMath.kaabaLat, lon1: GeoMath.kaabaLon,
                lat2: lat, lon2: lon
            )
            let actualBearing = GeoMath.bearingDegrees(
                lat1: GeoMath.kaabaLat, lon1: GeoMath.kaabaLon,
                lat2: lat, lon2: lon
            )
            XCTAssertEqual(dist, 35.0, accuracy: 0.2)
            XCTAssertEqual(GeoMath.angularDifferenceDegrees(b, actualBearing), 0.0, accuracy: 0.2)
        }
    }

    func testAntiClockwiseDeltaHandlesWrapAround() {
        XCTAssertEqual(GeoMath.antiClockwiseDeltaDegrees(prevBearing: 90.0, newBearing: 75.0), 15.0, accuracy: 0.001)
        XCTAssertEqual(GeoMath.antiClockwiseDeltaDegrees(prevBearing: 10.0, newBearing: 350.0), 20.0, accuracy: 0.001)
        XCTAssertEqual(GeoMath.antiClockwiseDeltaDegrees(prevBearing: 90.0, newBearing: 105.0), -15.0, accuracy: 0.001)
        XCTAssertEqual(GeoMath.antiClockwiseDeltaDegrees(prevBearing: 350.0, newBearing: 10.0), -20.0, accuracy: 0.001)
    }

    func testProjectOntoSegment() {
        let tStart = GeoMath.projectOntoSegment(
            aLat: GeoMath.safaLat, aLon: GeoMath.safaLon,
            bLat: GeoMath.marwaLat, bLon: GeoMath.marwaLon,
            pLat: GeoMath.safaLat, pLon: GeoMath.safaLon
        )
        let tEnd = GeoMath.projectOntoSegment(
            aLat: GeoMath.safaLat, aLon: GeoMath.safaLon,
            bLat: GeoMath.marwaLat, bLon: GeoMath.marwaLon,
            pLat: GeoMath.marwaLat, pLon: GeoMath.marwaLon
        )
        let tMid = GeoMath.projectOntoSegment(
            aLat: GeoMath.safaLat, aLon: GeoMath.safaLon,
            bLat: GeoMath.marwaLat, bLon: GeoMath.marwaLon,
            pLat: (GeoMath.safaLat + GeoMath.marwaLat) * 0.5,
            pLon: (GeoMath.safaLon + GeoMath.marwaLon) * 0.5
        )
        XCTAssertEqual(tStart, 0.0, accuracy: 0.001)
        XCTAssertEqual(tMid, 0.5, accuracy: 0.001)
        XCTAssertEqual(tEnd, 1.0, accuracy: 0.001)
    }
}
