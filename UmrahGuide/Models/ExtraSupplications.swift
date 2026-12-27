import Foundation

enum SupplicationCategory: String, CaseIterable, Identifiable {
    case comprehensive = "Comprehensive"
    case forgiveness = "Forgiveness"
    case family = "Family"
    case protection = "Protection"
    case dhikr = "Dhikr & Salawat"

    var id: String { rawValue }
    var displayName: String { rawValue }
}

struct SupplicationEntry: Identifiable, Equatable {
    let category: SupplicationCategory
    let dua: DuaItem

    var id: String { dua.id }
}

/// Curated collection of 22 authentic Prophetic & Qur'anic supplications from
/// Fortress of the Muslim (Hisn al-Muslim) and the authentic Sunnah — ideal for
/// reciting during Tawaf, Sa'i, at Safa & Marwa, Multazam, and throughout Umrah.
enum ExtraSupplications {
    static let all: [SupplicationEntry] = [
        // --- COMPREHENSIVE (JAWAMI' AL-DU'A) ---
        SupplicationEntry(
            category: .comprehensive,
            dua: DuaItem(
                id: "sup_wellbeing",
                title: "Forgiveness & Complete Well-Being",
                arabic: "اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ، اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي دِينِي وَدُنْيَايَ وَأَهْلِي وَمَالِي، اللَّهُمَّ اسْتُرْ عَوْرَاتِي وَآمِنْ رَوْعَاتِي، وَاحْفَظْنِي مِنْ بَيْنِ يَدَيَّ وَمِنْ خَلْفِي وَعَنْ يَمِينِي وَعَنْ شِمَالِي وَمِنْ فَوْقِي، وَأَعُوذُ بِكَ أَنْ أُغْتَالَ مِنْ تَحْتِي",
                transliteration: "Allāhumma innī asʾaluka l-ʿafwa wa-l-ʿāfiyata fī d-dunyā wa-l-ākhirah. Allāhumma innī asʾaluka l-ʿafwa wa-l-ʿāfiyata fī dīnī wa-dunyāya wa-ahlī wa-mālī. Allāhumma stur ʿawrātī wa-āmin rawʿātī, wa-ḥfaẓnī min bayni yadayya wa-min khalfī wa-ʿan yamīnī wa-ʿan shimālī wa-min fawqī, wa-aʿūdhu bika an ughtāla min taḥtī.",
                translation: "O Allah, I ask You for forgiveness and well-being in this world and in the Hereafter. O Allah, I ask You for forgiveness and well-being in my religion, my worldly affairs, my family, and my wealth. O Allah, conceal my faults, calm my fears, and protect me from in front of me, behind me, my right, my left, and above me, and I seek refuge in You from being taken unaware from beneath me.",
                source: "Hisn al-Muslim · Abu Dawud 5074, Ibn Majah 3871 (Sahih)"
            )
        ),
        SupplicationEntry(
            category: .comprehensive,
            dua: DuaItem(
                id: "sup_all_good",
                title: "Asking for All Good & Refuge from All Evil",
                arabic: "اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنَ الْخَيْرِ كُلِّهِ عَاجِلِهِ وَآجِلِهِ، مَا عَلِمْتُ مِنْهُ وَمَا لَمْ أَعْلَمْ، وَأَعُوذُ بِكَ مِنَ الشَّرِّ كُلِّهِ عَاجِلِهِ وَآجِلِهِ، مَا عَلِمْتُ مِنْهُ وَمَا لَمْ أَعْلَمْ، اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ خَيْرِ مَا سَأَلَكَ عَبْدُكَ وَنَبِيُّكَ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا عَاذَ بِهِ عَبْدُكَ وَنَبِيُّكَ، اللَّهُمَّ إِنِّي أَسْأَلُكَ الْجَنَّةَ وَمَا قَرَّبَ إِلَيْهَا مِنْ قَوْلٍ أَوْ عَمَلٍ، وَأَعُوذُ بِكَ مِنَ النَّارِ وَمَا قَرَّبَ إِلَيْهَا مِنْ قَوْلٍ أَوْ عَمَلٍ، وَأَسْأَلُكَ أَنْ تَجْعَلَ كُلَّ قَضَاءٍ قَضَيْتَهُ لِي خَيْرًا",
                transliteration: "Allāhumma innī asʾaluka mina l-khayri kullihi ʿājilihi wa-ājilihi, mā ʿalimtu minhu wa-mā lam aʿlam, wa-aʿūdhu bika mina sh-sharri kullihi ʿājilihi wa-ājilihi, mā ʿalimtu minhu wa-mā lam aʿlam. Allāhumma innī asʾaluka min khayri mā saʾalaka ʿabduka wa-nabiyyuk, wa-aʿūdhu bika min sharri mā ʿādha bihi ʿabduka wa-nabiyyuk. Allāhumma innī asʾaluka l-jannata wa-mā qarraba ilayhā min qawlin aw ʿamal, wa-aʿūdhu bika mina n-nāri wa-mā qarraba ilayhā min qawlin aw ʿamal, wa-asʾaluka an tajʿala kulla qaḍāʾin qaḍaytahu lī khayrā.",
                translation: "O Allah, I ask You for all good, both immediate and delayed, what I know of it and what I do not know; and I seek refuge in You from all evil, immediate and delayed, what I know of it and what I do not know. O Allah, I ask You for the good that Your servant and Prophet asked You for, and seek refuge from the evil he sought refuge from. O Allah, I ask You for Paradise and every word or deed that brings me closer to it, and seek refuge from the Fire and every word or deed that brings me closer to it; and I ask You to make every decree You ordain for me good.",
                source: "Sunan Ibn Majah 3846, Musnad Ahmad (Sahih)"
            )
        ),
        SupplicationEntry(
            category: .comprehensive,
            dua: DuaItem(
                id: "sup_set_right_affairs",
                title: "Setting Right Religion, World & Hereafter",
                arabic: "اللَّهُمَّ أَصْلِحْ لِي دِينِي الَّذِي هُوَ عِصْمَةُ أَمْرِي، وَأَصْلِحْ لِي دُنْيَايَ الَّتِي فِيهَا مَعَاشِي، وَأَصْلِحْ لِي آخِرَتِي الَّتِي فِيهَا مَعَادِي، وَاجْعَلِ الْحَيَاةَ زِيَادَةً لِي فِي كُلِّ خَيْرٍ، وَاجْعَلِ الْمَوْتَ رَاحَةً لِي مِنْ كُلِّ شَرٍّ",
                transliteration: "Allāhumma aṣliḥ lī dīnī alladhī huwa ʿiṣmatu amrī, wa-aṣliḥ lī dunyāya allatī fīhā maʿāshī, wa-aṣliḥ lī ākhiratī allatī fīhā maʿādī, wa-jʿali l-ḥayāta ziyādatan lī fī kulli khayr, wa-jʿali l-mawta rāḥatan lī min kulli sharr.",
                translation: "O Allah, set right for me my religion, which is the safeguard of my affairs; set right for me my worldly life, in which is my livelihood; set right for me my Hereafter, to which is my return; make life for me an increase in every good, and make death a relief for me from every evil.",
                source: "Hisn al-Muslim · Sahih Muslim 2720"
            )
        ),
        SupplicationEntry(
            category: .comprehensive,
            dua: DuaItem(
                id: "sup_guidance_piety",
                title: "Guidance, Piety, Chastity & Self-Sufficiency",
                arabic: "اللَّهُمَّ إِنِّي أَسْأَلُكَ الْهُدَى وَالتُّقَى وَالْعَفَافَ وَالْغِنَى",
                transliteration: "Allāhumma innī asʾaluka l-hudā wa-t-tuqā wa-l-ʿafāfa wa-l-ghinā.",
                translation: "O Allah, I ask You for guidance, piety, chastity, and self-sufficiency.",
                source: "Hisn al-Muslim · Sahih Muslim 2721"
            )
        ),
        SupplicationEntry(
            category: .comprehensive,
            dua: DuaItem(
                id: "sup_steadfast_heart",
                title: "Steadfastness of the Heart",
                arabic: "يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلَى دِينِكَ",
                transliteration: "Yā Muqalliba l-qulūbi thabbit qalbī ʿalā dīnik.",
                translation: "O Turner of the hearts, keep my heart firm upon Your religion.",
                source: "Hisn al-Muslim · Jami al-Tirmidhi 2140 (Sahih)"
            )
        ),
        SupplicationEntry(
            category: .comprehensive,
            dua: DuaItem(
                id: "sup_aid_worship",
                title: "Help in Remembrance, Gratitude & Worship",
                arabic: "اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ",
                transliteration: "Allāhumma aʿinnī ʿalā dhikrika wa-shukrika wa-ḥusni ʿibādatik.",
                translation: "O Allah, help me to remember You, to give thanks to You, and to worship You in the best manner.",
                source: "Hisn al-Muslim · Sunan Abi Dawud 1522 (Sahih)"
            )
        ),

        // --- FORGIVENESS & MERCY ---
        SupplicationEntry(
            category: .forgiveness,
            dua: DuaItem(
                id: "sup_sayyidul_istighfar",
                title: "Sayyidul Istighfar (Master Supplication for Forgiveness)",
                arabic: "اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ لَكَ بِذَنْبِي، فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ",
                transliteration: "Allāhumma anta Rabbī lā ilāha illā ant, khalaqtanī wa-anā ʿabduk, wa-anā ʿalā ʿahdika wa-waʿdika mā staṭaʿt, aʿūdhu bika min sharri mā ṣanaʿt, abūʾu laka bi-niʿmatika ʿalayya, wa-abūʾu laka bi-dhanbī, fa-ghfir lī, fa-innahu lā yaghfiru dh-dhunūba illā ant.",
                translation: "O Allah, You are my Lord, none has the right to be worshipped except You. You created me and I am Your servant, and I abide by Your covenant and promise as best I can. I seek refuge in You from the evil of what I have done. I acknowledge Your favour upon me and I acknowledge my sin, so forgive me, for surely none forgives sins except You.",
                source: "Hisn al-Muslim · Sahih al-Bukhari 6306"
            )
        ),
        SupplicationEntry(
            category: .forgiveness,
            dua: DuaItem(
                id: "sup_pardon",
                title: "Seeking Allah's Pardon",
                arabic: "اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي",
                transliteration: "Allāhumma innaka ʿafuwwun tuḥibbu l-ʿafwa fa-ʿfu ʿannī.",
                translation: "O Allah, You are Most Forgiving and You love to pardon, so pardon me.",
                source: "Hisn al-Muslim · Jami al-Tirmidhi 3513 (Sahih)"
            )
        ),
        SupplicationEntry(
            category: .forgiveness,
            dua: DuaItem(
                id: "sup_all_sins",
                title: "Forgiveness for Every Sin, Public & Private",
                arabic: "اللَّهُمَّ اغْفِرْ لِي ذَنْبِي كُلَّهُ، دِقَّهُ وَجِلَّهُ، وَأَوَّلَهُ وَآخِرَهُ، وَعَلَانِيَتَهُ وَسِرَّهُ",
                transliteration: "Allāhumma ghfir lī dhanbī kullahu, diqqahu wa-jillahu, wa-awwalahu wa-ākhirahu, wa-ʿalāniyatahu wa-sirrah.",
                translation: "O Allah, forgive me all of my sins — the small and the great, the first and the last, the open and the secret.",
                source: "Hisn al-Muslim · Sahih Muslim 483"
            )
        ),
        SupplicationEntry(
            category: .forgiveness,
            dua: DuaItem(
                id: "sup_adam_dua",
                title: "Supplication of Adam عليه السلام",
                arabic: "رَبَّنَا ظَلَمْنَا أَنْفُسَنَا وَإِنْ لَمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا لَنَكُونَنَّ مِنَ الْخَاسِرِينَ",
                transliteration: "Rabbanā ẓalamnā anfusanā wa-in lam taghfir lanā wa-tarḥamnā la-nakūnanna mina l-khāsirīn.",
                translation: "Our Lord, we have wronged ourselves, and if You do not forgive us and have mercy upon us, we will surely be among the losers.",
                source: "Surah al-A'raf, 7:23"
            )
        ),
        SupplicationEntry(
            category: .forgiveness,
            dua: DuaItem(
                id: "sup_repentance",
                title: "Seeking Forgiveness & Repentance",
                arabic: "رَبِّ اغْفِرْ لِي وَتُبْ عَلَيَّ إِنَّكَ أَنْتَ التَّوَّابُ الرَّحِيمُ",
                transliteration: "Rabbi ghfir lī wa-tub ʿalayya innaka anta t-Tawwābu r-Raḥīm.",
                translation: "My Lord, forgive me and accept my repentance, for You are the Ever-Accepting of repentance, the Most Merciful.",
                source: "Hisn al-Muslim · Sunan Abi Dawud 1516, Tirmidhi 3434 (Sahih)"
            )
        ),

        // --- FAMILY, PARENTS & LOVED ONES ---
        SupplicationEntry(
            category: .family,
            dua: DuaItem(
                id: "sup_parents_mercy",
                title: "Mercy for Parents",
                arabic: "رَبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا",
                transliteration: "Rabbi rḥamhumā kamā rabbayānī ṣaghīrā.",
                translation: "My Lord, have mercy upon them as they brought me up when I was small.",
                source: "Surah al-Isra, 17:24"
            )
        ),
        SupplicationEntry(
            category: .family,
            dua: DuaItem(
                id: "sup_spouse_offspring",
                title: "Comfort of the Eyes in Spouse & Children",
                arabic: "رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا",
                transliteration: "Rabbanā hab lanā min azwājinā wa-dhurriyyātinā qurrata aʿyunin wa-jʿalnā li-l-muttaqīna imāmā.",
                translation: "Our Lord, grant us from among our spouses and offspring comfort to our eyes and make us an example for the righteous.",
                source: "Surah al-Furqan, 25:74"
            )
        ),
        SupplicationEntry(
            category: .family,
            dua: DuaItem(
                id: "sup_ibrahim_family",
                title: "Dua of Ibrahim عليه السلام for Salah, Parents & Believers",
                arabic: "رَبِّ اجْعَلْنِي مُقِيمَ الصَّلَاةِ وَمِنْ ذُرِّيَّتِي رَبَّنَا وَتَقَبَّلْ دُعَاءِ ❁ رَبَّنَا اغْفِرْ لِي وَلِوَالِدَيَّ وَلِلْمُؤْمِنِينَ يَوْمَ يَقُومُ الْحِسَابُ",
                transliteration: "Rabbi jʿalnī muqīma ṣ-ṣalāti wa-min dhurriyyatī Rabbanā wa-taqabbal duʿāʾ. Rabbanā ghfir lī wa-li-wālidayya wa-li-l-muʾminīna yawma yaqūmu l-ḥisāb.",
                translation: "My Lord, make me an establisher of prayer, and [many] from my descendants. Our Lord, and accept my supplication. Our Lord, forgive me and my parents and the believers the Day the account is established.",
                source: "Surah Ibrahim, 14:40–41"
            )
        ),

        // --- PROTECTION, RELIEF & RELIANCE ---
        SupplicationEntry(
            category: .protection,
            dua: DuaItem(
                id: "sup_anxiety_grief",
                title: "Refuge from Worry, Grief, Laziness & Debt",
                arabic: "اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ، وَالْبُخْلِ وَالْجُبْنِ، وَضَلَعِ الدَّيْنِ وَغَلَبَةِ الرِّجَالِ",
                transliteration: "Allāhumma innī aʿūdhu bika mina l-hammi wa-l-ḥazan, wa-l-ʿajzi wa-l-kasal, wa-l-bukhli wa-l-jubn, wa-ḍalaʿi d-dayni wa-ghalabati r-rijāl.",
                translation: "O Allah, I seek refuge in You from worry and grief, from helplessness and laziness, from miserliness and cowardice, and from the burden of debt and being overpowered by men.",
                source: "Hisn al-Muslim · Sahih al-Bukhari 6363"
            )
        ),
        SupplicationEntry(
            category: .protection,
            dua: DuaItem(
                id: "sup_yunus",
                title: "Supplication of Yunus عليه السلام in Distress",
                arabic: "لَا إِلَهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ",
                transliteration: "Lā ilāha illā anta subḥānaka innī kuntu mina ẓ-ẓālimīn.",
                translation: "There is no deity except You; exalted are You. Indeed, I have been of the wrongdoers.",
                source: "Hisn al-Muslim · Surah al-Anbiya 21:87, Tirmidhi 3505"
            )
        ),
        SupplicationEntry(
            category: .protection,
            dua: DuaItem(
                id: "sup_ever_living",
                title: "Seeking Mercy & Relief Through Allah's Names",
                arabic: "يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ",
                transliteration: "Yā Ḥayyu yā Qayyūmu bi-raḥmatika astaghīth, aṣliḥ lī shaʾnī kullahu wa-lā takilnī ilā nafsī ṭarfata ʿayn.",
                translation: "O Ever-Living, O Sustainer, in Your mercy I seek relief. Set right all of my affairs and do not leave me to myself even for the blink of an eye.",
                source: "Hisn al-Muslim · al-Hakim, Sunan al-Nasa'i al-Kubra (Hasan)"
            )
        ),
        SupplicationEntry(
            category: .protection,
            dua: DuaItem(
                id: "sup_mercy_hope",
                title: "Hoping in Allah's Mercy",
                arabic: "اللَّهُمَّ رَحْمَتَكَ أَرْجُو فَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ، وَأَصْلِحْ لِي شَأْنِي كُلَّهُ، لَا إِلَهَ إِلَّا أَنْتَ",
                transliteration: "Allāhumma raḥmataka arjū fa-lā takilnī ilā nafsī ṭarfata ʿayn, wa-aṣliḥ lī shaʾnī kullahu, lā ilāha illā ant.",
                translation: "O Allah, it is Your mercy that I hope for, so do not leave me in charge of my affairs even for a blink of an eye, and rectify for me all of my affairs. None has the right to be worshipped except You.",
                source: "Hisn al-Muslim · Sunan Abi Dawud 5090 (Hasan)"
            )
        ),

        // --- DHIKR & SALAWAT ---
        SupplicationEntry(
            category: .dhikr,
            dua: DuaItem(
                id: "sup_salawat",
                title: "Salawat al-Ibrahimiyyah (Prayers Upon the Prophet ﷺ)",
                arabic: "اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ ❁ اللَّهُمَّ بَارِكْ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ كَمَا بَارَكْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ",
                transliteration: "Allāhumma ṣalli ʿalā Muḥammadin wa-ʿalā āli Muḥammadin kamā ṣallayta ʿalā Ibrāhīma wa-ʿalā āli Ibrāhīma innaka Ḥamīdun Majīd. Allāhumma bārik ʿalā Muḥammadin wa-ʿalā āli Muḥammadin kamā bārakta ʿalā Ibrāhīma wa-ʿalā āli Ibrāhīma innaka Ḥamīdun Majīd.",
                translation: "O Allah, send prayers upon Muhammad and upon the family of Muhammad, as You sent prayers upon Ibrahim and upon the family of Ibrahim; indeed You are Praiseworthy and Glorious. O Allah, bless Muhammad and the family of Muhammad, as You blessed Ibrahim and the family of Ibrahim; indeed You are Praiseworthy and Glorious.",
                source: "Hisn al-Muslim · Sahih al-Bukhari 3370"
            )
        ),
        SupplicationEntry(
            category: .dhikr,
            dua: DuaItem(
                id: "sup_light_heavy",
                title: "Two Phrases Beloved to the Most Merciful",
                arabic: "سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ",
                transliteration: "Subḥāna Llāhi wa-bi-ḥamdihi, subḥāna Llāhi l-ʿAẓīm.",
                translation: "Glory be to Allah and praise be to Him; Glory be to Allah the Tremendous.",
                source: "Hisn al-Muslim · Sahih al-Bukhari 6406",
                repeatHint: "Light on the tongue, heavy on the Scale of deeds."
            )
        ),
        SupplicationEntry(
            category: .dhikr,
            dua: DuaItem(
                id: "sup_four_beloved",
                title: "The Four Most Beloved Words to Allah",
                arabic: "سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، وَلَا إِلَهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ",
                transliteration: "Subḥāna Llāhi, wa-l-ḥamdu li-Llāhi, wa-lā ilāha illā Llāhu, wa-Llāhu akbar.",
                translation: "Glory be to Allah, all praise is due to Allah, there is no god except Allah, and Allah is the Greatest.",
                source: "Hisn al-Muslim · Sahih Muslim 2695"
            )
        ),
        SupplicationEntry(
            category: .dhikr,
            dua: DuaItem(
                id: "sup_treasure_paradise",
                title: "A Treasure from the Treasures of Paradise",
                arabic: "لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ",
                transliteration: "Lā ḥawla wa-lā quwwata illā bi-Llāh.",
                translation: "There is no might nor power except with Allah.",
                source: "Hisn al-Muslim · Sahih al-Bukhari 4205"
            )
        )
    ]
}
