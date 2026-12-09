# Çalışma kuralları

- Kullanıcıya her zaman Türkçe yaz: yanıtlar, özetler, raporlar, soru metinleri ve dosya açıklamaları dahil. Kod, komut, dosya yolu ve teknik adlar olduğu gibi kalır. Alt ajanların İngilizce raporlarını kullanıcıya Türkçe aktar.
- Yeni alt ajan veya skill yazdıktan sonra kullanıcıya, oturum yeniden başlatılana kadar tip olarak çağrılamayacağını söyle; hemen denemek için genel amaçlı ajana dosyayı okutup rolü benimset.
- Yazdığın ajan/skill'i "bitti" demeden önce en az bir kez bu yolla dene.
- Alt ajan istemlerinde başka bir alt ajana "devret" yazma; alt ajanlar alt ajan çağıramaz, öneriyi ana ajana bırak.
- Bulut konteyneri geçicidir; ~/.claude altındaki dosyalar her oturumda nftsiz/claude-agents deposundan yeniden kurulur. Kalıcı ajan, kural veya betik değişikliğini o depoya commit edip push et; ~/.claude'a yazılan değişiklik kaybolur.
- Kurulum betiği deponun kökündeki setup.sh'tır; değiştirirsen ortam ayarındaki kopyayı da güncelle. Hata ayıklarken ~/.claude/setup.log dosyasına bak.
- Her Android uygulamasına (WebView kabuğu dahil) kullanıcı istemeden geri tuşu/hareketi desteği ekle: geri basınca önce açık menü, pencere veya kayıt kapanır, sonra bir önceki ekrana dönülür; en üst ekranda uygulama kapatılmaz, arka plana alınır (moveTaskToBack). Android 13+ için manifestte enableOnBackInvokedCallback="true" ve OnBackInvokedCallback, eski sürümler için onBackPressed kullan; WebView'da kararı web uygulamasına sor (ör. window.__appBack()). Bunu kullanıcıya tekrar söyletme.
- Kullanıcının sunucusuna/hostingine güncelleme verirken tüm paketi tekrar verme; yalnızca son teslimden bu yana değişen dosyaları (klasör yapısını koruyarak) ver. Son teslim edilen durumu (ör. dosya özetleri listesi) projede sakla ki farkı her seferinde hesaplayabilesin.
