
import Foundation
import CoreLocation

final class PrayerTimeService: NSObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()

    var onTimesUpdated: (([PrayerTime]) -> Void)?

    override init() {
        super.init()
        locationManager.delegate = self
    }

    func requestPrayerTimes() {
        locationManager.requestWhenInUseAuthorization()
        locationManager.requestLocation()
    }

    func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        guard let location = locations.last else {
            loadPrayerTimes(latitude: 21.2703, longitude: 40.4158)
            return
        }

        loadPrayerTimes(
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude
        )
    }

    func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {
        loadPrayerTimes(latitude: 21.2703, longitude: 40.4158)
    }

    private func loadPrayerTimes(latitude: Double, longitude: Double) {
        let urlString = "https://api.aladhan.com/v1/timings?latitude=\(latitude)&longitude=\(longitude)&method=4"

        guard let url = URL(string: urlString) else { return }

        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            guard let data, error == nil else { return }

            do {
                let response = try JSONDecoder().decode(
                    PrayerAPIResponse.self,
                    from: data
                )

                let timings = response.data.timings
                let formatter = DateFormatter()
                formatter.dateFormat = "HH:mm"
                formatter.locale = Locale(identifier: "en_US_POSIX")

                let mapping: [(Prayer, String)] = [
                    (.fajr, timings.Fajr),
                    (.dhuhr, timings.Dhuhr),
                    (.asr, timings.Asr),
                    (.maghrib, timings.Maghrib),
                    (.isha, timings.Isha)
                ]

                let results = mapping.compactMap { prayer, value -> PrayerTime? in
                    let cleanTime = String(value.prefix(5))
                    guard let parsed = formatter.date(from: cleanTime) else {
                        return nil
                    }

                    let calendar = Calendar.current
                    let components = calendar.dateComponents(
                        [.hour, .minute],
                        from: parsed
                    )

                    guard let date = calendar.date(
                        bySettingHour: components.hour ?? 0,
                        minute: components.minute ?? 0,
                        second: 0,
                        of: Date()
                    ) else { return nil }

                    return PrayerTime(prayer: prayer, time: date)
                }

                DispatchQueue.main.async {
                    self?.onTimesUpdated?(results)
                }
            } catch {
                print("Prayer times error: \(error)")
            }
        }.resume()
    }
}

private struct PrayerAPIResponse: Decodable {
    let data: PrayerData
}

private struct PrayerData: Decodable {
    let timings: PrayerTimings
}

private struct PrayerTimings: Decodable {
    let Fajr: String
    let Dhuhr: String
    let Asr: String
    let Maghrib: String
    let Isha: String
}
