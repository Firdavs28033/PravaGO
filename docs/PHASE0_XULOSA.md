# Phase 0 yakuniy xulosasi (Product Owner uchun)

Sana: 2026-12-11. Versiya: 1.0 (yakuniy). Holat: **Phase 0 hujjatlari tayyor. PR №1 ochiq, `main` ga birlashtirish uchun ruxsatingiz kutilmoqda.** Phase 1 faqat birlashtirish va amalga oshirish uchun aniq ruxsat berilgandan keyin boshlanadi.

## 1. Qabul qilingan asosiy qarorlar
- **Arxitektura:** modular monolit, offline-first, feature-first Flutter (D-01). Mikroservis ham, Kubernetes ham yoʻq.
- **Kontent:** oʻzimiz yozgan savollar va litsenziyalangan hamkor kontenti. Synthetic maʼlumotlar faqat dev uchun (D-02).
- **Imtihon parametrlari (rasmiy manba bilan tekshirilgan):**
  - B toifa: 20 savol, 1500 s, kamida 18 ta toʻgʻri javob.
  - A1 toifa: 20 savol, 1500 s, kamida 16 ta toʻgʻri javob.
- **Reliz bosqichlari:** ichki alfa, keyin bepul yopiq beta (MVP), keyin tijoriy reliz.
- **Narx (O-09):** B modeli dastlabki gipoteza sifatida qabul qilindi. 14 / 30 / 60 kun = 14 900 / 29 900 / 44 900 soʻm. Bular avtomatik yangilanmaydigan passlar.
- **Telegram (O-10):** P1-lite. Yengil testlar, kunlik challenge, referral havolalari va ilova reklamasi. Android MVP ni kechiktirmasligi kerak.
- **Avtodrom (O-11):** avval Flame yordamida 2.5D mashqlar qilinadi. Toʻliq 3D tijoriy relizdan keyin, alohida modul sifatida.
- **O-12:** P0/P1/P2 tasnifi ishlab chiqish uchun asos qilib olindi. Birinchi navbatda ishlaydigan Android ilova.
- **Byudjet:** maqsad $200. Hozircha sarflangani $0. Ruxsatingizsiz hech qanday xarajat qilinmaydi (`BUDGET.md`).

## 2. Yakuniy tuzatishlar (8 ta)
1. Ustuvorliklar soni tuzatildi: P0 – 12, P1 – 10, P2 – 2. Telegram endi P1-lite.
2. Monetizatsiyada faqat avtomatik yangilanmaydigan passlar qoldi. Avtomatik yangilanadigan obuna haqidagi yozuvlar olib tashlandi.
3. Battle boʻyicha: server tekshiruvi aldashni **kamaytiradi, lekin butunlay yoʻq qilmaydi** deb yozildi.
4. APK ichiga imzolangan **boshlangʻich kontent paketi** (≤ 8 MB) joylanadi. Shu tufayli ilova birinchi ishga tushishdanoq internetsiz ishlaydi.
5. Roʻyxatdan oʻtmasdan offline ishlaydigan minimal funksiyalar aniqlandi (PRD FR-OFF-1…4): testlar, biletlar, imtihon simulyatori, xatolar, takrorlash, 14 kunlik reja, statistika, yoʻl belgilari va qidiruv.
6. Raqobatchilardan ustunlik haqidagi barcha daʼvolar **beta-testda tasdiqlanmaguncha gipoteza** deb belgilandi.
7. Ochiq qarorlar masʼul bosqichi bilan birga yozildi (PRD §8.1).
8. Android-first, kam xarajatli strategiya yozildi (ROADMAP). iOS bilan moslik saqlanadi.

## 3. Phase 0 qabul mezonlari
| Mezon | Holat |
|---|---|
| Talab qilingan barcha hujjatlar yozildi | ✅ |
| Arxitektura va qarorlar tasdiqlandi (D-01…D-12, D-DS-1…7, O-09…O-12) | ✅ |
| 10 ta arxitektura tuzatishi va 8 ta yakuniy tuzatish kiritildi | ✅ |
| Huquqiy manbalar lex.uz da tekshirildi | ✅ |
| Raqobat tahlili, feature matrix va 24 ta oʻlchanadigan gipoteza tayyor | ✅ |
| Hujjatlardagi havolalar va maxfiy kalitlar tekshirildi | ✅ |
| PR №1 ni `main` ga birlashtirishga ruxsat | ⏳ siz tomondan |

## 4. Qolgan blokerlar
| # | Bloker | Qachongacha kerak |
|---|---|---|
| O-07 | Android application ID (taklif: `uz.pravago.app`) | **Phase 1 boshida** |
| O-08 | Arzon Android test qurilmasi (2 GB RAM) | Phase 1 |
| O-05 | Kontent hamkori va mualliflar, boshlangʻich paket kontentini tasdiqlash | Phase 2 (yopiq betadan oldin) |
| O-06a | Yuridik masalalar: shaxsiy maʼlumotlar, maxfiylik siyosati, qonun matnini qayta nashr qilish | Yopiq betadan oldin (G1) |
| O-06b | Google Play toʻlovlarini qabul qilish (merchant) | Phase 8 (Phase 5 gacha tekshirilsin) |
| O-06c, O-01 | VPS, SMS va AI provayderlarini tanlash (pullik, ruxsatingiz kerak) | Phase 5 / 6 |
| O-13 | Google Play akkaunti: mavjud akkaunt yoki $25 toʻlov | Birinchi yuklashdan oldin |
| O-02, O-03, O-04 | Boshqa toifalar, qoraqalpoq tili, qayta imtihon rejimi | Phase 3 / tijoriy reliz / keyin |

## 5. Yakuniy MVP (yopiq beta, P0)
Mehmon sifatida offline ishlash (boshlangʻich paket bilan), 3 til, yorugʻ va qorongʻi tema, 4 ta tab. Mavzu testlari, biletlar, marafon, B va A1 imtihon simulyatori, xatolar, saqlanganlar, 5 daqiqalik mashq. Takrorlash (SRS), mavzuni oʻzlashtirish darajasi, adaptiv tanlov, 14 kunlik reja va tushuntirilgan tavsiyalar. Taxminiy tayyorgarlik bahosi. Bepul asosiy statistika. Yoʻl belgilari va 3 yozuvda offline qidiruv. Har bir variant uchun tekshirilgan izoh va qoida havolasi. SMS orqali akkaunt va sinxronlash (Phase 5). Manbaga tayangan AI Mentor (Phase 6). Django Admin orqali kontent boshqaruvi.

## 6. Phase 1 amalga oshirish roʻyxati (ruxsat berilgandan keyin)
- [ ] Yangi branch ochiladi, Flutter loyihasi yaratiladi, application ID qoʻyiladi (O-07), flavour'lar: dev / staging / prod.
- [ ] Riverpod, GoRouter, Drift, Dio va secure storage ulanadi. Feature-first tuzilma quriladi.
- [ ] uz-Latn, uz-Cyrl va ru lokalizatsiyasi, tilni ilova ichida almashtirish.
- [ ] Dizayn tokenlari (DESIGN_SYSTEM), yorugʻ va qorongʻi tema, Inter shrifti.
- [ ] Komponentlar: tugmalar, variant plitkasi, kartalar, chip'lar, progress halqasi va chizigʻi, pastki navigatsiya.
- [ ] 4 ta tabli asosiy oyna. Dev ekranlarida aniq "DEV" yoki "Tez kunda" belgisi. Original vaqtinchalik rasmlar.
- [ ] Dev uchun synthetic boshlangʻich paket va imzo tekshiruvi skeleti. Production uchun haqiqiy paket kontent tasdiqlangandan keyin qoʻshiladi.
- [ ] Django + DRF, PostgreSQL, Redis, dev/staging/production sozlamalari, Docker Compose, health endpoint'lar, structlog, `.env.example`.
- [ ] CI: flutter analyze, flutter test, ruff, pytest, gitleaks, osv-scanner/pip-audit, debug APK artefakti, SHA bilan pin qilingan action'lar, minimal ruxsatlar. Faqat Linux runner'lar.
- [ ] Golden skrinshotlar (yorugʻ/qorongʻi, 1.0 va 1.3 matn oʻlchami) va dizayn bilan solishtirish (D-DS-7).
- [ ] PROGRESS, CHANGELOG, BUDGET yangilanadi. Testlarning haqiqiy natijalari hisobotda keltiriladi.
