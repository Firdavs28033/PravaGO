# Phase 0 xulosasi (Product Owner uchun)

Sana: 2026-12-11. Versiya: 0.2 (arxitektura koʻrib chiqilgandan keyingi tuzatishlar bilan).
Holat: **tuzatishlar PR №1 ga kiritildi; PR ochiq, `main` ga birlashtirish uchun ruxsatingiz kutilmoqda.** Phase 1 ruxsatsiz boshlanmaydi.

## 1. Qabul qilingan qarorlar
- **Arxitektura:** modular monolit, offline-first, feature-first Flutter — tasdiqlangan (D-01).
- **Kontent:** oʻzimiz mustaqil yozgan savollar + litsenziyalangan hamkor kontenti; synthetic maʼlumotlar faqat dev'da (D-02).
- **Imtihon parametrlari** (rasmiy manbadan tekshirildi, `LEGAL_REFERENCES.md`):
  - B toifa: 20 savol, 25 daqiqa (1500 s), kamida 18 toʻgʻri, koʻpi bilan 2 xato.
  - A1 toifa: 20 savol, 25 daqiqa, kamida 16 toʻgʻri, koʻpi bilan 4 xato.
  - Har bir toifa uchun alohida, versiyalangan sozlama. Bir toifa parametrlari boshqasiga qoʻllanmaydi.
- **Bosqichlar:** ichki alfa → bepul yopiq beta (MVP, reklamasiz) → tijoriy reliz (Premium + interaktiv chorrahalar + xavfsizlik). Avtomaktab paneli keyinga qoldirildi.
- **Dizayn:** D-DS-1…7 qabul qilindi (Aktsent `#F59E0B`, Ogohlantirish `#FBBF24`, matn uchun toʻq ranglar, "taxminiy baho", "Biletlar", original 3D mashinalar, ishlamaydigan funksiya "Tez kunda" deb koʻrsatiladi).

## 2. Hali ochiq savollar
| # | Savol | Qachongacha kerak |
|---|---|---|
| O-01 | SMS provayder; AI provayder va oylik AI byudjeti summasi | Phase 5 / 6 |
| O-02 | B va A1 dan boshqa toifalar (masalan, dizayndagi "A toifa") uchun imtihon sozlamasi. Hozircha faqat B va A1 tanlanadi | Phase 3 |
| O-03 | Qoraqalpoq tili (imtihonni shu tilda ham topshirish mumkin — Nizom 25-band) | Tijoriy relizdan oldin |
| O-04 | Huquqdan mahrum qilinganlar uchun qayta imtihon rejimi (50 savol / 45 daqiqa / ≥46) | MVP dan keyin |
| O-05 | Kontent hamkori va savollar mualliflari jamoasi | Phase 2 (beta kontenti) |
| O-06 | Yuridik tekshiruv: shaxsiy maʼlumotlar lokalizatsiyasi, maxfiylik siyosati, store toʻlovlari | G1 gate / Phase 8 |
| O-07 | Android application ID (taklif: `uz.pravago.app`) | Phase 1 boshida |
| O-08 | iOS build muhiti (macOS) va haqiqiy arzon Android test qurilmasi | Phase 1 / 5 |
| O-09 | Chegirma belgisi: hisob boʻyicha ≈33 %, dizaynda −32 % | Phase 8 |
| — | D-M4, D-M5 (bepul tarif limitlari, B2B narxlari) | Beta natijalaridan keyin |

## 3. Keyingi qadam
PR №1 ni koʻrib chiqing. "PR №1 ni main ga birlashtir" deb yozsangiz, birlashtiraman. Phase 1 ni faqat alohida ruxsatingizdan keyin, alohida branch'da boshlayman.
