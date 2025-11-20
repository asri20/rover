# 🌐 Rover Web Dashboard (Flutter Web)

Proyek ini adalah **Command Center** untuk operator Rover, menyediakan **Augmented Security Intelligence** melalui antarmuka web. Dashboard ini dibangun menggunakan Flutter Web, berfokus pada visualisasi hasil MindSpore FR dan kontrol stir fisik.

---

### ✨ Fitur Utama & Inovasi

1.  **HMI Proportional Control:** Membaca input **Stir Fisik (Logitech G29)** melalui Gamepad API dan mengirimkan nilai *axis* proporsional ke Edge Device via MQTT.
2.  **Visualisasi AR Security:** Menampilkan *Live Video Feed* dengan *overlay* hasil **MindSpore FR** (kotak Intruder/Personnel) secara *real-time*.
3.  **Edge-Cloud Integration:** Terhubung ke **Huawei Cloud IoT Platform** untuk komunikasi data.

---

### 🛠️ Setup & Instalasi

1.  **Dependencies:** Jalankan `flutter pub get`.
2.  **Konfigurasi MQTT:** Pastikan alamat *broker* di `lib/services/mqtt_service.dart` sudah disetel ke *endpoint* **Huawei Cloud IoT** Anda.
3.  **Jalankan Aplikasi:**
    * Pastikan Anda memiliki *plugin* **gamepad** yang terpasang.
    * Jalankan di *browser*:
    ```bash
    flutter run -d chrome
    ```
4.  **Uji Kontrol:** Hubungkan stir fisik dan periksa konsol untuk memverifikasi log pengiriman perintah kontrol yang dikirim oleh `gamepad_service.dart`.