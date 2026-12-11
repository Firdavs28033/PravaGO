# Phase 0 xulosasi (Product Owner uchun)

Sana: 2026-12-11. Holat: **koʻrib chiqish va tasdiqlash kutilmoqda.** Phase 1 sizning yozma ruxsatingizsiz boshlanmaydi.

## 1. Nima tayyor
- Barcha talab qilingan hujjatlar `docs/` papkasida (texnik hujjatlar ingliz tilida, bu xulosa — oʻzbekcha).
- Tasdiqlangan dizayn `docs/design/pravago-ui-reference-v1.png` sifatida saqlandi; undan ranglar, shriftlar, komponentlar va navigatsiya `DESIGN_SYSTEM.md` ga koʻchirildi. Dizayn konsepsiyasi oʻzgartirilmadi.
- **Ilova kodi yozilmadi.** Hech qanday test ishga tushirilmadi, chunki hali kod yoʻq. Faqat hujjatlardagi havolalar tekshirildi va ranglarning kontrasti hisoblandi.

## 2. MVP va keyingi funksiyalar
- **MVP (Phase 1–6):** onboarding, mehmon rejimi, mavzu testlari, biletlar, imtihon simulyatori, offline baza, xatolar ustida ishlash, 14 kunlik reja, spaced repetition, AI tushuntirish, yoʻl belgilari, statistika, tayyorgarlik bahosi, kontent boshqaruvi.
- **Keyin (Phase 7–10):** interaktiv chorrahalar, XP va reytinglar, Premium toʻlovlar, referal, avtomaktab paneli, yakuniy xavfsizlik va relizga tayyorgarlik.

## 3. Sizning qaroringiz kerak boʻlgan savollar

| # | Savol | Tavsiyamiz |
|---|---|---|
| D-01 | PRD, MVP chegarasi va bosqichlar tartibini tasdiqlaysizmi? | Ha |
| D-02 | Savollar bazasi qayerdan olinadi (rasmiy baza, avtomaktab bilan litsenziya, oʻzimiz yozamiz)? | Oʻzimiz yozamiz + hamkor avtomaktab, yuristlar tekshiruvi bilan |
| D-03 | Haqiqiy imtihon parametrlari (savollar soni, vaqt, ruxsat etilgan xatolar) — rasmiy manba | Siz rasmiy manbani berasiz; simulyator sozlanadigan boʻladi |
| D-05 | SMS/OTP provayderi | Telefon + SMS kod |
| D-06 | Server qayerda turadi (shaxsiy maʼlumotlar qonuni boʻyicha) | Shaxsiy maʼlumotlar Oʻzbekistondagi serverda; yurist tasdiqlasin |
| D-07 | Premium birinchi relizda boʻlishi shartmi? | Avval bepul MVP, Premium Phase 8 da |
| D-08 | AI provayderi va oylik AI byudjeti | Bir provayder bilan boshlaymiz, byudjet limiti bilan |
| D-09 | Minimal OS: Android 8.1, iOS 15 | Ha |
| D-10 | Web panel texnologiyasi | Kontent uchun Django Admin, avtomaktab uchun Flutter Web |
| D-11 | Yakuniy nom va savdo belgisi tekshiruvi | Store'ga chiqishdan oldin tekshirish |
| D-12 / D-M1 | Narxlar: 29 900 / 59 900 / 89 900 soʻm (1/3/6 oy) | Dizayndagidek; chegirma foizi narxdan avtomatik hisoblanadi (3 oy ≈ 33 %, dizaynda −32 %) |
| D-M2 | Google Play / App Store toʻlovlarini Oʻzbekiston yuridik shaxsi qabul qila oladimi? | Phase 8 dan oldin tekshirish shart |
| D-M3 | Bepul rejada reklama boʻladimi? | MVP da reklamasiz |

### Dizayn boʻyicha savollar (dizayn oʻzgartirilmaydi, faqat tasdiq soʻraymiz)

| # | Savol | Tavsiyamiz |
|---|---|---|
| D-DS-1 | Loyiha sozlamalarida Warning = `#F59E0B`, dizayn rasmida esa Aktsent = `#F59E0B`, Ogohlantirish = `#FBBF24`. Qaysi biri toʻgʻri? | Dizayndagidek (siz dizaynga ustuvorlik bergansiz) |
| D-DS-2 | Yashil/qizil/sariq rangli **kichik matn** oq fonda yaxshi oʻqilmaydi (WCAG AA dan past). Faqat matn uchun toʻqroq variantlar qoʻshamizmi? | Ha; tugma, ikonka, progress ranglari oʻzgarmaydi |
| D-DS-3 | Bosh sahifadagi "Yana 4–6 kun, siz tayyorsiz!" vaʼda kabi oʻqiladi. Talab boʻyicha bu taxminiy baho deb belgilanishi kerak. | Joylashuv oʻsha, matn: "Taxminiy baho…" + "imtihon kafolati emas" |
| D-DS-4 | "Rasmiy biletlar" yozuvi — litsenziyalangan rasmiy kontent boʻlmaguncha ishlatib boʻlmaydi | Hozircha faqat "Biletlar" |
| D-DS-5 | Dizayndagi mashinalar real brendlarga oʻxshaydi | Xuddi shu uslubda original 3D mashinalar chizdiramiz |
| D-DS-6 | Interaktiv chorrahalar Phase 7 da (MVP dan keyin) | Plitkada "Tez kunda" yoki MVP ga koʻchirish (vaqt qoʻshiladi) |
| D-DS-7 | Gradient va radiuslarning aniq qiymatlari rasmdan taxminan olingan | Phase 1 da skrinshotlar bilan solishtirib tasdiqlaysiz |

## 4. Asosiy xavflar va blokerlar
1. **Litsenziyalangan savollar va rasmiy YHQ matni yoʻq** — MVP uchun eng muhim yoʻl. Ungacha faqat `[SYNTHETIC]` belgili sinov maʼlumotlari ishlatiladi.
2. **Rasmiy imtihon parametrlari** tasdiqlanmagan — taxmin qilmaymiz.
3. **Shaxsiy maʼlumotlarni lokalizatsiya qilish** talabi hosting tanloviga taʼsir qiladi.
4. **Store toʻlovlari** Oʻzbekiston uchun mavjudligi tekshirilmagan.
5. **AI xarajati** — kesh, limitlar va oldindan tekshirilgan tushuntirishlar bilan nazorat qilinadi.
6. Offline kontentni root qilingan qurilmadan chiqarib olish mumkin — texnik jihatdan toʻliq toʻsib boʻlmaydi (qabul qilinadigan xavf).

## 5. Muhit (qisqacha)
- Bulutli muhitda: Python 3.13, PostgreSQL 16, Redis 7, Docker, Java 21, Gradle bor. **Flutter va Android SDK yoʻq** — Phase 1 da oʻrnatiladi.
- iOS build uchun macOS kerak (GitHub macOS runner yoki Mac).
- Sizning kompyuteringizda `~/develop/flutter` papkasi bor. Iltimos, `flutter doctor -v` natijasini yuboring.
- Kerak boʻladigan akkauntlar: Google Play Console, Apple Developer, Firebase, Sentry, SMS provayder, AI provayder.

## 6. Keyingi qadam
Siz hujjatlarni koʻrib chiqasiz va yuqoridagi savollarga javob berasiz yoki "Phase 1 ni boshla" deb yozasiz. Tasdiqlanmaguncha PR `main` ga birlashtirilmaydi.
