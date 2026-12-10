/// Lightweight translations. Anything missing falls back to English, so new
/// screens work straight away and can be translated bit by bit: add the English
/// text as a key under each language below.
class L10n {
  static String code = 'en';

  static const names = {
    'en': 'English',
    'hi': 'हिन्दी',
    'te': 'తెలుగు',
  };

  static const _t = <String, Map<String, String>>{
    'hi': {
      'Home': 'होम',
      'Activity': 'गतिविधि',
      'Insights': 'विश्लेषण',
      'More': 'और',
      'Good morning': 'सुप्रभात',
      'Good afternoon': 'नमस्कार',
      'Good evening': 'शुभ संध्या',
      'TOTAL BALANCE': 'कुल बैलेंस',
      'Income': 'आय',
      'Spent': 'खर्च',
      'Recent activity': 'हाल की गतिविधि',
      'Accounts': 'खाते',
      'Budgets': 'बजट',
      'Goals': 'लक्ष्य',
      'Planned payments': 'निर्धारित भुगतान',
      'Categories': 'श्रेणियाँ',
      'Exchange rates': 'विनिमय दरें',
      'Loans': 'उधार',
      'Reports & search': 'रिपोर्ट और खोज',
      'Tracking': 'ट्रैकिंग',
      'Settings': 'सेटिंग्स',
      'Profile': 'प्रोफ़ाइल',
      'Currency': 'मुद्रा',
      'Appearance': 'रूप-रंग',
      'Money': 'पैसा',
      'Security': 'सुरक्षा',
      'Your data': 'आपका डेटा',
      'About': 'के बारे में',
      'Language': 'भाषा',
      'Save changes': 'बदलाव सहेजें',
      'Delete': 'हटाएं',
      'Edit': 'बदलें',
      'Close': 'बंद करें',
      'Cancel': 'रद्द करें',
      'Next': 'आगे',
      'Net worth': 'कुल संपत्ति',
      'NET WORTH': 'कुल संपत्ति',
    },
    'te': {
      'Home': 'హోమ్',
      'Activity': 'కార్యకలాపం',
      'Insights': 'విశ్లేషణ',
      'More': 'మరిన్ని',
      'Good morning': 'శుభోదయం',
      'Good afternoon': 'శుభ మధ్యాహ్నం',
      'Good evening': 'శుభ సాయంత్రం',
      'TOTAL BALANCE': 'మొత్తం బ్యాలెన్స్',
      'Income': 'ఆదాయం',
      'Spent': 'ఖర్చు',
      'Recent activity': 'ఇటీవలి కార్యకలాపం',
      'Accounts': 'ఖాతాలు',
      'Budgets': 'బడ్జెట్లు',
      'Goals': 'లక్ష్యాలు',
      'Planned payments': 'ప్రణాళిక చెల్లింపులు',
      'Categories': 'వర్గాలు',
      'Exchange rates': 'మారకం రేట్లు',
      'Loans': 'అప్పులు',
      'Reports & search': 'నివేదికలు & శోధన',
      'Tracking': 'ట్రాకింగ్',
      'Settings': 'సెట్టింగ్‌లు',
      'Profile': 'ప్రొఫైల్',
      'Currency': 'కరెన్సీ',
      'Appearance': 'రూపం',
      'Money': 'డబ్బు',
      'Security': 'భద్రత',
      'Your data': 'మీ డేటా',
      'About': 'గురించి',
      'Language': 'భాష',
      'Save changes': 'మార్పులు సేవ్ చేయండి',
      'Delete': 'తొలగించు',
      'Edit': 'సవరించు',
      'Close': 'మూసివేయి',
      'Cancel': 'రద్దు చేయి',
      'Next': 'తదుపరి',
      'Net worth': 'నికర విలువ',
      'NET WORTH': 'నికర విలువ',
    },
  };

  static String tr(String s) => _t[code]?[s] ?? s;
}

/// Translates a UI string into the chosen language (English if unknown).
String tr(String s) => L10n.tr(s);
