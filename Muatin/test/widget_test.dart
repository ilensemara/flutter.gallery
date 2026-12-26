import 'package:flutter_test/flutter_test.dart';
import 'package:muatin/models/bag.dart';
import 'package:muatin/models/item.dart';
import 'package:muatin/models/trip.dart';
import 'package:muatin/providers/auth_provider.dart';
import 'package:muatin/providers/trip_provider.dart';
import 'package:muatin/services/weather_service.dart';

void main() {
  const bag = Bag(
    id: 1,
    tripId: 1,
    name: 'Koper Bagasi',
    type: Bag.typeBagasi,
    limitKg: 10.0,
  );

  group('Logika Inti Bagasi', () {
    test('status aman, hampir penuh, batas pas, dan kelebihan 0.1 kg', () {
      final amanItems = [
        const Item(id: 1, bagId: 1, name: 'Baju', weightKg: 5.0, priority: 1),
      ];
      expect(TripProvider.totalBerat(amanItems), 5.0);
      expect(TripProvider.sisaBagasi(bag, amanItems), 5.0);
      expect(TripProvider.status(bag, amanItems), 'aman');

      final hampirPenuhItems = [
        const Item(id: 1, bagId: 1, name: 'Baju', weightKg: 8.0, priority: 1),
      ];
      expect(TripProvider.status(bag, hampirPenuhItems), 'hampir penuh');

      final pasBatasItems = [
        const Item(id: 1, bagId: 1, name: 'Baju', weightKg: 10.0, priority: 1),
      ];
      expect(TripProvider.sisaBagasi(bag, pasBatasItems), 0.0);
      expect(TripProvider.status(bag, pasBatasItems), 'hampir penuh');

      final lebihSedikitItems = [
        const Item(id: 1, bagId: 1, name: 'Baju', weightKg: 10.0, priority: 1),
        const Item(id: 2, bagId: 1, name: 'Kue', weightKg: 0.1, priority: 3),
      ];
      expect(TripProvider.sisaBagasi(bag, lebihSedikitItems), closeTo(-0.1, 1e-9));
      expect(TripProvider.status(bag, lebihSedikitItems), 'kelebihan');
    });

    test('simulasi sisaSetelahBeli tidak mengubah list barang', () {
      final items = [
        const Item(id: 1, bagId: 1, name: 'Jaket', weightKg: 7.0, priority: 1),
      ];
      final sisa = TripProvider.sisaSetelahBeli(bag, items, 2.5);
      expect(sisa, 0.5);
      expect(TripProvider.statusSetelahBeli(bag, items, 2.5), 'hampir penuh');
      expect(items.length, 1);
    });

    test('saranBarangDikeluarkan memprioritaskan prioritas 3 terberat dulu', () {
      final items = [
        const Item(id: 1, bagId: 1, name: 'Laptop', weightKg: 3.0, priority: 1),
        const Item(id: 2, bagId: 1, name: 'Sepatu Cadangan', weightKg: 1.5, priority: 3),
        const Item(id: 3, bagId: 1, name: 'Topi', weightKg: 0.5, priority: 3),
        const Item(id: 4, bagId: 1, name: 'Baju', weightKg: 6.5, priority: 2),
      ];
      // Total 11.5 kg, limit 10.0 kg -> kelebihan 1.5 kg.
      // Harus menyarankan Sepatu Cadangan (priority 3, 1.5 kg) saja.
      final saran = TripProvider.saranBarangDikeluarkan(bag, items);
      expect(saran.length, 1);
      expect(saran.first.name, 'Sepatu Cadangan');
    });
  });

  group('Saran Cuaca Open-Meteo', () {
    test('menghasilkan saran hujan, dingin, dan panas sesuai aturan', () {
      final forecasts = [
        DailyWeather(
          date: DateTime(2026, 12, 18),
          maxTempC: 32.0,
          minTempC: 12.0,
          maxRainProb: 75,
        ),
      ];
      final suggestions = WeatherService.buildSuggestions(forecasts);
      expect(suggestions.length, 3);
      expect(suggestions.map((s) => s.itemName), containsAll([
        'Payung / Jas Hujan',
        'Jaket Tebal',
        'Topi & Tabir Surya',
      ]));
    });
  });

  group('AuthProvider & Profil', () {
    test('login gagal mengembalikan error dan login benar berhasil', () {
      final auth = AuthProvider();
      expect(auth.login(email: 'rina@muatin.com', password: 'salah'), isNotNull);
      expect(auth.isLoggedIn, isFalse);

      expect(
        auth.login(email: 'rina@muatin.com', password: 'password123'),
        isNull,
      );
      expect(auth.isLoggedIn, isTrue);
      expect(auth.greetingName, 'Rina');
    });

    test('register validasi password tidak cocok dan berhasil daftar baru', () {
      final auth = AuthProvider();
      expect(
        auth.register(
          name: 'Budi',
          email: 'budi@muatin.com',
          password: 'rahasia1',
          confirmPassword: 'beda',
        ),
        'Password tidak cocok.',
      );

      expect(
        auth.register(
          name: 'Budi Santoso',
          email: 'budi@muatin.com',
          password: 'rahasia1',
          confirmPassword: 'rahasia1',
        ),
        isNull,
      );
      expect(auth.greetingName, 'Budi');

      expect(auth.updateProfile(name: 'Budi S.', avatarIndex: 2), isNull);
      expect(auth.currentUser?.name, 'Budi S.');
      expect(auth.currentUser?.avatarIndex, 2);

      expect(
        auth.changePassword(
          oldPassword: 'rahasia1',
          newPassword: 'barupassword',
          confirmPassword: 'barupassword',
        ),
        isNull,
      );
      auth.logout();
      expect(auth.isLoggedIn, isFalse);
    });
  });

  group('Status Selesai Perjalanan', () {
    test('isFinished true jika ditandai selesai manual atau endDate lewat', () {
      final futureTrip = Trip(
        name: 'Osaka',
        destination: 'Osaka, Jepang',
        startDate: DateTime.now().add(const Duration(days: 1)),
        endDate: DateTime.now().add(const Duration(days: 5)),
      );
      expect(futureTrip.isFinished, isFalse);
      expect(futureTrip.copyWith(isCompleted: true).isFinished, isTrue);

      final pastTrip = Trip(
        name: 'Bali',
        destination: 'Bali',
        startDate: DateTime.now().subtract(const Duration(days: 5)),
        endDate: DateTime.now().subtract(const Duration(days: 1)),
      );
      expect(pastTrip.isFinished, isTrue);
    });
  });
}
