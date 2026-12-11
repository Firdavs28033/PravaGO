# Phase 0 xulosasi (Product Owner uchun)

Sana: 2026-12-11. Versiya: 0.3 (arxitektura tuzatishlari + raqobat ustunligi yangilanishi).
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

## 1a. Raqobat tahlili (8 ta skrinshot asosida)
- **AvtoPilot:** Telegram Mini App sifatida ishlaydi, App Store / Google Play ilovalari ham bor. Unda AI Takrorlash, zaif savollar va 3D tartibga soluvchi bor (uchalasi Premium). Battle 5 kishigacha. 132 bilet / 1318 savol. Statistika toʻliq pullik. "2.1 oyda tayyor" koʻrsatkichi bor. Narxlar: 39 000 / 79 000 / 99 000 soʻm (14 kun / 1 oy / 2 oy), aksiyada 19 500 / 39 500 / 49 500.
- **Yodla:** 5 ta tab va gavjum bosh sahifa. 45 ta videodars, AI Monitoring (4 %), qopqonli savollar, Avtodrom 3D, Duel. Oʻquv xaritasidagi keyingi mavzular qulflangan. Referral "30 000 soʻmgacha". Bosh sahifada **50 % chegirma, sanab turgan taymer va "100 % kafolat beramiz"** banneri bor.
- **Xulosa:** "ilgʻor" funksiyalarning koʻpi raqobatchilarda allaqachon bor, shuning uchun ularning bor-yoʻqligi ustunlik bermaydi. PravaGO sifat, ishonch, oʻlchanadigan oʻquv natijasi va halol narx bilan ajralib turadi. Batafsil: `COMPETITOR_ANALYSIS.md`, 24 ta oʻlchanadigan ustunlik: `COMPETITIVE_ADVANTAGES.md`.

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
| O-09 | Narx modeli: A (1/3/6 oy) yoki eksperimental B (14/30/60 kun: 14 900 / 29 900 / 44 900) | Phase 8 |
| O-10 | Telegram Mini App: P2 (tavsiya) yoki P1-lite | Phase 5 dan oldin |
| O-11 | Avtodrom: avval 2.5D mashqlar, keyin 3D dvigatel boʻyicha sinov (spike) | Phase 7 dan keyin |
| O-12 | `FEATURE_MATRIX.md` dagi P0/P1/P2 tasnifi va 24 ta maqsadni tasdiqlash | Phase 1 dan oldin |
| — | D-M4, D-M5 (bepul tarif limitlari, B2B narxlari) | Beta natijalaridan keyin |

## 3. Keyingi qadam
PR №1 ni koʻrib chiqing. "PR №1 ni main ga birlashtir" deb yozsangiz, birlashtiraman. Phase 1 ni faqat alohida ruxsatingizdan keyin, alohida branch'da boshlayman.
