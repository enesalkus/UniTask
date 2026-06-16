# Proje Talimat Dokümanı (PRD) - UniTask Platformu

Bu doküman, Bir Yapay Zeka Ajanının (AI Agent) **UniTask** adlı kapalı devre üniversite mikro-iş platformunun MVP (Minimum Viable Product) sürümünü uçtan uca geliştirmesi için hazırlanmış kapsamlı bir talimat setidir. Ajanın mimari standartlara, fonksiyonel gereksinimlere ve akademik değerlendirme kriterlerine tam uyum sağlaması gerekmektedir.

---

## 1. Proje Genel Tanımı ve Hedefleri
**UniTask**, üniversite öğrencilerinin kendi ders programlarına uyacak şekilde esnek, kısa vadeli mikro-işler (taşınma yardımı, özel ders, evcil hayvan bakımı vb.) bulmasını ve ilan vermesini sağlayan güvenli, kapalı devre bir platformdur.

* **Hedef Kitle:** İlk etapta Polonya'nın Poznań şehrindeki üniversite öğrencileri (örneğin AMU ve PUT).
* **Temel Fark Yaratan Unsur:** Sadece doğrulanmış üniversite e-posta adreslerine (`.edu.pl`) sahip öğrencilerin katılabildiği güvenli ve özel bir topluluk olmasıdır.
* **Uygulama Teknolojisi:** Platform, hem web hem de mobil cihazlarda tamamen duyarlı (responsive) ve performanslı çalışabilmesi için **Flutter (Dart)** teknolojisi kullanılarak cross-platform mimaride geliştirilecektir.

---

## 2. Mimari ve Teknoloji Standartları (Architectural Decisions)
Geliştirici Ajanın, sistem altyapısını kurarken aşağıdaki Mimari Karar Kayıtlarına (ADR) ve Flutter mimari standartlarına harfiyen uyması zorunludur:

### ADR001: Flutter Cross-Platform ve Modüler Monolit Tasarım
* **Karar:** Uygulama **Flutter** kullanılarak geliştirilecektir. Kod tabanı, mantıksal olarak iki ana modüle (**Modül U** ve **Modül J**) ayrılmış modüler bir yapıda (feature-driven veya modüler klasör yapısı) kurulmalıdır.
* **Gerekçe:** Tek bir kod tabanından (Single Codebase) hem tamamen responsive bir Web uygulaması hem de mobil uygulama çıktısı alarak 6 aylık MVP takviminde hızı ve verimliliği maksimuma çıkarmak.

### ADR002: İlişkisel Veritabanı ve Veri Yönetimi
* **Karar:** Uygulamanın veri kararlılığı ve yönetimi için **PostgreSQL** (veya Flutter/Dart uyumlu bir backend/API katmanı üzerinden PostgreSQL entegrasyonu) kullanılacaktır.
* **Gerekçe:** Kullanıcılar, İşler, Değerlendirmeler ve Güven Skorları arasındaki yoğun ilişkisel bütünlüğü ve veri tutarlılığını garanti altına almak.

### ADR003: Altyapı ve Ölçeklenebilirlik
* **Karar:** Flutter Web dağıtımı ve backend servisleri, akademik dönem başlangıçlarında (özellikle Ekim ayı) yaşanacak ani trafik dalgalanmalarını karşılayabilmek adına otomatik ölçeklendirme (Auto-scaling) desteğine sahip bir bulut altyapısında (AWS, Azure vb.) barındırılmalıdır.

### Flutter Katman Ayrımı (Layer Separation) Kuralları
Kod tabanında temiz mimari (Clean Architecture) veya katmanlı mimari kuralları kesin çizgilerle uygulanmalıdır:
1. **Sunum Katmanı (Presentation Layer - UI & State Management):** Flutter widget'ları, tamamen responsive (ekran boyutuna göre dinamik ölçeklenen) arayüz bileşenleri ve durum yönetimi (State Management: BLoC, Provider veya Riverpod).
2. **İş Mantığı Katmanı (Domain/Service Layer):** İş kuralları, veri doğrulama (validation) mekanizmaları ve use-case tanımlamaları.
3. **Veri Katmanı (Data / Repository Layer):** API servisleri, veri modelleri (models), yerel önbelleğe alma (local caching) ve PostgreSQL veritabanı/backend ile haberleşen repository yapıları.

---

## 3. Fonksiyonel Modüller ve Gereksinimler (Faz 1 - MVP)

Sistem mantıksal olarak iki ana modülden oluşur. Yapay zeka ajanı Faz 1 gereksinimlerini eksiksiz kodlamalıdır.

### MODÜL U: Kullanıcı ve Profil Yönetimi (User & Profile Management)
* **U01 - Edu-Email Kayıt ve Doğrulama Sistemi:**
  * Kullanıcılar yalnızca geçerli bir üniversite e-posta uzantısıyla (`.edu.pl`, örn: `@st.amu.edu.pl`, `@student.put.poznan.pl`) kayıt olabilirler.
  * Kayıt sırasında dış e-posta sağlayıcı entegrasyonu simüle edilmeli veya bir doğrulama kodu/linki mekanizması işletilmelidir. Doğrulanmamış hesaplar sisteme giriş yapamaz.
* **U02 - Güven Skoru Profili (Trust Score Profile):**
  * Her öğrencinin profilinde ad-soyad, listelenmiş yetenekler, üniversite e-postası, doğrulama durumu ve kamuya açık bir **Güven Skoru (Trust Score)** yer alır.
  * Güven skoru, tamamlanan işlerin ardından kullanıcıların birbirine verdiği 1-5 arası yıldız puanlarının aritmetic ortalamasıyla otomatik olarak güncellenir.

### MODÜL J: İş ve İletişim Yönetimi (Job & Communication Management)
* **J01 - Mikro-İş İlanı Yayınlama ve Listeleme:**
  * Bir işveren öğrenci (Requester), ilan başlığı, detaylı açıklama, teklif edilen ödül/ücret, zaman damgası ve iş durumu (Açık / İşlemde / Tamamlandı) içeren bir ilan oluşturabilir.
  * Diğer öğrenciler bu ilanları listeleyebilir, arayabilir ve filtreleyebilir.
* **J02 - Güvenli İçi Mesajlaşma (Secure Messaging):**
  * İş veren ve iş arayan öğrenciler, telefon numarası veya sosyal medya paylaşmak zorunda kalmadan Flutter uygulaması içi bir sohbet paneli üzerinden detayları müzakere edebilir. (MVP aşamasında HTTP polling veya temel WebSocket kullanılabilir; anlık bildirimler Faz 2'ye bırakılmıştır).
* **J03 - Kullanıcı ve İlan Şikayet Sistemi (Reporting System):**
  * Kullanıcılar, kural ihlali yapan (ödeme yapmayan, uygunsuz içerik paylaşan veya dolandırıcılık şüphesi uyandıran) ilanları veya profilleri raporlayabilir.
  * **İş Akışı (UC1):** Kullanıcı "Rapor Et" butonuna tıklar -> Sistem kategorileri (Dolandırıcılık, Uygunsuz İçerik, Ödenmemiş İş) sunar -> Kullanıcı kategori seçip açıklama yazar -> Doğrulama hatası yoksa rapor onaylanır ve sistem yöneticisinin (Admin - ACT-002) paneline bayraklı (flagged) olarak düşer. Kategori seçilmezse validasyon hatası fırlatılır.

### ÖDEME SİMÜLASYONU GEREKSİNİMİ (ÖZEL TALİMAT)
* **Kritik Kural:** Stripe, BLIK veya herhangi bir harici gerçek ödeme geçidi (payment gateway) entegrasyonu **YAPILMAYACAKTIR**.
* **Simülasyon Akışı:** Sistemde her kullanıcının sanal bir cüzdan bakiyesi (simüle edilmiş bakiye) bulunacaktır. İş tamamlandığında iş veren (Requester) onay verdiğinde ücretin sanal hesaptan/cüzdandan düştüğü ve sağlayıcının (Provider) cüzdanına aktarıldığı varsayılarak iş durumu "Tamamlandı ve Ödendi" olarak güncellenmelidir. Ödeme akışı tamamen Flutter tarafında yönetilen yazılımsal bir durum modellemesinden (mock workflow) ibaret olmalıdır.

---

## 4. Ana İş Süreçleri ve Durum Diyagramı Mantığı

### BP01: Mikro-İş Yürütme ve Puanlama Süreci
1. **İlan Oluşturma:** Doğrulanmış öğrenci (Requester) ilanı `Açık (Open)` durumuyla yayınlar.
2. **Başvuru ve Müzakere:** İş arayan öğrenci (Provider) ilanı bulur ve dahili mesajlaşma üzerinden iletişime geçer. Koşullarda anlaşıldığında işin durumu `İşlemde (In Progress)` olarak güncellenir.
3. **Tamamlanma:** İş bittiğinde Sağlayıcı (Provider) işi bitti olarak işaretler, İstek sahibi (Requester) bunu onaylar. İş durumu `Tamamlandı (Completed)` olur.
4. **Değerlendirme:** Her iki taraf birbirine 1-5 arası puan ve metin yorumu bırakır. Veritabanında `User Rating` tablosuna yazılan bu veri, profillerdeki `Trust Score` değerini tetikler ve yeniden hesaplar.

---

## 5. Akademik Değerlendirme ve Kalite Kriterleri

Ajanın üreteceği Flutter kod yapısının şu akademik kriterlerden tam puan alması gerekmektedir:
* **Mimaride Katman Ayrımı (0-6 Puan):** Sunum (UI/State), domain (iş kuralları) ve veri (data/repository) katmanları kesinlikle birbirine karışmamalıdır. Spagetti kod yazılmamalı, bağımlılıklar enjekte edilmelidir (Dependency Injection).
* **Fonksiyonel Tamlık (0-12 Puan):** Yukarıda tanımlanan U01, U02, J01 ve J02 gereksinimleri çalışır durumda olmalıdır.
* **Fonksiyonel Olmayan Tamlık (0-6 Puan):** Mobil ve web ekran tasarımları responsive (duyarlı) kurallarına uygun olmalı, vergi muafiyeti/yasal sorumluluk reddi (Terms of Service) kayıt ekranında zorunlu bir onay kutusu (checkbox) olarak yer almalıdır.
* **Versiyon Kontrol ve Git Flow Uyumu (0-6 Puan):** Kodlar Git mantığına göre teslim edilecektir. Ana geliştirme `develop` dalında toplanmalı, her yeni özellik `feature-` ön ekiyle açılmalı ve test edilen sürümler `beta` üzerinden production sürümü olan `main` dalına aktarılmalıdır.

---

## 6. Ajan İçin Başlangıç Adımları ve Çıktı Beklentisi
1. **Flutter Projesini ve Klasör Yapısını Oluştur:** `clean architecture` veya `layered architecture` prensiplerine göre `features/authentication`, `features/jobs`, `features/chat` şeklinde modüler klasörleri yapılandır.
2. **State Management ve Veri Katmanını Kur:** Seçilen state management (BLoC/Provider/Riverpod) ile sahte veri akışlarını ve yerel/uzak servis entegrasyonlarını hazırla.
3. **Simüle Ödeme ve Mesajlaşma Mantığını Kodla:** Cüzdan bakiyelerini ve ilan durum geçişlerini yazılımsal olarak simüle et.
4. **Responsive UI Ekranlarını Hazırla:** Hem mobil dikey ekranda hem de web yatay ekranda kusursuz görünen Flutter arayüz bileşenlerini kodla.
5. **Test Senaryosu Hazırla:** En az bir ana işlev (Örn: Raporlama veya İş Tamamlama) için ön koşulları, adımları ve beklenen sonuçları içeren bir test yapısı kur.
