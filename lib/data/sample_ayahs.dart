/// TEMPORARY DATA — a small bundled subset so the UI is fully exercisable.
///
/// Replace by implementing a `QuranRepository` backed by the full dataset
/// (Tanzil / Quran.com API / bundled SQLite). Nothing in the UI reads this
/// file directly. Verify the Arabic text against your chosen authoritative
/// source before release; the translations here are placeholder wording.

/// surah number -> ordered list of (arabic, translation).
const Map<int, List<(String, String)>> sampleAyahs = {
  1: [
    ('بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
        'In the name of Allah, the Most Gracious, the Most Merciful.'),
    ('ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَٰلَمِينَ',
        'All praise belongs to Allah, Lord of all the worlds.'),
    ('ٱلرَّحْمَٰنِ ٱلرَّحِيمِ', 'The Most Gracious, the Most Merciful.'),
    ('مَٰلِكِ يَوْمِ ٱلدِّينِ', 'Master of the Day of Judgment.'),
    ('إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
        'You alone we worship, and You alone we ask for help.'),
    ('ٱهْدِنَا ٱلصِّرَٰطَ ٱلْمُسْتَقِيمَ', 'Guide us along the straight path,'),
    ('صِرَٰطَ ٱلَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ ٱلْمَغْضُوبِ عَلَيْهِمْ وَلَا ٱلضَّآلِّينَ',
        'the path of those You have blessed — not of those who earned Your anger, nor of those who went astray.'),
  ],
  94: [
    ('أَلَمْ نَشْرَحْ لَكَ صَدْرَكَ', 'Did We not open up your heart for you,'),
    ('وَوَضَعْنَا عَنكَ وِزْرَكَ', 'and remove from you your burden'),
    ('ٱلَّذِىٓ أَنقَضَ ظَهْرَكَ', 'which weighed heavily on your back,'),
    ('وَرَفَعْنَا لَكَ ذِكْرَكَ', 'and raise your reputation high?'),
    ('فَإِنَّ مَعَ ٱلْعُسْرِ يُسْرًا', 'For indeed, with hardship comes ease.'),
    ('إِنَّ مَعَ ٱلْعُسْرِ يُسْرًا', 'Indeed, with hardship comes ease.'),
    ('فَإِذَا فَرَغْتَ فَٱنصَبْ', 'So when you are free, strive on,'),
    ('وَإِلَىٰ رَبِّكَ فَٱرْغَب', 'and turn to your Lord with longing.'),
  ],
  103: [
    ('وَٱلْعَصْرِ', 'By time,'),
    ('إِنَّ ٱلْإِنسَٰنَ لَفِى خُسْرٍ', 'indeed, mankind is in loss,'),
    ('إِلَّا ٱلَّذِينَ ءَامَنُوا۟ وَعَمِلُوا۟ ٱلصَّٰلِحَٰتِ وَتَوَاصَوْا۟ بِٱلْحَقِّ وَتَوَاصَوْا۟ بِٱلصَّبْرِ',
        'except those who believe, do righteous deeds, and urge one another to truth and to patience.'),
  ],
  108: [
    ('إِنَّآ أَعْطَيْنَٰكَ ٱلْكَوْثَرَ', 'Indeed, We have granted you abundance.'),
    ('فَصَلِّ لِرَبِّكَ وَٱنكَرْ', 'So pray to your Lord and sacrifice.'),
    ('إِنَّ شَانِئَكَ هُوَ ٱلْأَبْتَرُ', 'Indeed, it is your enemy who is cut off.'),
  ],
  112: [
    ('قُلْ هُوَ ٱللَّهُ أَحَدٌ', 'Say: He is Allah, the One.'),
    ('ٱللَّهُ ٱلصَّمَدُ', 'Allah, the Eternal Refuge.'),
    ('لَمْ يَلِدْ وَلَمْ يُولَدْ', 'He has neither fathered nor been born,'),
    ('وَلَمْ يَكُن لَّهُۥ كُفُوًا أَحَدٌۢ', 'and there is none comparable to Him.'),
  ],
  113: [
    ('قُلْ أَعُوذُ بِرَبِّ ٱلْفَلَقِ', 'Say: I seek refuge in the Lord of daybreak'),
    ('مِن شَرِّ مَا خَلَقَ', 'from the evil of what He has created,'),
    ('وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ',
        'from the evil of the darkness when it settles,'),
    ('وَمِن شَرِّ ٱلنَّفَّٰثَٰتِ فِى ٱلْعُقَدِ',
        'from the evil of those who blow on knots,'),
    ('وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ',
        'and from the evil of an envier when he envies.'),
  ],
  114: [
    ('قُلْ أَعُوذُ بِرَبِّ ٱلنَّاسِ', 'Say: I seek refuge in the Lord of mankind,'),
    ('مَلِكِ ٱلنَّاسِ', 'the Sovereign of mankind,'),
    ('إِلَٰهِ ٱلنَّاسِ', 'the God of mankind,'),
    ('مِن شَرِّ ٱلْوَسْوَاسِ ٱلْخَنَّاسِ',
        'from the evil of the whispering retreater,'),
    ('ٱلَّذِى يُوَسْوِسُ فِى صُدُورِ ٱلنَّاسِ',
        'who whispers into the hearts of people,'),
    ('مِنَ ٱلْجِنَّةِ وَٱلنَّاسِ', 'from among jinn and mankind.'),
  ],
};
