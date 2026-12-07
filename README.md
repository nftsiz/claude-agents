# claude-agents

Claude Code için kendini geliştirme ajanları, çalışma kuralları ve bulut ortamı kurulum betiği.

## İçerik

- `.claude/agents/self-critic.md`: biten işi bağımsız eleştirir
- `.claude/agents/retrospective.md`: oturumdan ders çıkarır, kalıcı kuralları bu depoya yazar
- `.claude/agents/skill-builder.md`: tekrarlanan iş akışlarını skill'e çevirir
- `.claude/agents/agent-architect.md`: yeni ajanlar tasarlar, mevcutları iyileştirir
- `.claude/agents/web-developer.md`: web sitesi ve web uygulaması geliştirir
- `.claude/agents/web-qa.md`: web işini gerçek tarayıcıda bağımsız denetler (işlev, erişilebilirlik, mobil, performans, güvenlik)
- `.claude/agents/android-developer.md`: Kotlin/Jetpack Compose ile Android uygulaması geliştirir
- `.claude/agents/ios-developer.md`: Swift/SwiftUI ile iOS uygulaması geliştirir (derleme için macOS + Xcode gerekir)
- `CLAUDE.md`: çalışma kuralları
- `setup.sh`: bulut ortamı kurulum betiği

## setup.sh ne yapar

1. Anthropic'in resmî kataloğundan (`anthropics/claude-plugins-official`) 16 eklenti kurar: ajan içeren 10 eklenti, skill-creator ve web ve mobil için frontend-design, playwright, chrome-devtools-mcp, modern-web-guidance ve expo.
2. Bu depodaki ajanları `~/.claude/agents/` klasörüne kopyalar.
3. `CLAUDE.md` kurallarını `~/.claude/CLAUDE.md` içinde işaretli bir bloğa yazar. Sizin kendi satırlarınıza dokunmaz.
4. Android SDK'yı `/opt/android-sdk` klasörüne kurar (platforms;android-35, build-tools;35.0.0 ve 34.0.0, platform-tools; yaklaşık 630 MB). `ANDROID_HOME` ve PATH satırını `~/.bashrc` dosyasının en başına yazar, böylece etkileşimsiz kabuklarda da geçerli olur. Eksik paket varsa her oturumda yeniden dener. Google'ın [SDK lisansı](https://developer.android.com/studio/terms) otomatik kabul edilir. Konum `ANDROID_SDK_DIR` ile değiştirilebilir.

Oturumda bu deponun checkout'u varsa ajanları oradan alır ve kuralları iki kez yüklememek için `~/.claude/CLAUDE.md` bloğunu yazmaz. Oturumun açılmasını hiçbir zaman engellemez. Hatalar `~/.claude/setup.log` dosyasına yazılır.

## Kullanım

- **Bulut ortamı:** `setup.sh` içeriğini ortam ayarlarındaki kurulum betiği alanına yapıştırın.
- **Yerel makine:** `bash setup.sh` komutunu çalıştırın.
- **Sadece bu depoyla:** depoyla bir Claude Code oturumu açın, ajanlar proje düzeyinde yüklenir.

`setup.sh` dosyasını değiştirirseniz ortam ayarlarındaki kopyayı da güncelleyin.
