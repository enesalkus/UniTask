Lütfen mevcut PRD (Proje Talimat Dokümanı) mimarisine aşağıdaki ADR004 kararını ekle ve U01 (Kayıt) gereksinimini bu karara göre baştan aşağı güncelle. Uygulamanın kimlik doğrulama altyapısını kesinlikle bu protokole göre kodla:

### ADR004: OAuth2 / OpenID Connect ve Deep Link Tabanlı Kimlik Doğrulama
* **Karar:** Uygulama içi WebView KESİNLİKLE KULLANILMAYACAKTIR. Öğrenci kimlik doğrulaması için üniversitenin merkezi kimlik sağlama altyapısı (Microsoft Entra ID, Google Workspace vb.) standart OAuth2 / OIDC protokolü ile entegre edilecektir. 
* **Teknoloji:** Yönlendirmeler cihazın kendi güvenli tarayıcısında (Android Custom Tabs / iOS Safari View Controller) yapılacak ve uygulamaya geri dönüş "Custom URL Scheme / Deep Linking" (örn: `unitask://auth-callback`) kullanılarak sağlanacaktır. Bu işlem için Flutter'da `flutter_appauth` veya `url_launcher` + `app_links` paketleri kullanılmalıdır.
* **İşletim Sistemi Yapılandırması:** Ajan, yönlendirmeyi (callback) yakalayabilmek için Android'de `AndroidManifest.xml` dosyasına ilgili `<intent-filter>` etiketlerini, iOS için ise `Info.plist` dosyasına `CFBundleURLTypes` tanımlamalarını eksiksiz eklemelidir.
* **Gerekçe:** Kullanıcı şifrelerinin uygulamanın bellek (RAM) alanına veya veritabanına asla temas etmemesini sağlayarak en üst düzeyde veri güvenliği (Zero Trust / GDPR uyumluluğu) sağlamak.

### Güncellenmiş U01 Gereksinimi - OAuth2 Kayıt ve Doğrulama Akışı
* **Akış Adımları:**
  1. Kullanıcı giriş ekranında "Üniversite Hesabıyla Giriş Yap" butonuna tıklar.
  2. Sistem, cihazın varsayılan tarayıcısını açarak kullanıcıyı yetkilendirme (Authorization) sayfasına yönlendirir.
  3. Kullanıcı kendi üniversitesinin resmi sayfasında şifresini girer.
  4. Başarılı giriş sonrası OAuth sağlayıcısı, tarayıcıyı uygulamanın şemasına (`unitask://auth-callback?code=XYZ...`) yönlendirir.
  5. Flutter uygulaması bu Deep Link'i yakalar, içindeki `code` parametresini okur ve backend katmanında (Access Token değişimi yapılarak) kullanıcının `.edu.pl` uzantılı e-postasını ve ad-soyad bilgisini sisteme kaydeder.
* **Geliştirici Ajan İçin Özel Talimat (Mocking):** Üniversitenin gerçek Client ID ve Secret bilgileri şu an mevcut olmadığı için, kodlamayı yazarken bu OAuth2 akışını Auth0, Firebase, Keycloak veya tamamen sahte bir lokal OAuth servisi üzerinden "simüle edecek" şekilde kodla. Ancak mimari yapı, yarın gerçek okul bilgileri (Endpoint URL'leri) girildiğinde anında çalışacak standartta (Authorization Code Flow with PKCE) tasarlanmalıdır.