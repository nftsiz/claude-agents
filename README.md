# claude-agents

Claude Code için kendini geliştirme ajanları, çalışma kuralları ve bulut ortamı kurulum betiği.

## İçerik

- `.claude/agents/self-critic.md`: biten işi bağımsız eleştirir
- `.claude/agents/retrospective.md`: oturumdan ders çıkarır, kalıcı kuralları bu depoya yazar
- `.claude/agents/skill-builder.md`: tekrarlanan iş akışlarını skill'e çevirir
- `.claude/agents/agent-architect.md`: yeni ajanlar tasarlar, mevcutları iyileştirir
- `CLAUDE.md`: çalışma kuralları
- `setup.sh`: bulut ortamı kurulum betiği

## setup.sh ne yapar

1. Anthropic'in resmî eklentilerinden ajan içeren 11'ini kurar (`anthropics/claude-plugins-official`).
2. Bu depodaki ajanları `~/.claude/agents/` klasörüne kopyalar.
3. `CLAUDE.md` kurallarını `~/.claude/CLAUDE.md` içinde işaretli bir bloğa yazar. Sizin kendi satırlarınıza dokunmaz.

Oturumun açılmasını hiçbir zaman engellemez. Hatalar `~/.claude/setup.log` dosyasına yazılır.

## Kullanım

- **Bulut ortamı:** `setup.sh` içeriğini ortam ayarlarındaki kurulum betiği alanına yapıştırın.
- **Yerel makine:** `bash setup.sh` komutunu çalıştırın.
- **Sadece bu depoyla:** depoyla bir Claude Code oturumu açın, ajanlar proje düzeyinde yüklenir.

`setup.sh` dosyasını değiştirirseniz ortam ayarlarındaki kopyayı da güncelleyin.
