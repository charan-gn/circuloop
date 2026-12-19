import 'package:flutter/foundation.dart';

/// Languages offered to collectors, sellers and buyers. Add one by extending
/// [Lang] and appending a value to every line in [_s].
enum Lang {
  en('English', 'EN', '🇬🇧'),
  hi('हिन्दी', 'हि', '🇮🇳'),
  te('తెలుగు', 'తె', '🇮🇳');

  final String native;
  final String short;
  final String flag;
  const Lang(this.native, this.short, this.flag);
}

/// Null until the user picks a language on the welcome screen.
final ValueNotifier<Lang?> appLang = ValueNotifier<Lang?>(null);

String tr(String key) {
  final v = _s[key];
  if (v == null) return key;
  return v[(appLang.value ?? Lang.en).index];
}

const _s = <String, List<String>>{
  'good_morning': ['Good morning', 'सुप्रभात', 'శుభోదయం'],
  'good_afternoon': ['Good afternoon', 'नमस्कार', 'శుభ మధ్యాహ్నం'],
  'good_evening': ['Good evening', 'शुभ संध्या', 'శుభ సాయంత్రం'],
  'nav_home': ['Home', 'होम', 'హోమ్'],
  'nav_market': ['Market', 'बाज़ार', 'మార్కెట్'],
  'nav_relay': ['Relay', 'नेटवर्क', 'నెట్‌వర్క్'],
  'nav_profile': ['Profile', 'प्रोफ़ाइल', 'ప్రొఫైల్'],
  'peers': ['peers', 'साथी', 'మిత్రులు'],
  'credit_balance': ['Credit balance', 'क्रेडिट शेष', 'క్రెడిట్ నిల్వ'],
  'credits': ['credits', 'क्रेडिट', 'క్రెడిట్'],
  'my_lots': ['My listings', 'मेरी लिस्टिंग', 'నా లిస్టింగ్‌లు'],
  'see_all': ['See all', 'सभी देखें', 'అన్నీ చూడండి'],
  'latest': ['Latest', 'ताज़ा', 'తాజా'],
  'lots': ['Listings', 'लिस्टिंग', 'లిస్టింగ్‌లు'],
  'open_orders': ['Open orders', 'खुले ऑर्डर', 'ఓపెన్ ఆర్డర్లు'],
  'in_outbox': ['In outbox', 'भेजना बाकी', 'పంపాల్సినవి'],
  'a_register': ['Register\nlot', 'माल\nदर्ज करें', 'సరుకు\nనమోదు'],
  'a_scan': ['Scan &\nverify', 'स्कैन\nकरें', 'స్కాన్\nతనిఖీ'],
  'a_box': ['Transport\nbox', 'ढुलाई\nबॉक्स', 'రవాణా\nపెట్టె'],
  'a_barter': ['Barter', 'अदला-बदली', 'మార్పిడి'],
  'act_order': ['Order accepted', 'ऑर्डर मंज़ूर', 'ఆర్డర్ అంగీకారం'],
  'act_gps': ['GPS saved', 'GPS दर्ज', 'GPS నమోదు'],
  'act_tamper': ['Tamper alert', 'छेड़छाड़ चेतावनी', 'ట్యాంపర్ హెచ్చరిక'],
  'language': ['Language', 'भाषा', 'భాష'],
  'choose_language': ['Choose your language', 'अपनी भाषा चुनें', 'మీ భాషను ఎంచుకోండి'],
  'change_later': ['You can change this later', 'आप बाद में बदल सकते हैं', 'తర్వాత మార్చుకోవచ్చు'],
  'language_set': ['Language changed', 'भाषा बदल गई', 'భాష మారింది'],
  'profile': ['Profile', 'प्रोफ़ाइल', 'ప్రొఫైల్'],
};
