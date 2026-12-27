import Foundation

/// Complete Umrah step-by-step workflow, duas, checklists, Madhhab notes,
/// Ihram restrictions, and FAQs sourced faithfully from hajjumrahplanner.com/umrah-guide/.
enum UmrahGuideContent {

    static let duaYemeniCorner = DuaItem(
        id: "dua_yemeni_corner",
        title: "Between Rukn al-Yamani & Hajar al-Aswad",
        contextNote: "Touch the Yemeni Corner with your right hand if within reach (do not kiss or gesture from afar). Recite until the Black Stone:",
        arabic: "رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ ❁",
        transliteration: "Rabbanā ātinā fī d-dunyā ḥasanatan wa-fī l-ākhirati ḥasanatan wa-qinā ʿadhāba n-nār.",
        translation: "Our Lord, give us in this world [that which is] good and in the Hereafter [that which is] good and protect us from the punishment of the Fire.",
        source: "Surah al-Baqarah, 2:201"
    )

    static let duaIstilamStart = DuaItem(
        id: "dua_istilam_start",
        title: "Istilam at Hajar al-Aswad (Black Stone)",
        contextNote: "Face the Black Stone, raise hands to earlobes with palms facing it (symbolic istilam from afar is safest), and say:",
        arabic: "بِسْمِ اللَّهِ وَاللَّهُ أَكْبَرُ ❁ اللَّهُمَّ إِيمَانًا بِكَ وَتَصْدِيقًا بِكِتَابِكَ وَوَفَاءً بِعَهْدِكَ وَاتِّبَاعًا لِسُنَّةِ نَبِيِّكَ ❁",
        transliteration: "Bismi Llāhi wa-Llāhu akbaru, Allāhumma īmānan bika wa-taṣdīqan bi-kitābika wa-wafā’an bi-ʿahdika wa-ttibāʿan li-sunnati nabiyyik.",
        translation: "In the name of Allah, Allah is the Greatest. O Allah, out of faith in You, conviction in Your book, in fulfilment of Your covenant and in following the sunnah of Your Prophet ﷺ.",
        source: "Dua of Ali رضي الله عنه"
    )

    static let duaIstilamRoundEnd = DuaItem(
        id: "dua_istilam_end",
        title: "End of Circuit — Istilam",
        contextNote: "When level with the Black Stone (green light line), salute with palms facing it and say:",
        arabic: "بِسْمِ اللَّهِ وَاللَّهُ أَكْبَرُ ❁",
        transliteration: "Bismi Llāhi wa-Llāhu akbar.",
        translation: "In the name of Allah, Allah is the Greatest.",
        repeatHint: "Perform istilam 8 times in total during Tawaf (start + end of each of the 7 circuits)."
    )

    static let duaSafaMarwaList: [DuaItem] = [
        DuaItem(
            id: "dua_safa_takbir",
            title: "Takbir & Tahmid at Safa / Marwa",
            contextNote: "Face the Kaaba, raise hands to shoulders (not earlobes), and recite 3 times with personal duas in between:",
            arabic: "اللَّهُ أَكْبَرُ ❁ اللَّهُ أَكْبَرُ ❁ اللَّهُ أَكْبَرُ ❁ وَلِلَّهِ الْحَمْدُ ❁",
            transliteration: "Allāhu akbaru, Allāhu akbaru, Allāhu akbaru, wa-li-Llāhi l-ḥamd.",
            translation: "Allah is the Greatest, Allah is the Greatest, Allah is the Greatest, and to Allah belongs all praise.",
            repeatHint: "Recite this full set 3 times, making personal dua after the 1st and 2nd recitations."
        ),
        DuaItem(
            id: "dua_safa_tahlil",
            title: "Tahlil at Safa / Marwa",
            arabic: "لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ ❁ لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ ❁ يُحْيِي وَيُمِيتُ ❁ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ ❁",
            transliteration: "Lā ilāha illā Llāhu waḥdahu lā sharīka lahu, lahu l-mulku wa-lahu l-ḥamdu, yuḥyī wa-yumītu, wa-huwa ʿalā kulli shay’in Qadīr.",
            translation: "There is no god except Allah, alone without a partner. To Him belongs the Dominion, and to Him belongs all praise. He gives life and death, and He has power over everything."
        ),
        DuaItem(
            id: "dua_safa_victory",
            title: "Praise of Allah's Promise",
            arabic: "لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ ❁ أَنْجَزَ وَعْدَهُ وَنَصَرَ عَبْدَهُ وَهَزَمَ الْأَحْزَابَ وَحْدَهُ ❁",
            transliteration: "Lā ilāha illā Llāhu waḥdahu, anjaza waʿdahu wa-naṣara ʿabdahu wa-hazama l-aḥzāba waḥdah.",
            translation: "There is no god except Allah alone. He fulfilled His promise, supported His servant and defeated the Confederates alone.",
            source: "Sahih Muslim 1218a"
        )
    ]

    static let steps: [UmrahStep] = [
        // STEP 1
        UmrahStep(
            id: "step_prepare",
            stepNumber: 1,
            phase: .ihram,
            title: "Preparation & Personal Hygiene",
            shortTitle: "Prepare & Ghusl",
            summary: "Attend to grooming, perform ghusl, and know your Miqat before entering Ihram.",
            checklist: [
                ChecklistItem(id: "prep_restrictions", text: "Review the restrictions of Ihram", subtitle: "No perfume, cutting nails/hair, or stitched clothes for men once in Ihram"),
                ChecklistItem(id: "prep_miqat", text: "Know which Miqat you will pass and when", subtitle: "Make intention & Talbiyah before crossing it (including on flights)"),
                ChecklistItem(id: "prep_hygiene", text: "Clip nails & attend to personal grooming", subtitle: "Remove unwanted underarm and pubic hair before Ihram"),
                ChecklistItem(id: "prep_ghusl", text: "Perform Ghusl (ritual bath)", subtitle: "Highly emphasised sunnah; wudu suffices if ghusl is not possible"),
                ChecklistItem(id: "prep_meeting", text: "Pack a shoe drawstring bag & agree a meeting point", subtitle: "Silence phone notifications before entering the mosque")
            ],
            guidanceNotes: [
                "Before entering Ihram, men may apply attar or perfume to their heads and beards, taking care to keep it off the Ihram garments.",
                "If travelling via Jeddah, put on Ihram garments at home, at the airport, or well before the plane crosses the Miqat.",
                "If travelling from Madinah, your Miqat is Dhul Hulayfah (Abyar Ali). On the Haramain train, make intention and recite Talbiyah before departure as the train crosses the Miqat soon after leaving.",
                "If already staying in Makkah and performing another Umrah, exit the Haram boundary (e.g., Masjid Aisha in al-Tan'im) to enter Ihram."
            ]
        ),

        // STEP 2
        UmrahStep(
            id: "step_ihram_garments",
            stepNumber: 2,
            phase: .ihram,
            title: "Ihram Garments & Salah al-Ihram",
            shortTitle: "Ihram & 2 Rak'ahs",
            summary: "Change into Ihram garments and pray two rak'ahs of sunnah salah before entering Ihram.",
            checklist: [
                ChecklistItem(id: "ihram_wear", text: "Put on Ihram garments", subtitle: "Putting on the cloths alone does not yet activate Ihram restrictions"),
                ChecklistItem(id: "ihram_salah", text: "Pray 2 rak'ahs of Salah al-Ihram (nafl)", subtitle: "Recite Surah al-Kafirun (109) in 1st & Surah al-Ikhlas (112) in 2nd"),
                ChecklistItem(id: "ihram_dua", text: "Make personal dua after the prayer", subtitle: "Skip the 2 rak'ahs during disliked prayer times (after Fajr or Asr)")
            ],
            guidanceNotes: [
                "Men: Two clean unstitched cloths (Izar around the waist, Rida over both shoulders). Remove underwear, socks, and any head covering before entering Ihram.",
                "Men's sandals: Must not cover the heel and ankle. In the Hanafi school, the raised bone on the top middle of the foot (where shoes lace) must also remain uncovered.",
                "Women: Wear usual modest clothing and a head covering of any colour; socks are allowed. Keep face-covering fabric away from the skin.",
                "Menstruating women: Enter Ihram as usual by making intention and reciting Talbiyah, leave out the 2 rak'ahs, and wait until menstruation ends and ghusl is performed before Tawaf."
            ],
            madhhabNote: { madhhab, gender in
                if gender == .women {
                    if madhhab == .hanafi {
                        return "Hanafi: Gloves are permitted for women in Ihram. Keep any face veil away from the skin."
                    } else {
                        return "\(madhhab.displayName): Women should not wear gloves while in Ihram."
                    }
                } else {
                    if madhhab == .hanafi {
                        return "Hanafi: Keep the heel, ankle, and the raised bone on the top middle of the foot uncovered."
                    } else {
                        return "\(madhhab.displayName): Keep heels and ankles uncovered; men may cover their heads during Salah al-Ihram since Ihram hasn't begun yet."
                    }
                }
            }
        ),

        // STEP 3
        UmrahStep(
            id: "step_niyyah_talbiyah",
            stepNumber: 3,
            phase: .ihram,
            title: "Niyyah & Talbiyah (at the Miqat)",
            shortTitle: "Niyyah & Talbiyah",
            summary: "Make your intention for Umrah before crossing the Miqat and recite the Talbiyah.",
            duas: [
                DuaItem(
                    id: "dua_niyyah_short",
                    title: "Niyyah (Intention) — Short Form",
                    contextNote: "Intention is made in the heart; expressing it verbally with any of these forms is recommended:",
                    arabic: "لَبَّيْكَ اللَّهُمَّ عُمْرَةً ❁",
                    transliteration: "Labbayka Llāhumma ʿumrah.",
                    translation: "O Allah, here I am to perform Umrah."
                ),
                DuaItem(
                    id: "dua_niyyah_full",
                    title: "Niyyah — Seeking Ease & Acceptance",
                    arabic: "اللَّهُمَّ إِنِّي أُرِيدُ الْعُمْرَةَ فَيَسِّرْهَا لِي وَتَقَبَّلْهَا مِنِّي ❁",
                    transliteration: "Allāhumma innī urīdu l-ʿumrata fa-yassirhā lī wa-taqabbalhā minnī.",
                    translation: "O Allah, I intend to perform Umrah, so make it easy for me and accept it from me."
                ),
                DuaItem(
                    id: "dua_talbiyah",
                    title: "The Talbiyah",
                    contextNote: "Pause briefly at the four ❁ marks. Men recite aloud without disturbing others; women recite quietly.",
                    arabic: "لَبَّيْكَ اللَّهُمَّ لَبَّيْكَ ❁ لَبَّيْكَ لَا شَرِيكَ لَكَ لَبَّيْكَ ❁ إِنَّ الْحَمْدَ وَالنِّعْمَةَ لَكَ وَالْمُلْكَ ❁ لَا شَرِيكَ لَكَ ❁",
                    transliteration: "Labbayka Llāhumma labbayka, labbayka lā sharīka laka labbayka, inna l-ḥamda wa-n-niʿmata laka wa-l-mulka, lā sharīka lak.",
                    translation: "At Your service, Allah, at Your service. At Your service, You have no partner, at Your service. Truly all praise, favour and sovereignty are Yours. You have no partner.",
                    repeatHint: "Send salawat upon the Prophet ﷺ and make dua afterwards. Continue reciting along your journey."
                )
            ],
            checklist: [
                ChecklistItem(id: "miqat_niyyah", text: "Make intention (Niyyah) for Umrah before the Miqat"),
                ChecklistItem(id: "miqat_talbiyah", text: "Recite the Talbiyah at least once"),
                ChecklistItem(id: "miqat_muhrim", text: "You are now in Ihram (Muhrim)", subtitle: "Avoid all Ihram restrictions until after Halq or Taqsir")
            ],
            guidanceNotes: [
                "You can also say the brief intention: اللَّهُمَّ إِنِّي أُرِيدُ الْعُمْرَةَ (Allāhumma innī urīdu l-ʿumrah — O Allah, I intend to perform Umrah).",
                "If you accidentally break an Ihram restriction (such as perfume), stop and wash it off immediately.",
                "You may rest, eat, or shower at your Makkah hotel before Tawaf — just avoid scented soap or shampoo while in Ihram."
            ],
            madhhabNote: { madhhab, _ in
                switch madhhab {
                case .hanafi:
                    return "Hanafi: Ihram begins with intention + Talbiyah (or qualifying dhikr). Continue Talbiyah until your first Istilam at Tawaf."
                case .maliki:
                    return "Maliki: Ihram restrictions apply upon intention; Talbiyah is wajib. Stop Talbiyah at the Haram boundary (or on seeing the Kaaba if from al-Tan'im)."
                case .shafii, .hanbali:
                    return "\(madhhab.displayName): Ihram restrictions apply upon intention; Talbiyah is sunnah. Stop Talbiyah at the start of Tawaf."
                }
            }
        ),

        // STEP 4
        UmrahStep(
            id: "step_entering_makkah",
            stepNumber: 4,
            phase: .entering,
            title: "Entering Makkah & the Haram",
            shortTitle: "Entering Makkah",
            summary: "Enter the sacred Haram of Makkah with humility, dhikr, salawat, and the recommended dua.",
            duas: [
                DuaItem(
                    id: "dua_haram",
                    title: "Dua Upon Entering the Haram",
                    arabic: "اللَّهُمَّ هَذَا حَرَمُكَ وَأَمْنُكَ فَحَرِّمْنِي عَلَى النَّارِ ❁ وَآمِنِّي مِنْ عَذَابِكَ يَوْمَ تَبْعَثُ عِبَادَكَ ❁ وَاجْعَلْنِي مِنْ أَوْلِيَائِكَ وَأَهْلِ طَاعَتِكَ ❁",
                    transliteration: "Allāhumma hādhā ḥaramuka wa-amnuka fa-ḥarrimnī ʿalā n-nāri, wa-āminnī min ʿadhābika yawma tabʿathu ʿibādaka, wa-jʿalnī min awliyā’ika wa-ahli ṭāʿatik.",
                    translation: "O Allah, this is Your sanctuary and security, so make me unlawful to the hellfire, make me safe from Your punishment on the day You resurrect Your servants, and make me one of Your friends and one of the people who obey You."
                )
            ],
            checklist: [
                ChecklistItem(id: "haram_dua", text: "Recite the Dua of Entering the Haram & send salawat"),
                ChecklistItem(id: "haram_sanctity", text: "Observe the sanctity of the Haram", subtitle: "Do not cut vegetation, harm/scare birds or animals, or argue"),
                ChecklistItem(id: "haram_ready", text: "Rest if needed & make fresh wudu before heading to Masjid al-Haram", subtitle: "Keep only essentials and carry your shoe bag")
            ],
            guidanceNotes: [
                "Within the Haram boundary it is forbidden to cut/damage vegetation, harm or scare wild animals (including pigeons), carry weapons, or fight.",
                "If tired from travel, you may eat, sleep, or shower (using unscented products only) at your accommodation before going to Masjid al-Haram."
            ]
        ),

        // STEP 5
        UmrahStep(
            id: "step_entering_masjid",
            stepNumber: 5,
            phase: .entering,
            title: "Entering Masjid al-Haram",
            shortTitle: "Masjid al-Haram",
            summary: "Step in with your right foot (via Bab al-Salam if accessible) and recite the mosque entry duas.",
            duas: [
                DuaItem(
                    id: "dua_enter_masjid_1",
                    title: "Dua for Entering the Mosque",
                    contextNote: "Enter with your right foot and recite either or both duas:",
                    arabic: "بِسْمِ اللَّهِ ❁ اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ ❁ اللَّهُمَّ اغْفِرْ لِي وَافْتَحْ لِي أَبْوَابَ رَحْمَتِكَ ❁",
                    transliteration: "Bismi Llāhi, Allāhumma ṣalli ʿalā Muḥammadin, Allāhumma ghfir lī wa-ftaḥ lī abwāba raḥmatik.",
                    translation: "In the name of Allah. O Allah, send prayers upon Muhammad ﷺ. O Allah, forgive me and open for me the doors of Your Mercy."
                ),
                DuaItem(
                    id: "dua_enter_masjid_2",
                    title: "Seeking Protection Upon Entry",
                    arabic: "أَعُوذُ بِاللَّهِ الْعَظِيمِ وَبِوَجْهِهِ الْكَرِيمِ وَسُلْطَانِهِ الْقَدِيمِ مِنَ الشَّيْطَانِ الرَّجِيمِ ❁",
                    transliteration: "Aʿūdhu bi-Llāhi l-ʿAẓīmi wa-bi-wajhihi l-karīmi wa-sulṭānihi l-qadīmi mina sh-shayṭāni r-rajīm.",
                    translation: "I seek protection in Allah the Tremendous, His Noble Countenance, and His pre-eternal Sovereign Might from Shaytan the rejected."
                )
            ],
            checklist: [
                ChecklistItem(id: "masjid_right_foot", text: "Step into Masjid al-Haram with your right foot"),
                ChecklistItem(id: "masjid_duas", text: "Recite the entering-mosque dua(s)"),
                ChecklistItem(id: "masjid_tahiyyah", text: "Proceed straight toward the Mataf", subtitle: "Skip Tahiyyat al-Masjid when going directly to Tawaf — Tawaf is the greeting of Masjid al-Haram")
            ],
            guidanceNotes: [
                "Entering via Bab al-Salam is sunnah, though mosque staff may direct Umrah pilgrims to designated gates — follow their signs calmly.",
                "If you are NOT performing Tawaf straight away, you may pray two rak'ahs of Tahiyyat al-Masjid."
            ]
        ),

        // STEP 6
        UmrahStep(
            id: "step_first_sight",
            stepNumber: 6,
            phase: .entering,
            title: "First Sight of the Kaaba",
            shortTitle: "Sight of Kaaba",
            summary: "Step aside safely, raise your hands in humility, send salawat, and make heartfelt dua.",
            duas: [
                DuaItem(
                    id: "dua_sight_takbir",
                    title: "Takbir & Tahlil (Recite 3 Times)",
                    arabic: "اللَّهُ أَكْبَرُ ❁ اللَّهُ أَكْبَرُ ❁ لَا إِلَهَ إِلَّا اللَّهُ ❁",
                    transliteration: "Allāhu akbaru, Allāhu akbaru, lā ilāha illā Llāh.",
                    translation: "Allah is the Greatest. Allah is the Greatest. There is no god except Allah.",
                    repeatHint: "Repeat 3 times"
                ),
                DuaItem(
                    id: "dua_sight_honour",
                    title: "Sunnah Dua for the Sacred House",
                    arabic: "اللَّهُمَّ زِدْ هَذَا الْبَيْتَ تَشْرِيفًا وَتَعْظِيمًا وَتَكْرِيمًا وَمَهَابَةً ❁ وَزِدْ مَنْ شَرَّفَهُ وَكَرَّمَهُ مِمَّنْ حَجَّهُ أَوْ اعْتَمَرَهُ تَشْرِيفًا وَتَكْرِيمًا وَتَعْظِيمًا وَبِرًّا ❁",
                    transliteration: "Allāhumma zid hādhā l-bayta tashrīfan wa-taʿẓīman wa-takrīman wa-mahābatan, wa-zid man sharrafahu wa-karramahu mimman ḥajjahu awi ʿtamarahu tashrīfan wa-takrīman wa-taʿẓīman wa-birrā.",
                    translation: "O Allah, increase this House in honour, esteem, respect and reverence. And increase those who honour and respect it, of those who perform Hajj or Umrah, in honour, respect, esteem and piety."
                ),
                DuaItem(
                    id: "dua_sight_salam",
                    title: "Dua of Peace",
                    arabic: "اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ ❁ حَيِّنَا رَبَّنَا بِالسَّلَامِ ❁",
                    transliteration: "Allāhumma anta s-Salāmu wa-minka s-salāmu, ḥayyinā Rabbanā bi-s-salām.",
                    translation: "O Allah, You are Peace and from You is peace. Make us live, Lord, in peace."
                )
            ],
            checklist: [
                ChecklistItem(id: "sight_step_aside", text: "Stand clear of moving pilgrims", subtitle: "Do not obstruct the flow into the Mataf"),
                ChecklistItem(id: "sight_duas", text: "Recite the Takbir (3x) and Sunnah duas"),
                ChecklistItem(id: "sight_personal", text: "Send salawat & make personal dua for yourself and loved ones", subtitle: "Ask Allah for forgiveness, acceptance, and to make you among those whose duas are accepted")
            ],
            guidanceNotes: [
                "Umar ibn al-Khattab رضي الله عنه said: \"Dua is suspended between heaven and earth and none of it is taken up until you send prayers upon your Prophet ﷺ.\" (Jami al-Tirmidhi 486)."
            ]
        ),

        // STEP 7
        UmrahStep(
            id: "step_tawaf_prep",
            stepNumber: 7,
            phase: .tawaf,
            title: "Prepare & Begin Tawaf",
            shortTitle: "Start Tawaf",
            summary: "Confirm wudu, align with the Black Stone (green light line), make Tawaf niyyah, and perform the 1st Istilam.",
            duas: [
                DuaItem(
                    id: "dua_tawaf_niyyah",
                    title: "Tawaf Intention (Niyyah)",
                    contextNote: "Intention is in the heart; verbalising it is optional:",
                    arabic: "اللَّهُمَّ إِنِّي أُرِيدُ طَوَافَ بَيْتِكَ الْحَرَامِ فَيَسِّرْهُ لِي وَتَقَبَّلْهُ مِنِّي ❁",
                    transliteration: "Allāhumma innī urīdu ṭawāfa baytika l-ḥarāmi fa-yassirhu lī wa-taqabbalhu minnī.",
                    translation: "O Allah, I intend to perform tawaf of Your Sacred House, so make it easy for me and accept it from me."
                ),
                duaIstilamStart
            ],
            checklist: [
                ChecklistItem(id: "tprep_wudu", text: "Confirm you have Wudu", subtitle: "Maintain wudu throughout all 7 circuits"),
                ChecklistItem(id: "tprep_idtiba", text: "Men: Perform Idtiba (uncover right shoulder)", subtitle: "Pass upper cloth under right arm and drape both ends over left shoulder"),
                ChecklistItem(id: "tprep_stop_talbiyah", text: "Stop reciting the Talbiyah", subtitle: "Stop as you greet the Black Stone to begin Tawaf"),
                ChecklistItem(id: "tprep_align", text: "Align with Hajar al-Aswad (green light on opposite wall)", subtitle: "You may start from anywhere in the Mataf on this line"),
                ChecklistItem(id: "tprep_istilam", text: "Perform your 1st Istilam & turn right (Kaaba on your left)", subtitle: "Walk anti-clockwise around the outside of the Hatim (Hijr Ismail)")
            ],
            guidanceNotes: [
                "Avoid pushing to kiss the Black Stone; symbolic istilam from afar (facing it, palms raised to earlobes) is safe and fully sunnah.",
                "Never walk inside the Hatim (semi-circular wall beside the Kaaba); doing so invalidates that circuit."
            ],
            madhhabNote: { madhhab, gender in
                switch madhhab {
                case .maliki:
                    if gender == .men {
                        return "Maliki: Keep both shoulders covered during Tawaf (no Idtiba), though Raml in rounds 1–3 remains sunnah. Wudu is a condition of validity."
                    } else {
                        return "Maliki: Wudu is a condition of validity for Tawaf; consecutive circuits are required unless excused."
                    }
                case .shafii:
                    return "Shafi'i: Wudu is a condition of validity. Certain direct skin contact with a non-mahram breaks wudu (contact through clothing or uncertain contact in crowds does not)."
                case .hanbali:
                    return "Hanbali: Wudu is a condition of validity; if wudu breaks, Tawaf must be restarted after renewing wudu."
                case .hanafi:
                    return "Hanafi: First 4 circuits are fard, all 7 are wajib. Wudu is wajib; if wudu breaks, renew and resume where you stopped."
                }
            }
        ),

        // STEP 8
        UmrahStep(
            id: "step_tawaf_circuits",
            stepNumber: 8,
            phase: .tawaf,
            title: "Tawaf al-Umrah (7 Circuits)",
            shortTitle: "Tawaf (7 Rounds)",
            summary: "Walk 7 anti-clockwise circuits keeping the Kaaba on your left. Calibrate the Yemeni Corner on Round 1.",
            stepType: .tawafCounter,
            duas: [
                duaYemeniCorner,
                duaIstilamRoundEnd
            ],
            checklist: [
                ChecklistItem(id: "tawaf_hatim", text: "Walk outside the Hatim (Hijr Ismail) on every circuit"),
                ChecklistItem(id: "tawaf_yemeni_cal", text: "On Round 1, mark the Yemeni Corner for alerts on Rounds 2–7", subtitle: "Tap \"Mark Yemeni Corner\" when passing Rukn al-Yamani"),
                ChecklistItem(id: "tawaf_all7", text: "Complete all 7 circuits & final 8th Istilam at Hajar al-Aswad"),
                ChecklistItem(id: "tawaf_cover", text: "Men: Cover your right shoulder again after finishing Round 7")
            ],
            guidanceNotes: [
                "No fixed dua is prescribed per round: recite Qur'an, dhikr, salawat, and speak to Allah in your own words. Between Rukn al-Yamani and Hajar al-Aswad, recite Rabbana atina (2:201).",
                "Raml (brisk short steps for men): Sunnah during circuits 1–3 if there is space; walk normally on circuits 4–7. Women walk normally throughout.",
                "Congregational Salah: Pause, note your spot and round count, cover both shoulders (men), pray, then resume from where you stopped.",
                "Lost Count?: Check with a companion; otherwise take the lower number you are certain of (e.g., unsure between 3 or 4 → count 3 and do 4 more)."
            ],
            madhhabNote: { madhhab, _ in
                switch madhhab {
                case .hanafi, .shafii:
                    return "\(madhhab.displayName): If wudu breaks mid-Tawaf, note your spot, renew wudu, and resume from where you stopped."
                case .maliki, .hanbali:
                    return "\(madhhab.displayName): If wudu breaks during Tawaf, renew wudu and restart Tawaf from Circuit 1."
                }
            }
        ),

        // STEP 9
        UmrahStep(
            id: "step_salah_zamzam",
            stepNumber: 9,
            phase: .tawaf,
            title: "Two Rak'ahs, Zamzam & Multazam",
            shortTitle: "Salah & Zamzam",
            summary: "Cover both shoulders, pray 2 rak'ahs near Maqam Ibrahim, drink Zamzam, and make dua.",
            duas: [
                DuaItem(
                    id: "dua_maqam_ibrahim",
                    title: "Walking Toward Maqam Ibrahim",
                    contextNote: "Recite aloud as you walk to a clear spot with Maqam Ibrahim between you and the Kaaba (or anywhere in Masjid al-Haram):",
                    arabic: "وَاتَّخِذُوا مِنْ مَقَامِ إِبْرَاهِيمَ مُصَلًّى ❁",
                    transliteration: "Wa-ttakhidhū min maqāmi Ibrāhīma muṣallā.",
                    translation: "And take, [O believers], from the standing place of Abraham a place of prayer.",
                    source: "Surah al-Baqarah, 2:125"
                ),
                DuaItem(
                    id: "dua_zamzam",
                    title: "Dua After Drinking Zamzam",
                    contextNote: "Stand facing the Kaaba, make a heartfelt intention, say Bismillah, drink in 3 breaths, say Alhamdulillah, then recite:",
                    arabic: "اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا ❁ وَرِزْقًا وَاسِعًا ❁ وَعَمَلًا مُتَقَبَّلًا ❁ وَشِفَاءً مِنْ كُلِّ دَاءٍ ❁",
                    transliteration: "Allāhumma innī asʾaluka ʿilman nāfiʿan, wa-rizqan wāsiʿan, wa-ʿamalan mutaqabbalan, wa-shifā’an min kulli dā’.",
                    translation: "O Allah, I ask You for knowledge that is beneficial, provision that is abundant, accepted deeds, and a cure for every illness.",
                    source: "The Prophet ﷺ said: \"The water of Zamzam is for whatever purpose it is drunk for.\" (Ibn Majah 3062)"
                )
            ],
            checklist: [
                ChecklistItem(id: "post_cover", text: "Men: Ensure both shoulders are covered before praying"),
                ChecklistItem(id: "post_salah", text: "Pray 2 rak'ahs of Salah al-Tawaf", subtitle: "Sunnah to recite Surah al-Kafirun (109) & Surah al-Ikhlas (112), then make dua"),
                ChecklistItem(id: "post_zamzam", text: "Drink your fill of Zamzam water & recite the dua", subtitle: "You may also wipe Zamzam on your face and body"),
                ChecklistItem(id: "post_multazam", text: "Optional: Face the Multazam (between Black Stone & Kaaba door) and make dua"),
                ChecklistItem(id: "post_9th_istilam", text: "Sunnah: Perform a 9th final Istilam facing Hajar al-Aswad before Sa'i", subtitle: "Can be done from anywhere in the mosque; optional if difficult")
            ],
            guidanceNotes: [
                "Move well clear of pilgrims performing Tawaf before praying; if behind Maqam Ibrahim is crowded, pray anywhere in Masjid al-Haram.",
                "You may take a short rest before Sa'i (about 2.8 km total). Wudu is preferable for Sa'i, though not strictly required."
            ],
            madhhabNote: { madhhab, _ in
                switch madhhab {
                case .hanafi:
                    return "Hanafi: The 2 rak'ahs are wajib. If you finished Tawaf after Fajr, wait until after sunrise; if after Asr, pray them after Maghrib."
                case .maliki:
                    return "Maliki: Wait after Fajr/Asr disliked times before praying the 2 rak'ahs. Avoid a long unnecessary delay before starting Sa'i."
                case .shafii, .hanbali:
                    return "\(madhhab.displayName): The 2 rak'ahs are sunnah and may be prayed immediately after Tawaf, even after Fajr or Asr."
                }
            }
        ),

        // STEP 10
        UmrahStep(
            id: "step_sai_prep",
            stepNumber: 10,
            phase: .sai,
            title: "Proceed to Safa & Opening Dua",
            shortTitle: "Start at Safa",
            summary: "Walk toward the hill of Safa, recite the opening ayah once, face the Kaaba, and recite the Safa duas 3 times.",
            duas: [
                DuaItem(
                    id: "dua_safa_approach",
                    title: "Approaching Safa (Recite Once Only)",
                    contextNote: "Recite only once before Sa'i begins, not at the start of every lap:",
                    arabic: "إِنَّ الصَّفَا وَالْمَرْوَةَ مِنْ شَعَائِرِ اللَّهِ ❁",
                    transliteration: "Inna ṣ-Ṣafā wa-l-Marwata min shaʿā’iri Llāh.",
                    translation: "Indeed, as-Safa and al-Marwah are among the symbols of Allah.",
                    source: "Surah al-Baqarah, 2:158"
                ),
                DuaItem(
                    id: "dua_safa_begin",
                    title: "Then Say (Once Only)",
                    arabic: "أَبْدَأُ بِمَا بَدَأَ اللَّهُ بِهِ ❁",
                    transliteration: "Abda’u bi-mā bada’a Llāhu bih.",
                    translation: "I begin with that which Allah has begun with."
                )
            ] + duaSafaMarwaList,
            checklist: [
                ChecklistItem(id: "sprep_approach", text: "Follow signs to Safa & recite Surah al-Baqarah 2:158 once"),
                ChecklistItem(id: "sprep_face", text: "At Safa, face the Kaaba and raise hands to shoulders", subtitle: "Do not raise hands to earlobes as in Istilam"),
                ChecklistItem(id: "sprep_3x", text: "Recite the Safa dhikr 3 times, making personal dua in between")
            ],
            guidanceNotes: [
                "Sa'i covers ~2.8 km across 7 laps: Safa → Marwa is Lap 1, Marwa → Safa is Lap 2, finishing at Marwa on Lap 7.",
                "Wheelchairs and electric carts are available for those who need them."
            ],
            madhhabNote: { madhhab, _ in
                if madhhab == .hanafi {
                    return "Hanafi: Sa'i is wajib — begin at Safa, finish at Marwa, and cover the full distance on foot if able."
                } else {
                    return "\(madhhab.displayName): Sa'i is a rukn (integral pillar) of Umrah; all 7 laps must be completed before cutting hair."
                }
            }
        ),

        // STEP 11
        UmrahStep(
            id: "step_sai_laps",
            stepNumber: 11,
            phase: .sai,
            title: "Sa'i (7 Laps: Safa ↔ Marwa)",
            shortTitle: "Sa'i (7 Laps)",
            summary: "Walk 7 laps between Safa and Marwa. Pause at each hill to face the Kaaba and repeat the 3x dua.",
            stepType: .saiCounter,
            duas: duaSafaMarwaList,
            checklist: [
                ChecklistItem(id: "sai_green", text: "Men: Jog moderately between the Two Green Lights (Milayn al-Akhdarayn)", subtitle: "Only if space allows; women walk at a normal pace"),
                ChecklistItem(id: "sai_duas", text: "At each hill (Safa & Marwa), face Kaaba & recite the dhikr 3x with personal dua"),
                ChecklistItem(id: "sai_finish", text: "Finish Lap 7 at Marwa (no need to walk back to Safa)")
            ],
            guidanceNotes: [
                "Between the hills, there is no set dua per lap — engage in dhikr, Qur'an, salawat, and personal dua in any language.",
                "Lost Count?: Check which hill you are at! At Marwa you have completed an ODD number (1, 3, 5, 7); at Safa an EVEN number (2, 4, 6). If still unsure (e.g., 3 or 5), take the lower number (3).",
                "Wudu is recommended during Sa'i, but if you lose wudu you may continue and renew it before your next prayer."
            ]
        ),

        // STEP 12
        UmrahStep(
            id: "step_halq_completion",
            stepNumber: 12,
            phase: .completion,
            title: "Halq or Taqsir & Completion",
            shortTitle: "Hair Cut & Complete",
            summary: "Pray 2 optional rak'ahs, leave Masjid al-Haram with your left foot, and shave (Halq) or trim (Taqsir) your hair to exit Ihram.",
            duas: [
                DuaItem(
                    id: "dua_leave_masjid",
                    title: "Dua When Leaving Masjid al-Haram",
                    contextNote: "Step out with your left foot and recite:",
                    arabic: "بِسْمِ اللَّهِ وَالصَّلَاةُ وَالسَّلَامُ عَلَى رَسُولِ اللَّهِ ❁ اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ ❁",
                    transliteration: "Bismi Llāhi wa-ṣ-ṣalātu wa-s-salāmu ʿalā rasūli Llāhi, Allāhumma innī asʾaluka min faḍlik.",
                    translation: "In the name of Allah, and prayers and peace be upon the Messenger of Allah. O Allah, I ask You of Your bounty."
                )
            ],
            checklist: [
                ChecklistItem(id: "comp_nafl", text: "Recommended: Make final dua & pray 2 rak'ahs nafl in Masjid al-Haram"),
                ChecklistItem(id: "comp_leave", text: "Step out of Masjid al-Haram with your left foot & recite the leaving dua"),
                ChecklistItem(id: "comp_hair", text: "Perform Halq (shave) or Taqsir (trim hair)", subtitle: "You may visit a licensed barber nearby or cut your own hair"),
                ChecklistItem(id: "comp_exit", text: "Exit Ihram & thank Allah", subtitle: "Ihram restrictions are now lifted; may Allah accept your Umrah!")
            ],
            guidanceNotes: [
                "Men: Shaving the whole head (Halq) is more virtuous. If trimming (Taqsir), ask the barber for at least a fingertip's length (~2 cm / first finger crease) all over the head to satisfy all four schools.",
                "Men with very short hair: Under Hanafi rulings, if hair is too short to trim by a fingertip's length, have the head shaved.",
                "Women: Shorten hair only (never shave). In private, gather hair and trim slightly more than a fingertip's length from the ends (divide layered hair into sections).",
                "Licensed barbers are located in the shopping centres and hotels around Masjid al-Haram (especially near Marwa)."
            ],
            madhhabNote: { madhhab, gender in
                if gender == .women {
                    if madhhab == .hanafi {
                        return "Hanafi (Women): Trim at least a fingertip's length from at least a quarter of the head. If all hair is shorter than a fingertip's length, you are exempt and leave Ihram upon finishing Sa'i."
                    } else {
                        return "\(madhhab.displayName) (Women): Trim a fingertip's length from the ends of your hair."
                    }
                } else {
                    switch madhhab {
                    case .hanafi:
                        return "Hanafi (Men): Wajib. Shaving (Halq) is best; Taqsir minimum is a fingertip's length from at least 1/4 of the head (all over is safest)."
                    case .maliki, .hanbali:
                        return "\(madhhab.displayName) (Men): Wajib. Shaving is best; Taqsir must shorten hair across the whole head."
                    case .shafii:
                        return "Shafi'i (Men): Rukn. Shaving is best; minimum Taqsir is shortening at least three hairs (all over is recommended)."
                    }
                }
            }
        )
    ]

    static let ihramRestrictions: [(title: String, detail: String)] = [
        ("No perfume or scented products", "Avoid attar, scented soap, shampoo, lotion, or scented tissues on body or Ihram."),
        ("No cutting hair or nails", "Do not shave, trim, pluck hair, or clip fingernails/toenails until Halq or Taqsir."),
        ("Men: No stitched garments or head covering", "No underwear, shirts, trousers, hats, or socks; sandals must leave heel & ankle uncovered."),
        ("Women: Keep face uncovered", "Wear modest clothing and hijab; if covering the face, keep cloth off the skin."),
        ("No hunting or harming Haram wildlife", "Do not harm animals, scare birds/pigeons, or cut plants/trees within the Haram."),
        ("No marital intimacy or bad conduct", "Avoid foul language, arguing, fighting, and marital relations (Surah al-Baqarah 2:197).")
    ]

    static let quickFaqs: [(question: String, answer: String)] = [
        ("What if congregational Salah starts during Tawaf or Sa'i?",
         "Pause, note your exact spot and completed count, cover both shoulders (men), join the prayer, then resume from where you paused."),
        ("What if I lose count during Tawaf?",
         "Ask a companion counting with you. If still unsure, take the lower number you are certain of (e.g., 3 vs 4 → count 3 and do 4 more)."),
        ("What if I lose count during Sa'i?",
         "Check which hill you are at: Marwa = ODD completed laps (1, 3, 5, 7); Safa = EVEN completed laps (2, 4, 6). Between two same-parity numbers, take the lower."),
        ("Can I use my phone during Umrah?",
         "Yes, to read duas or keep count. Silence notifications beforehand and step out of the pilgrim flow if you need to pause and read."),
        ("Can I rest between Tawaf and Sa'i?",
         "Yes, a short rest and Zamzam drink are fine. Maliki pilgrims should avoid a lengthy unnecessary delay.")
    ]
}
