import Foundation

/// Pure-Swift spherical geodesy helpers (zero CoreLocation dependency for deterministic unit testing).
enum GeoMath {
    private static let earthRadiusMeters = 6_371_000.0

    // Real-world Masjid al-Haram coordinates (WGS-84)
    static let kaabaLat = 21.422487
    static let kaabaLon = 39.826206

    // Hajar al-Aswad (Black Stone) eastern corner bearing from Kaaba center (~105° ESE)
    static let defaultBlackStoneBearingDeg = 105.0

    // Approximate Rukn al-Yamani (Yemeni Corner) bearing from Kaaba center (~195° SSW)
    static let defaultYemeniCornerBearingDeg = 195.0

    // Mas'a endpoints (Safa at South end, Marwa at North end, ~390m apart)
    static let safaLat = 21.42143
    static let safaLon = 39.82735
    static let marwaLat = 21.42490
    static let marwaLon = 39.82732

    // Green Lights (Milayn al-Akhdarayn) approximate fraction along Safa -> Marwa corridor
    static let greenLightsStartFraction = 0.22
    static let greenLightsEndFraction = 0.42

    static func toRadians(_ deg: Double) -> Double { deg * .pi / 180.0 }
    static func toDegrees(_ rad: Double) -> Double { rad * 180.0 / .pi }

    /// Haversine great-circle distance in meters between two WGS-84 coordinates.
    static func distanceMeters(lat1: Double, lon1: Double, lat2: Double, lon2: Double) -> Double {
        let dLat = toRadians(lat2 - lat1)
        let dLon = toRadians(lon2 - lon1)
        let rLat1 = toRadians(lat1)
        let rLat2 = toRadians(lat2)

        let a = sin(dLat / 2) * sin(dLat / 2) +
            cos(rLat1) * cos(rLat2) * sin(dLon / 2) * sin(dLon / 2)
        let c = 2 * atan2(sqrt(a), sqrt(1 - a))
        return earthRadiusMeters * c
    }

    /// Initial compass bearing in degrees [0, 360) from point 1 to point 2.
    static func bearingDegrees(lat1: Double, lon1: Double, lat2: Double, lon2: Double) -> Double {
        let rLat1 = toRadians(lat1)
        let rLat2 = toRadians(lat2)
        let dLon = toRadians(lon2 - lon1)

        let y = sin(dLon) * cos(rLat2)
        let x = cos(rLat1) * sin(rLat2) - sin(rLat1) * cos(rLat2) * cos(dLon)
        return normalizeDegrees(toDegrees(atan2(y, x)))
    }

    /// Normalize any angle to [0, 360).
    static func normalizeDegrees(_ deg: Double) -> Double {
        let m = deg.truncatingRemainder(dividingBy: 360.0)
        return m < 0.0 ? m + 360.0 : m
    }

    /// Shortest unsigned angular difference between two compass bearings, in [0, 180].
    static func angularDifferenceDegrees(_ a: Double, _ b: Double) -> Double {
        let diff = ((b - a + 540.0).truncatingRemainder(dividingBy: 360.0))
        let wrapped = diff < 0 ? diff + 360.0 : diff
        return abs(wrapped - 180.0)
    }

    /// Signed anti-clockwise sweep in degrees (-180, 180] from prevBearing to newBearing.
    /// Walking anti-clockwise around the Kaaba moves East (90°) -> North (0°) -> West (270°) -> South (180°),
    /// so decreasing compass bearing represents positive anti-clockwise progress.
    static func antiClockwiseDeltaDegrees(prevBearing: Double, newBearing: Double) -> Double {
        let raw = normalizeDegrees(prevBearing - newBearing)
        return raw > 180.0 ? raw - 360.0 : raw
    }

    /// Destination coordinate given a start point, compass bearing (degrees), and distance (meters).
    static func destinationPoint(lat: Double, lon: Double, bearingDeg: Double, distanceMeters: Double) -> (Double, Double) {
        let angularDist = distanceMeters / earthRadiusMeters
        let brng = toRadians(bearingDeg)
        let lat1 = toRadians(lat)
        let lon1 = toRadians(lon)

        let lat2 = asin(sin(lat1) * cos(angularDist) + cos(lat1) * sin(angularDist) * cos(brng))
        let lon2 = lon1 + atan2(
            sin(brng) * sin(angularDist) * cos(lat1),
            cos(angularDist) - sin(lat1) * sin(lat2)
        )
        return (toDegrees(lat2), toDegrees(lon2))
    }

    /// Projects point P onto segment A -> B using local equirectangular tangent plane.
    static func projectOntoSegment(
        aLat: Double, aLon: Double,
        bLat: Double, bLon: Double,
        pLat: Double, pLon: Double
    ) -> Double {
        let cosLat = cos(toRadians((aLat + bLat) * 0.5))
        let abX = (bLon - aLon) * cosLat
        let abY = bLat - aLat
        let apX = (pLon - aLon) * cosLat
        let apY = pLat - aLat
        let abLenSq = abX * abX + abY * abY
        if abLenSq <= 1e-14 { return 0.0 }
        return (apX * abX + apY * abY) / abLenSq
    }
}
