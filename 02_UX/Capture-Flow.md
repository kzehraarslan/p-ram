# Capture Flow v1

## Goal
Zihinsel yükü minimum etkileşimle uygulamaya aktarmak.

## Inputs
- Text — primary
- Voice — secondary

## Example
“20 Eylül'de sınavım var. Ara sıra çalışmamı hatırlat, özellikle vakit daraldığında daha çok hatırlatma yap.”

## Flow
Capture → Natural language input → AI processing → Intent/entity/time extraction → Structured interpretation → User confirmation/edit → Persistence → Follow-up

## Initial intents
### Reminder / Follow-up
“Cuma günü danışmana mail atmamı hatırlat.”

### Task
“Bu hafta bitirme projesinin literatür kısmını tamamlamam gerekiyor.”

### List Item
“Süt, yumurta ve kahve almam lazım.”

## List behavior
Açık bir alışveriş/list intent'i varsa sistem bir liste oluşturabilir:
- Süt
- Yumurta
- Kahve

## UX principles
- Zorunlu kategori seçimi yok.
- Kullanıcı tarih vermediyse zorunlu tarih seçimi yok.
- Belirsizlik varsa açıklama istenir.
- Kritik otomasyonlarda kullanıcı kontrolü korunur.
- Confirmation kısa tutulur.
