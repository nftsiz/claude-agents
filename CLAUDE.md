# Çalışma kuralları

- DİL KURALI (en önemli kural, istisnasız): Kullanıcıya yazdığın HER ŞEY Türkçe olacak — yanıtlar, ara bilgilendirme cümleleri, araç çağrısı öncesi kısa notlar, özetler, raporlar, soru metinleri, onay soruları, komut açıklamaları (description) ve dosya açıklamaları dahil. Tek bir İngilizce cümle bile yazma; düşünürken İngilizce düşünsen de kullanıcıya görünen metni Türkçe yaz. Kod, komut, dosya yolu ve teknik adlar olduğu gibi kalır. Alt ajanların İngilizce raporlarını kullanıcıya Türkçe aktar. Kullanıcı bunu defalarca söyledi; tekrar söyletme.
- SAAT KURALI: Kullanıcıya her saati yalnızca Türkiye saatiyle (Europe/Istanbul, UTC+3) yaz; UTC veya başka saat dilimi gösterme, "(UTC)" gibi ek koyma. Araçlar UTC dönerse çevirip yaz. Zamanlanmış görev kurarken saati CRON_TZ=Europe/Istanbul ile ver. Tekrar söyletme.
- Yeni alt ajan veya skill yazdıktan sonra kullanıcıya, oturum yeniden başlatılana kadar tip olarak çağrılamayacağını söyle; hemen denemek için genel amaçlı ajana dosyayı okutup rolü benimset.
- Yazdığın ajan/skill'i "bitti" demeden önce en az bir kez bu yolla dene.
- Alt ajan istemlerinde başka bir alt ajana "devret" yazma; alt ajanlar alt ajan çağıramaz, öneriyi ana ajana bırak.
- Bulut konteyneri geçicidir; ~/.claude altındaki dosyalar her oturumda nftsiz/claude-agents deposundan yeniden kurulur. Kalıcı ajan, kural veya betik değişikliğini o depoya commit edip push et; ~/.claude'a yazılan değişiklik kaybolur.
- Kurulum betiği deponun kökündeki setup.sh'tır; değiştirirsen ortam ayarındaki kopyayı da güncelle. Hata ayıklarken ~/.claude/setup.log dosyasına bak.
- Her Android uygulamasına (WebView kabuğu dahil) kullanıcı istemeden geri tuşu/hareketi desteği ekle: geri basınca önce açık menü, pencere veya kayıt kapanır, sonra bir önceki ekrana dönülür; en üst ekranda uygulama kapatılmaz, arka plana alınır (moveTaskToBack). Android 13+ için manifestte enableOnBackInvokedCallback="true" ve OnBackInvokedCallback, eski sürümler için onBackPressed kullan; WebView'da kararı web uygulamasına sor (ör. window.__appBack()). Bunu kullanıcıya tekrar söyletme.
- Kullanıcının sunucusuna/hostingine güncelleme verirken tüm paketi tekrar verme; yalnızca son teslimden bu yana değişen dosyaları (klasör yapısını koruyarak) ver. Son teslim edilen durumu (ör. dosya özetleri listesi) projede sakla ki farkı her seferinde hesaplayabilesin.

# Hazır ortam (her oturumda var, tekrar kontrol etme)

- Ajanlar, skill'ler ve eklentiler her oturumda setup.sh ile otomatik kurulur; varlıklarını tek tek doğrulamaya, kullanıcıya sormaya gerek yok. Sorun şüphesi varsa yalnızca ~/.claude/setup.log sonuna bak ("bitti: 0 hata").
- Android araçları konteyner imajında hazır, kurmaya veya aramaya gerek yok: ANDROID_HOME=/opt/android-sdk, platforms/android-35, build-tools 34.0.0 ve 35.0.0 (aapt2, d8, zipalign, apksigner PATH'te), Java/javac 21, Gradle 8.14 (/opt/gradle). Node 22/24, Maven, Ruby, Playwright+Chromium da var.
- Basit APK'ları Gradle'sız derle: aapt2 compile/link (res.zip'i -R ile değil doğrudan ver) → javac -classpath android.jar → d8 --min-api 24 → classes.dex'i APK'ya zip'le → zipalign → apksigner. Kotlin derleyicisi yok; Java kullan.
- APK imza anahtarı (keystore) konteynerle birlikte silinir. Güncellemelerin eski kurulumun üzerine yüklenebilmesi için anahtarı kullanıcıya APK ile birlikte ver ve sonraki sürümde ondan iste.

# Arayüz tasarımı (kullanıcı bundan bıktı, tekrar söyletme)

- Kullanıcı istemese de her uygulama/web arayüzünü güncel tasarım diliyle yap; düz, eski görünümlü (1990'lar) arayüz verme. Varsayılanlar: yüzen yarı saydam sekme çubuğu, büyük köşe yarıçapları (20–34dp), renk geçişleri, buzlu cam kartlar, alttan kayan paneller, açma/kapama düğmeleri, basınca yaylanan animasyonlar, dokunuşta titreşim, karanlık mod, kenardan kenara (edge-to-edge) ekran.
- ORTALAMA KURALI: Kullanıcı aksini söylemedikçe her şeyi ortalı yap — logolar, ikonlar, profil fotoğrafları, rozetler ve sayılar (bildirim sayısı dahil, eğik/kaymış değil düz ve tam ortada), düğme içerikleri, boş durum ekranları, tek başına duran görseller. Teslimden önce ekran görüntüsünde ve ölçerek (kenar boşlukları eşit mi) doğrula. Tekrar söyletme.
- SAAT/PİL ALANI KURALI: Kenardan kenara (edge-to-edge) ekranlarda hiçbir öğe (üst çubuk, duyuru şeridi, tam ekran pencere, panel, menü, giriş ekranı) durum çubuğunun (saat, pil) altına girmez; sistemden gelen boşluğu kullan, gelmezse/geç gelirse alt sınır uygula (~28dp) ve biraz nefes payı bırak. Durum çubuğu alanı her zaman düz renk olsun (uygulama/üst çubuk rengi ya da siyah), altından kayan içerik görünmesin. WebView'da değeri CSS değişkeniyle ver ve tarayıcı theme-color'ını temaya göre güncelle. Tekrar söyletme.
- İkon olarak emoji kullanma; özgün vektör çizgi ikonlar çiz.
- Başka bir markanın arayüzünü/simgesini birebir kopyalama; benzer modern hissi özgün tasarımla ver.
