import Foundation

/// Generates realistic GPS walks around the Kaaba (anti-clockwise from Hajar al-Aswad)
/// and along the Mas'a (Safa <-> Marwa) so pilgrims can preview & test GPS round counting,
/// Yemeni Corner calibration, and Green Lights alerts anywhere.
enum UmrahSimulator {

    static func tawafPointAtSweep(
        antiClockwiseSweepDeg: Double,
        radiusMeters: Double = 32.0,
        startBearingDeg: Double = GeoMath.defaultBlackStoneBearingDeg,
        timestampMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)
    ) -> LocationFix {
        let bearing = GeoMath.normalizeDegrees(startBearingDeg - antiClockwiseSweepDeg)
        let (lat, lon) = GeoMath.destinationPoint(
            lat: GeoMath.kaabaLat,
            lon: GeoMath.kaabaLon,
            bearingDeg: bearing,
            distanceMeters: radiusMeters
        )
        return LocationFix(
            latitude: lat,
            longitude: lon,
            accuracyMeters: 4.0,
            timestampMs: timestampMs
        )
    }

    static func saiPointAtFraction(
        fractionFromSafaToMarwa: Double,
        timestampMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)
    ) -> LocationFix {
        let t = max(0.0, min(1.0, fractionFromSafaToMarwa))
        let lat = GeoMath.safaLat + (GeoMath.marwaLat - GeoMath.safaLat) * t
        let lon = GeoMath.safaLon + (GeoMath.marwaLon - GeoMath.safaLon) * t
        return LocationFix(
            latitude: lat,
            longitude: lon,
            accuracyMeters: 5.0,
            timestampMs: timestampMs
        )
    }
}
