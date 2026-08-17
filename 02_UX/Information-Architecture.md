# Information Architecture v1

## Primary navigation
1. Home
2. Memory
3. Profile / Settings

## Home
Amaç: “Şu anda benim bilmem gereken ne var?”

Hiyerarşi:
1. Current status / greeting
2. Today
3. Upcoming
4. “Aklında kalsın” capture action

Home, Memory'nin tamamını tekrar etmemelidir.

## Memory
Amaç: “Daha önce uygulamaya bıraktığım şeyi nasıl bulurum?”

Yapı:
- Search
- Active
- Past / Archived

Reminder / Follow-up, Task ve List ayrı üst seviye sekmeler değildir; MemoryItem'ın türleridir.

## Profile / Settings
- Account
- Notifications
- Calendar integrations
- Voice / input preferences
- Privacy and data
- Subscription
- About

## Central domain concept
**MemoryItem**

Bir MemoryItem başlangıçta reminder/follow-up, task veya list olabilir. Gelecekte başka türler eklenebilir.
