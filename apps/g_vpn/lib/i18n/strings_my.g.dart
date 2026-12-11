///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'strings.g.dart';

// Path: <root>
class TranslationsMy extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsMy({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.my,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <my>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsMy _root = this; // ignore: unused_field

	@override 
	TranslationsMy $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsMy(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$common$my common = _Translations$common$my._(_root);
	@override late final _Translations$nav$my nav = _Translations$nav$my._(_root);
	@override late final _Translations$home$my home = _Translations$home$my._(_root);
	@override late final _Translations$servers$my servers = _Translations$servers$my._(_root);
	@override late final _Translations$pro$my pro = _Translations$pro$my._(_root);
	@override late final _Translations$rules$my rules = _Translations$rules$my._(_root);
	@override late final _Translations$apps$my apps = _Translations$apps$my._(_root);
	@override late final _Translations$location$my location = _Translations$location$my._(_root);
	@override late final _Translations$addServer$my addServer = _Translations$addServer$my._(_root);
	@override late final _Translations$button$my button = _Translations$button$my._(_root);
	@override late final _Translations$wol$my wol = _Translations$wol$my._(_root);
	@override late final _Translations$speed$my speed = _Translations$speed$my._(_root);
	@override late final _Translations$router$my router = _Translations$router$my._(_root);
	@override late final _Translations$network$my network = _Translations$network$my._(_root);
	@override late final _Translations$devices$my devices = _Translations$devices$my._(_root);
	@override late final _Translations$ping$my ping = _Translations$ping$my._(_root);
	@override late final _Translations$status$my status = _Translations$status$my._(_root);
	@override late final _Translations$tools$my tools = _Translations$tools$my._(_root);
	@override late final _Translations$trace$my trace = _Translations$trace$my._(_root);
	@override late final _Translations$ports$my ports = _Translations$ports$my._(_root);
	@override late final _Translations$wifi$my wifi = _Translations$wifi$my._(_root);
	@override late final _Translations$errors$my errors = _Translations$errors$my._(_root);
	@override late final _Translations$scan$my scan = _Translations$scan$my._(_root);
	@override late final _Translations$legal$my legal = _Translations$legal$my._(_root);
	@override late final _Translations$update$my update = _Translations$update$my._(_root);
	@override late final _Translations$details$my details = _Translations$details$my._(_root);
	@override late final _Translations$share$my share = _Translations$share$my._(_root);
	@override late final _Translations$add$my add = _Translations$add$my._(_root);
	@override late final _Translations$backup$my backup = _Translations$backup$my._(_root);
	@override late final _Translations$gs$my gs = _Translations$gs$my._(_root);
	@override late final _Translations$map$my map = _Translations$map$my._(_root);
	@override late final _Translations$stats$my stats = _Translations$stats$my._(_root);
	@override late final _Translations$recents$my recents = _Translations$recents$my._(_root);
	@override late final _Translations$presets$my presets = _Translations$presets$my._(_root);
	@override late final _Translations$shield$my shield = _Translations$shield$my._(_root);
	@override late final _Translations$checks$my checks = _Translations$checks$my._(_root);
	@override late final _Translations$toolSettings$my toolSettings = _Translations$toolSettings$my._(_root);
	@override late final _Translations$security$my security = _Translations$security$my._(_root);
	@override late final _Translations$providers$my providers = _Translations$providers$my._(_root);
	@override late final _Translations$alerts$my alerts = _Translations$alerts$my._(_root);
	@override late final _Translations$report$my report = _Translations$report$my._(_root);
	@override late final _Translations$breaches$my breaches = _Translations$breaches$my._(_root);
	@override late final _Translations$blocked$my blocked = _Translations$blocked$my._(_root);
	@override late final _Translations$onion$my onion = _Translations$onion$my._(_root);
}

// Path: common
class _Translations$common$my extends Translations$common$en {
	_Translations$common$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get gotIt => 'နားလည်ပါပြီ';
	@override String get about => 'အကြောင်း';
	@override String get connect => 'ချိတ်ဆက်ရန်';
	@override String get connected => 'ချိတ်ဆက်ထားသည်';
	@override String get retry => 'ထပ်စမ်းရန်';
	@override String get ok => 'OK';
	@override String get remove => 'ဖယ်ရှားရန်';
	@override String get cancel => 'မလုပ်တော့ပါ';
	@override String get continueLabel => 'ဆက်လုပ်ရန်';
	@override String get notNow => 'ယခုမဟုတ်ပါ';
	@override String get openSettings => 'ဆက်တင်များ ဖွင့်ရန်';
	@override String get close => 'ပိတ်ရန်';
	@override String get off => 'ပိတ်ထားသည်';
	@override String get changesReconnect => 'ပြောင်းလဲမှုများက VPN ကို ပြန်ချိတ်ပါမည်';
}

// Path: nav
class _Translations$nav$my extends Translations$nav$en {
	_Translations$nav$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get vpn => 'VPN';
	@override String get servers => 'ဆာဗာများ';
	@override String get tools => 'ကိရိယာများ';
	@override String get rules => 'စည်းမျဉ်းများ';
	@override String get pro => 'Pro';
}

// Path: home
class _Translations$home$my extends Translations$home$en {
	_Translations$home$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override late final _Translations$home$status$my status = _Translations$home$status$my._(_root);
	@override String resumesAt({required Object time}) => '${time} တွင် ပြန်စမည် · ယခုပြန်စရန် နှိပ်ပါ';
	@override String get ipFailed => 'သင့် IP ကို စစ်ဆေး၍ မရပါ';
	@override String get ipChecking => 'သင့် IP ကို စစ်ဆေးနေသည်';
	@override String get themeSystem => 'အပြင်အဆင်: ဖုန်းအတိုင်း';
	@override String get themeLight => 'အပြင်အဆင်: အလင်း';
	@override String get themeDark => 'အပြင်အဆင်: အမှောင်';
	@override String get free => 'အခမဲ့';
	@override String get pickServer => 'ဆာဗာ ရွေးရန်';
	@override late final _Translations$home$network$my network = _Translations$home$network$my._(_root);
	@override late final _Translations$home$card$my card = _Translations$home$card$my._(_root);
	@override late final _Translations$home$tiles$my tiles = _Translations$home$tiles$my._(_root);
	@override late final _Translations$home$fastest$my fastest = _Translations$home$fastest$my._(_root);
	@override late final _Translations$home$ip$my ip = _Translations$home$ip$my._(_root);
}

// Path: servers
class _Translations$servers$my extends Translations$servers$en {
	_Translations$servers$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get title => 'ဆာဗာများ';
	@override String get aboutServers => 'ဆာဗာများအကြောင်း';
	@override late final _Translations$servers$tabs$my tabs = _Translations$servers$tabs$my._(_root);
	@override late final _Translations$servers$sheet$my sheet = _Translations$servers$sheet$my._(_root);
	@override late final _Translations$servers$badges$my badges = _Translations$servers$badges$my._(_root);
	@override late final _Translations$servers$filters$my filters = _Translations$servers$filters$my._(_root);
	@override String get loadFailed => 'စာရင်း မဖွင့်နိုင်ပါ';
	@override String get noServers => 'ယခု ဆာဗာ မရှိပါ';
	@override String get best => 'ယခု သင့်အတွက် အကောင်းဆုံး';
	@override String get topRanked => 'ယခု ထိပ်ဆုံးအဆင့်';
	@override String get addHeading => 'ဆာဗာ ထည့်ရန်';
	@override String get scanQr => 'QR စကင်န်';
	@override String get importFile => 'ဖိုင်တင်သွင်းရန်';
	@override String get paste => 'ကူးထည့်ရန်';
	@override late final _Translations$servers$own$my own = _Translations$servers$own$my._(_root);
	@override String get configBroken => 'Config ကို စစ်ဆေးရန် လိုသည်';
	@override String get connectedBadge => 'ချိတ်ထားသည်';
	@override String get scannedServer => 'စကင်န်ဖတ်ထားသော ဆာဗာ';
	@override String get scanFailedTitle => 'စကင်န် မဖတ်နိုင်ပါ';
	@override String get scanFailedBody => 'ဤဖုန်းတွင် စကင်နာ မရနိုင်ပါ။';
	@override String get importFailedTitle => 'တင်သွင်း၍ မရပါ';
	@override String get importFailedBody => 'ထိုဖိုင်ကို ဖတ်၍ မရပါ။';
	@override String get renameTitle => 'ဆာဗာ အမည်ပြောင်းရန်';
	@override String get nameHint => 'အမည်၊ ဥပမာ အိမ် router';
	@override String get save => 'သိမ်းရန်';
	@override String get rename => 'အမည်ပြောင်းရန်';
	@override String get disconnect => 'ချိတ်ဆက်မှုဖြုတ်ရန်';
	@override String get more => 'နောက်ထပ်ရွေးချယ်စရာများ';
	@override String get justNow => 'ယခုလေးတင်';
	@override String minutesAgo({required Object n}) => '${n} မိနစ်အကြာက';
	@override String hoursAgo({required Object n}) => '${n} နာရီအကြာက';
	@override String daysAgo({required Object n}) => '${n} ရက်အကြာက';
	@override String get neverUsed => 'မသုံးရသေးပါ';
	@override String lastUsed({required Object when}) => 'နောက်ဆုံးသုံးခဲ့သည် ${when}';
	@override String get disconnectFirst => 'ဖယ်ရှားရန် အရင်ချိတ်ဆက်မှုဖြုတ်ပါ';
	@override String get removeConfirm => 'ဤဆာဗာကို G VPN မှ ဖယ်ရှားမလား။ ၎င်း၏ဆက်တင်များကို ဤဖုန်းမှ ဖျက်မည်၊ ဆာဗာကိုယ်တိုင် မပြောင်းပါ။';
	@override String get gTab => 'G Servers';
	@override String get search => 'နိုင်ငံ ရှာရန်';
	@override String get noMatch => 'ကိုက်ညီသော ဆာဗာ မရှိပါ။';
	@override String bestPing({required Object ms}) => 'အကောင်းဆုံး ${ms} ms';
	@override String get bestTag => 'အကောင်းဆုံး';
	@override String get ownHero => 'ကျွန်ုပ်တို့၏ ကိုယ်ပိုင်ဆာဗာများ';
	@override String get ownHeroSub => 'ပိုမြန်၊ လျှို့ဝှက်၊ ဖုန်းတိုင်းတွင် ကိုယ်ပိုင်သော့';
	@override String count({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'ဆာဗာ ${n} ခု',
	);
	@override String showAll({required Object n}) => 'အားလုံးပြရန် (${n})';
	@override String get showFewer => 'လျှော့ပြရန်';
	@override String get fastTab => 'မြန်';
	@override String get fastestFree => 'အမြန်ဆုံး အခမဲ့';
	@override String get pickedForYou => 'သင့်ကွန်ရက်အတွက် ရွေးထားသည်';
	@override String get bestNow => 'ယခုအကောင်းဆုံး';
	@override String seeAll({required Object n}) => 'အားလုံးကြည့်ရန် (${n})';
	@override String get statSpeed => 'Mbps';
	@override String get statPing => 'ms ping';
	@override String get statQuality => 'အရည်အသွေး';
	@override String get proTag => 'PRO';
	@override String savedList({required Object ago}) => 'သိမ်းထားသောစာရင်း · ${ago}';
}

// Path: pro
class _Translations$pro$my extends Translations$pro$en {
	_Translations$pro$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get owned => 'သင့်တွင် Pro ရှိသည်';
	@override String get waitingPlay => 'Google Play ကို စောင့်နေသည်';
	@override String startTrial({required Object days}) => '${days} ရက် အခမဲ့ စမ်းသုံးရန်';
	@override String get restore => 'ပြန်ယူရန်';
	@override String save({required Object pct}) => '${pct}% သက်သာ';
	@override String get yearly => 'နှစ်စဉ်';
	@override String get monthly => 'လစဉ်';
	@override String get billedMonthly => 'လစဉ် ငွေတောင်းခံ';
	@override String daysFree({required Object days}) => '${days} ရက် အခမဲ့';
	@override String perMonth({required Object price}) => 'တစ်လ ${price}';
	@override String get title => 'G VPN Pro';
	@override String get renewGeneric => 'စာရင်းသွင်းမှုများကို ပယ်ဖျက်သည်အထိ အလိုအလျောက် သက်တမ်းတိုးသည်။ Google Play တွင် အချိန်မရွေး ပယ်ဖျက်နိုင်သည်။';
	@override String renewTrial({required Object days, required Object period, required Object price}) => '${days} ရက် အခမဲ့၊ ထို့နောက် ${period} တိုင်း ${price}။ ပယ်ဖျက်သည်အထိ အလိုအလျောက် သက်တမ်းတိုးသည်။ ငွေမကောက်ခံစေရန် စမ်းသုံးမှုမပြီးမီ အနည်းဆုံး တစ်ရက်အလိုတွင် Google Play တွင် ပယ်ဖျက်ပါ။';
	@override String renew({required Object period, required Object price}) => '${period} တိုင်း ${price}။ ပယ်ဖျက်သည်အထိ အလိုအလျောက် သက်တမ်းတိုးသည်။ Google Play တွင် အချိန်မရွေး ပယ်ဖျက်နိုင်သည်။';
	@override String get year => 'နှစ်';
	@override String get month => 'လ';
	@override String get manage => 'စာရင်းသွင်းမှု စီမံရန်';
	@override late final _Translations$pro$free$my free = _Translations$pro$free$my._(_root);
	@override String get heroLine => 'ကျွန်ုပ်တို့၏ အမြန်ဆာဗာများနှင့် အကန့်အသတ်မဲ့ စစ်ဆေးမှုများ';
	@override String get start => 'Pro စတင်ရန်';
	@override String get compareFree => 'အခမဲ့';
	@override String get comparePro => 'PRO';
	@override String get rowFreeServers => 'အခမဲ့ဆာဗာများ';
	@override String get rowTools => 'အမြန်နှုန်းစမ်း၊ ကိရိယာ၊ Wi-Fi စစ်ဆေးမှု';
	@override String get rowGServers => 'G Servers၊ မှတ်တမ်းမရှိ';
	@override String get rowLinks => 'လင့်ခ်စစ်ဆေးမှု';
	@override String linksFree({required Object n}) => 'တစ်လ ${n} ကြိမ်';
	@override String get unlimited => 'အကန့်အသတ်မဲ့';
}

// Path: rules
class _Translations$rules$my extends Translations$rules$en {
	_Translations$rules$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get title => 'စည်းမျဉ်းများ';
	@override late final _Translations$rules$info$my info = _Translations$rules$info$my._(_root);
	@override String get protection => 'ကာကွယ်မှု';
	@override String get shield => 'အကာအကွယ်';
	@override String get privateDns => 'VPN မပါဘဲ အကာအကွယ်';
	@override String get privateDnsSub => 'Private DNS အတွက် dns.quad9.net ကို ကူးယူပါ';
	@override String get privateDnsCopied => 'dns.quad9.net ကူးယူပြီး';
	@override String get privateDnsHow => 'ဆက်တင်များဖွင့်ပြီး Private DNS ကို ရှာ၊ "Private DNS provider hostname" ကို ရွေးပြီး ကူးထည့်ပါ။';
	@override String get stay => 'ချိတ်ဆက်ထားရန်';
	@override String get alwaysOn => 'အမြဲဖွင့် VPN';
	@override String get alwaysOnSub => 'G VPN ရပ်သွားပါက Android က ပြန်စတင်ပေးသည်';
	@override String get battery => 'ဘက်ထရီ';
	@override String get batteryOk => 'ကန့်သတ်မထား';
	@override String get batteryRestricted => 'ကန့်သတ်ထား: နောက်ခံတွင် ရပ်နိုင်သည်';
	@override String get autoConnect => 'အလိုအလျောက် ချိတ်ဆက်';
	@override String get autoOff => 'ပိတ်ထားသည်';
	@override String get autoOffSub => 'သင်နှိပ်မှသာ';
	@override String get autoOpen => 'အများသုံး Wi-Fi';
	@override String get autoOpenSub => 'ဖွင့်ထားသော၊ WEP သို့မဟုတ် ဝင်ရောက်ရသော ကွန်ရက်များ';
	@override String get autoAny => 'Wi-Fi တိုင်း';
	@override String get autoAnySub => 'မည်သည့် Wi-Fi ကွန်ရက်မဆို';
	@override String get apps => 'အက်ပ်များ';
	@override String get appsDirect => 'တိုက်ရိုက်အက်ပ်များ';
	@override String get appsNone => 'အက်ပ်တိုင်း VPN ကို သုံးသည်';
	@override String appsSome({required Object n}) => 'အက်ပ် ${n} ခု VPN မသုံးပါ';
	@override String get appearance => 'အသွင်အပြင်';
	@override String get themePhone => 'ဖုန်း';
	@override String get themeLight => 'အလင်း';
	@override String get themeDark => 'အမှောင်';
	@override String get about => 'အကြောင်း';
}

// Path: apps
class _Translations$apps$my extends Translations$apps$en {
	_Translations$apps$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get title => 'တိုက်ရိုက်အက်ပ်များ';
	@override String get sheetSubtitle => 'ရွေးထားသော အက်ပ်များသည် VPN မပါဘဲ ချိတ်ဆက်သည်။ ကျန်အားလုံး ကာကွယ်ထားဆဲ။';
	@override String get whyTitle => 'အက်ပ်ကို ဘာကြောင့် ချန်ထားသနည်း';
	@override String get whyBody => 'ဘဏ်နှင့် ငွေပေးချေမှုအက်ပ်များသည် VPN လိပ်စာများကို မကြာခဏ ပိတ်ဆို့သဖြင့် VPN ဖြင့် ငွေပေးချေမှု မအောင်မြင်နိုင်ပါ။ ဒေသတွင်းဝန်ဆောင်မှုအချို့သည် ကိုယ့်နိုင်ငံမှသာ အလုပ်လုပ်သည်။';
	@override String get favouritesBody => 'မကြာခဏ ပြောင်းသော အက်ပ်များကို ကြယ်ပွင့်ပေးပါ၊ ၎င်းတို့သည် ထိပ်တွင် ရှိနေမည်။';
	@override String get whileConnected => 'ချိတ်ဆက်ထားစဉ်';
	@override String get whileConnectedBody => 'ဤစာရင်းကို ပြောင်းပါက VPN ကို ခဏ ပြန်ချိတ်မည်။';
	@override String search({required Object n}) => 'အက်ပ် ${n} ခုတွင် ရှာရန်';
	@override String get skipping => 'VPN မသုံးပါ';
	@override String get skippingNone => 'မရှိပါ။ အက်ပ်တိုင်း VPN မှတဆင့် သွားသည်။';
	@override String protectAgain({required Object app}) => '${app} ကို ပြန်ကာကွယ်ရန်';
	@override String get banking => 'ဘဏ်နှင့် ငွေပေးချေမှု';
	@override String bankingFound({required Object n}) => 'VPN ကို ပိတ်ဆို့နိုင်သော ${n} ခု တွေ့သည်';
	@override String get addAll => 'အားလုံးထည့်ရန်';
	@override String get favourites => 'အကြိုက်ဆုံးများ';
	@override String get all => 'အက်ပ်အားလုံး';
	@override String found({required Object n}) => '${n} ခု တွေ့သည်';
	@override String get noMatch => 'ကိုက်ညီသော အက်ပ် မရှိပါ။';
	@override String showAll({required Object n}) => 'အားလုံးပြရန် (${n})';
	@override String get skips => 'VPN မသုံးပါ';
	@override String get unstar => 'အကြိုက်ဆုံးမှ ဖယ်ရန်';
	@override String get star => 'အကြိုက်ဆုံးသို့ ထည့်ရန်';
}

// Path: location
class _Translations$location$my extends Translations$location$en {
	_Translations$location$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get title => 'Wi-Fi အတွက် တည်နေရာ ခွင့်ပြုပါ';
	@override String get useHome => 'ပင်မစာမျက်နှာတွင် Wi-Fi အမည် ပြရန်';
	@override String get useScan => 'အနီးရှိ ကွန်ရက်နှင့် ချန်နယ်များကို စစ်ရန်';
	@override String get private => 'ဤဖုန်းတွင်သာ ရှိသည်။ သင့်တည်နေရာကို ဘယ်တော့မှ မစုဆောင်းပါ။';
	@override String get switchTitle => 'တည်နေရာ ဖွင့်ပါ';
	@override String get switchBody => 'တည်နေရာ ပိတ်ထားစဉ် Android က Wi-Fi အမည်များကို ဖျောက်ထားသည်';
}

// Path: addServer
class _Translations$addServer$my extends Translations$addServer$en {
	_Translations$addServer$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get clipboardEmpty => 'ကလစ်ဘုတ် ဗလာဖြစ်နေသည်။';
	@override String get title => 'သင့်ဆာဗာ ထည့်ပါ';
	@override String get body => 'router၊ VPS သို့မဟုတ် အိမ်ဆာဗာမှ WireGuard config ကို ကူးထည့်ပါ။';
	@override String get nameHint => 'အမည်၊ ဥပမာ အိမ် router';
	@override String get paste => 'ကူးထည့်ရန်';
	@override String get save => 'ဆာဗာ သိမ်းရန်';
	@override String notWireguard({required Object error}) => 'ဤသည် WireGuard config မဟုတ်ပါ: ${error}';
}

// Path: button
class _Translations$button$my extends Translations$button$en {
	_Translations$button$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get stop => 'ရပ်ရန်';
	@override String get connecting => 'ချိတ်ဆက်နေသည်';
	@override String get stopping => 'ရပ်နေသည်';
	@override String get connect => 'ချိတ်ဆက်ရန်';
	@override String get disconnect => 'ချိတ်ဆက်မှုဖြုတ်ရန်';
}

// Path: wol
class _Translations$wol$my extends Translations$wol$en {
	_Translations$wol$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get info => 'ဆက်တင်တွင် Wake on LAN ဖွင့်ထားပါက ဤ Wi-Fi ပေါ်ရှိ ကွန်ပျူတာ သို့မဟုတ် NAS ကို ဖွင့်ပေးသည်။ ဖုန်းသည် ကွန်ရက်တစ်ခုတည်းတွင် ရှိရမည်၊ VPN ကို အရင်ပိတ်ပါ။';
	@override String get badMac => 'ဤသည် MAC လိပ်စာ မဟုတ်ပါ။ AA:BB:CC:DD:EE:FF ကဲ့သို့ ဖြစ်ရမည်။';
	@override String get sent => 'နှိုးရန် အချက်ပြ ပို့ပြီး။ စက်သည် တစ်မိနစ်အတွင်း စတင်သင့်သည်။';
	@override String get title => 'Wake on LAN';
	@override String get mac => 'MAC လိပ်စာ';
	@override String failed({required Object error}) => 'ပို့၍ မရပါ: ${error}';
	@override String get computer => 'ကွန်ပျူတာ';
	@override String get pick => 'နှိုးမည့်စက်ကို ရွေးပါ';
	@override String waking({required Object name}) => '${name} ကို နှိုးနေသည်';
	@override String get yours => 'သင့်စက်များ';
	@override String wakeNamed({required Object name}) => '${name} ကို နှိုးရန်';
	@override String get removeHint => 'ဖယ်ရှားရန် စက်ကို ဖိထားပါ';
	@override String get add => 'စက် ထည့်ရန်';
	@override String get name => 'အမည်';
	@override String get saveWake => 'သိမ်းပြီး နှိုးရန်';
}

// Path: speed
class _Translations$speed$my extends Translations$speed$en {
	_Translations$speed$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get download => 'ဒေါင်းလုဒ်';
	@override String get upload => 'အပ်လုဒ်';
	@override String get finding => 'ဆာဗာ ရှာနေသည်';
	@override String get throughVpn => 'VPN မှတဆင့်';
	@override String get directNoVpn => 'တိုက်ရိုက်၊ VPN မပါ';
	@override String get title => 'အမြန်နှုန်း စမ်းသပ်ခြင်း';
	@override String get stop => 'ရပ်ရန်';
	@override String get start => 'စမ်းသပ်မှု စတင်ရန်';
	@override String get again => 'ထပ်စမ်းရန်';
	@override String get viaVpn => 'VPN ဖြင့်';
	@override String get direct => 'တိုက်ရိုက်';
	@override String get mbps => 'Mbps';
	@override String get ping => 'PING';
	@override String get vsDirect => 'တိုက်ရိုက်နှင့် နှိုင်းယှဉ်';
	@override String get compare => 'အနီးရှိ ဝန်ဆောင်မှုပေးသူများနှင့် နှိုင်းယှဉ်ရန်';
	@override String get compareSub => 'အမြန်နှုန်းကိုသာ မျှဝေသည်၊ သင့် IP ကို ဘယ်တော့မှ မမျှဝေပါ';
	@override String get tierTv => 'တီဗီကြီးများ';
	@override String get tierLaptopLarge => 'လက်ပ်တော့ကြီးများ';
	@override String get tierTablet => 'တက်ဘလက်နှင့် လက်ပ်တော့များ';
	@override String get tierPhone => 'ဖုန်းများ';
	@override String get tierSmallPhone => 'ဖုန်းငယ်များ';
	@override String get tierCalls => 'ခေါ်ဆိုမှုနှင့် အသံ';
	@override String get messagingOnly => 'မက်ဆေ့ချ်သာ';
	@override String get videoQuality => 'ဗီဒီယို အရည်အသွေး';
	@override String get preview => 'အစမ်းကြည့်';
	@override String get history => 'မှတ်တမ်း';
	@override String get clear => 'ရှင်းရန်';
	@override String get viaVpnLower => 'VPN ဖြင့်';
	@override String get directLower => 'တိုက်ရိုက်';
	@override String get gradeA => '4K ထုတ်လွှင့်မှုများနှင့် ဗီဒီယိုခေါ်ဆိုမှုများ တစ်ပြိုင်နက်';
	@override String get gradeB => 'HD ထုတ်လွှင့်မှုနှင့် ချောမွေ့သော ဗီဒီယိုခေါ်ဆိုမှု';
	@override String get gradeC => 'HD တစ်ခု၊ လူများချိန်တွင် ခေါ်ဆိုမှု ထစ်နိုင်သည်';
	@override String get gradeD => 'ကြည့်ရှုခြင်းနှင့် မက်ဆေ့ချ်၊ ဗီဒီယို ခက်ခဲသည်';
	@override String get yourCountry => 'သင့်နိုင်ငံ';
	@override String get median => 'အလယ်အလတ် ဒေါင်းလုဒ်၊ နောက်ဆုံး ရက် ၃၀';
	@override String get fromUsers => 'Mbps · G VPN အသုံးပြုသူများ၏ စမ်းသပ်မှုမှ';
	@override String get costLittle => 'VPN ကြောင့် အမြန်နှုန်း အနည်းငယ်သာ လျော့သည်';
	@override String get costNoticeable => 'တိုက်ရိုက်ထက် သိသိသာသာ နှေးသည်';
	@override String get costMuch => 'အလွန်နှေးသည်။ အခြားဆာဗာ စမ်းပါ';
	@override String get ofDirect => 'သင့်တိုက်ရိုက်အမြန်နှုန်း၏';
	@override String get none => 'မရှိ';
	@override String ms({required Object n}) => '${n} ms';
	@override String previewTier({required Object tier}) => 'အစမ်းကြည့် · ${tier}';
	@override String streamsUpTo({required Object tier, required Object who}) => '${tier} အထိ ကြည့်နိုင်သည် · ${who}';
	@override String today({required Object time}) => 'ယနေ့ ${time}';
	@override String tests({required Object n}) => 'စမ်းသပ်မှု ${n} ကြိမ်';
	@override String gradeVpn({required Object label}) => 'VPN ဖြင့် ${label}';
	@override String gradeIsp({required Object isp, required Object label}) => '${isp} တွင် ${label}';
	@override String notEnough({required Object isp}) => '${isp} အတွက် စမ်းသပ်မှု မလုံလောက်သေးပါ';
	@override String get yourProvider => 'သင့်ဝန်ဆောင်မှုပေးသူ';
	@override String rankLine({required Object where, required Object isp, required Object of, required Object rank}) => '${where} ရှိ ${isp}: ${of} ခုအနက် ${rank}';
	@override String costLine({required Object note, required Object mbps}) => '${note} · တိုက်ရိုက် ${mbps} Mbps';
	@override String mbpsValue({required Object v}) => '${v} Mbps';
	@override String get gradeExcellent => 'အလွန်ကောင်း';
	@override String get gradeVeryGood => 'အတော်ကောင်း';
	@override String get gradeGood => 'ကောင်း';
	@override String get gradeFair => 'သင့်တင့်';
	@override String get gradeSlow => 'နှေး';
	@override String get gradeVerySlow => 'အလွန်နှေး';
}

// Path: router
class _Translations$router$my extends Translations$router$en {
	_Translations$router$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get info => 'UPnP မှတဆင့် စက်များသည် အင်တာနက်သို့ ပေါက်များကို ကိုယ်တိုင်ဖွင့်နိုင်မနိုင် router ကို မေးပြီး ဖွင့်ထားသည်များကို ပြသည်။ ဖတ်ရုံသာ၊ ဘာမှမပြောင်းပါ။ UPnP မလိုပါက (ဂိမ်းစက်အချို့ လိုသည်) router တွင် ပိတ်ထားခြင်းက ပိုလုံခြုံသည်။';
	@override String get title => 'Router စစ်ဆေးခြင်း';
	@override String get asking => 'Router ကို မေးနေသည်';
	@override String get again => 'ထပ်စစ်ရန်';
	@override String get check => 'Router စစ်ရန်';
	@override String get off => 'UPnP ပိတ်ထားသည်';
	@override String get offBody => 'စက်များ ပေါက်များကို ကိုယ်တိုင် မဖွင့်နိုင်ပါ။';
	@override String get onBody => 'ယခု ၎င်းမှတဆင့် ဖွင့်ထားသော ပေါက် မရှိပါ။';
	@override String get checkEach => 'တစ်ခုချင်းကို သင်သိကြောင်း စစ်ပါ။';
	@override String get cgnat => 'ဝန်ဆောင်မှုပေးသူ၏ မျှဝေလိပ်စာ: အင်တာနက်မှ မရောက်နိုင်ပါ။';
	@override String get noDescription => 'ဖော်ပြချက် မရှိ';
	@override String opened({required Object n}) => 'စက်များ ဖွင့်ထားသော ပေါက် ${n} ခု';
	@override String mapping({required Object proto, required Object host}) => '${proto} မှ ${host} သို့';
	@override String get upnpOn => 'UPnP ဖွင့်ထားသည်';
	@override String get routerLabel => 'Router';
	@override String get internetAddress => 'အင်တာနက် လိပ်စာ';
	@override String get openedBy => 'စက်များ ဖွင့်ထားသည်';
}

// Path: network
class _Translations$network$my extends Translations$network$en {
	_Translations$network$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get title => 'ဤကွန်ရက်';
	@override String get wifi => 'Wi-Fi';
	@override String get mobile => 'မိုဘိုင်းဒေတာ';
	@override String get ethernet => 'Ethernet';
	@override String get offline => 'အော့ဖ်လိုင်း';
	@override String get risky => 'အန္တရာယ်ရှိသော ကွန်ရက်။ ဤနေရာတွင် VPN ချိတ်ပါ။';
	@override String get review => 'မယုံကြည်မီ စစ်ကြည့်သင့်သည်။';
	@override String get covered => 'VPN ဖြင့် ကာကွယ်ထားသည်။';
	@override String get safe => 'ဤကွန်ရက် လုံခြုံပုံရသည်။';
	@override String get mobileSentence => 'မိုဘိုင်းဒေတာ။';
	@override String get notConnected => 'မချိတ်ထားပါ။';
	@override String get showName => 'အမည်ပြရန်';
	@override String get sitesSee => 'ဆိုက်များ မြင်သည်';
	@override String get provider => 'ဝန်ဆောင်မှုပေးသူ';
	@override String get location => 'တည်နေရာ';
	@override String get couldNotCheck => 'စစ်၍ မရပါ';
	@override String get checking => 'စစ်ဆေးနေသည်';
	@override String get signal => 'လိုင်းအား';
	@override String get linkSpeed => 'ချိတ်ဆက်မှုအမြန်နှုန်း';
	@override String get gateway => 'Gateway';
	@override String get none => 'မရှိ';
	@override String get privateDns => 'Private DNS';
	@override String get automatic => 'အလိုအလျောက်';
	@override String get off => 'ပိတ်';
	@override String get metered => 'ဒေတာကန့်သတ်';
	@override String get yes => 'ဟုတ်';
	@override String get no => 'မဟုတ်';
	@override String readFailed({required Object error}) => 'ကွန်ရက်ကို ဖတ်၍ မရပါ: ${error}';
}

// Path: devices
class _Translations$devices$my extends Translations$devices$en {
	_Translations$devices$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get info => 'သင့် Wi-Fi အပိုင်းအခြားရှိ လိပ်စာတိုင်းကို ခေါက်ပြီး စက်များကို မိမိကိုယ်ကို ကြေညာရန် တောင်းဆိုသည်။ ငြင်းဆိုသော စက်ကိုလည်း ရေတွက်သည်- ငြင်းဆိုမှုက ၎င်းရှိကြောင်း သက်သေပြသည်။\n\nအမည်များ- စက်များ ထုတ်ပြန်သည့်အရာ (Bonjour၊ UPnP၊ Windows အမည်များ) နှင့် သင့် router မှ။\n\nမသိသောစက်များ- Android က ဟာ့ဒ်ဝဲလိပ်စာများကို အက်ပ်များမှ ဖျောက်ထားသဖြင့် အမည်မကြေညာသော တိတ်ဆိတ်သည့်စက်ကို မသိနိုင်ပါ။ ၎င်းတို့အတွက် router ၏ စက်စာရင်းကို ကြည့်ပါ။\n\nအသစ်- ဤကွန်ရက်၏ နောက်ဆုံးစစ်ဆေးမှုတွင် မတွေ့ခဲ့သော စက်။';
	@override String get needWifi => 'Wi-Fi ကွန်ရက်သို့ အရင်ချိတ်ပါ။';
	@override String get title => 'စက်များ';
	@override String get again => 'ထပ်စစ်ရန်';
	@override String get looking => 'စက်များ ရှာနေသည်';
	@override String get all => 'အားလုံး';
	@override String get phones => 'ဖုန်းများ';
	@override String get tvs => 'တီဗီများ';
	@override String get computers => 'ကွန်ပျူတာများ';
	@override String get other => 'အခြား';
	@override String get thisPhone => 'ဤဖုန်း';
	@override String get router => 'Router';
	@override String get unknown => 'မသိသောစက်';
	@override String get address => 'လိပ်စာ';
	@override String get answersIn => 'တုံ့ပြန်ချိန်';
	@override String get type => 'အမျိုးအစား';
	@override String get newBadge => 'အသစ်';
	@override String scanning({required Object n}) => '254 အနက် ${n} စစ်နေသည်';
	@override String newSince({required Object n}) => 'နောက်ဆုံးစစ်ဆေးမှုမှစ၍ အသစ် ${n} ခု';
	@override String ms({required Object n}) => '${n} ms';
	@override String get cameras => 'ကင်မရာများ';
	@override String get device => 'စက်';
	@override String get online => 'အွန်လိုင်း';
	@override String get model => 'မော်ဒယ်';
	@override String get announced => 'မိမိကိုယ်ကို ကြေညာသည့်အမည်';
	@override String get services => 'ဖွင့်ထားသော ဝန်ဆောင်မှုများ';
	@override String get checkingServices => 'ဝန်ဆောင်မှုများ စစ်နေသည်';
	@override String get noServices => 'အသုံးများသော ဝန်ဆောင်မှု မတုံ့ပြန်ပါ';
	@override String get rename => 'အမည်ပြောင်းရန်';
	@override String get save => 'သိမ်းရန်';
	@override late final _Translations$devices$kinds$my kinds = _Translations$devices$kinds$my._(_root);
	@override String get details => 'ကွန်ရက်အသေးစိတ်';
	@override String get listView => 'စာရင်း';
	@override String get meshView => 'ကွန်ရက်ပုံ';
	@override String get offlineHeading => 'အော့ဖ်လိုင်း';
	@override String seen({required Object when}) => 'တွေ့ခဲ့သည် ${when}';
	@override String agoMinutes({required Object n}) => '${n} မိနစ်အကြာက';
	@override String agoHours({required Object n}) => '${n} နာရီအကြာက';
	@override String agoDays({required Object n}) => '${n} ရက်အကြာက';
	@override String get throughVpn => 'VPN မှတဆင့်';
	@override String get closer => 'နီးလေ = ပိုမြန်မြန်တုံ့ပြန်လေ';
	@override String get yours => 'ဒါ သင့်ဟာလား။';
	@override String get mine => 'ကျွန်ုပ်ဟာ';
	@override String get notMine => 'ကျွန်ုပ်ဟာ မဟုတ်';
	@override String get whatIsIt => 'ဒါ ဘာလဲ။';
	@override String ourGuess({required Object kind}) => 'ကျွန်ုပ်တို့ခန့်မှန်းချက်- ${kind}';
	@override String get groupPersonal => 'ဖုန်းနှင့် ကွန်ပျူတာများ';
	@override String get groupHome => 'အိမ်နှင့် မီဒီယာ';
	@override String get groupNetwork => 'ကွန်ရက်နှင့် စမတ်အိမ်';
	@override String onlineCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'အွန်လိုင်း ${n}',
	);
	@override String offlineCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'အော့ဖ်လိုင်း ${n}',
	);
	@override String toConfirm({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'အတည်ပြုရန် ${n}',
	);
}

// Path: ping
class _Translations$ping$my extends Translations$ping$en {
	_Translations$ping$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get askTitle => 'Host ကို ping လုပ်ရန်';
	@override String get askHint => 'example.com သို့မဟုတ် 192.168.1.10';
	@override String get title => 'Ping';
	@override String get router => 'Router';
	@override String get pause => 'ခဏရပ်';
	@override String get start => 'စတင်';
	@override String get host => 'Host';
	@override String get live => 'တိုက်ရိုက်';
	@override String get ago => 'စက္ကန့် ၆၀ အကြာက';
	@override String get min => 'အနိမ့်';
	@override String get avg => 'ပျမ်းမျှ';
	@override String get jitter => 'JITTER';
	@override String get loss => 'ဆုံးရှုံး';
	@override String get goodFor => 'အတွက် လုံလောက်သည်';
	@override String get calls => 'ဗီဒီယိုခေါ်ဆိုမှု';
	@override String get games => 'အွန်လိုင်းဂိမ်း';
	@override String get streaming => 'ထုတ်လွှင့်ကြည့်ရှုမှု';
	@override String get great => 'အလွန်ကောင်း';
	@override String get okay => 'အဆင်ပြေ';
	@override String get poor => 'အားနည်း';
	@override String get lost => 'ပျောက်';
	@override String get now => 'ယခု';
}

// Path: status
class _Translations$status$my extends Translations$status$en {
	_Translations$status$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get info => 'ဝန်ဆောင်မှုတိုင်းသို့ သုံးကြိမ်ချိတ်ပြီး အမြန်ဆုံးတုံ့ပြန်မှုကို ပြသည်။\n\nဤနေရာတွင် ပိတ်ထားသည်- တိုက်ရိုက်မတုံ့ပြန်သော်လည်း VPN ဖြင့် အလုပ်လုပ်သော ဝန်ဆောင်မှုကို သင့်ကွန်ရက် သို့မဟုတ် နိုင်ငံက ပိတ်ထားသည်။\n\nမှတ်တမ်း- ဤဖုန်းမှ နောက်ဆုံး ၂၄ နာရီ စစ်ဆေးမှုများ၊ ဤဖုန်းတွင်သာ သိမ်းသည်။';
	@override String get title => 'ဝန်ဆောင်မှု အခြေအနေ';
	@override String get checking => 'စစ်နေသည်';
	@override String get again => 'ထပ်စစ်ရန်';
	@override String get viaVpn => 'VPN ဖြင့် စစ်ထားသည်';
	@override String get direct => 'တိုက်ရိုက် စစ်ထားသည်';
	@override String get favourites => 'အကြိုက်ဆုံးများ';
	@override String get edit => 'ပြင်ရန်';
	@override String get last24 => 'နောက်ဆုံး ၂၄ နာရီ';
	@override String get ago => '၂၄ နာရီအကြာက';
	@override String get all => 'ဝန်ဆောင်မှုအားလုံး';
	@override String get pickFour => 'လေးခုအထိ ရွေးပါ';
	@override String get outage => 'VPN ဖြင့်ပင်- ပြတ်တောက်နေဖွယ်ရှိ';
	@override String get blocked => 'ဤကွန်ရက်တွင် ပိတ်ထားနိုင်သည်';
	@override String get connect => 'ချိတ်ဆက်ရန်';
	@override String get blockedShort => 'ပိတ်ထား';
	@override String get now => 'ယခု';
	@override String checks({required Object n}) => 'စစ်ဆေးမှု ${n} ကြိမ်';
	@override String andMore({required Object first, required Object n}) => '${first} နှင့် နောက်ထပ် ${n}';
	@override String notReachable({required Object who}) => '${who} ကို မရောက်နိုင်ပါ';
}

// Path: tools
class _Translations$tools$my extends Translations$tools$en {
	_Translations$tools$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get wifi => 'Wi-Fi';
	@override String get mobile => 'မိုဘိုင်းဒေတာ';
	@override String get ethernet => 'Ethernet';
	@override String get checking => 'စစ်နေသည်';
	@override String get offline => 'အော့ဖ်လိုင်း';
	@override String get title => 'ကိရိယာများ';
	@override String get networkDesc => 'လုံခြုံရေးစစ်ဆေးမှု၊ ဆိုက်များမြင်သည့်အရာ၊ လိုင်းအား၊ router နှင့် DNS။';
	@override String get internet => 'အင်တာနက်';
	@override String get speed => 'အမြန်နှုန်း စမ်းသပ်';
	@override String get speedDesc => 'ဒေါင်းလုဒ်၊ အပ်လုဒ်နှင့် ဗီဒီယိုအရည်အသွေး';
	@override String get ping => 'Ping';
	@override String get pingDesc => 'တိုက်ရိုက် တုံ့ပြန်ချိန်နှင့် jitter';
	@override String get status => 'ဝန်ဆောင်မှု အခြေအနေ';
	@override String get statusDesc => 'အက်ပ်ကို ဤနေရာမှ ရောက်နိုင်လား၊ ပိတ်ထားလား။';
	@override String get trace => 'Traceroute';
	@override String get traceDesc => 'ဆိုက်သို့သွားသော လမ်းရှိ မှတ်တိုင်တိုင်း';
	@override String get security => 'ဤကွန်ရက်';
	@override String get devices => 'ဤကွန်ရက်ရှိ စက်များ';
	@override String get devicesDesc => 'သင့် Wi-Fi တွင် ဘယ်သူရှိသလဲ';
	@override String get router => 'Router စစ်ဆေးခြင်း';
	@override String get routerDesc => 'သင့်စက်များ ဖွင့်ထားသော ပေါက်များ';
	@override String get ports => 'ဖွင့်ထားသော ပေါက်များ';
	@override String get portsDesc => 'စက် သို့မဟုတ် ဆာဗာရှိ အန္တရာယ်ရှိသော ပေါက်များ';
	@override String get utilities => 'အသုံးဝင်ကိရိယာများ';
	@override String get wifiScanner => 'Wi-Fi စကင်နာ';
	@override String get wifiDesc => 'ပတ်ဝန်းကျင်ရှိ ကွန်ရက်များနှင့် အရှင်းဆုံးချန်နယ်';
	@override String get wol => 'Wake on LAN';
	@override String get wolDesc => 'ဤကွန်ရက်ရှိ ကွန်ပျူတာကို ဖွင့်ရန်';
	@override String get passwordCheck => 'စကားဝှက် စစ်ဆေးခြင်း';
	@override String get passwordCheckDesc => 'ပေါက်ကြားခဲ့သလား။';
	@override String get linkCheck => 'လင့်ခ် စစ်ဆေးခြင်း';
	@override String get linkCheckDesc => 'ဖွင့်ရန် လုံခြုံလား။';
	@override String get breaches => 'ဒေတာပေါက်ကြားမှုများ';
	@override String get breachesDesc => 'မကြာသေးမီက ဘာပေါက်ကြားခဲ့သလဲ';
	@override String get blocked => 'ဘာတွေ ပိတ်ထားသလဲ';
	@override String get blockedDesc => 'ဤကွန်ရက်တွင် ပိတ်ထားသော ဆိုက်များ';
	@override String get helpTitle => 'တစ်စုံတစ်ဦးကို ချိတ်ဆက်ရန် ကူညီပါ';
	@override String get helpDesc => 'ပိတ်ဆို့ခံနိုင်ငံများရှိ လူများနှင့် bandwidth အနည်းငယ် မျှဝေပါ';
	@override String get helpInfo => 'သင့်ဖုန်းသည် Tor ကွန်ရက်အတွက် စေတနာ့ဝန်ထမ်း တံတားတစ်ခုဖြစ်သော Snowflake ဖြစ်လာသည်။ Tor ကို ပိတ်ဆို့ထားသော နိုင်ငံများရှိ လူများသည် ၎င်းမှတဆင့် လွတ်လပ်သော အင်တာနက်သို့ ရောက်ရှိသည်။ ၎င်းတို့သည် သင့်ဒေတာ သို့မဟုတ် အဆက်အသွယ်များကို မမြင်ရ၊ သင်လည်း ၎င်းတို့ဖွင့်သည့်အရာကို မမြင်ရပါ။ မူလအားဖြင့် ဒေတာကန့်သတ်မထားသော Wi-Fi ပေါ်တွင်နှင့် အားသွင်းနေစဉ်သာ လည်ပတ်ပြီး လစဉ်ကန့်သတ်ချက်တွင် ရပ်သည်။ ကူညီခဲ့သူများသည် သင့်ဖုန်းမှတဆင့် ချိတ်ဆက်ခဲ့သူများကို ရေတွက်ခြင်းဖြစ်ပြီး ၎င်းတို့အကြောင်း အခြားဘာမှ မသိမ်းပါ။';
	@override String get helpOnNow => 'ယခု ကူညီနေသည်';
	@override String get helpWaitingWifi => 'Wi-Fi ကို စောင့်နေသည်';
	@override String get helpWaitingCharging => 'အားသွင်းခြင်းကို စောင့်နေသည်';
	@override String get helpLimitReached => 'လစဉ်ကန့်သတ်ချက် ပြည့်ပြီ';
	@override String get helpStarting => 'စတင်နေသည်';
	@override String get helpedToday => 'ယနေ့ ကူညီခဲ့သူ';
	@override String get helpThisMonth => 'ဤလ';
	@override String get helpShared => 'မျှဝေပြီး';
	@override String get helpWifiOnly => 'Wi-Fi တွင်သာ';
	@override String get helpChargingOnly => 'အားသွင်းနေစဉ်သာ';
	@override String get helpDataLimit => 'ဒေတာကန့်သတ်ချက်';
	@override String get helpNoLimit => 'ကန့်သတ်ချက်မရှိ';
}

// Path: trace
class _Translations$trace$my extends Translations$trace$en {
	_Translations$trace$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get info => 'မှတ်တိုင်တစ်ခုစီသည် သင့်ဒေတာ ဆိုက်သို့သွားရာတွင် ဖြတ်သန်းသော router တစ်ခုဖြစ်သည်။\n\nတိတ်ဆိတ်သော မှတ်တိုင်များ- router အများအပြားသည် ဤစုံစမ်းမှုများကို ဘယ်တော့မှ မတုံ့ပြန်ပါ။ ပုံမှန်ဖြစ်ပြီး ချို့ယွင်းချက် မဟုတ်ပါ။\n\nVPN ဖွင့်ထားလျှင်- လမ်းကြောင်းသည် tunnel အတွင်းမှ စသဖြင့် သင့်ကွန်ရက်နှင့် ဝန်ဆောင်မှုပေးသူကို ဖျောက်ထားသည်။\n\nမည်သို့- အက်ပ်များ ဤပက်ကတ်များကို တိုက်ရိုက်မပို့နိုင်သဖြင့် Android ၏ ping ကိရိယာကို မှတ်တိုင်ကန့်သတ်ချက်ဖြင့် သုံးသည်။';
	@override String get title => 'Traceroute';
	@override String get stop => 'ရပ်ရန်';
	@override String get trace => 'လိုက်ကြည့်ရန်';
	@override String get again => 'ထပ်လိုက်ကြည့်ရန်';
	@override String get destination => 'ဦးတည်ရာ';
	@override String get hops => 'မှတ်တိုင်များ';
	@override String get answered => 'တုံ့ပြန်ခဲ့';
	@override String get total => 'စုစုပေါင်း';
	@override String get thisPhone => 'ဤဖုန်း';
	@override String get silentOne => 'တိတ်ဆိတ်သော မှတ်တိုင် ၁ ခု';
	@override String get yourRouter => 'သင့် router';
	@override String ms({required Object n}) => '${n} ms';
	@override String silentMany({required Object n}) => 'တိတ်ဆိတ်သော မှတ်တိုင် ${n} ခု';
	@override String hop({required Object n}) => 'မှတ်တိုင် ${n}';
	@override String slowest({required Object ms, required Object hop}) => 'နှောင့်နှေးမှု အများစု ${ms} ms ကို မှတ်တိုင် ${hop} တွင် ပေါင်းထည့်သည်- များသောအားဖြင့် နိုင်ငံများကြား ကေဘယ်ရှည် သို့မဟုတ် လူများသော လိုင်း။';
	@override String get popular => 'လူကြိုက်များ';
	@override String get recent => 'မကြာသေးမီက';
	@override String get clearRecent => 'မကြာသေးမီကများ ရှင်းရန်';
	@override String hopsCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'မှတ်တိုင် ${n} ခု',
	);
}

// Path: ports
class _Translations$ports$my extends Translations$ports$en {
	_Translations$ports$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get ftpNote => 'စကားဝှက်များကို ကုဒ်မပြောင်းဘဲ ပို့သည်။';
	@override String get sshNote => 'အဝေးမှ ဝင်ရောက်ခြင်း။ သင်ထည့်သွင်းထားပါက အဆင်ပြေသည်။';
	@override String get telnetNote => 'ကုဒ်မပြောင်းထားသော အဝေးမှဝင်ရောက်ခြင်း၊ botnet များ နှစ်သက်သည်။';
	@override String get dnsNote => 'router တွင် ပုံမှန်ဖြစ်သည်။';
	@override String get web => 'ဝဘ် (HTTP)';
	@override String get webNote => 'များသောအားဖြင့် router စီမံခန့်ခွဲမှုစာမျက်နှာ။';
	@override String get webTls => 'ဝဘ် (HTTPS)';
	@override String get smb => 'Windows ဖိုင်မျှဝေခြင်း';
	@override String get smbNote => 'အင်တာနက်သို့ ဘယ်တော့မှ မဖွင့်ထားသင့်ပါ။';
	@override String get rtsp => 'RTSP ကင်မရာ ထုတ်လွှင့်မှု';
	@override String get rtspNote => 'ဤနေရာတွင် ကင်မရာက ထုတ်လွှင့်နေနိုင်သည်။';
	@override String get upnpNote => 'စက်များကို router ပေါက်များ ကိုယ်တိုင်ဖွင့်ခွင့်ပေးသည်။';
	@override String get rdp => 'Remote Desktop';
	@override String get rdpNote => 'အသုံးများသော ချိုးဖောက်ဝင်ရောက်မှု လမ်းကြောင်း။';
	@override String get vncNote => 'မျက်နှာပြင်မျှဝေခြင်း၊ မကြာခဏ စကားဝှက်မရှိ။';
	@override String get tr069Note => 'ISP ၏ အဝေးမှ စီမံခန့်ခွဲမှု။';
	@override String get webAlt => 'ဝဘ် (alt)';
	@override String get webAltTls => 'ဝဘ် (alt HTTPS)';
	@override String get title => 'ဖွင့်ထားသော ပေါက်များ';
	@override String get check => 'ပေါက်များ စစ်ရန်';
	@override String get address => 'စက် သို့မဟုတ် ဆာဗာ လိပ်စာ';
	@override String get risky => 'အန္တရာယ်ရှိ';
	@override String get review => 'စစ်ကြည့်ပါ';
	@override String get normal => 'ပုံမှန်';
	@override String info({required Object n}) => 'အိမ်သုံး router နှင့် စက်များတွင် အရေးကြီးသော ပေါက် ${n} ခုကို စစ်ပြီး ဖွင့်ထားသည့် တစ်ခုစီကို ရှင်းပြသည်။\n\nသင်ပိုင်ဆိုင်သော သို့မဟုတ် စီမံသော စက်နှင့် ဆာဗာများကိုသာ စစ်ပါ။';
	@override String checking({required Object n}) => 'ပေါက် ${n} ခု စစ်နေသည်';
	@override String yourRouter({required Object ip}) => 'သင့် router သည် ${ip}';
	@override String noneOpen({required Object host}) => '${host} တွင် အသုံးများသော ပေါက် မဖွင့်ထားပါ။';
	@override String summary({required Object n, required Object open}) => 'စစ်ထားသော ${n} ခုအနက် ${open} ခု ဖွင့်ထား';
	@override String riskyCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'အန္တရာယ်ရှိ ${n} ခု',
	);
	@override String get noneRisky => 'အန္တရာယ်ရှိသည့်အရာ မရှိ';
}

// Path: wifi
class _Translations$wifi$my extends Translations$wifi$en {
	_Translations$wifi$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get title => 'Wi-Fi စကင်နာ';
	@override String get allow => 'Wi-Fi စစ်ဆေးခြင်း ခွင့်ပြုရန်';
	@override String get needsPermission => 'တည်နေရာ ခွင့်ပြုချက် လိုသည်။';
	@override String get scanning => 'စစ်နေသည်';
	@override String get again => 'ထပ်စစ်ရန်';
	@override String get failed => 'စစ်ဆေးမှု မအောင်မြင်ပါ';
	@override String get none => 'ကွန်ရက် မတွေ့ပါ။ တည်နေရာဝန်ဆောင်မှု ပိတ်ထားနိုင်သည်။';
	@override String get hidden => 'ဖျောက်ထားသော ကွန်ရက်';
	@override String nearby({required Object n}) => 'အနီးတွင် ကွန်ရက် ${n} ခု';
	@override String get permissionInfo => 'Android သည် အနီးရှိ Wi-Fi ကွန်ရက်များကို တည်နေရာခွင့်ပြုချက်ရှိသော အက်ပ်များကိုသာ ပြသည်။ G VPN သည် ၎င်းကို ဤဖုန်းတွင် ကွန်ရက်များ စာရင်းပြုစုရန်သာ သုံးသည်။';
	@override String get info => 'ဖုန်း၏ နောက်ဆုံးစစ်ဆေးမှုမှ ကွန်ရက်များကို ပြသည်။ Android သည် တစ်မိနစ်လျှင် စစ်ဆေးမှု အနည်းငယ်သာ ခွင့်ပြုသဖြင့် ချက်ချင်းပြန်စစ်ပါက စာရင်းတူကို ပြနိုင်သည်။ အကြံပြုချန်နယ်သည် မထပ်သော 1၊ 6 နှင့် 11 အနက် အရှင်းဆုံးဖြစ်သည်။';
	@override String get airMap => 'လေထုမြေပုံ';
	@override String get channels => 'ချန်နယ်များ';
	@override String get list => 'စာရင်း';
	@override String get secure => 'လုံခြုံ';
	@override String get weakLabel => 'အားနည်း';
	@override String get openLabel => 'ဖွင့်ထား';
	@override String get sizeIsWidth => 'အရွယ် = ချန်နယ်အကျယ်';
	@override String get strongest => 'အအားကောင်းဆုံး';
	@override String get openNearby => 'အနီးရှိ ဖွင့်ထားသည်များ';
	@override String get onYourChannel => 'သင့်ချန်နယ်ပေါ်တွင်';
	@override String get noneNearby => 'မရှိ';
	@override String get verdictOpen => 'အနီးရှိ မည်သူမဆို ပို့သည့်အရာကို ဖတ်နိုင်သည်';
	@override String get verdictWep => 'လုံခြုံရေးဟောင်း၊ ချိုးဖောက်ရလွယ်';
	@override String get verdictWpa => 'လုံခြုံရေးဟောင်း';
	@override String get verdictWps => 'WPS ဖွင့်ထားသည်- ဝင်ရောက်ရ ပိုလွယ်';
	@override String get verdictGood => 'ကောင်းစွာ ကာကွယ်ထားသည်';
	@override String get maker => 'ထုတ်လုပ်သူ';
	@override String get address => 'ဟာ့ဒ်ဝဲလိပ်စာ';
	@override String get privateAddress => 'ကိုယ်ရေးလုံခြုံမှုအတွက် router က ဖန်တီးထားသည်';
	@override String get you => 'သင်';
	@override String onClear({required Object name}) => '${name} သည် ရှင်းသော ချန်နယ်ပေါ်တွင်ရှိသည်';
	@override String move({required Object name, required Object n}) => '${name} ကို ချန်နယ် ${n} သို့ ရွှေ့ပါ';
	@override String get clear => 'ရှင်း';
	@override String get busy => 'အလုပ်များ';
	@override String get crowded => 'ကျပ်';
	@override String get allBands => 'band အားလုံး';
	@override String get openOnly => 'ဖွင့်ထားသည်များသာ';
	@override String count({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'ကွန်ရက် ${n} ခု',
	);
}

// Path: errors
class _Translations$errors$my extends Translations$errors$en {
	_Translations$errors$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get notAuthorized => 'VPN ခွင့်ပြုချက် မရပါ။';
	@override String get turnedOff => 'စနစ် သို့မဟုတ် အခြားအက်ပ်က VPN ကို ပိတ်လိုက်သည်။';
	@override String get busy => 'ခွင့်ပြုချက်တောင်းခံမှု ဖွင့်ထားပြီးဖြစ်သည်။';
	@override String get cancelled => 'ချိတ်ဆက်မှု ပယ်ဖျက်လိုက်သည်။';
	@override String badConfig({required Object error}) => 'ဤဆာဗာ config မမှန်ကန်ပါ: ${error}';
	@override String get timeout => 'ဆာဗာ မတုံ့ပြန်ပါ။';
	@override String get refused => 'ဆာဗာက ချိတ်ဆက်မှုကို ငြင်းဆိုသည်။';
	@override String failed({required Object error}) => 'ချိတ်ဆက်၍ မရပါ: ${error}';
	@override String get tryAnother => 'အသိုင်းအဝိုင်းဆာဗာများ ပေါ်လိုက်ပျောက်လိုက်ဖြစ်သည်၊ အခြားတစ်ခု စမ်းပါ။';
	@override String get downloadFailed => 'ဤဆာဗာ၏ ဆက်တင်များကို ဒေါင်းလုဒ်မရပါ။ ချိတ်ဆက်မှုကို စစ်ပါ သို့မဟုတ် အခြားဆာဗာ ရွေးပါ။';
}

// Path: scan
class _Translations$scan$my extends Translations$scan$en {
	_Translations$scan$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get mobile => 'မိုဘိုင်းဒေတာ';
	@override String get ping => 'PING';
	@override String get noReply => 'တုံ့ပြန်မှုမရှိ';
	@override String get dns => 'DNS';
	@override String get dnsQuad9 => 'Quad9၊ tunnel';
	@override String get dnsTunnel => 'tunnel အတွင်း';
	@override String get privateDns => 'Private DNS';
	@override String get dnsIsp => 'ISP: မြင်ရသည်';
	@override String get network => 'ကွန်ရက်';
	@override String get offline => 'အော့ဖ်လိုင်း';
	@override String get open => 'ဖွင့်ထား၊ စကားဝှက်မရှိ';
	@override String get wep => 'WEP၊ ချိုးဖောက်ခံရ';
	@override String get owe => 'ဖွင့်ထား၊ ကုဒ်ပြောင်းထား';
	@override String get enterprise => 'လုပ်ငန်းသုံး';
	@override String get unknown => 'မသိ';
	@override String get wifi => 'WI-FI';
	@override String get signIn => 'ဝင်ရောက်ရန် စာမျက်နှာ';
	@override String ms({required Object n}) => '${n} ms';
	@override String covered({required Object what}) => '${what}၊ ကာကွယ်ထား';
}

// Path: legal
class _Translations$legal$my extends Translations$legal$en {
	_Translations$legal$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get privacy => 'ကိုယ်ရေးလုံခြုံမှု မူဝါဒ';
	@override String get terms => 'အသုံးပြုမှု စည်းကမ်းများ';
	@override String get licences => 'Open-source လိုင်စင်များ';
}

// Path: update
class _Translations$update$my extends Translations$update$en {
	_Translations$update$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get ready => 'အပ်ဒိတ် အဆင်သင့်ဖြစ်ပြီ';
	@override String get restart => 'ပြန်စရန်';
}

// Path: details
class _Translations$details$my extends Translations$details$en {
	_Translations$details$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get share => 'မျှဝေရန်';
	@override String connectedFor({required Object n}) => 'ချိတ်ထားသည် · ${n} မိနစ်';
	@override String get notConnected => 'မချိတ်ထား';
	@override String get downloaded => 'ဒေါင်းလုဒ်';
	@override String get uploaded => 'အပ်လုဒ်';
	@override String get lastUsed => 'နောက်ဆုံးသုံး';
	@override String get connection => 'ချိတ်ဆက်မှု';
	@override String get protocol => 'ပရိုတိုကော';
	@override String get address => 'သင့်လိပ်စာ';
	@override String get dns => 'DNS';
	@override String get routes => 'လမ်းကြောင်းများ';
	@override String get allTraffic => 'ဒေတာအားလုံး';
	@override String someRoutes({required Object n}) => 'ကွန်ရက် ${n} ခု';
	@override String get keepalive => 'Keepalive';
	@override String get serverKey => 'ဆာဗာသော့';
	@override String get copy => 'ကူးယူရန်';
	@override String get copied => 'ကူးယူပြီး';
	@override String get manage => 'စီမံရန်';
	@override String get export => 'အရန်သိမ်းရန် ထုတ်ယူရန်';
	@override String get exportSub => 'သင့်ဆာဗာအားလုံး ဖိုင်တစ်ခုတည်းတွင်';
}

// Path: share
class _Translations$share$my extends Translations$share$en {
	_Translations$share$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String title({required Object name}) => '${name} ကို မျှဝေရန်';
	@override String get sameKey => 'ဤသည် ဤဖုန်း၏သော့ကို မျှဝေသည်။ ၎င်းရှိသူ မည်သူမဆို သင့်ဆာဗာကို သင့်အနေဖြင့် သုံးနိုင်ပြီး တစ်ကြိမ်လျှင် စက်တစ်ခုသာ ချိတ်နိုင်သည်။';
	@override String get scanHint => 'အခြားဖုန်းတွင်: G VPN၊ ဆာဗာများ၊ QR စကင်န်။ သိမ်းထားသောပုံလည်း ရသည်။';
	@override String get saveImage => 'ပုံသိမ်းရန်';
	@override String get send => 'ပို့ရန်';
	@override String get appTitle => 'G VPN ကို မျှဝေရန်';
	@override String get appInfo => 'Google Play ရောက်ရန်ခက်သော နေရာများတွင် အက်ပ်ကိုယ်တိုင်ကို ပို့ပါ- Nearby Share သို့မဟုတ် Bluetooth ဖြင့် ဖုန်းမှဖုန်းသို့ အင်တာနက်မလိုဘဲ သွားသည်။ အခြားဖုန်းက ထိုရင်းမြစ်မှ ထည့်သွင်းခွင့် တောင်းနိုင်သည်။ သို့မဟုတ် လင့်ခ်ပို့ပါ၊ ကုဒ်ကို စကင်န်ဖတ်ခိုင်းပါ။';
	@override String get appScanHint => 'Google Play တွင်ဖွင့်ရန် စကင်န်ဖတ်ပါ';
	@override String get appSendApp => 'အက်ပ်ကို ပို့ရန်';
	@override String appSendAppSub({required Object size}) => 'အင်တာနက်မလို · ${size}';
	@override String get appDownload => 'ဒေါင်းလုဒ်လင့်ခ် ပို့ရန်';
	@override String get appDownloadSub => 'Google Play မပါဘဲ အလုပ်လုပ်သည်';
	@override String get appSendLink => 'လင့်ခ် ပို့ရန်';
	@override String get appSendLinkSub => 'Google Play လင့်ခ်';
	@override String appMessage({required Object url}) => 'G VPN: အခမဲ့ VPN နှင့် Onion မုဒ်။ ${url}';
}

// Path: add
class _Translations$add$my extends Translations$add$en {
	_Translations$add$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get title => 'ဆာဗာ ထည့်ရန်';
	@override String get subtitle => 'မည်သည့် WireGuard ဆာဗာမဆို: router၊ VPS သို့မဟုတ် အိမ်ဆာဗာ။';
	@override String get camera => 'ကင်မရာဖြင့် စကင်န်';
	@override String get cameraSub => 'အခြားမျက်နှာပြင်ပေါ်ရှိ QR';
	@override String get image => 'ပုံမှ';
	@override String get imageSub => 'Screenshot သို့မဟုတ် သိမ်းထားသောဓာတ်ပုံ';
	@override String get noQr => 'ထိုပုံတွင် QR ကုဒ် မတွေ့ပါ။';
	@override String get tip => 'QR ကို WhatsApp သို့မဟုတ် Telegram တွင် ရခဲ့သလား။ ပုံပေါ်ရှိ မျှဝေရန်ကို နှိပ်ပြီး G VPN ကို ရွေးပါ။';
}

// Path: backup
class _Translations$backup$my extends Translations$backup$en {
	_Translations$backup$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String restored({required Object n}) => 'ဆာဗာ ${n} ခု ပြန်ရပြီ';
	@override String get nothingNew => 'ဤဆာဗာများ ရှိပြီးသား';
}

// Path: gs
class _Translations$gs$my extends Translations$gs$en {
	_Translations$gs$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get proRequired => 'G Servers သည် G VPN Pro စာရင်းသွင်းသူများအတွက်ဖြစ်သည်။';
	@override String get off => 'G Servers ကို ယခု ပိတ်ထားသည်။';
	@override String get network => 'G Servers သို့ မရောက်နိုင်ပါ။ ချိတ်ဆက်မှုကို စစ်ပြီး ထပ်စမ်းပါ။';
	@override String get active => 'အသုံးပြုနေ';
	@override String get servers => 'G Servers';
	@override String busy({required Object n}) => '${n}% အလုပ်များ';
	@override String get offline => 'အော့ဖ်လိုင်း';
	@override String get devices => 'သင့်စက်များ';
	@override String subtitle({required Object country}) => 'G Server · ${country} · WireGuard';
	@override String get busyLabel => 'အလုပ်များမှု';
	@override String get status => 'အခြေအနေ';
	@override String get online => 'အွန်လိုင်း';
	@override String get onThisServer => 'ဤဆာဗာပေါ်တွင်';
	@override String get thisPhone => 'ဤဖုန်း';
	@override String get added => 'ထည့်ပြီး · သော့ကို ဤနေရာတွင် ဖန်တီး';
	@override String get notAdded => 'ချိတ်ဆက်သည့်အခါ ထည့်မည်';
	@override String get logs => 'လုပ်ဆောင်ချက် မှတ်တမ်း';
	@override String get noneKept => 'မသိမ်းပါ';
	@override String get privacy => 'ဆာဗာသည် ဤဖုန်းကို ၎င်း၏ public key ဖြင့်သာ သိသည်။ သင်ဝင်ရောက်သော ဆိုက်များ သို့မဟုတ် ပို့သောဒေတာကို မှတ်တမ်းမတင်ပါ။';
	@override String get stepPro1 => 'Google အကောင့်တူဖြင့် ဝင်ထားသော ဖုန်းတွင် G VPN ကို ထည့်သွင်းပါ။';
	@override String get stepPro2 => 'Pro တက်ဘ်ကို ဖွင့်ပါ။ Pro သည် အလိုအလျောက်ပွင့်သည်၊ သို့မဟုတ် ပြန်ယူရန်ကို နှိပ်ပါ။';
	@override String get step3 => 'ချိတ်ဆက်ရန်ကို နှိပ်ပါ။ ဖုန်းက သော့ဖန်တီးပြီး G Servers သို့ ထည့်သွင်းခံရသည်။ QR မလို၊ ကုဒ်မလို။';
	@override String get stepFree1 => 'ဖုန်းတွင် G VPN ကို ထည့်သွင်းပါ။';
	@override String get stepFree2 => 'Pro တက်ဘ်ကို ဖွင့်ပါ။';
	@override String get devicesIntroPro => 'Pro သည် သင့် Google အကောင့်နှင့်အတူ ပါသည်။ ဖုန်းတိုင်းတွင် ကိုယ်ပိုင်သော့ရှိသဖြင့် တစ်ခုနှင့်တစ်ခု မဖြုတ်ချပါ။';
	@override String get devicesIntroFree => 'ဖုန်းတိုင်းတွင် ကိုယ်ပိုင်သော့ရှိသဖြင့် တစ်ခုနှင့်တစ်ခု မဖြုတ်ချပါ။';
	@override String get otherPhone => 'အခြားဖုန်း';
	@override String lastConnected({required Object when}) => 'နောက်ဆုံးချိတ်ခဲ့သည် ${when}';
	@override String get noDevices => 'G Server သို့ တစ်ကြိမ်ချိတ်ပါ၊ သင့်ဖုန်းများ ဤနေရာတွင် ပေါ်လာမည်။';
	@override String get addTitle => 'ဖုန်းထည့်ရန် သို့မဟုတ် ပြန်ထည့်သွင်းရန်';
	@override String idle({required Object n}) => 'ရက် ${n} ရက် မချိတ်ဆက်သော ဖုန်းကို G Servers မှ အလိုအလျောက် ဖယ်ရှားသဖြင့် ဖုန်းဟောင်းက နေရာမယူပါ။';
	@override String limitNote({required Object n}) => 'အစီအစဉ်တစ်ခုလျှင် ဖုန်း ${n} လုံးအထိ။';
	@override String fullTitle({required Object n}) => 'နေရာ ${n} ခုလုံး ပြည့်နေသည်';
	@override String get fullBody => 'မသုံးတော့သော ဖုန်းကို ဖယ်ရှားပါ၊ ဤဖုန်း ချက်ချင်း ချိတ်ဆက်မည်။';
	@override String get busyNow => 'ယခု ဖုန်းအသစ် များလွန်းသည်။ ခဏနေမှ ထပ်စမ်းပါ။';
	@override String get serverFull => 'ဤဆာဗာ ပြည့်နေသည်။ အခြား G Server စမ်းပါ။';
	@override String get ping => 'PING';
	@override String get last24 => 'အလုပ်များမှု၊ နောက်ဆုံး ၂၄ နာရီ';
	@override String get noHistory => 'ဆာဗာကို တစ်နေ့တာ သုံးသည်နှင့်အမျှ ဇယား ပြည့်လာမည်။';
	@override String chartLabel({required Object max}) => 'နောက်ဆုံး ၂၄ နာရီ အလုပ်များမှု၊ အများဆုံး ${max} ရာခိုင်နှုန်း';
	@override String get hoursAgo => '၂၄ နာရီအကြာက';
	@override String get now => 'ယခု';
	@override String get included => 'ပါဝင်သည်';
	@override String get perkServers => 'မြန်ဆန်၍ လျှို့ဝှက်သော ဆာဗာများ';
	@override String get perkServersSub => 'WireGuard၊ ကျွန်ုပ်တို့လည်ပတ်၊ လုပ်ဆောင်ချက်မှတ်တမ်းမရှိ';
	@override String get perkLinks => 'အကန့်အသတ်မဲ့ လင့်ခ်စစ်ဆေးမှု';
	@override String get perkLinksSub => 'သင့်ထံပို့သော လင့်ခ်တိုင်းကို စစ်ပါ';
	@override String devicesOf({required Object limit, required Object used}) => 'သင့်စက်များ · ${limit} အနက် ${used}';
	@override String get eachKey => 'ဖုန်းတိုင်းတွင် ကိုယ်ပိုင်သော့';
	@override String get connected => 'ချိတ်ထားသည်';
	@override String get bestNow => 'ယခု သင့်အတွက် အကောင်းဆုံး';
	@override String get logsShort => 'မှတ်တမ်း';
	@override String get howConnects => 'ချိတ်ဆက်ပုံ';
	@override String get howConnectsInfo => 'စံ သည် ရိုးရိုး WireGuard ဖြစ်ပြီး အမြန်ဆုံးဖြစ်သည်။\n\nလျှို့ဝှက် သည် VPN ကို ပိတ်ဆို့သော ကွန်ရက်များအတွက် ဤသည် VPN ဖြစ်ကြောင်း ဖုံးကွယ်ပေးသည်။ လူသိများသော ဆိုက်သို့ သာမန် HTTPS နှင့်တူသော Reality ကို အရင်စမ်းပြီး၊ ထို့နောက် အမှတ်အသားများ ဖယ်ထားသော WireGuard ဖြစ်သည့် AmneziaWG ကို စမ်းသည်။\n\nအလိုအလျောက် သည် VPN ကို ကျယ်ကျယ်ပြန့်ပြန့် ပိတ်ဆို့ထားသည့်နေရာတွင် လျှို့ဝှက်ကို အရင်သုံးပြီး အခြားနေရာများတွင် စံကို သုံးကာ စံ မဖြတ်ကျော်နိုင်ပါက လျှို့ဝှက်သို့ ကိုယ်တိုင်ပြောင်းသည်။';
	@override String get modeAuto => 'အလိုအလျောက်';
	@override String get modeAutoSub => 'ဤနေရာအတွက် အကောင်းဆုံး';
	@override String get modeStandard => 'စံ';
	@override String get modeStandardSub => 'အမြန်ဆုံး';
	@override String get modeStealth => 'လျှို့ဝှက်';
	@override String get modeStealthSub => 'ပိတ်ဆို့ရခက်';
	@override String stealthVia({required Object way}) => 'လျှို့ဝှက် · ${way}';
}

// Path: map
class _Translations$map$my extends Translations$map$en {
	_Translations$map$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get open => 'မြေပုံဖွင့်ရန်';
	@override String get searchCountries => 'နိုင်ငံ ရှာရန်';
	@override String get noMatch => 'ကိုက်ညီသော နိုင်ငံ မရှိ';
	@override String get locate => 'ကျွန်ုပ်၏တည်နေရာ';
	@override String get list => 'စာရင်း';
	@override String get map => 'မြေပုံ';
	@override String freeServers({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'အခမဲ့ဆာဗာ ${n} ခု',
	);
	@override late final _Translations$map$grade$my grade = _Translations$map$grade$my._(_root);
	@override String get switchTo => 'ပြောင်းရန်';
	@override String freeServer({required Object n}) => 'အခမဲ့ဆာဗာ ${n}';
	@override String get best => 'အကောင်းဆုံး';
	@override String gServers({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'G Server ${n} ခု',
	);
}

// Path: stats
class _Translations$stats$my extends Translations$stats$en {
	_Translations$stats$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get thisWeek => 'ဤအပတ်';
	@override String get time => 'အချိန်';
	@override String get data => 'ဒေတာ';
	@override String get protected => 'ကာကွယ်ထား';
	@override String get throughVpn => 'VPN မှတဆင့်';
	@override String get seeDetails => 'အသေးစိတ်ကြည့်ရန်';
	@override String get title => 'စာရင်းအင်း';
	@override String get week => 'အပတ်';
	@override String get month => 'လ';
	@override String get protectedLabel => 'ကာကွယ်ထား';
	@override String get dataUsed => 'သုံးခဲ့သော ဒေတာ';
	@override String get byServer => 'ဆာဗာအလိုက်';
	@override String get onPhone => 'ဤဖုန်းတွင်သာ သိမ်းသည်';
	@override String get reset => 'ပြန်စရန်';
	@override String get resetTitle => 'စာရင်းအင်း ပြန်စမလား။';
	@override String get resetBody => 'ဤဖုန်းရှိ ကာကွယ်ချိန်နှင့် ဒေတာကို ရှင်းသည်။ ပြန်ပြင်၍ မရပါ။';
	@override String hm({required Object h, required Object m}) => '${h} နာရီ ${m} မိနစ်';
	@override String m({required Object m}) => '${m} မိနစ်';
	@override String get empty => 'ရေတွက်ရန် ချိတ်ဆက်ပါ။';
}

// Path: recents
class _Translations$recents$my extends Translations$recents$en {
	_Translations$recents$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get title => 'မကြာသေးမီက';
	@override String get allServers => 'ဆာဗာအားလုံး';
	@override String get free => 'အခမဲ့ဆာဗာ';
	@override String get yours => 'သင့်ဆာဗာ';
	@override String get gserver => 'G Server';
}

// Path: presets
class _Translations$presets$my extends Translations$presets$en {
	_Translations$presets$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get title => 'ကြိုတင်သတ်မှတ်ချက်များ';
	@override String get all => 'အားလုံး';
	@override String get newPreset => 'သတ်မှတ်ချက်အသစ်';
	@override String get edit => 'သတ်မှတ်ချက် ပြင်ရန်';
	@override String get name => 'အမည်';
	@override String get namePlaceholder => 'ကျွန်ုပ်၏ သတ်မှတ်ချက်';
	@override String get server => 'ဆာဗာ';
	@override String get fastestOption => 'အမြန်ဆုံး';
	@override String get countryOption => 'နိုင်ငံ';
	@override String get pickCountry => 'နိုင်ငံ ရွေးပါ';
	@override String get skipMyCountry => 'ကျွန်ုပ်နိုင်ငံကို ကျော်ရန်';
	@override String get notMine => 'ကျွန်ုပ်နိုင်ငံ မဟုတ်';
	@override String get protocol => 'ပရိုတိုကော';
	@override String get auto => 'အလိုအလျောက်';
	@override String get tryNext => 'ပိတ်ထားပါက နောက်ဆာဗာ စမ်းရန်';
	@override String get shield => 'အကာအကွယ်';
	@override String get followRules => 'စည်းမျဉ်းများအတိုင်း';
	@override String get allApps => 'အက်ပ်တိုင်း VPN မှတဆင့်';
	@override String get allAppsShort => 'အက်ပ်အားလုံး';
	@override String get save => 'သိမ်းရန်';
	@override String get delete => 'ဖျက်ရန်';
	@override String get reset => 'မူလအတိုင်း ပြန်ထားရန်';
	@override String get none => 'ယခု ဤသတ်မှတ်ချက်နှင့် ကိုက်ညီသော အခမဲ့ဆာဗာ မရှိပါ။';
	@override late final _Translations$presets$names$my names = _Translations$presets$names$my._(_root);
	@override String get where => 'နေရာ';
	@override String get protection => 'ကာကွယ်မှု';
	@override String get connection => 'ချိတ်ဆက်မှု';
	@override String get newChip => 'အသစ်';
}

// Path: shield
class _Translations$shield$my extends Translations$shield$en {
	_Translations$shield$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get title => 'အကာအကွယ်';
	@override String get sub => 'ချိတ်ဆက်ထားစဉ် အလုပ်လုပ်သည်';
	@override String get off => 'ပိတ်';
	@override String get offSub => 'ဆာဗာ၏ ကိုယ်ပိုင် DNS';
	@override String get malware => 'မဲလ်ဝဲ';
	@override String get malwareSub => 'အန္တရာယ်ရှိနှင့် လိမ်လည်ဆိုက်များကို ပိတ်သည်';
	@override String get family => 'မဲလ်ဝဲနှင့် လူကြီးဆိုက်များ';
	@override String get familySub => 'လူကြီးအကြောင်းအရာကိုပါ ပိတ်သည်';
	@override String get custom => 'စိတ်ကြိုက် DNS';
	@override String get customSub => 'ကိုယ်ပိုင် DNS ဆာဗာများ';
	@override String get customHint => 'IP လိပ်စာ၊ ဥပမာ 1.1.1.1';
	@override String get invalid => 'IP လိပ်စာ တစ်ခု သို့မဟုတ် နှစ်ခု ထည့်ပါ။';
}

// Path: checks
class _Translations$checks$my extends Translations$checks$en {
	_Translations$checks$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get title => 'လုံခြုံရေး စစ်ဆေးမှုများ';
	@override String get password => 'စကားဝှက်';
	@override String get link => 'လင့်ခ်';
	@override String get pwTitle => 'ပေါက်ကြားခဲ့သလား။';
	@override String get pwHint => 'စစ်မည့်စကားဝှက်';
	@override String get showPassword => 'စကားဝှက် ပြရန်';
	@override String get hidePassword => 'စကားဝှက် ဖျောက်ရန်';
	@override String get check => 'စစ်ရန်';
	@override String get leaked => 'ပေါက်ကြားမှုများတွင် တွေ့သည်';
	@override String seen({required Object n}) => '${n} ကြိမ် တွေ့ခဲ့သည်';
	@override String get leakedAdvice => 'သုံးသည့်နေရာတိုင်းတွင် ပြောင်းပါ၊ အီးမေးလ်နှင့် ဘဏ်မှ စပါ။';
	@override String get notFound => 'သိရှိထားသော ပေါက်ကြားမှုများတွင် မရှိ';
	@override String get notFoundAdvice => 'ကောင်းသောလက္ခဏာ၊ အာမခံချက်မဟုတ်ပါ။ အကောင့်တိုင်းအတွက် မတူညီသော စကားဝှက် သုံးပါ။';
	@override String get failed => 'စစ်၍ မရပါ။ ထပ်စမ်းပါ။';
	@override String get private => 'သင့်စကားဝှက် ဤဖုန်းမှ ဘယ်တော့မှ မထွက်ပါ';
	@override String get linkTitle => 'ဤလင့်ခ် လုံခြုံလား။';
	@override String get linkHint => 'စစ်မည့်လင့်ခ်';
	@override String get paste => 'ကူးထည့်ရန်';
	@override String get danger => 'အန္တရာယ်ရှိသော လင့်ခ်';
	@override String get dangerAdvice => 'မဖွင့်ပါနှင့်၊ မည်သည့်အချက်အလက်မျှ မထည့်ပါနှင့်။';
	@override String get clear => 'သိရှိထားသော မဲလ်ဝဲ သို့မဟုတ် လိမ်လည်မှုစာရင်းတွင် မရှိ';
	@override String get clearAdvice => 'မည်သည့်နေရာတွင်မဆို ဝင်ရောက်မီ လိပ်စာကို ကြည့်ပါ။';
	@override String get goesTo => 'သွားရာ';
	@override String get redirects => 'လမ်းလွှဲမှုများ';
	@override String get invalid => 'ဝဘ်လိပ်စာနှင့် မတူပါ။';
	@override String get busy => 'စစ်ဆေးမှု များလွန်းသည်။ ခဏနေမှ ထပ်စမ်းပါ။';
	@override String get unavailable => 'လင့်ခ်စစ်ဆေးမှု ယခု မရနိုင်ပါ။';
	@override String get listed => 'မဲလ်ဝဲ သို့မဟုတ် လိမ်လည်မှုဖြင့် လူသိများ';
	@override String get missing => 'ဤလိပ်စာတွင် ဝဘ်ဆိုက် မရှိ';
	@override String get missingAdvice => 'စာလုံးပေါင်းကို စစ်ပါ- လိမ်လည်သူများ အလားတူလိပ်စာများ သုံးလေ့ရှိသည်။';
	@override String left({required Object total, required Object n}) => 'ဤလ အခမဲ့စစ်ဆေးမှု ${total} အနက် ${n} ကျန်သည်';
	@override String get usedUp => 'ဤလ၏ အခမဲ့ လင့်ခ်စစ်ဆေးမှုများ ကုန်ပြီ';
	@override String get usedUpSub => 'Pro တွင် လင့်ခ်စစ်ဆေးမှု အကန့်အသတ်မဲ့။ အခမဲ့စစ်ဆေးမှုများ ၁ ရက်နေ့တွင် ပြန်ရမည်။';
	@override String get getPro => 'Pro ရယူရန်';
}

// Path: toolSettings
class _Translations$toolSettings$my extends Translations$toolSettings$en {
	_Translations$toolSettings$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get title => 'ကိရိယာ ဆက်တင်များ';
	@override String get askMobile => 'မိုဘိုင်းဒေတာဖြင့် အမြန်နှုန်းမစမ်းမီ မေးရန်';
	@override String get askMobileSub => 'မြန်သောချိတ်ဆက်မှုတွင် စမ်းသပ်မှုသည် 100 MB ကျော် သုံးနိုင်သည်';
	@override String get mobileTitle => 'မိုဘိုင်းဒေတာ သုံးမလား။';
	@override String get mobileBody => 'မြန်သောချိတ်ဆက်မှုတွင် အမြန်နှုန်းစမ်းသပ်မှုသည် 100 MB ကျော် သုံးနိုင်သည်။';
	@override String get mobileGo => 'စမ်းရန်';
	@override String get safe => 'လုံခြုံ';
	@override String get unsafe => 'မလုံခြုံ';
	@override String devices({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'စက် ${n} ခု',
	);
	@override String get hideMac => 'ဟာ့ဒ်ဝဲလိပ်စာများ ဖျောက်ရန်';
	@override String get hideMacSub => 'MAC လိပ်စာ၏ ထုတ်လုပ်သူအပိုင်းကိုသာ ပြသည်';
	@override String get names => 'router နှင့် ဆာဗာ အမည်များ ပြရန်';
	@override String get namesSub => 'Traceroute တွင် လိပ်စာများ၏ အမည်ကို ရှာသည်';
	@override String get remember => 'မကြာသေးမီက host များကို မှတ်ထားရန်';
	@override String get rememberSub => 'Traceroute အတွက်';
	@override String get clear => 'ကိရိယာမှတ်တမ်း ရှင်းရန်';
	@override String get clearSub => 'မကြာသေးမီက host များနှင့် ကွန်ရက်တိုင်းရှိ စက်များကို မေ့သည်';
	@override String get clearGo => 'ရှင်းရန်';
}

// Path: security
class _Translations$security$my extends Translations$security$en {
	_Translations$security$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get tab => 'လုံခြုံရေး';
	@override String get good => 'ကောင်း';
	@override String get fair => 'သင့်တင့်';
	@override String get atRisk => 'အန္တရာယ်ရှိ';
	@override String get allClear => 'ပြင်စရာ မရှိ';
	@override String checked({required Object time}) => 'စစ်ခဲ့သည် ${time}';
	@override String get trend => 'နောက်ဆုံး နှစ်ပတ်';
	@override String get checking => 'ဤကွန်ရက်ကို စစ်နေသည်';
	@override String get snoozed => 'ဆိုင်းငံ့ထား';
	@override String get remindLater => 'နောက်မှ သတိပေးရန်';
	@override String get unsnooze => 'ယခု သတိပေးရန်';
	@override String get review => 'စစ်ကြည့်ရန်';
	@override String get confirmGo => 'အတည်ပြုရန်';
	@override String get scanGo => 'စစ်ရန်';
	@override String get look => 'ကြည့်ရန်';
	@override String get connectGo => 'ချိတ်ဆက်ရန်';
	@override String get checkAgain => 'ထပ်စစ်ရန်';
	@override String get wifiOpen => 'Wi-Fi ဖွင့်ထားသည်';
	@override String get wifiOpenDetail => 'အနီးရှိ မည်သူမဆို ပို့သည့်အရာကို မြင်နိုင်သည်';
	@override String get wifiWep => 'Wi-Fi သည် WEP ကို သုံးသည်';
	@override String get wifiWepDetail => 'လုံခြုံရေးဟောင်း၊ ချိုးဖောက်ရလွယ်';
	@override String get wifiOwe => 'Wi-Fi သည် Enhanced Open ကို သုံးသည်';
	@override String get wifiOweDetail => 'ကုဒ်ပြောင်းထားသော်လည်း မည်သူမဆို ဝင်နိုင်သည်';
	@override String get wifiSecure => 'Wi-Fi ကုဒ်ပြောင်းခြင်း';
	@override String get wifiUnknown => 'Wi-Fi လုံခြုံရေး မသိ';
	@override String get wifiUnknownDetail => 'Android က မည်သို့ကာကွယ်ထားကြောင်း မပြောပါ';
	@override String get wps => 'WPS ဖွင့်ထားသည်';
	@override String get wpsDetail => 'router ဆက်တင်တွင် ပိတ်ပါ';
	@override String get upnpOff => 'Router သည် ပေါက်များကို ပိတ်ထားသည်';
	@override String get upnpOffDetail => 'UPnP ပိတ်ထားသည်';
	@override String get upnpOn => 'Router သည် စက်များကို ပေါက်ဖွင့်ခွင့်ပြုသည်';
	@override String get upnpOnDetail => 'UPnP ဖွင့်ထားသည်';
	@override String get portsOk => 'router တွင် အန္တရာယ်ရှိသော ပေါက် မရှိ';
	@override String get portsRisky => 'router တွင် အန္တရာယ်ရှိသော ပေါက်များ ဖွင့်ထား';
	@override String get scanFirst => 'ဘယ်သူရှိလဲ သိရန် စစ်ပါ';
	@override String get scanFirstDetail => 'မသိသောစက်များက အမှတ်ကို လျှော့စေသည်';
	@override String get notMineDetail => 'router ၏ စက်စာရင်းကို ကြည့်ပါ';
	@override String get confirmDetail => 'သင့်ဟာများကို မှတ်သားပါ';
	@override String get devicesOk => 'စက်တိုင်းကို သိသည်';
	@override String get devicesOkDetail => 'တစ်ခုချင်း အတည်ပြုပြီး';
	@override String get camera => 'ဤကွန်ရက်တွင် ကင်မရာ ရှိသည်';
	@override String get dnsHijack => 'မသိသော အမည်များကို လမ်းလွှဲသည်';
	@override String get dnsHijackDetail => 'သင့်ဝန်ဆောင်မှုပေးသူ သို့မဟုတ် router က ရှာဖွေမှုများကို ပြင်ရေးသည်';
	@override String get dnsOk => 'DNS ပုံမှန်တုံ့ပြန်သည်';
	@override String get dnsOkDetail => 'လမ်းလွှဲမှု လက္ခဏာ မရှိ';
	@override String get vpnOn => 'VPN ဖွင့်ထားသည်';
	@override String get vpnOnDetail => 'ဒေတာသည် tunnel မှတဆင့် ထွက်သည်';
	@override String get vpnOff => 'VPN ပိတ်ထားသည်';
	@override String get vpnOffDetail => 'သင့်ဝန်ဆောင်မှုပေးသူက ဆိုက်တိုင်းကို မြင်သည်';
	@override String toFix({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'ပြင်စရာ ${n} ခု',
	);
	@override String upnpOpened({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'စက်များ ဖွင့်ထားသော ပေါက် ${n} ခု',
	);
	@override String portsChecked({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'ပေါက် ${n} ခု စစ်ပြီး',
	);
	@override String notMine({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'စက် ${n} ခု သင့်ဟာ မဟုတ်',
	);
	@override String confirm({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'အတည်ပြုရန် စက် ${n} ခု',
	);
}

// Path: providers
class _Translations$providers$my extends Translations$providers$en {
	_Translations$providers$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get tab => 'အင်တာနက်';
	@override String get unavailable => 'ဝန်ဆောင်မှုပေးသူစာရင်းသို့ မရောက်နိုင်ပါ။ ချိတ်ဆက်မှုကို စစ်ပါ။';
	@override String get cached => 'VPN မပါဘဲ နောက်ဆုံးစစ်ဆေးမှုအရ';
	@override String get notEnough => 'အဆင့်သတ်မှတ်ချက် မလုံလောက်သေးပါ';
	@override String get yourRating => 'ဤလ သင့်အဆင့်သတ်မှတ်ချက်';
	@override String get yourSpeed => 'သင့်အမြန်နှုန်း';
	@override String get runTest => 'အမြန်နှုန်း စမ်းရန်';
	@override String get aboutAverage => 'ဤနေရာတွင် ပျမ်းမျှခန့်';
	@override String aboveAverage({required Object pct}) => 'ဒေသပျမ်းမျှထက် ${pct}% ပိုမြင့်';
	@override String belowAverage({required Object pct}) => 'ဒေသပျမ်းမျှထက် ${pct}% ပိုနိမ့်';
	@override String get call => 'ဖုန်းခေါ်ရန်';
	@override String get website => 'ဝဘ်ဆိုက်';
	@override String get outages => 'ပြတ်တောက်မှုများ';
	@override String get rate => 'အဆင့်သတ်မှတ်ရန်';
	@override String get changeRating => 'အဆင့် ပြောင်းရန်';
	@override String get compare => 'နှိုင်းယှဉ်ရန်';
	@override String rateTitle({required Object name}) => '${name} ကို အဆင့်သတ်မှတ်ရန်';
	@override String get oncePerMonth => 'တစ်လ တစ်ကြိမ်';
	@override String get tapStars => 'ကြယ်များကို နှိပ်ပါ';
	@override String verified({required Object mbps}) => 'သင့်အမြန်နှုန်းစမ်းသပ်မှုဖြင့် အတည်ပြု: ${mbps} Mbps';
	@override String get busy => 'ဤနေရာမှ အဆင့်သတ်မှတ်ချက် များလွန်းသည်။ နောက်မှ စမ်းပါ။';
	@override String get failed => 'တင်၍ မရပါ။ ထပ်စမ်းပါ။';
	@override String get post => 'အဆင့်သတ်မှတ်ချက် တင်ရန်';
	@override String get nearTitle => 'အနီးရှိ ဝန်ဆောင်မှုပေးသူများ';
	@override String slower({required Object pct}) => 'သင့်ဒေါင်းလုဒ်သည် ဤနေရာရှိ သင့်ဝန်ဆောင်မှုပေးသူ ပျမ်းမျှထက် ${pct}% နိမ့်သည်';
	@override String inPlace({required Object place}) => '${place} ရှိ အိမ်သုံးအင်တာနက်';
	@override String get byRating => 'အဆင့်';
	@override String get bySpeed => 'အမြန်နှုန်း';
	@override String get footnote => 'အမြန်နှုန်းများသည် G VPN စမ်းသပ်မှုများ၏ ပျမ်းမျှ';
	@override String get noneNearby => 'အနီးတွင် အဆင့်သတ်မှတ်ချက် မရှိသေးပါ။ ပထမဆုံးဖြစ်ပါ။';
	@override String get you => 'သင်';
	@override String get topRated => 'အဆင့်အမြင့်ဆုံး';
	@override String starsOf({required Object n}) => '5 အနက် ${n}';
	@override late final _Translations$providers$tags$my tags = _Translations$providers$tags$my._(_root);
	@override late final _Translations$providers$words$my words = _Translations$providers$words$my._(_root);
	@override String ratings({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'အဆင့်သတ်မှတ်ချက် ${n} ခု',
	);
}

// Path: alerts
class _Translations$alerts$my extends Translations$alerts$en {
	_Translations$alerts$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get channel => 'သတိပေးချက်များ';
	@override String get title => 'သတိပေးချက်များ';
	@override String get markAllRead => 'အားလုံး ဖတ်ပြီးအဖြစ် မှတ်ရန်';
	@override String get clearAll => 'အားလုံး ရှင်းရန်';
	@override String get thisNetwork => 'ဤကွန်ရက်';
	@override String openWifiTitle({required Object name}) => 'ဖွင့်ထားသော Wi-Fi သို့ ဝင်ခဲ့သည်: ${name}';
	@override String get openWifiBody => 'အနီးရှိ မည်သူမဆို ပို့သည့်အရာကို မြင်နိုင်သည်။ G VPN ကို ဖွင့်ပါ။';
	@override String get reportTitle => 'သင့်အပတ်စဉ် အစီရင်ခံစာ အဆင်သင့်';
	@override String reportBody({required Object hours}) => 'ပြီးခဲ့သောအပတ် ${hours} နာရီ ကာကွယ်ခဲ့သည်';
	@override String blockedTitle({required Object name}) => '${name} ကို ဤနေရာတွင် ပိတ်ထားသည်';
	@override String get blockedBody => 'VPN မှတဆင့် တုံ့ပြန်သည်';
	@override late final _Translations$alerts$kinds$my kinds = _Translations$alerts$kinds$my._(_root);
	@override String newDeviceTitle({required num n, required Object network}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${network} တွင် စက်အသစ် ${n} ခု',
	);
	@override String get settings => 'သတိပေးချက် ဆက်တင်များ';
	@override String get look => 'ကြည့်ရန်';
	@override String get read => 'ဖတ်ပြီး';
	@override String get open => 'ဖွင့်ရန်';
	@override String get check => 'စစ်ရန်';
	@override String get today => 'ယနေ့';
	@override String get thisWeek => 'ဤအပတ်';
	@override String get earlier => 'အရင်က';
	@override String get all => 'အားလုံး';
	@override String get quiet => 'အားလုံး ငြိမ်သက်';
	@override String get quietSub => 'မကြာသေးမီက သင့်ကို မလိုအပ်ခဲ့ပါ';
	@override String breachTitle({required Object name}) => 'ပေါက်ကြားမှုအသစ်: ${name}';
	@override late final _Translations$alerts$status$my status = _Translations$alerts$status$my._(_root);
}

// Path: report
class _Translations$report$my extends Translations$report$en {
	_Translations$report$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get title => 'အပတ်စဉ် အစီရင်ခံစာ';
	@override String get share => 'ပုံအဖြစ် မျှဝေရန်';
	@override String get shareText => 'G VPN နှင့် ကျွန်ုပ်၏အပတ်';
	@override String get safer => 'ပိုလုံခြုံသော အပတ်';
	@override String get moreProtected => 'ပြီးခဲ့သောအပတ်ထက် ပိုကာကွယ်ခဲ့';
	@override String get yourWeek => 'သင့်အပတ်';
	@override String soFar({required Object range}) => '${range}၊ ယခုထိ';
	@override String get protected => 'ကာကွယ်ထား';
	@override String get data => 'ဒေတာ';
	@override String get security => 'လုံခြုံရေး';
	@override String get speed => 'အကောင်းဆုံး အမြန်နှုန်း';
	@override String get noScore => 'မစစ်ရသေး';
	@override String get noTest => 'စမ်းသပ်မှု မရှိ';
	@override String get bestDirect => 'တိုက်ရိုက် စမ်းသပ်မှု';
	@override String moreThan({required Object d}) => 'ပြီးခဲ့သောအပတ်ထက် ${d} ပိုများ';
	@override String lessThan({required Object d}) => 'ပြီးခဲ့သောအပတ်ထက် ${d} ပိုနည်း';
	@override String get protectedTime => 'ကာကွယ်ချိန်';
	@override String mostUsed({required Object name}) => 'အသုံးအများဆုံး: ${name}';
	@override String get quiet => 'ငြိမ်သက်သော အပတ်- သင့်ကို ဘာမှ မလိုအပ်ခဲ့';
	@override String newDevices({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'စက်အသစ် ${n} ခု ဝင်ခဲ့',
	);
	@override String openWifi({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'ဖွင့်ထားသော Wi-Fi ${n} ခုသို့ ဝင်ခဲ့',
	);
	@override String blocked({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'အက်ပ် ${n} ခု ပိတ်ခံရ',
	);
	@override String breaches({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'ကြီးမားသော ပေါက်ကြားမှုအသစ် ${n} ခု',
	);
}

// Path: breaches
class _Translations$breaches$my extends Translations$breaches$en {
	_Translations$breaches$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get title => 'ဒေတာပေါက်ကြားမှုများ';
	@override String get info => 'Have I Been Pwned ၏ အများသုံးစာရင်းမှ နောက်ဆုံး ဒေတာပေါက်ကြားမှုများ။ သင့်အကြောင်း ဘာမှမပို့ပါ- စာရင်းသည် လူတိုင်းအတွက် တူညီသည်။\n\nပေါက်ကြားခံရသော ဆိုက်တွင် အကောင့်ရှိခဲ့ပါက ထိုစကားဝှက်နှင့် ပြန်သုံးခဲ့သည့်နေရာတိုင်းတွင် ပြောင်းပါ။';
	@override String get unavailable => 'ပေါက်ကြားမှုစာရင်း မဖွင့်နိုင်ပါ။ ချိတ်ဆက်မှုကို စစ်ပါ။';
	@override String get biggest => 'ဤလ အကြီးဆုံး';
	@override String get newest => 'အသစ်ဆုံး';
	@override String get biggestSort => 'အကြီးဆုံး';
	@override String get withPasswords => 'စကားဝှက်များ ပါဝင်';
	@override String get passwordsMark => 'စကားဝှက်များ';
	@override String get one => 'ပေါက်ကြားမှု';
	@override String get checkPassword => 'စကားဝှက် စစ်ရန်';
	@override String get verified => 'အတည်ပြုပြီး';
	@override String get hasPasswords => 'စကားဝှက်များ ပါသည်';
	@override String get accountsLabel => 'အကောင့်များ';
	@override String get happened => 'ဖြစ်ပွားခဲ့';
	@override String get published => 'ထုတ်ပြန်ခဲ့';
	@override String get website => 'ဝဘ်ဆိုက်';
	@override String get leaked => 'ဘာပေါက်ကြားခဲ့သလဲ';
	@override String get ifUsed => 'သင်သုံးခဲ့ပါက';
	@override String get stepPassword => 'ထိုနေရာတွင် သုံးခဲ့သော စကားဝှက်ကို ပြောင်းပါ';
	@override String get stepReuse => 'တူညီသောစကားဝှက် သုံးခဲ့သည့်နေရာတိုင်းတွင် ပြောင်းပါ';
	@override String get stepTwoStep => 'ရနိုင်သည့်နေရာတွင် နှစ်ဆင့်ဝင်ရောက်မှု ဖွင့်ပါ';
	@override String get stepScams => 'လိမ်လည်ဖုန်းခေါ်ဆိုမှုနှင့် စာတိုများကို မျှော်လင့်ထားပါ';
	@override String accounts({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'အကောင့် ${count} ခု',
	);
	@override String worldwide({required Object n}) => 'ကမ္ဘာတစ်ဝှမ်း · ${n}';
	@override String get noneHere => 'လတ်တလောစာရင်းတွင် ဤနေရာမှ ပေါက်ကြားမှု မရှိပါ။';
	@override String get bigMap => 'မြေပုံကြီး';
	@override String get showInList => 'စာရင်းတွင် ပြရန်';
	@override String get mapTitle => 'ပေါက်ကြားမှု မြေပုံ';
	@override String get zoomIn => 'ချဲ့ရန်';
	@override String get zoomOut => 'ချုံ့ရန်';
	@override String get wholeWorld => 'ကမ္ဘာတစ်ခုလုံး';
	@override String count({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'ပေါက်ကြားမှု ${n} ခု',
	);
	@override String get findCountry => 'နိုင်ငံ ရှာရန်';
	@override String get seeAll => 'အားလုံးကြည့်ရန်';
	@override String get search => 'ပေါက်ကြားမှုများ ရှာရန်';
}

// Path: blocked
class _Translations$blocked$my extends Translations$blocked$en {
	_Translations$blocked$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get title => 'ဘာတွေ ပိတ်ထားသလဲ';
	@override String get info => 'လူသိများသော ဆိုက်များကို ဤဖုန်းမှ VPN မပါဘဲ စမ်းပြီး ဤကွန်ရက်က မည်သည်တို့ကို မည်သို့ပိတ်ထားကြောင်း ပြသည်။\n\nလိပ်စာမှား- ကွန်ရက်၏ အမည်ရှာဖွေမှုက အဖြေမှားပေးသည်။\n\nဖြတ်ချ- ချိတ်ဆက်မှုစစချင်း ပြန်သတ်မှတ်ခံရသည်။\n\nတုံ့ပြန်မှုမရှိ- ဘာမှ ပြန်မလာပါ။\n\nပိတ်ဆို့စာမျက်နှာ- ဆိုက်အစား အခြားတစ်ခုက တုံ့ပြန်သည်။\n\nစမ်းသပ်မှုသည် ဆိုက်ကို မည်သည့်နေရာတွင် ပိတ်ထားကြောင်း ပြသည်၊ မည်သူပိတ်ကြောင်း မဟုတ်ပါ။ ဘာမှ မသိမ်း၊ မပို့ပါ။';
	@override String get thisNetwork => 'ဤကွန်ရက်';
	@override String get country => 'သင့်နိုင်ငံ';
	@override String get question => 'ဤနေရာတွင် ဘာတွေ ပိတ်ထားသလဲ။';
	@override String get testingOn => 'စမ်းသပ်နေသည်';
	@override String get vpnOn => 'VPN ဖွင့်ထား';
	@override String get turnOff => 'စမ်းရန် G VPN ကို ပိတ်ပါ';
	@override String get test => 'ဤကွန်ရက်ကို စမ်းရန်';
	@override String get stop => 'ရပ်ရန်';
	@override String sitesToTest({required Object n}) => 'စမ်းမည့်ဆိုက်များ · ${n}';
	@override String ofSites({required Object n}) => 'ဆိုက် ${n} ခုအနက်';
	@override String blockedCount({required Object n}) => 'ပိတ်ထား ${n}';
	@override String openCount({required Object n}) => 'ဖွင့်ရ ${n}';
	@override String noneBlocked({required Object network}) => '${network} တွင် ဘာမှ မပိတ်ထားပါ';
	@override String openOf({required Object total, required Object open}) => '${total} အနက် ${open} ဖွင့်ရ';
	@override String get allWork => 'အားလုံး G VPN ဖြင့် အလုပ်လုပ်သည်';
	@override String get blockedHeading => 'ပိတ်ထား';
	@override String get byKind => 'အမျိုးအစားအလိုက်';
	@override String get worksVpn => 'VPN ဖြင့် အလုပ်လုပ်သည်';
	@override String get failsVpn => 'VPN ဖြင့်လည်း ပိတ်ထား';
	@override String get checkVpn => 'G VPN ဖြင့် စစ်ရန်';
	@override String get connect => 'G VPN ချိတ်ရန်';
	@override String get again => 'ထပ်စမ်းရန်';
	@override String get withoutVpn => 'VPN မပါ';
	@override String get throughVpn => 'G VPN ဖြင့်';
	@override String get notChecked => 'မစစ်ရသေး';
	@override String get opens => 'ဖွင့်ရသည်';
	@override String get stillBlocked => 'ပိတ်ထား';
	@override String get whatHappened => 'ဘာဖြစ်ခဲ့သလဲ';
	@override String countryBlocked({required Object country}) => '${country} တွင် ပိတ်ထားသော ဆိုက်များ';
	@override String get countrySub => 'နောက်ဆုံး ရက် ၃၀ အတွင်း စေတနာ့ဝန်ထမ်းများ၏ စမ်းသပ်မှုမှ တွေ့ရှိ';
	@override String get countryNone => 'နောက်ဆုံး ရက် ၃၀ အတွင်း ပိတ်ထားသော ဆိုက် အစီရင်ခံမှု မရှိပါ။';
	@override String get countryUnavailable => 'နိုင်ငံ၏ ရလဒ်များ မဖွင့်နိုင်ပါ။ ချိတ်ဆက်မှုကို စစ်ပါ။';
	@override String get confirmed => 'ပိတ်ထား';
	@override String get oftenFails => 'မကြာခဏ မအောင်မြင်';
	@override late final _Translations$blocked$kinds$my kinds = _Translations$blocked$kinds$my._(_root);
	@override late final _Translations$blocked$how$my how = _Translations$blocked$how$my._(_root);
	@override late final _Translations$blocked$fail$my fail = _Translations$blocked$fail$my._(_root);
	@override late final _Translations$blocked$steps$my steps = _Translations$blocked$steps$my._(_root);
	@override late final _Translations$blocked$consent$my consent = _Translations$blocked$consent$my._(_root);
	@override String someBlocked({required num n, required Object network}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: '${network} တွင် ဆိုက် ${n} ခု ပိတ်ထား',
	);
	@override String tests({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		other: 'စမ်းသပ်မှု ${n} ကြိမ်',
	);
}

// Path: home.status
class _Translations$home$status$my extends Translations$home$status$en {
	_Translations$home$status$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get paused => 'ခဏရပ်ထားသည်';
	@override String get reconnecting => 'ပြန်ချိတ်နေသည်';
	@override String get protected => 'ကာကွယ်ထားသည်';
	@override String get connecting => 'ချိတ်ဆက်နေသည်';
	@override String get stopping => 'ရပ်နေသည်';
	@override String get notProtected => 'မကာကွယ်ထားပါ';
}

// Path: home.network
class _Translations$home$network$my extends Translations$home$network$en {
	_Translations$home$network$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get title => 'ဤကွန်ရက်';
	@override String get wifi => 'Wi-Fi';
	@override String get offline => 'အော့ဖ်လိုင်း';
	@override String get showName => 'အမည်ပြရန်';
	@override String get scanFailed => 'စစ်ဆေးမှု မအောင်မြင်ပါ။ ကွန်ရက်ပြောင်းသည့်အခါ ပြန်စစ်ပါမည်။';
	@override String get checking => 'ဤကွန်ရက်ကို စစ်ဆေးနေသည်';
	@override String get refresh => 'ပြန်စစ်ရန်';
	@override String get security => 'လုံခြုံရေး';
	@override String get ping => 'Ping';
	@override String get lookups => 'DNS ရှာဖွေမှုများ';
	@override String get securityNone => 'မရှိ';
	@override String get lookupsVisible => 'မြင်ရသည်';
	@override String get lookupsPrivate => 'လျှို့ဝှက်';
	@override String get verdictOpen => 'ဖွင့်ထားသော Wi-Fi';
	@override String get verdictWeak => 'Wi-Fi လုံခြုံရေး အားနည်း';
	@override String get verdictSignIn => 'ဝင်ရောက်ရန် လိုအပ်';
	@override String get verdictVisible => 'ရှာဖွေမှုများ မြင်ရသည်';
	@override String get verdictSafe => 'လုံခြုံပုံရသည်';
	@override String get coverIt => 'ကာကွယ်ရန် ချိတ်ဆက်ပါ';
}

// Path: home.card
class _Translations$home$card$my extends Translations$home$card$en {
	_Translations$home$card$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get downloaded => 'ဒေါင်းလုဒ်';
	@override String get uploaded => 'အပ်လုဒ်';
	@override String get wireguard => 'WireGuard';
	@override String openvpn({required Object proto}) => 'OpenVPN ${proto}';
	@override String get selected => 'ရွေးထားသည်';
	@override String get browsingFrom => 'ဤနေရာမှ ကြည့်ရှုနေသည်';
	@override String get disconnect => 'ချိတ်ဆက်မှုဖြုတ်ရန်';
	@override String get change => 'ပြောင်းရန်';
	@override String get enabled => 'ဖွင့်ထားသည်';
	@override String get shield => 'အကာအကွယ်';
	@override String get stepRoute => 'လမ်းကြောင်း ရှာနေသည်';
	@override String get stepHandshake => 'လက်ဆွဲနှုတ်ဆက်ခြင်း';
	@override String get stepEncrypt => 'ဒေတာကို ကုဒ်ပြောင်းခြင်း';
}

// Path: home.tiles
class _Translations$home$tiles$my extends Translations$home$tiles$en {
	_Translations$home$tiles$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get shield => 'အကာအကွယ်';
	@override String get appsDirect => 'တိုက်ရိုက်အက်ပ်များ';
	@override String get appsAll => 'အက်ပ်အားလုံး ကာကွယ်ထားသည်';
	@override String appsSkip({required Object n}) => '${n} ခု VPN မသုံးပါ';
	@override String get autoConnect => 'အလိုအလျောက် ချိတ်ဆက်';
	@override String get autoOpen => 'အများသုံး Wi-Fi တွင်';
	@override String get autoAny => 'Wi-Fi တိုင်းတွင်';
	@override String get speed => 'အမြန်နှုန်း';
	@override String get speedTap => 'စမ်းရန် နှိပ်ပါ';
	@override String speedDirect({required Object mbps}) => 'တိုက်ရိုက် ${mbps} Mbps';
}

// Path: home.fastest
class _Translations$home$fastest$my extends Translations$home$fastest$en {
	_Translations$home$fastest$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get title => 'အမြန်ဆုံး အခမဲ့ဆာဗာ';
	@override String get pickedFrom => 'ရွေးထားသည့်နေရာ';
	@override String more({required Object n}) => '+${n}';
	@override String get finding => 'အမြန်ဆုံးဆာဗာကို ရှာနေသည်';
	@override String get failed => 'အခမဲ့ဆာဗာများ မဖွင့်နိုင်ပါ';
	@override String get how => 'ဆာဗာကို မည်သို့ရွေးသနည်း';
	@override String get sheetBody => 'G VPN သည် အမြန်နှုန်း၊ ဝန်နှင့် ဆက်တိုက်လည်ပတ်ချိန်အလိုက် ယခုအကောင်းဆုံးအဆင့်ရှိသော အခမဲ့ဆာဗာသို့ ချိတ်ဆက်ပေးသည်။ ဆာဗာများ ပြောင်းလဲသည်နှင့်အမျှ အဆင့်လည်း ပြောင်းသည်။';
}

// Path: home.ip
class _Translations$home$ip$my extends Translations$home$ip$en {
	_Translations$home$ip$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get title => 'ဝဘ်ဆိုက်များ မြင်ရသည့်အရာ';
	@override String get real => 'သင့်တကယ့်တည်နေရာ';
	@override String get vpn => 'VPN တည်နေရာ';
	@override String get address => 'IP လိပ်စာ';
	@override String get coordinates => 'ကိုဩဒိနိတ်';
	@override String get note => 'သင့် IP မှ ခန့်မှန်းထားသည်။ ဘယ်တော့မှ မသိမ်းပါ။';
	@override String get hide => 'ကျွန်ုပ်၏တည်နေရာ ဖျောက်ရန်';
	@override String near({required Object place}) => '${place} အနီး';
}

// Path: servers.tabs
class _Translations$servers$tabs$my extends Translations$servers$tabs$en {
	_Translations$servers$tabs$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get pro => 'Pro';
	@override String get free => 'အခမဲ့';
	@override String get yours => 'သင့်ဟာ';
}

// Path: servers.sheet
class _Translations$servers$sheet$my extends Translations$servers$sheet$en {
	_Translations$servers$sheet$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get title => 'ဆာဗာများ ဘယ်ကလာသနည်း';
	@override String get subtitle => 'အမျိုးအစား သုံးမျိုး၊ စာရင်းတစ်ခု';
	@override String get free => 'စေတနာ့ဝန်ထမ်း ဆာဗာများ၊ နှစ်နာရီတစ်ကြိမ် စစ်ဆေးသည်။ ၎င်းတို့၏ ပိုင်ရှင်များက ချိတ်ဆက်မှုမှတ်တမ်းကို နှစ်ပတ်ခန့် သိမ်းထားသည်။';
	@override String get pro => 'ကျွန်ုပ်တို့က WireGuard ဖြင့် လည်ပတ်သည်။ လုပ်ဆောင်ချက်မှတ်တမ်း မရှိ၊ အကောင့် မလို။';
	@override String get yours => 'သင်လည်ပတ်သော မည်သည့် WireGuard ဆာဗာမဆို: router၊ VPS သို့မဟုတ် အိမ်ဆာဗာ။';
}

// Path: servers.badges
class _Translations$servers$badges$my extends Translations$servers$badges$en {
	_Translations$servers$badges$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get mostUsed => 'အသုံးအများဆုံး';
	@override String get mostStable => 'အတည်ငြိမ်ဆုံး';
	@override String get fastest => 'အမြန်ဆုံး';
}

// Path: servers.filters
class _Translations$servers$filters$my extends Translations$servers$filters$en {
	_Translations$servers$filters$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get all => 'အားလုံး';
	@override String get fastest => 'အမြန်ဆုံး';
	@override String get stable => 'အတည်ငြိမ်ဆုံး';
	@override String get popular => 'လူကြိုက်များ';
}

// Path: servers.own
class _Translations$servers$own$my extends Translations$servers$own$en {
	_Translations$servers$own$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get title => 'ကိုယ်ပိုင်ဆာဗာ လည်ပတ်ပါ';
	@override String get subtitle => 'မည်သည့် WireGuard ဆာဗာမဆို ရသည်';
	@override String get router => 'Router';
	@override String get routerBody => 'router အများအပြားတွင် WireGuard ပါဝင်သည်။ client config ကို ထုတ်ယူပြီး ၎င်း၏ QR ကုဒ်ကို ဤနေရာတွင် စကင်န်ဖတ်ပါ။';
	@override String get vps => 'VPS';
	@override String get vpsBody => 'မည်သည့် Linux ဆာဗာငယ်မဆို။ WireGuard ထည့်သွင်း၊ client တစ်ခုဖန်တီးပြီး config ဖိုင်ကို တင်သွင်းပါ။';
	@override String get home => 'အိမ်ဆာဗာ';
	@override String get homeBody => 'ကိုယ်ပိုင်ကွန်ရက်ကို နေရာတိုင်းမှ ဤနည်းအတိုင်း ဝင်ပါ။';
	@override String get noneYet => 'ဆာဗာ မရှိသေးဘူးလား။';
	@override String get addAnother => 'နောက်တစ်ခု ထည့်ရန်';
	@override String get hint => 'router၊ VPS သို့မဟုတ် အိမ်ဆာဗာတွင် လည်ပတ်ပါ';
}

// Path: pro.free
class _Translations$pro$free$my extends Translations$pro$free$en {
	_Translations$pro$free$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get title => 'သင့်အစီအစဉ်';
	@override String get headline => 'အားလုံး အခမဲ့';
	@override String get body => 'ဆာဗာအားလုံးနှင့် ကိရိယာအားလုံး၊ အကောင့်မလို၊ ကြော်ငြာမရှိ။';
	@override String get included => 'ပါဝင်သည်';
	@override String get servers => 'အခမဲ့ဆာဗာများ';
	@override String get serversSub => 'နိုင်ငံ ဒါဇင်ချီတွင် အမြန်နှုန်းနှင့် တည်ငြိမ်မှုအလိုက် အဆင့်သတ်မှတ်ထားသည်';
	@override String get own => 'ကိုယ်ပိုင်ဆာဗာများ';
	@override String get ownSub => 'မည်သည့် WireGuard router၊ VPS သို့မဟုတ် အိမ်ဆာဗာနှင့်မဆို ချိတ်ပါ';
	@override String get shield => 'အကာအကွယ်';
	@override String get shieldSub => 'သိရှိထားသော မဲလ်ဝဲနှင့် လိမ်လည်ဆိုက်များကို ပိတ်ဆို့သည်';
	@override String get auto => 'အလိုအလျောက်ချိတ်ဆက်ခြင်းနှင့် အက်ပ်စည်းမျဉ်းများ';
	@override String get autoSub => 'အများသုံး Wi-Fi ကို ကာကွယ်ပါ၊ ဘဏ်အက်ပ်များကို တိုက်ရိုက်သွားခွင့်ပြုပါ';
	@override String get pause => 'ခဏရပ်ခြင်းနှင့် Quick Settings';
	@override String get pauseSub => 'အကြောင်းကြားချက်မှ ခဏရပ်ပါ၊ tile မှ ဖွင့်ပိတ်ပါ';
	@override String get tools => 'ကွန်ရက်ကိရိယာ အားလုံး';
	@override String get toolsSub => 'အမြန်နှုန်းစမ်းသပ်ခြင်း၊ ping၊ ဝန်ဆောင်မှုအခြေအနေ၊ traceroute၊ စက်များ နှင့် အခြား';
	@override String get later => 'G VPN Pro သည် ကျွန်ုပ်တို့လည်ပတ်သော ပိုမြန်သည့်ဆာဗာများ ထည့်ပါမည်။ အထက်ပါအားလုံး အခမဲ့ ဆက်ရှိမည်။';
}

// Path: rules.info
class _Translations$rules$info$my extends Translations$rules$info$en {
	_Translations$rules$info$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get shield => 'ချိတ်ဆက်ထားစဉ် အကာအကွယ်က DNS ရှာဖွေမှုများကို စစ်ထုတ်သည်: Quad9 က မဲလ်ဝဲနှင့် လိမ်လည်မှုကို ပိတ်ဆို့သည်၊ Cloudflare for Families က လူကြီးဆိုက်များကိုပါ ပိတ်ဆို့သည်၊ သို့မဟုတ် ကိုယ်ပိုင် DNS ကို သုံးပါ။ ကြော်ငြာများကို ဘယ်တော့မှ မပိတ်ပါ။';
	@override String get autoConnect => 'အလိုအလျောက်ချိတ်ဆက်ခြင်း: သင်ရွေးထားသော WireGuard ဆာဗာကို သုံးသည်။ ကိုယ်တိုင်ချိတ်ဆက်မှုဖြုတ်ပါက အခြားကွန်ရက်သို့ ဝင်သည်အထိ ခဏရပ်ထားမည်။';
	@override String get apps => 'တိုက်ရိုက်အက်ပ်များ: VPN မသုံးသော အက်ပ်များသည် တိုက်ရိုက်ချိတ်ဆက်သည်။ ဘဏ်များက VPN လိပ်စာများကို မကြာခဏ ပိတ်ဆို့သဖြင့် VPN ဖြင့် ငွေပေးချေမှု မအောင်မြင်နိုင်ပါ။';
	@override String get reconnect => 'အကာအကွယ် သို့မဟုတ် အက်ပ်များကို ပြောင်းပါက VPN ကို ခဏ ပြန်ချိတ်မည်။';
	@override String get stay => 'ချိတ်ဆက်ထားရန်: ဖုန်းအချို့သည် ဘက်ထရီချွေတာရန် နောက်ခံအက်ပ်များကို ရပ်တန့်သည်။ အမြဲဖွင့် VPN နှင့် ကန့်သတ်မထားသော ဘက်ထရီဆက်တင်က G VPN ကို ဆက်လည်ပတ်စေသည်။';
}

// Path: devices.kinds
class _Translations$devices$kinds$my extends Translations$devices$kinds$en {
	_Translations$devices$kinds$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get phone => 'ဖုန်း';
	@override String get computer => 'ကွန်ပျူတာ';
	@override String get tv => 'တီဗီ';
	@override String get speaker => 'စပီကာ';
	@override String get printer => 'ပရင်တာ';
	@override String get camera => 'ကင်မရာ';
	@override String get smartHome => 'စမတ်အိမ်';
	@override String get router => 'Router';
	@override String get unknown => 'မကြေညာထား';
}

// Path: map.grade
class _Translations$map$grade$my extends Translations$map$grade$en {
	_Translations$map$grade$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get fast => 'မြန်';
	@override String get good => 'ကောင်း';
	@override String get slow => 'နှေး';
}

// Path: presets.names
class _Translations$presets$names$my extends Translations$presets$names$en {
	_Translations$presets$names$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get fastest => 'အမြန်ဆုံး';
	@override String get unblock => 'ပိတ်ဆို့မှုဖြေ';
	@override String get streaming => 'ထုတ်လွှင့်ကြည့်ရှု';
	@override String get privacy => 'အမြင့်ဆုံး လျှို့ဝှက်ရေး';
}

// Path: providers.tags
class _Translations$providers$tags$my extends Translations$providers$tags$en {
	_Translations$providers$tags$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get fast => 'မြန်';
	@override String get reliable => 'ယုံကြည်ရ';
	@override String get support => 'ကောင်းသော ပံ့ပိုးမှု';
	@override String get price => 'သင့်တင့်သောဈေး';
	@override String get slowEvenings => 'ညနေ နှေး';
	@override String get drops => 'မကြာခဏ ပြတ်';
	@override String get poorSupport => 'ပံ့ပိုးမှု ညံ့';
	@override String get pricey => 'ဈေးကြီး';
}

// Path: providers.words
class _Translations$providers$words$my extends Translations$providers$words$en {
	_Translations$providers$words$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get bad => 'ဆိုး';
	@override String get poor => 'ညံ့';
	@override String get okay => 'အဆင်ပြေ';
	@override String get good => 'ကောင်း';
	@override String get great => 'အလွန်ကောင်း';
}

// Path: alerts.kinds
class _Translations$alerts$kinds$my extends Translations$alerts$kinds$en {
	_Translations$alerts$kinds$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get newDevice => 'ကျွန်ုပ် Wi-Fi ရှိ စက်အသစ်များ';
	@override String get openWifi => 'ဖွင့်ထားသော သို့မဟုတ် အားနည်းသော Wi-Fi';
	@override String get blocked => 'ပိတ်ထားသော အက်ပ်များ';
	@override String get report => 'အပတ်စဉ် အစီရင်ခံစာ';
	@override String get breach => 'ပေါက်ကြားမှုများ';
}

// Path: alerts.status
class _Translations$alerts$status$my extends Translations$alerts$status$en {
	_Translations$alerts$status$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get background => 'နာရီအနည်းငယ်တိုင်း';
	@override String checked({required Object time}) => 'နောက်ဆုံးစစ်ခဲ့သည် ${time}';
	@override String get wifi => 'သင်ဝင်သော ကွန်ရက်တိုင်း';
	@override String get blocked => 'ဝန်ဆောင်မှု အခြေအနေ လည်ပတ်သည့်အခါ';
	@override String get report => 'တနင်္လာနေ့တိုင်း';
}

// Path: blocked.kinds
class _Translations$blocked$kinds$my extends Translations$blocked$kinds$en {
	_Translations$blocked$kinds$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get social => 'လူမှုကွန်ရက်';
	@override String get messaging => 'မက်ဆေ့ချ်';
	@override String get news => 'သတင်း';
	@override String get video => 'ဗီဒီယိုနှင့် ဂီတ';
	@override String get privacy => 'ကိုယ်ရေးလုံခြုံမှု ကိရိယာများ';
}

// Path: blocked.how
class _Translations$blocked$how$my extends Translations$blocked$how$en {
	_Translations$blocked$how$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get dns => 'လိပ်စာမှား';
	@override String get reset => 'ဖြတ်ချ';
	@override String get timeout => 'တုံ့ပြန်မှုမရှိ';
	@override String get page => 'ပိတ်ဆို့စာမျက်နှာ';
	@override String get open => 'ဖွင့်ရ';
}

// Path: blocked.fail
class _Translations$blocked$fail$my extends Translations$blocked$fail$en {
	_Translations$blocked$fail$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get noAnswer => 'တုံ့ပြန်မှုမရှိ';
	@override String get refused => 'ငြင်းဆို';
	@override String cutOff({required Object s}) => '${s} စက္ကန့်အပြီး ဖြတ်ချ';
	@override String get wrongCert => 'လက်မှတ်မှား';
}

// Path: blocked.steps
class _Translations$blocked$steps$my extends Translations$blocked$steps$en {
	_Translations$blocked$steps$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get lookup => 'အမည်ရှာဖွေမှု';
	@override String get connect => 'ချိတ်ဆက်';
	@override String get handshake => 'လုံခြုံသော လက်ဆွဲနှုတ်ဆက်ခြင်း';
}

// Path: blocked.consent
class _Translations$blocked$consent$my extends Translations$blocked$consent$en {
	_Translations$blocked$consent$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get title => 'ပထမဆုံး စမ်းသပ်မှုမတိုင်မီ';
	@override String get body => 'စမ်းသပ်မှုသည် ဆိုက်တိုင်းကို ဤဖုန်းမှ VPN မပါဘဲ ဘရောက်ဇာကဲ့သို့ ဖွင့်သည်။';
	@override String get noticeTitle => 'သတိထားမိနိုင်သည်';
	@override String get notice => 'သင့်ဝန်ဆောင်မှုပေးသူက ဤဆိုက်များ ဖွင့်နေသည်ကို မြင်သည်။ နိုင်ငံအချို့တွင် စမ်းသပ်ရန်ပင် ဝင်ရောက်ခြင်းက အာရုံစိုက်ခံရနိုင်သည်။ လုံခြုံသည်ဟု ခံစားရသည့်နေရာတွင်သာ စမ်းပါ။';
	@override String get ok => 'နားလည်ပါပြီ၊ စမ်းရန်';
}

// Path: onion
class _Translations$onion$my extends Translations$onion$en {
	_Translations$onion$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get tab => 'Onion';
	@override String get title => 'Onion မုဒ်';
	@override String get poweredBy => 'Tor ဖြင့် လည်ပတ်';
	@override String get connect => 'Tor မှတဆင့် ချိတ်ဆက်ရန်';
	@override String get you => 'သင်';
	@override String get web => 'ဝဘ်';
	@override String get free => 'အခမဲ့';
	@override String get noAccount => 'အကောင့်မလို';
	@override String get slower => 'ပိုနှေး';
	@override String get waysIn => 'ဝင်ပေါက်များ';
	@override String get exitCountry => 'ထွက်ပေါက်နိုင်ငံ';
	@override String get appsDirect => 'တိုက်ရိုက်အက်ပ်များ';
	@override String get anyCountry => 'မည်သည့်နိုင်ငံမဆို';
	@override String get anyCountrySub => 'အမြန်ဆုံး၊ အလျှို့ဝှက်ဆုံး';
	@override String get searchCountries => 'နိုင်ငံ ရှာရန်';
	@override String get connecting => 'Tor သို့ ချိတ်ဆက်နေသည်';
	@override String get stepReach => 'ကွန်ရက်သို့ ရောက်ရန်';
	@override String get stepRelays => 'relay စာရင်း ရယူရန်';
	@override String get stepCircuit => 'circuit တည်ဆောက်ရန်';
	@override String via({required Object way}) => '${way} မှတဆင့်';
	@override String get hops => 'Tor မှတဆင့် ၃ ဆင့်';
	@override String get bridge => 'တံတား';
	@override String get relay => 'Relay';
	@override String exitHop({required Object country}) => 'ထွက်ပေါက်၊ ${country}';
	@override String get newIdentity => 'အထောက်အထား အသစ်';
	@override String get newIdentityDone => 'circuit အသစ်၊ ထွက်ပေါက်အသစ်';
	@override String get disconnect => 'ချိတ်ဆက်မှုဖြုတ်ရန်';
	@override String get cancel => 'မလုပ်တော့ပါ';
	@override String get recommended => 'အကြံပြု';
	@override String lastWorked({required Object way}) => 'ဤကွန်ရက်တွင် နောက်ဆုံးအလုပ်လုပ်ခဲ့သည်: ${way}';
	@override late final _Translations$onion$ways$my ways = _Translations$onion$ways$my._(_root);
	@override String get customHint => 'တစ်ကြောင်းလျှင် တံတားလိုင်း တစ်ခု';
	@override String get save => 'သိမ်းရန်';
	@override String get failed => 'Tor ချိတ်ဆက်၍ မရပါ။ အခြားဝင်ပေါက် စမ်းပါ။';
	@override String get info => 'Onion မုဒ်သည် သင့်ဒေတာကို Tor ကွန်ရက်၏ စေတနာ့ဝန်ထမ်း relay သုံးခုမှတဆင့် ပို့သည်။ မည်သည့် relay မျှ သင်မည်သူဖြစ်ကြောင်းနှင့် သင်ဘာဖွင့်ကြောင်း နှစ်ခုလုံးကို မသိပါ။\n\nVPN ထက် နှေးပြီး ဝဘ်နှင့် အက်ပ်ဒေတာကို သယ်ဆောင်သော်လည်း ခေါ်ဆိုမှုနှင့် ဂိမ်းများကို မသယ်ပါ၊ အမြဲ အခမဲ့ဖြစ်သည်။\n\nဝင်ပေါက်များ- Tor ပိတ်ထားသည့်နေရာတွင် တံတားက ချိတ်ဆက်မှုကို ဖုံးကွယ်ပေးသဖြင့် ဖြတ်ကျော်နိုင်သည်။ အလိုအလျောက်သည် နည်းလမ်းတိုင်းကို စမ်းပြီး ကွန်ရက်တိုင်းတွင် အလုပ်လုပ်ခဲ့သည်ကို မှတ်ထားသည်။';
	@override String get exit => 'ထွက်ပေါက်';
	@override String get fallback => 'အခမဲ့ဆာဗာများ ဤနေရာတွင် မချိတ်ဆက်နိုင်ပါ။ Onion သို့ ပြောင်းလိုက်သည်။';
}

// Path: onion.ways
class _Translations$onion$ways$my extends Translations$onion$ways$en {
	_Translations$onion$ways$my._(TranslationsMy root) : this._root = root, super.internal(root);

	final TranslationsMy _root; // ignore: unused_field

	// Translations
	@override String get auto => 'အလိုအလျောက်';
	@override String get autoSub => 'ဤကွန်ရက်တွင် အလုပ်လုပ်သည်ကို ရွေးသည်';
	@override String get direct => 'တိုက်ရိုက်';
	@override String get directSub => 'အမြန်ဆုံး၊ Tor မပိတ်ထားသည့်နေရာတွင်';
	@override String get snowflake => 'Snowflake';
	@override String get snowflakeSub => 'ဗီဒီယိုခေါ်ဆိုမှုနှင့် တူသည်';
	@override String get obfs4 => 'obfs4';
	@override String get obfs4Sub => 'ကျပန်းဒေတာနှင့် တူသည်';
	@override String get meek => 'meek';
	@override String get meekSub => 'သာမန်ဝဘ်ဒေတာနှင့် တူသည်';
	@override String get custom => 'စိတ်ကြိုက်တံတားများ';
	@override String get customSub => 'သင်ရခဲ့သော တံတားလိုင်းများကို ကူးထည့်ပါ';
	@override String customCount({required Object n}) => 'စိတ်ကြိုက် (${n})';
	@override String get webtunnel => 'WebTunnel';
	@override String get webtunnelSub => 'သာမန်ဝဘ်ဆိုက်နှင့် တူသည်';
}

/// The flat map containing all translations for locale <my>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsMy {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'common.gotIt' => 'နားလည်ပါပြီ',
			'common.about' => 'အကြောင်း',
			'common.connect' => 'ချိတ်ဆက်ရန်',
			'common.connected' => 'ချိတ်ဆက်ထားသည်',
			'common.retry' => 'ထပ်စမ်းရန်',
			'common.ok' => 'OK',
			'common.remove' => 'ဖယ်ရှားရန်',
			'common.cancel' => 'မလုပ်တော့ပါ',
			'common.continueLabel' => 'ဆက်လုပ်ရန်',
			'common.notNow' => 'ယခုမဟုတ်ပါ',
			'common.openSettings' => 'ဆက်တင်များ ဖွင့်ရန်',
			'common.close' => 'ပိတ်ရန်',
			'common.off' => 'ပိတ်ထားသည်',
			'common.changesReconnect' => 'ပြောင်းလဲမှုများက VPN ကို ပြန်ချိတ်ပါမည်',
			'nav.vpn' => 'VPN',
			'nav.servers' => 'ဆာဗာများ',
			'nav.tools' => 'ကိရိယာများ',
			'nav.rules' => 'စည်းမျဉ်းများ',
			'nav.pro' => 'Pro',
			'home.status.paused' => 'ခဏရပ်ထားသည်',
			'home.status.reconnecting' => 'ပြန်ချိတ်နေသည်',
			'home.status.protected' => 'ကာကွယ်ထားသည်',
			'home.status.connecting' => 'ချိတ်ဆက်နေသည်',
			'home.status.stopping' => 'ရပ်နေသည်',
			'home.status.notProtected' => 'မကာကွယ်ထားပါ',
			'home.resumesAt' => ({required Object time}) => '${time} တွင် ပြန်စမည် · ယခုပြန်စရန် နှိပ်ပါ',
			'home.ipFailed' => 'သင့် IP ကို စစ်ဆေး၍ မရပါ',
			'home.ipChecking' => 'သင့် IP ကို စစ်ဆေးနေသည်',
			'home.themeSystem' => 'အပြင်အဆင်: ဖုန်းအတိုင်း',
			'home.themeLight' => 'အပြင်အဆင်: အလင်း',
			'home.themeDark' => 'အပြင်အဆင်: အမှောင်',
			'home.free' => 'အခမဲ့',
			'home.pickServer' => 'ဆာဗာ ရွေးရန်',
			'home.network.title' => 'ဤကွန်ရက်',
			'home.network.wifi' => 'Wi-Fi',
			'home.network.offline' => 'အော့ဖ်လိုင်း',
			'home.network.showName' => 'အမည်ပြရန်',
			'home.network.scanFailed' => 'စစ်ဆေးမှု မအောင်မြင်ပါ။ ကွန်ရက်ပြောင်းသည့်အခါ ပြန်စစ်ပါမည်။',
			'home.network.checking' => 'ဤကွန်ရက်ကို စစ်ဆေးနေသည်',
			'home.network.refresh' => 'ပြန်စစ်ရန်',
			'home.network.security' => 'လုံခြုံရေး',
			'home.network.ping' => 'Ping',
			'home.network.lookups' => 'DNS ရှာဖွေမှုများ',
			'home.network.securityNone' => 'မရှိ',
			'home.network.lookupsVisible' => 'မြင်ရသည်',
			'home.network.lookupsPrivate' => 'လျှို့ဝှက်',
			'home.network.verdictOpen' => 'ဖွင့်ထားသော Wi-Fi',
			'home.network.verdictWeak' => 'Wi-Fi လုံခြုံရေး အားနည်း',
			'home.network.verdictSignIn' => 'ဝင်ရောက်ရန် လိုအပ်',
			'home.network.verdictVisible' => 'ရှာဖွေမှုများ မြင်ရသည်',
			'home.network.verdictSafe' => 'လုံခြုံပုံရသည်',
			'home.network.coverIt' => 'ကာကွယ်ရန် ချိတ်ဆက်ပါ',
			'home.card.downloaded' => 'ဒေါင်းလုဒ်',
			'home.card.uploaded' => 'အပ်လုဒ်',
			'home.card.wireguard' => 'WireGuard',
			'home.card.openvpn' => ({required Object proto}) => 'OpenVPN ${proto}',
			'home.card.selected' => 'ရွေးထားသည်',
			'home.card.browsingFrom' => 'ဤနေရာမှ ကြည့်ရှုနေသည်',
			'home.card.disconnect' => 'ချိတ်ဆက်မှုဖြုတ်ရန်',
			'home.card.change' => 'ပြောင်းရန်',
			'home.card.enabled' => 'ဖွင့်ထားသည်',
			'home.card.shield' => 'အကာအကွယ်',
			'home.card.stepRoute' => 'လမ်းကြောင်း ရှာနေသည်',
			'home.card.stepHandshake' => 'လက်ဆွဲနှုတ်ဆက်ခြင်း',
			'home.card.stepEncrypt' => 'ဒေတာကို ကုဒ်ပြောင်းခြင်း',
			'home.tiles.shield' => 'အကာအကွယ်',
			'home.tiles.appsDirect' => 'တိုက်ရိုက်အက်ပ်များ',
			'home.tiles.appsAll' => 'အက်ပ်အားလုံး ကာကွယ်ထားသည်',
			'home.tiles.appsSkip' => ({required Object n}) => '${n} ခု VPN မသုံးပါ',
			'home.tiles.autoConnect' => 'အလိုအလျောက် ချိတ်ဆက်',
			'home.tiles.autoOpen' => 'အများသုံး Wi-Fi တွင်',
			'home.tiles.autoAny' => 'Wi-Fi တိုင်းတွင်',
			'home.tiles.speed' => 'အမြန်နှုန်း',
			'home.tiles.speedTap' => 'စမ်းရန် နှိပ်ပါ',
			'home.tiles.speedDirect' => ({required Object mbps}) => 'တိုက်ရိုက် ${mbps} Mbps',
			'home.fastest.title' => 'အမြန်ဆုံး အခမဲ့ဆာဗာ',
			'home.fastest.pickedFrom' => 'ရွေးထားသည့်နေရာ',
			'home.fastest.more' => ({required Object n}) => '+${n}',
			'home.fastest.finding' => 'အမြန်ဆုံးဆာဗာကို ရှာနေသည်',
			'home.fastest.failed' => 'အခမဲ့ဆာဗာများ မဖွင့်နိုင်ပါ',
			'home.fastest.how' => 'ဆာဗာကို မည်သို့ရွေးသနည်း',
			'home.fastest.sheetBody' => 'G VPN သည် အမြန်နှုန်း၊ ဝန်နှင့် ဆက်တိုက်လည်ပတ်ချိန်အလိုက် ယခုအကောင်းဆုံးအဆင့်ရှိသော အခမဲ့ဆာဗာသို့ ချိတ်ဆက်ပေးသည်။ ဆာဗာများ ပြောင်းလဲသည်နှင့်အမျှ အဆင့်လည်း ပြောင်းသည်။',
			'home.ip.title' => 'ဝဘ်ဆိုက်များ မြင်ရသည့်အရာ',
			'home.ip.real' => 'သင့်တကယ့်တည်နေရာ',
			'home.ip.vpn' => 'VPN တည်နေရာ',
			'home.ip.address' => 'IP လိပ်စာ',
			'home.ip.coordinates' => 'ကိုဩဒိနိတ်',
			'home.ip.note' => 'သင့် IP မှ ခန့်မှန်းထားသည်။ ဘယ်တော့မှ မသိမ်းပါ။',
			'home.ip.hide' => 'ကျွန်ုပ်၏တည်နေရာ ဖျောက်ရန်',
			'home.ip.near' => ({required Object place}) => '${place} အနီး',
			'servers.title' => 'ဆာဗာများ',
			'servers.aboutServers' => 'ဆာဗာများအကြောင်း',
			'servers.tabs.pro' => 'Pro',
			'servers.tabs.free' => 'အခမဲ့',
			'servers.tabs.yours' => 'သင့်ဟာ',
			'servers.sheet.title' => 'ဆာဗာများ ဘယ်ကလာသနည်း',
			'servers.sheet.subtitle' => 'အမျိုးအစား သုံးမျိုး၊ စာရင်းတစ်ခု',
			'servers.sheet.free' => 'စေတနာ့ဝန်ထမ်း ဆာဗာများ၊ နှစ်နာရီတစ်ကြိမ် စစ်ဆေးသည်။ ၎င်းတို့၏ ပိုင်ရှင်များက ချိတ်ဆက်မှုမှတ်တမ်းကို နှစ်ပတ်ခန့် သိမ်းထားသည်။',
			'servers.sheet.pro' => 'ကျွန်ုပ်တို့က WireGuard ဖြင့် လည်ပတ်သည်။ လုပ်ဆောင်ချက်မှတ်တမ်း မရှိ၊ အကောင့် မလို။',
			'servers.sheet.yours' => 'သင်လည်ပတ်သော မည်သည့် WireGuard ဆာဗာမဆို: router၊ VPS သို့မဟုတ် အိမ်ဆာဗာ။',
			'servers.badges.mostUsed' => 'အသုံးအများဆုံး',
			'servers.badges.mostStable' => 'အတည်ငြိမ်ဆုံး',
			'servers.badges.fastest' => 'အမြန်ဆုံး',
			'servers.filters.all' => 'အားလုံး',
			'servers.filters.fastest' => 'အမြန်ဆုံး',
			'servers.filters.stable' => 'အတည်ငြိမ်ဆုံး',
			'servers.filters.popular' => 'လူကြိုက်များ',
			'servers.loadFailed' => 'စာရင်း မဖွင့်နိုင်ပါ',
			'servers.noServers' => 'ယခု ဆာဗာ မရှိပါ',
			'servers.best' => 'ယခု သင့်အတွက် အကောင်းဆုံး',
			'servers.topRanked' => 'ယခု ထိပ်ဆုံးအဆင့်',
			'servers.addHeading' => 'ဆာဗာ ထည့်ရန်',
			'servers.scanQr' => 'QR စကင်န်',
			'servers.importFile' => 'ဖိုင်တင်သွင်းရန်',
			'servers.paste' => 'ကူးထည့်ရန်',
			'servers.own.title' => 'ကိုယ်ပိုင်ဆာဗာ လည်ပတ်ပါ',
			'servers.own.subtitle' => 'မည်သည့် WireGuard ဆာဗာမဆို ရသည်',
			'servers.own.router' => 'Router',
			'servers.own.routerBody' => 'router အများအပြားတွင် WireGuard ပါဝင်သည်။ client config ကို ထုတ်ယူပြီး ၎င်း၏ QR ကုဒ်ကို ဤနေရာတွင် စကင်န်ဖတ်ပါ။',
			'servers.own.vps' => 'VPS',
			'servers.own.vpsBody' => 'မည်သည့် Linux ဆာဗာငယ်မဆို။ WireGuard ထည့်သွင်း၊ client တစ်ခုဖန်တီးပြီး config ဖိုင်ကို တင်သွင်းပါ။',
			'servers.own.home' => 'အိမ်ဆာဗာ',
			'servers.own.homeBody' => 'ကိုယ်ပိုင်ကွန်ရက်ကို နေရာတိုင်းမှ ဤနည်းအတိုင်း ဝင်ပါ။',
			'servers.own.noneYet' => 'ဆာဗာ မရှိသေးဘူးလား။',
			'servers.own.addAnother' => 'နောက်တစ်ခု ထည့်ရန်',
			'servers.own.hint' => 'router၊ VPS သို့မဟုတ် အိမ်ဆာဗာတွင် လည်ပတ်ပါ',
			'servers.configBroken' => 'Config ကို စစ်ဆေးရန် လိုသည်',
			'servers.connectedBadge' => 'ချိတ်ထားသည်',
			'servers.scannedServer' => 'စကင်န်ဖတ်ထားသော ဆာဗာ',
			'servers.scanFailedTitle' => 'စကင်န် မဖတ်နိုင်ပါ',
			'servers.scanFailedBody' => 'ဤဖုန်းတွင် စကင်နာ မရနိုင်ပါ။',
			'servers.importFailedTitle' => 'တင်သွင်း၍ မရပါ',
			'servers.importFailedBody' => 'ထိုဖိုင်ကို ဖတ်၍ မရပါ။',
			'servers.renameTitle' => 'ဆာဗာ အမည်ပြောင်းရန်',
			'servers.nameHint' => 'အမည်၊ ဥပမာ အိမ် router',
			'servers.save' => 'သိမ်းရန်',
			'servers.rename' => 'အမည်ပြောင်းရန်',
			'servers.disconnect' => 'ချိတ်ဆက်မှုဖြုတ်ရန်',
			'servers.more' => 'နောက်ထပ်ရွေးချယ်စရာများ',
			'servers.justNow' => 'ယခုလေးတင်',
			'servers.minutesAgo' => ({required Object n}) => '${n} မိနစ်အကြာက',
			'servers.hoursAgo' => ({required Object n}) => '${n} နာရီအကြာက',
			'servers.daysAgo' => ({required Object n}) => '${n} ရက်အကြာက',
			'servers.neverUsed' => 'မသုံးရသေးပါ',
			'servers.lastUsed' => ({required Object when}) => 'နောက်ဆုံးသုံးခဲ့သည် ${when}',
			'servers.disconnectFirst' => 'ဖယ်ရှားရန် အရင်ချိတ်ဆက်မှုဖြုတ်ပါ',
			'servers.removeConfirm' => 'ဤဆာဗာကို G VPN မှ ဖယ်ရှားမလား။ ၎င်း၏ဆက်တင်များကို ဤဖုန်းမှ ဖျက်မည်၊ ဆာဗာကိုယ်တိုင် မပြောင်းပါ။',
			'servers.gTab' => 'G Servers',
			'servers.search' => 'နိုင်ငံ ရှာရန်',
			'servers.noMatch' => 'ကိုက်ညီသော ဆာဗာ မရှိပါ။',
			'servers.bestPing' => ({required Object ms}) => 'အကောင်းဆုံး ${ms} ms',
			'servers.bestTag' => 'အကောင်းဆုံး',
			'servers.ownHero' => 'ကျွန်ုပ်တို့၏ ကိုယ်ပိုင်ဆာဗာများ',
			'servers.ownHeroSub' => 'ပိုမြန်၊ လျှို့ဝှက်၊ ဖုန်းတိုင်းတွင် ကိုယ်ပိုင်သော့',
			'servers.count' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'ဆာဗာ ${n} ခု', ), 
			'servers.showAll' => ({required Object n}) => 'အားလုံးပြရန် (${n})',
			'servers.showFewer' => 'လျှော့ပြရန်',
			'servers.fastTab' => 'မြန်',
			'servers.fastestFree' => 'အမြန်ဆုံး အခမဲ့',
			'servers.pickedForYou' => 'သင့်ကွန်ရက်အတွက် ရွေးထားသည်',
			'servers.bestNow' => 'ယခုအကောင်းဆုံး',
			'servers.seeAll' => ({required Object n}) => 'အားလုံးကြည့်ရန် (${n})',
			'servers.statSpeed' => 'Mbps',
			'servers.statPing' => 'ms ping',
			'servers.statQuality' => 'အရည်အသွေး',
			'servers.proTag' => 'PRO',
			'servers.savedList' => ({required Object ago}) => 'သိမ်းထားသောစာရင်း · ${ago}',
			'pro.owned' => 'သင့်တွင် Pro ရှိသည်',
			'pro.waitingPlay' => 'Google Play ကို စောင့်နေသည်',
			'pro.startTrial' => ({required Object days}) => '${days} ရက် အခမဲ့ စမ်းသုံးရန်',
			'pro.restore' => 'ပြန်ယူရန်',
			'pro.save' => ({required Object pct}) => '${pct}% သက်သာ',
			'pro.yearly' => 'နှစ်စဉ်',
			'pro.monthly' => 'လစဉ်',
			'pro.billedMonthly' => 'လစဉ် ငွေတောင်းခံ',
			'pro.daysFree' => ({required Object days}) => '${days} ရက် အခမဲ့',
			'pro.perMonth' => ({required Object price}) => 'တစ်လ ${price}',
			'pro.title' => 'G VPN Pro',
			'pro.renewGeneric' => 'စာရင်းသွင်းမှုများကို ပယ်ဖျက်သည်အထိ အလိုအလျောက် သက်တမ်းတိုးသည်။ Google Play တွင် အချိန်မရွေး ပယ်ဖျက်နိုင်သည်။',
			'pro.renewTrial' => ({required Object days, required Object period, required Object price}) => '${days} ရက် အခမဲ့၊ ထို့နောက် ${period} တိုင်း ${price}။ ပယ်ဖျက်သည်အထိ အလိုအလျောက် သက်တမ်းတိုးသည်။ ငွေမကောက်ခံစေရန် စမ်းသုံးမှုမပြီးမီ အနည်းဆုံး တစ်ရက်အလိုတွင် Google Play တွင် ပယ်ဖျက်ပါ။',
			'pro.renew' => ({required Object period, required Object price}) => '${period} တိုင်း ${price}။ ပယ်ဖျက်သည်အထိ အလိုအလျောက် သက်တမ်းတိုးသည်။ Google Play တွင် အချိန်မရွေး ပယ်ဖျက်နိုင်သည်။',
			'pro.year' => 'နှစ်',
			'pro.month' => 'လ',
			'pro.manage' => 'စာရင်းသွင်းမှု စီမံရန်',
			'pro.free.title' => 'သင့်အစီအစဉ်',
			'pro.free.headline' => 'အားလုံး အခမဲ့',
			'pro.free.body' => 'ဆာဗာအားလုံးနှင့် ကိရိယာအားလုံး၊ အကောင့်မလို၊ ကြော်ငြာမရှိ။',
			'pro.free.included' => 'ပါဝင်သည်',
			'pro.free.servers' => 'အခမဲ့ဆာဗာများ',
			'pro.free.serversSub' => 'နိုင်ငံ ဒါဇင်ချီတွင် အမြန်နှုန်းနှင့် တည်ငြိမ်မှုအလိုက် အဆင့်သတ်မှတ်ထားသည်',
			'pro.free.own' => 'ကိုယ်ပိုင်ဆာဗာများ',
			'pro.free.ownSub' => 'မည်သည့် WireGuard router၊ VPS သို့မဟုတ် အိမ်ဆာဗာနှင့်မဆို ချိတ်ပါ',
			'pro.free.shield' => 'အကာအကွယ်',
			'pro.free.shieldSub' => 'သိရှိထားသော မဲလ်ဝဲနှင့် လိမ်လည်ဆိုက်များကို ပိတ်ဆို့သည်',
			'pro.free.auto' => 'အလိုအလျောက်ချိတ်ဆက်ခြင်းနှင့် အက်ပ်စည်းမျဉ်းများ',
			'pro.free.autoSub' => 'အများသုံး Wi-Fi ကို ကာကွယ်ပါ၊ ဘဏ်အက်ပ်များကို တိုက်ရိုက်သွားခွင့်ပြုပါ',
			'pro.free.pause' => 'ခဏရပ်ခြင်းနှင့် Quick Settings',
			'pro.free.pauseSub' => 'အကြောင်းကြားချက်မှ ခဏရပ်ပါ၊ tile မှ ဖွင့်ပိတ်ပါ',
			'pro.free.tools' => 'ကွန်ရက်ကိရိယာ အားလုံး',
			'pro.free.toolsSub' => 'အမြန်နှုန်းစမ်းသပ်ခြင်း၊ ping၊ ဝန်ဆောင်မှုအခြေအနေ၊ traceroute၊ စက်များ နှင့် အခြား',
			'pro.free.later' => 'G VPN Pro သည် ကျွန်ုပ်တို့လည်ပတ်သော ပိုမြန်သည့်ဆာဗာများ ထည့်ပါမည်။ အထက်ပါအားလုံး အခမဲ့ ဆက်ရှိမည်။',
			'pro.heroLine' => 'ကျွန်ုပ်တို့၏ အမြန်ဆာဗာများနှင့် အကန့်အသတ်မဲ့ စစ်ဆေးမှုများ',
			'pro.start' => 'Pro စတင်ရန်',
			'pro.compareFree' => 'အခမဲ့',
			'pro.comparePro' => 'PRO',
			'pro.rowFreeServers' => 'အခမဲ့ဆာဗာများ',
			'pro.rowTools' => 'အမြန်နှုန်းစမ်း၊ ကိရိယာ၊ Wi-Fi စစ်ဆေးမှု',
			'pro.rowGServers' => 'G Servers၊ မှတ်တမ်းမရှိ',
			'pro.rowLinks' => 'လင့်ခ်စစ်ဆေးမှု',
			'pro.linksFree' => ({required Object n}) => 'တစ်လ ${n} ကြိမ်',
			'pro.unlimited' => 'အကန့်အသတ်မဲ့',
			'rules.title' => 'စည်းမျဉ်းများ',
			'rules.info.shield' => 'ချိတ်ဆက်ထားစဉ် အကာအကွယ်က DNS ရှာဖွေမှုများကို စစ်ထုတ်သည်: Quad9 က မဲလ်ဝဲနှင့် လိမ်လည်မှုကို ပိတ်ဆို့သည်၊ Cloudflare for Families က လူကြီးဆိုက်များကိုပါ ပိတ်ဆို့သည်၊ သို့မဟုတ် ကိုယ်ပိုင် DNS ကို သုံးပါ။ ကြော်ငြာများကို ဘယ်တော့မှ မပိတ်ပါ။',
			'rules.info.autoConnect' => 'အလိုအလျောက်ချိတ်ဆက်ခြင်း: သင်ရွေးထားသော WireGuard ဆာဗာကို သုံးသည်။ ကိုယ်တိုင်ချိတ်ဆက်မှုဖြုတ်ပါက အခြားကွန်ရက်သို့ ဝင်သည်အထိ ခဏရပ်ထားမည်။',
			'rules.info.apps' => 'တိုက်ရိုက်အက်ပ်များ: VPN မသုံးသော အက်ပ်များသည် တိုက်ရိုက်ချိတ်ဆက်သည်။ ဘဏ်များက VPN လိပ်စာများကို မကြာခဏ ပိတ်ဆို့သဖြင့် VPN ဖြင့် ငွေပေးချေမှု မအောင်မြင်နိုင်ပါ။',
			'rules.info.reconnect' => 'အကာအကွယ် သို့မဟုတ် အက်ပ်များကို ပြောင်းပါက VPN ကို ခဏ ပြန်ချိတ်မည်။',
			'rules.info.stay' => 'ချိတ်ဆက်ထားရန်: ဖုန်းအချို့သည် ဘက်ထရီချွေတာရန် နောက်ခံအက်ပ်များကို ရပ်တန့်သည်။ အမြဲဖွင့် VPN နှင့် ကန့်သတ်မထားသော ဘက်ထရီဆက်တင်က G VPN ကို ဆက်လည်ပတ်စေသည်။',
			'rules.protection' => 'ကာကွယ်မှု',
			'rules.shield' => 'အကာအကွယ်',
			'rules.privateDns' => 'VPN မပါဘဲ အကာအကွယ်',
			'rules.privateDnsSub' => 'Private DNS အတွက် dns.quad9.net ကို ကူးယူပါ',
			'rules.privateDnsCopied' => 'dns.quad9.net ကူးယူပြီး',
			'rules.privateDnsHow' => 'ဆက်တင်များဖွင့်ပြီး Private DNS ကို ရှာ၊ "Private DNS provider hostname" ကို ရွေးပြီး ကူးထည့်ပါ။',
			'rules.stay' => 'ချိတ်ဆက်ထားရန်',
			'rules.alwaysOn' => 'အမြဲဖွင့် VPN',
			'rules.alwaysOnSub' => 'G VPN ရပ်သွားပါက Android က ပြန်စတင်ပေးသည်',
			'rules.battery' => 'ဘက်ထရီ',
			'rules.batteryOk' => 'ကန့်သတ်မထား',
			'rules.batteryRestricted' => 'ကန့်သတ်ထား: နောက်ခံတွင် ရပ်နိုင်သည်',
			'rules.autoConnect' => 'အလိုအလျောက် ချိတ်ဆက်',
			'rules.autoOff' => 'ပိတ်ထားသည်',
			'rules.autoOffSub' => 'သင်နှိပ်မှသာ',
			'rules.autoOpen' => 'အများသုံး Wi-Fi',
			'rules.autoOpenSub' => 'ဖွင့်ထားသော၊ WEP သို့မဟုတ် ဝင်ရောက်ရသော ကွန်ရက်များ',
			'rules.autoAny' => 'Wi-Fi တိုင်း',
			'rules.autoAnySub' => 'မည်သည့် Wi-Fi ကွန်ရက်မဆို',
			'rules.apps' => 'အက်ပ်များ',
			'rules.appsDirect' => 'တိုက်ရိုက်အက်ပ်များ',
			'rules.appsNone' => 'အက်ပ်တိုင်း VPN ကို သုံးသည်',
			'rules.appsSome' => ({required Object n}) => 'အက်ပ် ${n} ခု VPN မသုံးပါ',
			'rules.appearance' => 'အသွင်အပြင်',
			'rules.themePhone' => 'ဖုန်း',
			'rules.themeLight' => 'အလင်း',
			'rules.themeDark' => 'အမှောင်',
			'rules.about' => 'အကြောင်း',
			'apps.title' => 'တိုက်ရိုက်အက်ပ်များ',
			'apps.sheetSubtitle' => 'ရွေးထားသော အက်ပ်များသည် VPN မပါဘဲ ချိတ်ဆက်သည်။ ကျန်အားလုံး ကာကွယ်ထားဆဲ။',
			'apps.whyTitle' => 'အက်ပ်ကို ဘာကြောင့် ချန်ထားသနည်း',
			'apps.whyBody' => 'ဘဏ်နှင့် ငွေပေးချေမှုအက်ပ်များသည် VPN လိပ်စာများကို မကြာခဏ ပိတ်ဆို့သဖြင့် VPN ဖြင့် ငွေပေးချေမှု မအောင်မြင်နိုင်ပါ။ ဒေသတွင်းဝန်ဆောင်မှုအချို့သည် ကိုယ့်နိုင်ငံမှသာ အလုပ်လုပ်သည်။',
			'apps.favouritesBody' => 'မကြာခဏ ပြောင်းသော အက်ပ်များကို ကြယ်ပွင့်ပေးပါ၊ ၎င်းတို့သည် ထိပ်တွင် ရှိနေမည်။',
			'apps.whileConnected' => 'ချိတ်ဆက်ထားစဉ်',
			'apps.whileConnectedBody' => 'ဤစာရင်းကို ပြောင်းပါက VPN ကို ခဏ ပြန်ချိတ်မည်။',
			'apps.search' => ({required Object n}) => 'အက်ပ် ${n} ခုတွင် ရှာရန်',
			'apps.skipping' => 'VPN မသုံးပါ',
			'apps.skippingNone' => 'မရှိပါ။ အက်ပ်တိုင်း VPN မှတဆင့် သွားသည်။',
			'apps.protectAgain' => ({required Object app}) => '${app} ကို ပြန်ကာကွယ်ရန်',
			'apps.banking' => 'ဘဏ်နှင့် ငွေပေးချေမှု',
			'apps.bankingFound' => ({required Object n}) => 'VPN ကို ပိတ်ဆို့နိုင်သော ${n} ခု တွေ့သည်',
			'apps.addAll' => 'အားလုံးထည့်ရန်',
			'apps.favourites' => 'အကြိုက်ဆုံးများ',
			'apps.all' => 'အက်ပ်အားလုံး',
			'apps.found' => ({required Object n}) => '${n} ခု တွေ့သည်',
			'apps.noMatch' => 'ကိုက်ညီသော အက်ပ် မရှိပါ။',
			'apps.showAll' => ({required Object n}) => 'အားလုံးပြရန် (${n})',
			'apps.skips' => 'VPN မသုံးပါ',
			'apps.unstar' => 'အကြိုက်ဆုံးမှ ဖယ်ရန်',
			'apps.star' => 'အကြိုက်ဆုံးသို့ ထည့်ရန်',
			'location.title' => 'Wi-Fi အတွက် တည်နေရာ ခွင့်ပြုပါ',
			'location.useHome' => 'ပင်မစာမျက်နှာတွင် Wi-Fi အမည် ပြရန်',
			'location.useScan' => 'အနီးရှိ ကွန်ရက်နှင့် ချန်နယ်များကို စစ်ရန်',
			'location.private' => 'ဤဖုန်းတွင်သာ ရှိသည်။ သင့်တည်နေရာကို ဘယ်တော့မှ မစုဆောင်းပါ။',
			'location.switchTitle' => 'တည်နေရာ ဖွင့်ပါ',
			'location.switchBody' => 'တည်နေရာ ပိတ်ထားစဉ် Android က Wi-Fi အမည်များကို ဖျောက်ထားသည်',
			'addServer.clipboardEmpty' => 'ကလစ်ဘုတ် ဗလာဖြစ်နေသည်။',
			'addServer.title' => 'သင့်ဆာဗာ ထည့်ပါ',
			'addServer.body' => 'router၊ VPS သို့မဟုတ် အိမ်ဆာဗာမှ WireGuard config ကို ကူးထည့်ပါ။',
			'addServer.nameHint' => 'အမည်၊ ဥပမာ အိမ် router',
			'addServer.paste' => 'ကူးထည့်ရန်',
			'addServer.save' => 'ဆာဗာ သိမ်းရန်',
			'addServer.notWireguard' => ({required Object error}) => 'ဤသည် WireGuard config မဟုတ်ပါ: ${error}',
			'button.stop' => 'ရပ်ရန်',
			'button.connecting' => 'ချိတ်ဆက်နေသည်',
			'button.stopping' => 'ရပ်နေသည်',
			'button.connect' => 'ချိတ်ဆက်ရန်',
			'button.disconnect' => 'ချိတ်ဆက်မှုဖြုတ်ရန်',
			'wol.info' => 'ဆက်တင်တွင် Wake on LAN ဖွင့်ထားပါက ဤ Wi-Fi ပေါ်ရှိ ကွန်ပျူတာ သို့မဟုတ် NAS ကို ဖွင့်ပေးသည်။ ဖုန်းသည် ကွန်ရက်တစ်ခုတည်းတွင် ရှိရမည်၊ VPN ကို အရင်ပိတ်ပါ။',
			'wol.badMac' => 'ဤသည် MAC လိပ်စာ မဟုတ်ပါ။ AA:BB:CC:DD:EE:FF ကဲ့သို့ ဖြစ်ရမည်။',
			'wol.sent' => 'နှိုးရန် အချက်ပြ ပို့ပြီး။ စက်သည် တစ်မိနစ်အတွင်း စတင်သင့်သည်။',
			'wol.title' => 'Wake on LAN',
			'wol.mac' => 'MAC လိပ်စာ',
			'wol.failed' => ({required Object error}) => 'ပို့၍ မရပါ: ${error}',
			'wol.computer' => 'ကွန်ပျူတာ',
			'wol.pick' => 'နှိုးမည့်စက်ကို ရွေးပါ',
			'wol.waking' => ({required Object name}) => '${name} ကို နှိုးနေသည်',
			'wol.yours' => 'သင့်စက်များ',
			'wol.wakeNamed' => ({required Object name}) => '${name} ကို နှိုးရန်',
			'wol.removeHint' => 'ဖယ်ရှားရန် စက်ကို ဖိထားပါ',
			'wol.add' => 'စက် ထည့်ရန်',
			'wol.name' => 'အမည်',
			'wol.saveWake' => 'သိမ်းပြီး နှိုးရန်',
			'speed.download' => 'ဒေါင်းလုဒ်',
			'speed.upload' => 'အပ်လုဒ်',
			'speed.finding' => 'ဆာဗာ ရှာနေသည်',
			'speed.throughVpn' => 'VPN မှတဆင့်',
			'speed.directNoVpn' => 'တိုက်ရိုက်၊ VPN မပါ',
			'speed.title' => 'အမြန်နှုန်း စမ်းသပ်ခြင်း',
			'speed.stop' => 'ရပ်ရန်',
			'speed.start' => 'စမ်းသပ်မှု စတင်ရန်',
			'speed.again' => 'ထပ်စမ်းရန်',
			'speed.viaVpn' => 'VPN ဖြင့်',
			'speed.direct' => 'တိုက်ရိုက်',
			'speed.mbps' => 'Mbps',
			'speed.ping' => 'PING',
			'speed.vsDirect' => 'တိုက်ရိုက်နှင့် နှိုင်းယှဉ်',
			'speed.compare' => 'အနီးရှိ ဝန်ဆောင်မှုပေးသူများနှင့် နှိုင်းယှဉ်ရန်',
			'speed.compareSub' => 'အမြန်နှုန်းကိုသာ မျှဝေသည်၊ သင့် IP ကို ဘယ်တော့မှ မမျှဝေပါ',
			'speed.tierTv' => 'တီဗီကြီးများ',
			'speed.tierLaptopLarge' => 'လက်ပ်တော့ကြီးများ',
			'speed.tierTablet' => 'တက်ဘလက်နှင့် လက်ပ်တော့များ',
			'speed.tierPhone' => 'ဖုန်းများ',
			'speed.tierSmallPhone' => 'ဖုန်းငယ်များ',
			'speed.tierCalls' => 'ခေါ်ဆိုမှုနှင့် အသံ',
			'speed.messagingOnly' => 'မက်ဆေ့ချ်သာ',
			'speed.videoQuality' => 'ဗီဒီယို အရည်အသွေး',
			'speed.preview' => 'အစမ်းကြည့်',
			'speed.history' => 'မှတ်တမ်း',
			'speed.clear' => 'ရှင်းရန်',
			'speed.viaVpnLower' => 'VPN ဖြင့်',
			'speed.directLower' => 'တိုက်ရိုက်',
			'speed.gradeA' => '4K ထုတ်လွှင့်မှုများနှင့် ဗီဒီယိုခေါ်ဆိုမှုများ တစ်ပြိုင်နက်',
			'speed.gradeB' => 'HD ထုတ်လွှင့်မှုနှင့် ချောမွေ့သော ဗီဒီယိုခေါ်ဆိုမှု',
			'speed.gradeC' => 'HD တစ်ခု၊ လူများချိန်တွင် ခေါ်ဆိုမှု ထစ်နိုင်သည်',
			'speed.gradeD' => 'ကြည့်ရှုခြင်းနှင့် မက်ဆေ့ချ်၊ ဗီဒီယို ခက်ခဲသည်',
			'speed.yourCountry' => 'သင့်နိုင်ငံ',
			'speed.median' => 'အလယ်အလတ် ဒေါင်းလုဒ်၊ နောက်ဆုံး ရက် ၃၀',
			'speed.fromUsers' => 'Mbps · G VPN အသုံးပြုသူများ၏ စမ်းသပ်မှုမှ',
			'speed.costLittle' => 'VPN ကြောင့် အမြန်နှုန်း အနည်းငယ်သာ လျော့သည်',
			'speed.costNoticeable' => 'တိုက်ရိုက်ထက် သိသိသာသာ နှေးသည်',
			'speed.costMuch' => 'အလွန်နှေးသည်။ အခြားဆာဗာ စမ်းပါ',
			'speed.ofDirect' => 'သင့်တိုက်ရိုက်အမြန်နှုန်း၏',
			'speed.none' => 'မရှိ',
			'speed.ms' => ({required Object n}) => '${n} ms',
			'speed.previewTier' => ({required Object tier}) => 'အစမ်းကြည့် · ${tier}',
			'speed.streamsUpTo' => ({required Object tier, required Object who}) => '${tier} အထိ ကြည့်နိုင်သည် · ${who}',
			'speed.today' => ({required Object time}) => 'ယနေ့ ${time}',
			'speed.tests' => ({required Object n}) => 'စမ်းသပ်မှု ${n} ကြိမ်',
			'speed.gradeVpn' => ({required Object label}) => 'VPN ဖြင့် ${label}',
			'speed.gradeIsp' => ({required Object isp, required Object label}) => '${isp} တွင် ${label}',
			'speed.notEnough' => ({required Object isp}) => '${isp} အတွက် စမ်းသပ်မှု မလုံလောက်သေးပါ',
			'speed.yourProvider' => 'သင့်ဝန်ဆောင်မှုပေးသူ',
			'speed.rankLine' => ({required Object where, required Object isp, required Object of, required Object rank}) => '${where} ရှိ ${isp}: ${of} ခုအနက် ${rank}',
			'speed.costLine' => ({required Object note, required Object mbps}) => '${note} · တိုက်ရိုက် ${mbps} Mbps',
			'speed.mbpsValue' => ({required Object v}) => '${v} Mbps',
			'speed.gradeExcellent' => 'အလွန်ကောင်း',
			'speed.gradeVeryGood' => 'အတော်ကောင်း',
			'speed.gradeGood' => 'ကောင်း',
			'speed.gradeFair' => 'သင့်တင့်',
			'speed.gradeSlow' => 'နှေး',
			'speed.gradeVerySlow' => 'အလွန်နှေး',
			'router.info' => 'UPnP မှတဆင့် စက်များသည် အင်တာနက်သို့ ပေါက်များကို ကိုယ်တိုင်ဖွင့်နိုင်မနိုင် router ကို မေးပြီး ဖွင့်ထားသည်များကို ပြသည်။ ဖတ်ရုံသာ၊ ဘာမှမပြောင်းပါ။ UPnP မလိုပါက (ဂိမ်းစက်အချို့ လိုသည်) router တွင် ပိတ်ထားခြင်းက ပိုလုံခြုံသည်။',
			'router.title' => 'Router စစ်ဆေးခြင်း',
			'router.asking' => 'Router ကို မေးနေသည်',
			'router.again' => 'ထပ်စစ်ရန်',
			'router.check' => 'Router စစ်ရန်',
			'router.off' => 'UPnP ပိတ်ထားသည်',
			'router.offBody' => 'စက်များ ပေါက်များကို ကိုယ်တိုင် မဖွင့်နိုင်ပါ။',
			'router.onBody' => 'ယခု ၎င်းမှတဆင့် ဖွင့်ထားသော ပေါက် မရှိပါ။',
			'router.checkEach' => 'တစ်ခုချင်းကို သင်သိကြောင်း စစ်ပါ။',
			'router.cgnat' => 'ဝန်ဆောင်မှုပေးသူ၏ မျှဝေလိပ်စာ: အင်တာနက်မှ မရောက်နိုင်ပါ။',
			'router.noDescription' => 'ဖော်ပြချက် မရှိ',
			'router.opened' => ({required Object n}) => 'စက်များ ဖွင့်ထားသော ပေါက် ${n} ခု',
			'router.mapping' => ({required Object proto, required Object host}) => '${proto} မှ ${host} သို့',
			'router.upnpOn' => 'UPnP ဖွင့်ထားသည်',
			'router.routerLabel' => 'Router',
			'router.internetAddress' => 'အင်တာနက် လိပ်စာ',
			'router.openedBy' => 'စက်များ ဖွင့်ထားသည်',
			'network.title' => 'ဤကွန်ရက်',
			'network.wifi' => 'Wi-Fi',
			'network.mobile' => 'မိုဘိုင်းဒေတာ',
			'network.ethernet' => 'Ethernet',
			'network.offline' => 'အော့ဖ်လိုင်း',
			'network.risky' => 'အန္တရာယ်ရှိသော ကွန်ရက်။ ဤနေရာတွင် VPN ချိတ်ပါ။',
			'network.review' => 'မယုံကြည်မီ စစ်ကြည့်သင့်သည်။',
			'network.covered' => 'VPN ဖြင့် ကာကွယ်ထားသည်။',
			'network.safe' => 'ဤကွန်ရက် လုံခြုံပုံရသည်။',
			'network.mobileSentence' => 'မိုဘိုင်းဒေတာ။',
			'network.notConnected' => 'မချိတ်ထားပါ။',
			'network.showName' => 'အမည်ပြရန်',
			'network.sitesSee' => 'ဆိုက်များ မြင်သည်',
			'network.provider' => 'ဝန်ဆောင်မှုပေးသူ',
			'network.location' => 'တည်နေရာ',
			'network.couldNotCheck' => 'စစ်၍ မရပါ',
			'network.checking' => 'စစ်ဆေးနေသည်',
			'network.signal' => 'လိုင်းအား',
			'network.linkSpeed' => 'ချိတ်ဆက်မှုအမြန်နှုန်း',
			'network.gateway' => 'Gateway',
			'network.none' => 'မရှိ',
			'network.privateDns' => 'Private DNS',
			'network.automatic' => 'အလိုအလျောက်',
			'network.off' => 'ပိတ်',
			'network.metered' => 'ဒေတာကန့်သတ်',
			'network.yes' => 'ဟုတ်',
			'network.no' => 'မဟုတ်',
			'network.readFailed' => ({required Object error}) => 'ကွန်ရက်ကို ဖတ်၍ မရပါ: ${error}',
			'devices.info' => 'သင့် Wi-Fi အပိုင်းအခြားရှိ လိပ်စာတိုင်းကို ခေါက်ပြီး စက်များကို မိမိကိုယ်ကို ကြေညာရန် တောင်းဆိုသည်။ ငြင်းဆိုသော စက်ကိုလည်း ရေတွက်သည်- ငြင်းဆိုမှုက ၎င်းရှိကြောင်း သက်သေပြသည်။\n\nအမည်များ- စက်များ ထုတ်ပြန်သည့်အရာ (Bonjour၊ UPnP၊ Windows အမည်များ) နှင့် သင့် router မှ။\n\nမသိသောစက်များ- Android က ဟာ့ဒ်ဝဲလိပ်စာများကို အက်ပ်များမှ ဖျောက်ထားသဖြင့် အမည်မကြေညာသော တိတ်ဆိတ်သည့်စက်ကို မသိနိုင်ပါ။ ၎င်းတို့အတွက် router ၏ စက်စာရင်းကို ကြည့်ပါ။\n\nအသစ်- ဤကွန်ရက်၏ နောက်ဆုံးစစ်ဆေးမှုတွင် မတွေ့ခဲ့သော စက်။',
			'devices.needWifi' => 'Wi-Fi ကွန်ရက်သို့ အရင်ချိတ်ပါ။',
			'devices.title' => 'စက်များ',
			'devices.again' => 'ထပ်စစ်ရန်',
			'devices.looking' => 'စက်များ ရှာနေသည်',
			'devices.all' => 'အားလုံး',
			'devices.phones' => 'ဖုန်းများ',
			'devices.tvs' => 'တီဗီများ',
			'devices.computers' => 'ကွန်ပျူတာများ',
			'devices.other' => 'အခြား',
			'devices.thisPhone' => 'ဤဖုန်း',
			'devices.router' => 'Router',
			'devices.unknown' => 'မသိသောစက်',
			'devices.address' => 'လိပ်စာ',
			'devices.answersIn' => 'တုံ့ပြန်ချိန်',
			'devices.type' => 'အမျိုးအစား',
			'devices.newBadge' => 'အသစ်',
			'devices.scanning' => ({required Object n}) => '254 အနက် ${n} စစ်နေသည်',
			'devices.newSince' => ({required Object n}) => 'နောက်ဆုံးစစ်ဆေးမှုမှစ၍ အသစ် ${n} ခု',
			'devices.ms' => ({required Object n}) => '${n} ms',
			'devices.cameras' => 'ကင်မရာများ',
			'devices.device' => 'စက်',
			'devices.online' => 'အွန်လိုင်း',
			'devices.model' => 'မော်ဒယ်',
			'devices.announced' => 'မိမိကိုယ်ကို ကြေညာသည့်အမည်',
			'devices.services' => 'ဖွင့်ထားသော ဝန်ဆောင်မှုများ',
			'devices.checkingServices' => 'ဝန်ဆောင်မှုများ စစ်နေသည်',
			'devices.noServices' => 'အသုံးများသော ဝန်ဆောင်မှု မတုံ့ပြန်ပါ',
			'devices.rename' => 'အမည်ပြောင်းရန်',
			'devices.save' => 'သိမ်းရန်',
			'devices.kinds.phone' => 'ဖုန်း',
			'devices.kinds.computer' => 'ကွန်ပျူတာ',
			'devices.kinds.tv' => 'တီဗီ',
			'devices.kinds.speaker' => 'စပီကာ',
			'devices.kinds.printer' => 'ပရင်တာ',
			'devices.kinds.camera' => 'ကင်မရာ',
			'devices.kinds.smartHome' => 'စမတ်အိမ်',
			'devices.kinds.router' => 'Router',
			'devices.kinds.unknown' => 'မကြေညာထား',
			'devices.details' => 'ကွန်ရက်အသေးစိတ်',
			'devices.listView' => 'စာရင်း',
			'devices.meshView' => 'ကွန်ရက်ပုံ',
			'devices.offlineHeading' => 'အော့ဖ်လိုင်း',
			'devices.seen' => ({required Object when}) => 'တွေ့ခဲ့သည် ${when}',
			'devices.agoMinutes' => ({required Object n}) => '${n} မိနစ်အကြာက',
			'devices.agoHours' => ({required Object n}) => '${n} နာရီအကြာက',
			'devices.agoDays' => ({required Object n}) => '${n} ရက်အကြာက',
			'devices.throughVpn' => 'VPN မှတဆင့်',
			'devices.closer' => 'နီးလေ = ပိုမြန်မြန်တုံ့ပြန်လေ',
			'devices.yours' => 'ဒါ သင့်ဟာလား။',
			'devices.mine' => 'ကျွန်ုပ်ဟာ',
			'devices.notMine' => 'ကျွန်ုပ်ဟာ မဟုတ်',
			'devices.whatIsIt' => 'ဒါ ဘာလဲ။',
			'devices.ourGuess' => ({required Object kind}) => 'ကျွန်ုပ်တို့ခန့်မှန်းချက်- ${kind}',
			'devices.groupPersonal' => 'ဖုန်းနှင့် ကွန်ပျူတာများ',
			'devices.groupHome' => 'အိမ်နှင့် မီဒီယာ',
			'devices.groupNetwork' => 'ကွန်ရက်နှင့် စမတ်အိမ်',
			'devices.onlineCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'အွန်လိုင်း ${n}', ), 
			'devices.offlineCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'အော့ဖ်လိုင်း ${n}', ), 
			'devices.toConfirm' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'အတည်ပြုရန် ${n}', ), 
			'ping.askTitle' => 'Host ကို ping လုပ်ရန်',
			'ping.askHint' => 'example.com သို့မဟုတ် 192.168.1.10',
			'ping.title' => 'Ping',
			'ping.router' => 'Router',
			'ping.pause' => 'ခဏရပ်',
			'ping.start' => 'စတင်',
			'ping.host' => 'Host',
			'ping.live' => 'တိုက်ရိုက်',
			'ping.ago' => 'စက္ကန့် ၆၀ အကြာက',
			'ping.min' => 'အနိမ့်',
			'ping.avg' => 'ပျမ်းမျှ',
			'ping.jitter' => 'JITTER',
			'ping.loss' => 'ဆုံးရှုံး',
			'ping.goodFor' => 'အတွက် လုံလောက်သည်',
			'ping.calls' => 'ဗီဒီယိုခေါ်ဆိုမှု',
			'ping.games' => 'အွန်လိုင်းဂိမ်း',
			'ping.streaming' => 'ထုတ်လွှင့်ကြည့်ရှုမှု',
			'ping.great' => 'အလွန်ကောင်း',
			'ping.okay' => 'အဆင်ပြေ',
			'ping.poor' => 'အားနည်း',
			'ping.lost' => 'ပျောက်',
			'ping.now' => 'ယခု',
			'status.info' => 'ဝန်ဆောင်မှုတိုင်းသို့ သုံးကြိမ်ချိတ်ပြီး အမြန်ဆုံးတုံ့ပြန်မှုကို ပြသည်။\n\nဤနေရာတွင် ပိတ်ထားသည်- တိုက်ရိုက်မတုံ့ပြန်သော်လည်း VPN ဖြင့် အလုပ်လုပ်သော ဝန်ဆောင်မှုကို သင့်ကွန်ရက် သို့မဟုတ် နိုင်ငံက ပိတ်ထားသည်။\n\nမှတ်တမ်း- ဤဖုန်းမှ နောက်ဆုံး ၂၄ နာရီ စစ်ဆေးမှုများ၊ ဤဖုန်းတွင်သာ သိမ်းသည်။',
			'status.title' => 'ဝန်ဆောင်မှု အခြေအနေ',
			'status.checking' => 'စစ်နေသည်',
			'status.again' => 'ထပ်စစ်ရန်',
			'status.viaVpn' => 'VPN ဖြင့် စစ်ထားသည်',
			'status.direct' => 'တိုက်ရိုက် စစ်ထားသည်',
			'status.favourites' => 'အကြိုက်ဆုံးများ',
			'status.edit' => 'ပြင်ရန်',
			'status.last24' => 'နောက်ဆုံး ၂၄ နာရီ',
			'status.ago' => '၂၄ နာရီအကြာက',
			'status.all' => 'ဝန်ဆောင်မှုအားလုံး',
			'status.pickFour' => 'လေးခုအထိ ရွေးပါ',
			'status.outage' => 'VPN ဖြင့်ပင်- ပြတ်တောက်နေဖွယ်ရှိ',
			'status.blocked' => 'ဤကွန်ရက်တွင် ပိတ်ထားနိုင်သည်',
			'status.connect' => 'ချိတ်ဆက်ရန်',
			'status.blockedShort' => 'ပိတ်ထား',
			'status.now' => 'ယခု',
			'status.checks' => ({required Object n}) => 'စစ်ဆေးမှု ${n} ကြိမ်',
			'status.andMore' => ({required Object first, required Object n}) => '${first} နှင့် နောက်ထပ် ${n}',
			'status.notReachable' => ({required Object who}) => '${who} ကို မရောက်နိုင်ပါ',
			'tools.wifi' => 'Wi-Fi',
			'tools.mobile' => 'မိုဘိုင်းဒေတာ',
			'tools.ethernet' => 'Ethernet',
			'tools.checking' => 'စစ်နေသည်',
			'tools.offline' => 'အော့ဖ်လိုင်း',
			'tools.title' => 'ကိရိယာများ',
			'tools.networkDesc' => 'လုံခြုံရေးစစ်ဆေးမှု၊ ဆိုက်များမြင်သည့်အရာ၊ လိုင်းအား၊ router နှင့် DNS။',
			'tools.internet' => 'အင်တာနက်',
			'tools.speed' => 'အမြန်နှုန်း စမ်းသပ်',
			'tools.speedDesc' => 'ဒေါင်းလုဒ်၊ အပ်လုဒ်နှင့် ဗီဒီယိုအရည်အသွေး',
			'tools.ping' => 'Ping',
			'tools.pingDesc' => 'တိုက်ရိုက် တုံ့ပြန်ချိန်နှင့် jitter',
			'tools.status' => 'ဝန်ဆောင်မှု အခြေအနေ',
			'tools.statusDesc' => 'အက်ပ်ကို ဤနေရာမှ ရောက်နိုင်လား၊ ပိတ်ထားလား။',
			'tools.trace' => 'Traceroute',
			'tools.traceDesc' => 'ဆိုက်သို့သွားသော လမ်းရှိ မှတ်တိုင်တိုင်း',
			'tools.security' => 'ဤကွန်ရက်',
			'tools.devices' => 'ဤကွန်ရက်ရှိ စက်များ',
			'tools.devicesDesc' => 'သင့် Wi-Fi တွင် ဘယ်သူရှိသလဲ',
			'tools.router' => 'Router စစ်ဆေးခြင်း',
			'tools.routerDesc' => 'သင့်စက်များ ဖွင့်ထားသော ပေါက်များ',
			'tools.ports' => 'ဖွင့်ထားသော ပေါက်များ',
			'tools.portsDesc' => 'စက် သို့မဟုတ် ဆာဗာရှိ အန္တရာယ်ရှိသော ပေါက်များ',
			'tools.utilities' => 'အသုံးဝင်ကိရိယာများ',
			'tools.wifiScanner' => 'Wi-Fi စကင်နာ',
			'tools.wifiDesc' => 'ပတ်ဝန်းကျင်ရှိ ကွန်ရက်များနှင့် အရှင်းဆုံးချန်နယ်',
			'tools.wol' => 'Wake on LAN',
			'tools.wolDesc' => 'ဤကွန်ရက်ရှိ ကွန်ပျူတာကို ဖွင့်ရန်',
			'tools.passwordCheck' => 'စကားဝှက် စစ်ဆေးခြင်း',
			'tools.passwordCheckDesc' => 'ပေါက်ကြားခဲ့သလား။',
			'tools.linkCheck' => 'လင့်ခ် စစ်ဆေးခြင်း',
			_ => null,
		} ?? switch (path) {
			'tools.linkCheckDesc' => 'ဖွင့်ရန် လုံခြုံလား။',
			'tools.breaches' => 'ဒေတာပေါက်ကြားမှုများ',
			'tools.breachesDesc' => 'မကြာသေးမီက ဘာပေါက်ကြားခဲ့သလဲ',
			'tools.blocked' => 'ဘာတွေ ပိတ်ထားသလဲ',
			'tools.blockedDesc' => 'ဤကွန်ရက်တွင် ပိတ်ထားသော ဆိုက်များ',
			'tools.helpTitle' => 'တစ်စုံတစ်ဦးကို ချိတ်ဆက်ရန် ကူညီပါ',
			'tools.helpDesc' => 'ပိတ်ဆို့ခံနိုင်ငံများရှိ လူများနှင့် bandwidth အနည်းငယ် မျှဝေပါ',
			'tools.helpInfo' => 'သင့်ဖုန်းသည် Tor ကွန်ရက်အတွက် စေတနာ့ဝန်ထမ်း တံတားတစ်ခုဖြစ်သော Snowflake ဖြစ်လာသည်။ Tor ကို ပိတ်ဆို့ထားသော နိုင်ငံများရှိ လူများသည် ၎င်းမှတဆင့် လွတ်လပ်သော အင်တာနက်သို့ ရောက်ရှိသည်။ ၎င်းတို့သည် သင့်ဒေတာ သို့မဟုတ် အဆက်အသွယ်များကို မမြင်ရ၊ သင်လည်း ၎င်းတို့ဖွင့်သည့်အရာကို မမြင်ရပါ။ မူလအားဖြင့် ဒေတာကန့်သတ်မထားသော Wi-Fi ပေါ်တွင်နှင့် အားသွင်းနေစဉ်သာ လည်ပတ်ပြီး လစဉ်ကန့်သတ်ချက်တွင် ရပ်သည်။ ကူညီခဲ့သူများသည် သင့်ဖုန်းမှတဆင့် ချိတ်ဆက်ခဲ့သူများကို ရေတွက်ခြင်းဖြစ်ပြီး ၎င်းတို့အကြောင်း အခြားဘာမှ မသိမ်းပါ။',
			'tools.helpOnNow' => 'ယခု ကူညီနေသည်',
			'tools.helpWaitingWifi' => 'Wi-Fi ကို စောင့်နေသည်',
			'tools.helpWaitingCharging' => 'အားသွင်းခြင်းကို စောင့်နေသည်',
			'tools.helpLimitReached' => 'လစဉ်ကန့်သတ်ချက် ပြည့်ပြီ',
			'tools.helpStarting' => 'စတင်နေသည်',
			'tools.helpedToday' => 'ယနေ့ ကူညီခဲ့သူ',
			'tools.helpThisMonth' => 'ဤလ',
			'tools.helpShared' => 'မျှဝေပြီး',
			'tools.helpWifiOnly' => 'Wi-Fi တွင်သာ',
			'tools.helpChargingOnly' => 'အားသွင်းနေစဉ်သာ',
			'tools.helpDataLimit' => 'ဒေတာကန့်သတ်ချက်',
			'tools.helpNoLimit' => 'ကန့်သတ်ချက်မရှိ',
			'trace.info' => 'မှတ်တိုင်တစ်ခုစီသည် သင့်ဒေတာ ဆိုက်သို့သွားရာတွင် ဖြတ်သန်းသော router တစ်ခုဖြစ်သည်။\n\nတိတ်ဆိတ်သော မှတ်တိုင်များ- router အများအပြားသည် ဤစုံစမ်းမှုများကို ဘယ်တော့မှ မတုံ့ပြန်ပါ။ ပုံမှန်ဖြစ်ပြီး ချို့ယွင်းချက် မဟုတ်ပါ။\n\nVPN ဖွင့်ထားလျှင်- လမ်းကြောင်းသည် tunnel အတွင်းမှ စသဖြင့် သင့်ကွန်ရက်နှင့် ဝန်ဆောင်မှုပေးသူကို ဖျောက်ထားသည်။\n\nမည်သို့- အက်ပ်များ ဤပက်ကတ်များကို တိုက်ရိုက်မပို့နိုင်သဖြင့် Android ၏ ping ကိရိယာကို မှတ်တိုင်ကန့်သတ်ချက်ဖြင့် သုံးသည်။',
			'trace.title' => 'Traceroute',
			'trace.stop' => 'ရပ်ရန်',
			'trace.trace' => 'လိုက်ကြည့်ရန်',
			'trace.again' => 'ထပ်လိုက်ကြည့်ရန်',
			'trace.destination' => 'ဦးတည်ရာ',
			'trace.hops' => 'မှတ်တိုင်များ',
			'trace.answered' => 'တုံ့ပြန်ခဲ့',
			'trace.total' => 'စုစုပေါင်း',
			'trace.thisPhone' => 'ဤဖုန်း',
			'trace.silentOne' => 'တိတ်ဆိတ်သော မှတ်တိုင် ၁ ခု',
			'trace.yourRouter' => 'သင့် router',
			'trace.ms' => ({required Object n}) => '${n} ms',
			'trace.silentMany' => ({required Object n}) => 'တိတ်ဆိတ်သော မှတ်တိုင် ${n} ခု',
			'trace.hop' => ({required Object n}) => 'မှတ်တိုင် ${n}',
			'trace.slowest' => ({required Object ms, required Object hop}) => 'နှောင့်နှေးမှု အများစု ${ms} ms ကို မှတ်တိုင် ${hop} တွင် ပေါင်းထည့်သည်- များသောအားဖြင့် နိုင်ငံများကြား ကေဘယ်ရှည် သို့မဟုတ် လူများသော လိုင်း။',
			'trace.popular' => 'လူကြိုက်များ',
			'trace.recent' => 'မကြာသေးမီက',
			'trace.clearRecent' => 'မကြာသေးမီကများ ရှင်းရန်',
			'trace.hopsCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'မှတ်တိုင် ${n} ခု', ), 
			'ports.ftpNote' => 'စကားဝှက်များကို ကုဒ်မပြောင်းဘဲ ပို့သည်။',
			'ports.sshNote' => 'အဝေးမှ ဝင်ရောက်ခြင်း။ သင်ထည့်သွင်းထားပါက အဆင်ပြေသည်။',
			'ports.telnetNote' => 'ကုဒ်မပြောင်းထားသော အဝေးမှဝင်ရောက်ခြင်း၊ botnet များ နှစ်သက်သည်။',
			'ports.dnsNote' => 'router တွင် ပုံမှန်ဖြစ်သည်။',
			'ports.web' => 'ဝဘ် (HTTP)',
			'ports.webNote' => 'များသောအားဖြင့် router စီမံခန့်ခွဲမှုစာမျက်နှာ။',
			'ports.webTls' => 'ဝဘ် (HTTPS)',
			'ports.smb' => 'Windows ဖိုင်မျှဝေခြင်း',
			'ports.smbNote' => 'အင်တာနက်သို့ ဘယ်တော့မှ မဖွင့်ထားသင့်ပါ။',
			'ports.rtsp' => 'RTSP ကင်မရာ ထုတ်လွှင့်မှု',
			'ports.rtspNote' => 'ဤနေရာတွင် ကင်မရာက ထုတ်လွှင့်နေနိုင်သည်။',
			'ports.upnpNote' => 'စက်များကို router ပေါက်များ ကိုယ်တိုင်ဖွင့်ခွင့်ပေးသည်။',
			'ports.rdp' => 'Remote Desktop',
			'ports.rdpNote' => 'အသုံးများသော ချိုးဖောက်ဝင်ရောက်မှု လမ်းကြောင်း။',
			'ports.vncNote' => 'မျက်နှာပြင်မျှဝေခြင်း၊ မကြာခဏ စကားဝှက်မရှိ။',
			'ports.tr069Note' => 'ISP ၏ အဝေးမှ စီမံခန့်ခွဲမှု။',
			'ports.webAlt' => 'ဝဘ် (alt)',
			'ports.webAltTls' => 'ဝဘ် (alt HTTPS)',
			'ports.title' => 'ဖွင့်ထားသော ပေါက်များ',
			'ports.check' => 'ပေါက်များ စစ်ရန်',
			'ports.address' => 'စက် သို့မဟုတ် ဆာဗာ လိပ်စာ',
			'ports.risky' => 'အန္တရာယ်ရှိ',
			'ports.review' => 'စစ်ကြည့်ပါ',
			'ports.normal' => 'ပုံမှန်',
			'ports.info' => ({required Object n}) => 'အိမ်သုံး router နှင့် စက်များတွင် အရေးကြီးသော ပေါက် ${n} ခုကို စစ်ပြီး ဖွင့်ထားသည့် တစ်ခုစီကို ရှင်းပြသည်။\n\nသင်ပိုင်ဆိုင်သော သို့မဟုတ် စီမံသော စက်နှင့် ဆာဗာများကိုသာ စစ်ပါ။',
			'ports.checking' => ({required Object n}) => 'ပေါက် ${n} ခု စစ်နေသည်',
			'ports.yourRouter' => ({required Object ip}) => 'သင့် router သည် ${ip}',
			'ports.noneOpen' => ({required Object host}) => '${host} တွင် အသုံးများသော ပေါက် မဖွင့်ထားပါ။',
			'ports.summary' => ({required Object n, required Object open}) => 'စစ်ထားသော ${n} ခုအနက် ${open} ခု ဖွင့်ထား',
			'ports.riskyCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'အန္တရာယ်ရှိ ${n} ခု', ), 
			'ports.noneRisky' => 'အန္တရာယ်ရှိသည့်အရာ မရှိ',
			'wifi.title' => 'Wi-Fi စကင်နာ',
			'wifi.allow' => 'Wi-Fi စစ်ဆေးခြင်း ခွင့်ပြုရန်',
			'wifi.needsPermission' => 'တည်နေရာ ခွင့်ပြုချက် လိုသည်။',
			'wifi.scanning' => 'စစ်နေသည်',
			'wifi.again' => 'ထပ်စစ်ရန်',
			'wifi.failed' => 'စစ်ဆေးမှု မအောင်မြင်ပါ',
			'wifi.none' => 'ကွန်ရက် မတွေ့ပါ။ တည်နေရာဝန်ဆောင်မှု ပိတ်ထားနိုင်သည်။',
			'wifi.hidden' => 'ဖျောက်ထားသော ကွန်ရက်',
			'wifi.nearby' => ({required Object n}) => 'အနီးတွင် ကွန်ရက် ${n} ခု',
			'wifi.permissionInfo' => 'Android သည် အနီးရှိ Wi-Fi ကွန်ရက်များကို တည်နေရာခွင့်ပြုချက်ရှိသော အက်ပ်များကိုသာ ပြသည်။ G VPN သည် ၎င်းကို ဤဖုန်းတွင် ကွန်ရက်များ စာရင်းပြုစုရန်သာ သုံးသည်။',
			'wifi.info' => 'ဖုန်း၏ နောက်ဆုံးစစ်ဆေးမှုမှ ကွန်ရက်များကို ပြသည်။ Android သည် တစ်မိနစ်လျှင် စစ်ဆေးမှု အနည်းငယ်သာ ခွင့်ပြုသဖြင့် ချက်ချင်းပြန်စစ်ပါက စာရင်းတူကို ပြနိုင်သည်။ အကြံပြုချန်နယ်သည် မထပ်သော 1၊ 6 နှင့် 11 အနက် အရှင်းဆုံးဖြစ်သည်။',
			'wifi.airMap' => 'လေထုမြေပုံ',
			'wifi.channels' => 'ချန်နယ်များ',
			'wifi.list' => 'စာရင်း',
			'wifi.secure' => 'လုံခြုံ',
			'wifi.weakLabel' => 'အားနည်း',
			'wifi.openLabel' => 'ဖွင့်ထား',
			'wifi.sizeIsWidth' => 'အရွယ် = ချန်နယ်အကျယ်',
			'wifi.strongest' => 'အအားကောင်းဆုံး',
			'wifi.openNearby' => 'အနီးရှိ ဖွင့်ထားသည်များ',
			'wifi.onYourChannel' => 'သင့်ချန်နယ်ပေါ်တွင်',
			'wifi.noneNearby' => 'မရှိ',
			'wifi.verdictOpen' => 'အနီးရှိ မည်သူမဆို ပို့သည့်အရာကို ဖတ်နိုင်သည်',
			'wifi.verdictWep' => 'လုံခြုံရေးဟောင်း၊ ချိုးဖောက်ရလွယ်',
			'wifi.verdictWpa' => 'လုံခြုံရေးဟောင်း',
			'wifi.verdictWps' => 'WPS ဖွင့်ထားသည်- ဝင်ရောက်ရ ပိုလွယ်',
			'wifi.verdictGood' => 'ကောင်းစွာ ကာကွယ်ထားသည်',
			'wifi.maker' => 'ထုတ်လုပ်သူ',
			'wifi.address' => 'ဟာ့ဒ်ဝဲလိပ်စာ',
			'wifi.privateAddress' => 'ကိုယ်ရေးလုံခြုံမှုအတွက် router က ဖန်တီးထားသည်',
			'wifi.you' => 'သင်',
			'wifi.onClear' => ({required Object name}) => '${name} သည် ရှင်းသော ချန်နယ်ပေါ်တွင်ရှိသည်',
			'wifi.move' => ({required Object name, required Object n}) => '${name} ကို ချန်နယ် ${n} သို့ ရွှေ့ပါ',
			'wifi.clear' => 'ရှင်း',
			'wifi.busy' => 'အလုပ်များ',
			'wifi.crowded' => 'ကျပ်',
			'wifi.allBands' => 'band အားလုံး',
			'wifi.openOnly' => 'ဖွင့်ထားသည်များသာ',
			'wifi.count' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'ကွန်ရက် ${n} ခု', ), 
			'errors.notAuthorized' => 'VPN ခွင့်ပြုချက် မရပါ။',
			'errors.turnedOff' => 'စနစ် သို့မဟုတ် အခြားအက်ပ်က VPN ကို ပိတ်လိုက်သည်။',
			'errors.busy' => 'ခွင့်ပြုချက်တောင်းခံမှု ဖွင့်ထားပြီးဖြစ်သည်။',
			'errors.cancelled' => 'ချိတ်ဆက်မှု ပယ်ဖျက်လိုက်သည်။',
			'errors.badConfig' => ({required Object error}) => 'ဤဆာဗာ config မမှန်ကန်ပါ: ${error}',
			'errors.timeout' => 'ဆာဗာ မတုံ့ပြန်ပါ။',
			'errors.refused' => 'ဆာဗာက ချိတ်ဆက်မှုကို ငြင်းဆိုသည်။',
			'errors.failed' => ({required Object error}) => 'ချိတ်ဆက်၍ မရပါ: ${error}',
			'errors.tryAnother' => 'အသိုင်းအဝိုင်းဆာဗာများ ပေါ်လိုက်ပျောက်လိုက်ဖြစ်သည်၊ အခြားတစ်ခု စမ်းပါ။',
			'errors.downloadFailed' => 'ဤဆာဗာ၏ ဆက်တင်များကို ဒေါင်းလုဒ်မရပါ။ ချိတ်ဆက်မှုကို စစ်ပါ သို့မဟုတ် အခြားဆာဗာ ရွေးပါ။',
			'scan.mobile' => 'မိုဘိုင်းဒေတာ',
			'scan.ping' => 'PING',
			'scan.noReply' => 'တုံ့ပြန်မှုမရှိ',
			'scan.dns' => 'DNS',
			'scan.dnsQuad9' => 'Quad9၊ tunnel',
			'scan.dnsTunnel' => 'tunnel အတွင်း',
			'scan.privateDns' => 'Private DNS',
			'scan.dnsIsp' => 'ISP: မြင်ရသည်',
			'scan.network' => 'ကွန်ရက်',
			'scan.offline' => 'အော့ဖ်လိုင်း',
			'scan.open' => 'ဖွင့်ထား၊ စကားဝှက်မရှိ',
			'scan.wep' => 'WEP၊ ချိုးဖောက်ခံရ',
			'scan.owe' => 'ဖွင့်ထား၊ ကုဒ်ပြောင်းထား',
			'scan.enterprise' => 'လုပ်ငန်းသုံး',
			'scan.unknown' => 'မသိ',
			'scan.wifi' => 'WI-FI',
			'scan.signIn' => 'ဝင်ရောက်ရန် စာမျက်နှာ',
			'scan.ms' => ({required Object n}) => '${n} ms',
			'scan.covered' => ({required Object what}) => '${what}၊ ကာကွယ်ထား',
			'legal.privacy' => 'ကိုယ်ရေးလုံခြုံမှု မူဝါဒ',
			'legal.terms' => 'အသုံးပြုမှု စည်းကမ်းများ',
			'legal.licences' => 'Open-source လိုင်စင်များ',
			'update.ready' => 'အပ်ဒိတ် အဆင်သင့်ဖြစ်ပြီ',
			'update.restart' => 'ပြန်စရန်',
			'details.share' => 'မျှဝေရန်',
			'details.connectedFor' => ({required Object n}) => 'ချိတ်ထားသည် · ${n} မိနစ်',
			'details.notConnected' => 'မချိတ်ထား',
			'details.downloaded' => 'ဒေါင်းလုဒ်',
			'details.uploaded' => 'အပ်လုဒ်',
			'details.lastUsed' => 'နောက်ဆုံးသုံး',
			'details.connection' => 'ချိတ်ဆက်မှု',
			'details.protocol' => 'ပရိုတိုကော',
			'details.address' => 'သင့်လိပ်စာ',
			'details.dns' => 'DNS',
			'details.routes' => 'လမ်းကြောင်းများ',
			'details.allTraffic' => 'ဒေတာအားလုံး',
			'details.someRoutes' => ({required Object n}) => 'ကွန်ရက် ${n} ခု',
			'details.keepalive' => 'Keepalive',
			'details.serverKey' => 'ဆာဗာသော့',
			'details.copy' => 'ကူးယူရန်',
			'details.copied' => 'ကူးယူပြီး',
			'details.manage' => 'စီမံရန်',
			'details.export' => 'အရန်သိမ်းရန် ထုတ်ယူရန်',
			'details.exportSub' => 'သင့်ဆာဗာအားလုံး ဖိုင်တစ်ခုတည်းတွင်',
			'share.title' => ({required Object name}) => '${name} ကို မျှဝေရန်',
			'share.sameKey' => 'ဤသည် ဤဖုန်း၏သော့ကို မျှဝေသည်။ ၎င်းရှိသူ မည်သူမဆို သင့်ဆာဗာကို သင့်အနေဖြင့် သုံးနိုင်ပြီး တစ်ကြိမ်လျှင် စက်တစ်ခုသာ ချိတ်နိုင်သည်။',
			'share.scanHint' => 'အခြားဖုန်းတွင်: G VPN၊ ဆာဗာများ၊ QR စကင်န်။ သိမ်းထားသောပုံလည်း ရသည်။',
			'share.saveImage' => 'ပုံသိမ်းရန်',
			'share.send' => 'ပို့ရန်',
			'share.appTitle' => 'G VPN ကို မျှဝေရန်',
			'share.appInfo' => 'Google Play ရောက်ရန်ခက်သော နေရာများတွင် အက်ပ်ကိုယ်တိုင်ကို ပို့ပါ- Nearby Share သို့မဟုတ် Bluetooth ဖြင့် ဖုန်းမှဖုန်းသို့ အင်တာနက်မလိုဘဲ သွားသည်။ အခြားဖုန်းက ထိုရင်းမြစ်မှ ထည့်သွင်းခွင့် တောင်းနိုင်သည်။ သို့မဟုတ် လင့်ခ်ပို့ပါ၊ ကုဒ်ကို စကင်န်ဖတ်ခိုင်းပါ။',
			'share.appScanHint' => 'Google Play တွင်ဖွင့်ရန် စကင်န်ဖတ်ပါ',
			'share.appSendApp' => 'အက်ပ်ကို ပို့ရန်',
			'share.appSendAppSub' => ({required Object size}) => 'အင်တာနက်မလို · ${size}',
			'share.appDownload' => 'ဒေါင်းလုဒ်လင့်ခ် ပို့ရန်',
			'share.appDownloadSub' => 'Google Play မပါဘဲ အလုပ်လုပ်သည်',
			'share.appSendLink' => 'လင့်ခ် ပို့ရန်',
			'share.appSendLinkSub' => 'Google Play လင့်ခ်',
			'share.appMessage' => ({required Object url}) => 'G VPN: အခမဲ့ VPN နှင့် Onion မုဒ်။ ${url}',
			'add.title' => 'ဆာဗာ ထည့်ရန်',
			'add.subtitle' => 'မည်သည့် WireGuard ဆာဗာမဆို: router၊ VPS သို့မဟုတ် အိမ်ဆာဗာ။',
			'add.camera' => 'ကင်မရာဖြင့် စကင်န်',
			'add.cameraSub' => 'အခြားမျက်နှာပြင်ပေါ်ရှိ QR',
			'add.image' => 'ပုံမှ',
			'add.imageSub' => 'Screenshot သို့မဟုတ် သိမ်းထားသောဓာတ်ပုံ',
			'add.noQr' => 'ထိုပုံတွင် QR ကုဒ် မတွေ့ပါ။',
			'add.tip' => 'QR ကို WhatsApp သို့မဟုတ် Telegram တွင် ရခဲ့သလား။ ပုံပေါ်ရှိ မျှဝေရန်ကို နှိပ်ပြီး G VPN ကို ရွေးပါ။',
			'backup.restored' => ({required Object n}) => 'ဆာဗာ ${n} ခု ပြန်ရပြီ',
			'backup.nothingNew' => 'ဤဆာဗာများ ရှိပြီးသား',
			'gs.proRequired' => 'G Servers သည် G VPN Pro စာရင်းသွင်းသူများအတွက်ဖြစ်သည်။',
			'gs.off' => 'G Servers ကို ယခု ပိတ်ထားသည်။',
			'gs.network' => 'G Servers သို့ မရောက်နိုင်ပါ။ ချိတ်ဆက်မှုကို စစ်ပြီး ထပ်စမ်းပါ။',
			'gs.active' => 'အသုံးပြုနေ',
			'gs.servers' => 'G Servers',
			'gs.busy' => ({required Object n}) => '${n}% အလုပ်များ',
			'gs.offline' => 'အော့ဖ်လိုင်း',
			'gs.devices' => 'သင့်စက်များ',
			'gs.subtitle' => ({required Object country}) => 'G Server · ${country} · WireGuard',
			'gs.busyLabel' => 'အလုပ်များမှု',
			'gs.status' => 'အခြေအနေ',
			'gs.online' => 'အွန်လိုင်း',
			'gs.onThisServer' => 'ဤဆာဗာပေါ်တွင်',
			'gs.thisPhone' => 'ဤဖုန်း',
			'gs.added' => 'ထည့်ပြီး · သော့ကို ဤနေရာတွင် ဖန်တီး',
			'gs.notAdded' => 'ချိတ်ဆက်သည့်အခါ ထည့်မည်',
			'gs.logs' => 'လုပ်ဆောင်ချက် မှတ်တမ်း',
			'gs.noneKept' => 'မသိမ်းပါ',
			'gs.privacy' => 'ဆာဗာသည် ဤဖုန်းကို ၎င်း၏ public key ဖြင့်သာ သိသည်။ သင်ဝင်ရောက်သော ဆိုက်များ သို့မဟုတ် ပို့သောဒေတာကို မှတ်တမ်းမတင်ပါ။',
			'gs.stepPro1' => 'Google အကောင့်တူဖြင့် ဝင်ထားသော ဖုန်းတွင် G VPN ကို ထည့်သွင်းပါ။',
			'gs.stepPro2' => 'Pro တက်ဘ်ကို ဖွင့်ပါ။ Pro သည် အလိုအလျောက်ပွင့်သည်၊ သို့မဟုတ် ပြန်ယူရန်ကို နှိပ်ပါ။',
			'gs.step3' => 'ချိတ်ဆက်ရန်ကို နှိပ်ပါ။ ဖုန်းက သော့ဖန်တီးပြီး G Servers သို့ ထည့်သွင်းခံရသည်။ QR မလို၊ ကုဒ်မလို။',
			'gs.stepFree1' => 'ဖုန်းတွင် G VPN ကို ထည့်သွင်းပါ။',
			'gs.stepFree2' => 'Pro တက်ဘ်ကို ဖွင့်ပါ။',
			'gs.devicesIntroPro' => 'Pro သည် သင့် Google အကောင့်နှင့်အတူ ပါသည်။ ဖုန်းတိုင်းတွင် ကိုယ်ပိုင်သော့ရှိသဖြင့် တစ်ခုနှင့်တစ်ခု မဖြုတ်ချပါ။',
			'gs.devicesIntroFree' => 'ဖုန်းတိုင်းတွင် ကိုယ်ပိုင်သော့ရှိသဖြင့် တစ်ခုနှင့်တစ်ခု မဖြုတ်ချပါ။',
			'gs.otherPhone' => 'အခြားဖုန်း',
			'gs.lastConnected' => ({required Object when}) => 'နောက်ဆုံးချိတ်ခဲ့သည် ${when}',
			'gs.noDevices' => 'G Server သို့ တစ်ကြိမ်ချိတ်ပါ၊ သင့်ဖုန်းများ ဤနေရာတွင် ပေါ်လာမည်။',
			'gs.addTitle' => 'ဖုန်းထည့်ရန် သို့မဟုတ် ပြန်ထည့်သွင်းရန်',
			'gs.idle' => ({required Object n}) => 'ရက် ${n} ရက် မချိတ်ဆက်သော ဖုန်းကို G Servers မှ အလိုအလျောက် ဖယ်ရှားသဖြင့် ဖုန်းဟောင်းက နေရာမယူပါ။',
			'gs.limitNote' => ({required Object n}) => 'အစီအစဉ်တစ်ခုလျှင် ဖုန်း ${n} လုံးအထိ။',
			'gs.fullTitle' => ({required Object n}) => 'နေရာ ${n} ခုလုံး ပြည့်နေသည်',
			'gs.fullBody' => 'မသုံးတော့သော ဖုန်းကို ဖယ်ရှားပါ၊ ဤဖုန်း ချက်ချင်း ချိတ်ဆက်မည်။',
			'gs.busyNow' => 'ယခု ဖုန်းအသစ် များလွန်းသည်။ ခဏနေမှ ထပ်စမ်းပါ။',
			'gs.serverFull' => 'ဤဆာဗာ ပြည့်နေသည်။ အခြား G Server စမ်းပါ။',
			'gs.ping' => 'PING',
			'gs.last24' => 'အလုပ်များမှု၊ နောက်ဆုံး ၂၄ နာရီ',
			'gs.noHistory' => 'ဆာဗာကို တစ်နေ့တာ သုံးသည်နှင့်အမျှ ဇယား ပြည့်လာမည်။',
			'gs.chartLabel' => ({required Object max}) => 'နောက်ဆုံး ၂၄ နာရီ အလုပ်များမှု၊ အများဆုံး ${max} ရာခိုင်နှုန်း',
			'gs.hoursAgo' => '၂၄ နာရီအကြာက',
			'gs.now' => 'ယခု',
			'gs.included' => 'ပါဝင်သည်',
			'gs.perkServers' => 'မြန်ဆန်၍ လျှို့ဝှက်သော ဆာဗာများ',
			'gs.perkServersSub' => 'WireGuard၊ ကျွန်ုပ်တို့လည်ပတ်၊ လုပ်ဆောင်ချက်မှတ်တမ်းမရှိ',
			'gs.perkLinks' => 'အကန့်အသတ်မဲ့ လင့်ခ်စစ်ဆေးမှု',
			'gs.perkLinksSub' => 'သင့်ထံပို့သော လင့်ခ်တိုင်းကို စစ်ပါ',
			'gs.devicesOf' => ({required Object limit, required Object used}) => 'သင့်စက်များ · ${limit} အနက် ${used}',
			'gs.eachKey' => 'ဖုန်းတိုင်းတွင် ကိုယ်ပိုင်သော့',
			'gs.connected' => 'ချိတ်ထားသည်',
			'gs.bestNow' => 'ယခု သင့်အတွက် အကောင်းဆုံး',
			'gs.logsShort' => 'မှတ်တမ်း',
			'gs.howConnects' => 'ချိတ်ဆက်ပုံ',
			'gs.howConnectsInfo' => 'စံ သည် ရိုးရိုး WireGuard ဖြစ်ပြီး အမြန်ဆုံးဖြစ်သည်။\n\nလျှို့ဝှက် သည် VPN ကို ပိတ်ဆို့သော ကွန်ရက်များအတွက် ဤသည် VPN ဖြစ်ကြောင်း ဖုံးကွယ်ပေးသည်။ လူသိများသော ဆိုက်သို့ သာမန် HTTPS နှင့်တူသော Reality ကို အရင်စမ်းပြီး၊ ထို့နောက် အမှတ်အသားများ ဖယ်ထားသော WireGuard ဖြစ်သည့် AmneziaWG ကို စမ်းသည်။\n\nအလိုအလျောက် သည် VPN ကို ကျယ်ကျယ်ပြန့်ပြန့် ပိတ်ဆို့ထားသည့်နေရာတွင် လျှို့ဝှက်ကို အရင်သုံးပြီး အခြားနေရာများတွင် စံကို သုံးကာ စံ မဖြတ်ကျော်နိုင်ပါက လျှို့ဝှက်သို့ ကိုယ်တိုင်ပြောင်းသည်။',
			'gs.modeAuto' => 'အလိုအလျောက်',
			'gs.modeAutoSub' => 'ဤနေရာအတွက် အကောင်းဆုံး',
			'gs.modeStandard' => 'စံ',
			'gs.modeStandardSub' => 'အမြန်ဆုံး',
			'gs.modeStealth' => 'လျှို့ဝှက်',
			'gs.modeStealthSub' => 'ပိတ်ဆို့ရခက်',
			'gs.stealthVia' => ({required Object way}) => 'လျှို့ဝှက် · ${way}',
			'map.open' => 'မြေပုံဖွင့်ရန်',
			'map.searchCountries' => 'နိုင်ငံ ရှာရန်',
			'map.noMatch' => 'ကိုက်ညီသော နိုင်ငံ မရှိ',
			'map.locate' => 'ကျွန်ုပ်၏တည်နေရာ',
			'map.list' => 'စာရင်း',
			'map.map' => 'မြေပုံ',
			'map.freeServers' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'အခမဲ့ဆာဗာ ${n} ခု', ), 
			'map.grade.fast' => 'မြန်',
			'map.grade.good' => 'ကောင်း',
			'map.grade.slow' => 'နှေး',
			'map.switchTo' => 'ပြောင်းရန်',
			'map.freeServer' => ({required Object n}) => 'အခမဲ့ဆာဗာ ${n}',
			'map.best' => 'အကောင်းဆုံး',
			'map.gServers' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'G Server ${n} ခု', ), 
			'stats.thisWeek' => 'ဤအပတ်',
			'stats.time' => 'အချိန်',
			'stats.data' => 'ဒေတာ',
			'stats.protected' => 'ကာကွယ်ထား',
			'stats.throughVpn' => 'VPN မှတဆင့်',
			'stats.seeDetails' => 'အသေးစိတ်ကြည့်ရန်',
			'stats.title' => 'စာရင်းအင်း',
			'stats.week' => 'အပတ်',
			'stats.month' => 'လ',
			'stats.protectedLabel' => 'ကာကွယ်ထား',
			'stats.dataUsed' => 'သုံးခဲ့သော ဒေတာ',
			'stats.byServer' => 'ဆာဗာအလိုက်',
			'stats.onPhone' => 'ဤဖုန်းတွင်သာ သိမ်းသည်',
			'stats.reset' => 'ပြန်စရန်',
			'stats.resetTitle' => 'စာရင်းအင်း ပြန်စမလား။',
			'stats.resetBody' => 'ဤဖုန်းရှိ ကာကွယ်ချိန်နှင့် ဒေတာကို ရှင်းသည်။ ပြန်ပြင်၍ မရပါ။',
			'stats.hm' => ({required Object h, required Object m}) => '${h} နာရီ ${m} မိနစ်',
			'stats.m' => ({required Object m}) => '${m} မိနစ်',
			'stats.empty' => 'ရေတွက်ရန် ချိတ်ဆက်ပါ။',
			'recents.title' => 'မကြာသေးမီက',
			'recents.allServers' => 'ဆာဗာအားလုံး',
			'recents.free' => 'အခမဲ့ဆာဗာ',
			'recents.yours' => 'သင့်ဆာဗာ',
			'recents.gserver' => 'G Server',
			'presets.title' => 'ကြိုတင်သတ်မှတ်ချက်များ',
			'presets.all' => 'အားလုံး',
			'presets.newPreset' => 'သတ်မှတ်ချက်အသစ်',
			'presets.edit' => 'သတ်မှတ်ချက် ပြင်ရန်',
			'presets.name' => 'အမည်',
			'presets.namePlaceholder' => 'ကျွန်ုပ်၏ သတ်မှတ်ချက်',
			'presets.server' => 'ဆာဗာ',
			'presets.fastestOption' => 'အမြန်ဆုံး',
			'presets.countryOption' => 'နိုင်ငံ',
			'presets.pickCountry' => 'နိုင်ငံ ရွေးပါ',
			'presets.skipMyCountry' => 'ကျွန်ုပ်နိုင်ငံကို ကျော်ရန်',
			'presets.notMine' => 'ကျွန်ုပ်နိုင်ငံ မဟုတ်',
			'presets.protocol' => 'ပရိုတိုကော',
			'presets.auto' => 'အလိုအလျောက်',
			'presets.tryNext' => 'ပိတ်ထားပါက နောက်ဆာဗာ စမ်းရန်',
			'presets.shield' => 'အကာအကွယ်',
			'presets.followRules' => 'စည်းမျဉ်းများအတိုင်း',
			'presets.allApps' => 'အက်ပ်တိုင်း VPN မှတဆင့်',
			'presets.allAppsShort' => 'အက်ပ်အားလုံး',
			'presets.save' => 'သိမ်းရန်',
			'presets.delete' => 'ဖျက်ရန်',
			'presets.reset' => 'မူလအတိုင်း ပြန်ထားရန်',
			'presets.none' => 'ယခု ဤသတ်မှတ်ချက်နှင့် ကိုက်ညီသော အခမဲ့ဆာဗာ မရှိပါ။',
			'presets.where' => 'နေရာ',
			'presets.protection' => 'ကာကွယ်မှု',
			'presets.connection' => 'ချိတ်ဆက်မှု',
			'presets.newChip' => 'အသစ်',
			'presets.names.fastest' => 'အမြန်ဆုံး',
			'presets.names.unblock' => 'ပိတ်ဆို့မှုဖြေ',
			'presets.names.streaming' => 'ထုတ်လွှင့်ကြည့်ရှု',
			'presets.names.privacy' => 'အမြင့်ဆုံး လျှို့ဝှက်ရေး',
			'shield.title' => 'အကာအကွယ်',
			'shield.sub' => 'ချိတ်ဆက်ထားစဉ် အလုပ်လုပ်သည်',
			'shield.off' => 'ပိတ်',
			'shield.offSub' => 'ဆာဗာ၏ ကိုယ်ပိုင် DNS',
			'shield.malware' => 'မဲလ်ဝဲ',
			'shield.malwareSub' => 'အန္တရာယ်ရှိနှင့် လိမ်လည်ဆိုက်များကို ပိတ်သည်',
			'shield.family' => 'မဲလ်ဝဲနှင့် လူကြီးဆိုက်များ',
			'shield.familySub' => 'လူကြီးအကြောင်းအရာကိုပါ ပိတ်သည်',
			'shield.custom' => 'စိတ်ကြိုက် DNS',
			'shield.customSub' => 'ကိုယ်ပိုင် DNS ဆာဗာများ',
			'shield.customHint' => 'IP လိပ်စာ၊ ဥပမာ 1.1.1.1',
			'shield.invalid' => 'IP လိပ်စာ တစ်ခု သို့မဟုတ် နှစ်ခု ထည့်ပါ။',
			'checks.title' => 'လုံခြုံရေး စစ်ဆေးမှုများ',
			'checks.password' => 'စကားဝှက်',
			'checks.link' => 'လင့်ခ်',
			'checks.pwTitle' => 'ပေါက်ကြားခဲ့သလား။',
			'checks.pwHint' => 'စစ်မည့်စကားဝှက်',
			'checks.showPassword' => 'စကားဝှက် ပြရန်',
			'checks.hidePassword' => 'စကားဝှက် ဖျောက်ရန်',
			'checks.check' => 'စစ်ရန်',
			'checks.leaked' => 'ပေါက်ကြားမှုများတွင် တွေ့သည်',
			'checks.seen' => ({required Object n}) => '${n} ကြိမ် တွေ့ခဲ့သည်',
			'checks.leakedAdvice' => 'သုံးသည့်နေရာတိုင်းတွင် ပြောင်းပါ၊ အီးမေးလ်နှင့် ဘဏ်မှ စပါ။',
			'checks.notFound' => 'သိရှိထားသော ပေါက်ကြားမှုများတွင် မရှိ',
			'checks.notFoundAdvice' => 'ကောင်းသောလက္ခဏာ၊ အာမခံချက်မဟုတ်ပါ။ အကောင့်တိုင်းအတွက် မတူညီသော စကားဝှက် သုံးပါ။',
			'checks.failed' => 'စစ်၍ မရပါ။ ထပ်စမ်းပါ။',
			'checks.private' => 'သင့်စကားဝှက် ဤဖုန်းမှ ဘယ်တော့မှ မထွက်ပါ',
			'checks.linkTitle' => 'ဤလင့်ခ် လုံခြုံလား။',
			'checks.linkHint' => 'စစ်မည့်လင့်ခ်',
			'checks.paste' => 'ကူးထည့်ရန်',
			'checks.danger' => 'အန္တရာယ်ရှိသော လင့်ခ်',
			'checks.dangerAdvice' => 'မဖွင့်ပါနှင့်၊ မည်သည့်အချက်အလက်မျှ မထည့်ပါနှင့်။',
			'checks.clear' => 'သိရှိထားသော မဲလ်ဝဲ သို့မဟုတ် လိမ်လည်မှုစာရင်းတွင် မရှိ',
			'checks.clearAdvice' => 'မည်သည့်နေရာတွင်မဆို ဝင်ရောက်မီ လိပ်စာကို ကြည့်ပါ။',
			'checks.goesTo' => 'သွားရာ',
			'checks.redirects' => 'လမ်းလွှဲမှုများ',
			'checks.invalid' => 'ဝဘ်လိပ်စာနှင့် မတူပါ။',
			'checks.busy' => 'စစ်ဆေးမှု များလွန်းသည်။ ခဏနေမှ ထပ်စမ်းပါ။',
			'checks.unavailable' => 'လင့်ခ်စစ်ဆေးမှု ယခု မရနိုင်ပါ။',
			'checks.listed' => 'မဲလ်ဝဲ သို့မဟုတ် လိမ်လည်မှုဖြင့် လူသိများ',
			'checks.missing' => 'ဤလိပ်စာတွင် ဝဘ်ဆိုက် မရှိ',
			'checks.missingAdvice' => 'စာလုံးပေါင်းကို စစ်ပါ- လိမ်လည်သူများ အလားတူလိပ်စာများ သုံးလေ့ရှိသည်။',
			'checks.left' => ({required Object total, required Object n}) => 'ဤလ အခမဲ့စစ်ဆေးမှု ${total} အနက် ${n} ကျန်သည်',
			'checks.usedUp' => 'ဤလ၏ အခမဲ့ လင့်ခ်စစ်ဆေးမှုများ ကုန်ပြီ',
			'checks.usedUpSub' => 'Pro တွင် လင့်ခ်စစ်ဆေးမှု အကန့်အသတ်မဲ့။ အခမဲ့စစ်ဆေးမှုများ ၁ ရက်နေ့တွင် ပြန်ရမည်။',
			'checks.getPro' => 'Pro ရယူရန်',
			'toolSettings.title' => 'ကိရိယာ ဆက်တင်များ',
			'toolSettings.askMobile' => 'မိုဘိုင်းဒေတာဖြင့် အမြန်နှုန်းမစမ်းမီ မေးရန်',
			'toolSettings.askMobileSub' => 'မြန်သောချိတ်ဆက်မှုတွင် စမ်းသပ်မှုသည် 100 MB ကျော် သုံးနိုင်သည်',
			'toolSettings.mobileTitle' => 'မိုဘိုင်းဒေတာ သုံးမလား။',
			'toolSettings.mobileBody' => 'မြန်သောချိတ်ဆက်မှုတွင် အမြန်နှုန်းစမ်းသပ်မှုသည် 100 MB ကျော် သုံးနိုင်သည်။',
			'toolSettings.mobileGo' => 'စမ်းရန်',
			'toolSettings.safe' => 'လုံခြုံ',
			'toolSettings.unsafe' => 'မလုံခြုံ',
			'toolSettings.devices' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'စက် ${n} ခု', ), 
			'toolSettings.hideMac' => 'ဟာ့ဒ်ဝဲလိပ်စာများ ဖျောက်ရန်',
			'toolSettings.hideMacSub' => 'MAC လိပ်စာ၏ ထုတ်လုပ်သူအပိုင်းကိုသာ ပြသည်',
			'toolSettings.names' => 'router နှင့် ဆာဗာ အမည်များ ပြရန်',
			'toolSettings.namesSub' => 'Traceroute တွင် လိပ်စာများ၏ အမည်ကို ရှာသည်',
			'toolSettings.remember' => 'မကြာသေးမီက host များကို မှတ်ထားရန်',
			'toolSettings.rememberSub' => 'Traceroute အတွက်',
			'toolSettings.clear' => 'ကိရိယာမှတ်တမ်း ရှင်းရန်',
			'toolSettings.clearSub' => 'မကြာသေးမီက host များနှင့် ကွန်ရက်တိုင်းရှိ စက်များကို မေ့သည်',
			'toolSettings.clearGo' => 'ရှင်းရန်',
			'security.tab' => 'လုံခြုံရေး',
			'security.good' => 'ကောင်း',
			'security.fair' => 'သင့်တင့်',
			'security.atRisk' => 'အန္တရာယ်ရှိ',
			'security.allClear' => 'ပြင်စရာ မရှိ',
			'security.checked' => ({required Object time}) => 'စစ်ခဲ့သည် ${time}',
			'security.trend' => 'နောက်ဆုံး နှစ်ပတ်',
			'security.checking' => 'ဤကွန်ရက်ကို စစ်နေသည်',
			'security.snoozed' => 'ဆိုင်းငံ့ထား',
			'security.remindLater' => 'နောက်မှ သတိပေးရန်',
			'security.unsnooze' => 'ယခု သတိပေးရန်',
			'security.review' => 'စစ်ကြည့်ရန်',
			'security.confirmGo' => 'အတည်ပြုရန်',
			'security.scanGo' => 'စစ်ရန်',
			'security.look' => 'ကြည့်ရန်',
			'security.connectGo' => 'ချိတ်ဆက်ရန်',
			'security.checkAgain' => 'ထပ်စစ်ရန်',
			'security.wifiOpen' => 'Wi-Fi ဖွင့်ထားသည်',
			'security.wifiOpenDetail' => 'အနီးရှိ မည်သူမဆို ပို့သည့်အရာကို မြင်နိုင်သည်',
			'security.wifiWep' => 'Wi-Fi သည် WEP ကို သုံးသည်',
			'security.wifiWepDetail' => 'လုံခြုံရေးဟောင်း၊ ချိုးဖောက်ရလွယ်',
			'security.wifiOwe' => 'Wi-Fi သည် Enhanced Open ကို သုံးသည်',
			'security.wifiOweDetail' => 'ကုဒ်ပြောင်းထားသော်လည်း မည်သူမဆို ဝင်နိုင်သည်',
			'security.wifiSecure' => 'Wi-Fi ကုဒ်ပြောင်းခြင်း',
			'security.wifiUnknown' => 'Wi-Fi လုံခြုံရေး မသိ',
			'security.wifiUnknownDetail' => 'Android က မည်သို့ကာကွယ်ထားကြောင်း မပြောပါ',
			'security.wps' => 'WPS ဖွင့်ထားသည်',
			'security.wpsDetail' => 'router ဆက်တင်တွင် ပိတ်ပါ',
			'security.upnpOff' => 'Router သည် ပေါက်များကို ပိတ်ထားသည်',
			'security.upnpOffDetail' => 'UPnP ပိတ်ထားသည်',
			'security.upnpOn' => 'Router သည် စက်များကို ပေါက်ဖွင့်ခွင့်ပြုသည်',
			'security.upnpOnDetail' => 'UPnP ဖွင့်ထားသည်',
			'security.portsOk' => 'router တွင် အန္တရာယ်ရှိသော ပေါက် မရှိ',
			'security.portsRisky' => 'router တွင် အန္တရာယ်ရှိသော ပေါက်များ ဖွင့်ထား',
			'security.scanFirst' => 'ဘယ်သူရှိလဲ သိရန် စစ်ပါ',
			'security.scanFirstDetail' => 'မသိသောစက်များက အမှတ်ကို လျှော့စေသည်',
			'security.notMineDetail' => 'router ၏ စက်စာရင်းကို ကြည့်ပါ',
			'security.confirmDetail' => 'သင့်ဟာများကို မှတ်သားပါ',
			'security.devicesOk' => 'စက်တိုင်းကို သိသည်',
			'security.devicesOkDetail' => 'တစ်ခုချင်း အတည်ပြုပြီး',
			'security.camera' => 'ဤကွန်ရက်တွင် ကင်မရာ ရှိသည်',
			'security.dnsHijack' => 'မသိသော အမည်များကို လမ်းလွှဲသည်',
			'security.dnsHijackDetail' => 'သင့်ဝန်ဆောင်မှုပေးသူ သို့မဟုတ် router က ရှာဖွေမှုများကို ပြင်ရေးသည်',
			'security.dnsOk' => 'DNS ပုံမှန်တုံ့ပြန်သည်',
			'security.dnsOkDetail' => 'လမ်းလွှဲမှု လက္ခဏာ မရှိ',
			'security.vpnOn' => 'VPN ဖွင့်ထားသည်',
			'security.vpnOnDetail' => 'ဒေတာသည် tunnel မှတဆင့် ထွက်သည်',
			'security.vpnOff' => 'VPN ပိတ်ထားသည်',
			'security.vpnOffDetail' => 'သင့်ဝန်ဆောင်မှုပေးသူက ဆိုက်တိုင်းကို မြင်သည်',
			'security.toFix' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'ပြင်စရာ ${n} ခု', ), 
			'security.upnpOpened' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'စက်များ ဖွင့်ထားသော ပေါက် ${n} ခု', ), 
			'security.portsChecked' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'ပေါက် ${n} ခု စစ်ပြီး', ), 
			'security.notMine' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'စက် ${n} ခု သင့်ဟာ မဟုတ်', ), 
			'security.confirm' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'အတည်ပြုရန် စက် ${n} ခု', ), 
			'providers.tab' => 'အင်တာနက်',
			'providers.unavailable' => 'ဝန်ဆောင်မှုပေးသူစာရင်းသို့ မရောက်နိုင်ပါ။ ချိတ်ဆက်မှုကို စစ်ပါ။',
			'providers.cached' => 'VPN မပါဘဲ နောက်ဆုံးစစ်ဆေးမှုအရ',
			'providers.notEnough' => 'အဆင့်သတ်မှတ်ချက် မလုံလောက်သေးပါ',
			'providers.yourRating' => 'ဤလ သင့်အဆင့်သတ်မှတ်ချက်',
			'providers.yourSpeed' => 'သင့်အမြန်နှုန်း',
			'providers.runTest' => 'အမြန်နှုန်း စမ်းရန်',
			'providers.aboutAverage' => 'ဤနေရာတွင် ပျမ်းမျှခန့်',
			'providers.aboveAverage' => ({required Object pct}) => 'ဒေသပျမ်းမျှထက် ${pct}% ပိုမြင့်',
			'providers.belowAverage' => ({required Object pct}) => 'ဒေသပျမ်းမျှထက် ${pct}% ပိုနိမ့်',
			'providers.call' => 'ဖုန်းခေါ်ရန်',
			'providers.website' => 'ဝဘ်ဆိုက်',
			'providers.outages' => 'ပြတ်တောက်မှုများ',
			'providers.rate' => 'အဆင့်သတ်မှတ်ရန်',
			'providers.changeRating' => 'အဆင့် ပြောင်းရန်',
			'providers.compare' => 'နှိုင်းယှဉ်ရန်',
			'providers.rateTitle' => ({required Object name}) => '${name} ကို အဆင့်သတ်မှတ်ရန်',
			'providers.oncePerMonth' => 'တစ်လ တစ်ကြိမ်',
			'providers.tapStars' => 'ကြယ်များကို နှိပ်ပါ',
			'providers.verified' => ({required Object mbps}) => 'သင့်အမြန်နှုန်းစမ်းသပ်မှုဖြင့် အတည်ပြု: ${mbps} Mbps',
			'providers.busy' => 'ဤနေရာမှ အဆင့်သတ်မှတ်ချက် များလွန်းသည်။ နောက်မှ စမ်းပါ။',
			'providers.failed' => 'တင်၍ မရပါ။ ထပ်စမ်းပါ။',
			'providers.post' => 'အဆင့်သတ်မှတ်ချက် တင်ရန်',
			'providers.nearTitle' => 'အနီးရှိ ဝန်ဆောင်မှုပေးသူများ',
			'providers.slower' => ({required Object pct}) => 'သင့်ဒေါင်းလုဒ်သည် ဤနေရာရှိ သင့်ဝန်ဆောင်မှုပေးသူ ပျမ်းမျှထက် ${pct}% နိမ့်သည်',
			'providers.inPlace' => ({required Object place}) => '${place} ရှိ အိမ်သုံးအင်တာနက်',
			'providers.byRating' => 'အဆင့်',
			'providers.bySpeed' => 'အမြန်နှုန်း',
			'providers.footnote' => 'အမြန်နှုန်းများသည် G VPN စမ်းသပ်မှုများ၏ ပျမ်းမျှ',
			'providers.noneNearby' => 'အနီးတွင် အဆင့်သတ်မှတ်ချက် မရှိသေးပါ။ ပထမဆုံးဖြစ်ပါ။',
			'providers.you' => 'သင်',
			'providers.topRated' => 'အဆင့်အမြင့်ဆုံး',
			'providers.starsOf' => ({required Object n}) => '5 အနက် ${n}',
			'providers.tags.fast' => 'မြန်',
			'providers.tags.reliable' => 'ယုံကြည်ရ',
			'providers.tags.support' => 'ကောင်းသော ပံ့ပိုးမှု',
			'providers.tags.price' => 'သင့်တင့်သောဈေး',
			'providers.tags.slowEvenings' => 'ညနေ နှေး',
			'providers.tags.drops' => 'မကြာခဏ ပြတ်',
			'providers.tags.poorSupport' => 'ပံ့ပိုးမှု ညံ့',
			'providers.tags.pricey' => 'ဈေးကြီး',
			'providers.words.bad' => 'ဆိုး',
			'providers.words.poor' => 'ညံ့',
			'providers.words.okay' => 'အဆင်ပြေ',
			'providers.words.good' => 'ကောင်း',
			'providers.words.great' => 'အလွန်ကောင်း',
			'providers.ratings' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'အဆင့်သတ်မှတ်ချက် ${n} ခု', ), 
			'alerts.channel' => 'သတိပေးချက်များ',
			'alerts.title' => 'သတိပေးချက်များ',
			'alerts.markAllRead' => 'အားလုံး ဖတ်ပြီးအဖြစ် မှတ်ရန်',
			'alerts.clearAll' => 'အားလုံး ရှင်းရန်',
			'alerts.thisNetwork' => 'ဤကွန်ရက်',
			'alerts.openWifiTitle' => ({required Object name}) => 'ဖွင့်ထားသော Wi-Fi သို့ ဝင်ခဲ့သည်: ${name}',
			'alerts.openWifiBody' => 'အနီးရှိ မည်သူမဆို ပို့သည့်အရာကို မြင်နိုင်သည်။ G VPN ကို ဖွင့်ပါ။',
			'alerts.reportTitle' => 'သင့်အပတ်စဉ် အစီရင်ခံစာ အဆင်သင့်',
			'alerts.reportBody' => ({required Object hours}) => 'ပြီးခဲ့သောအပတ် ${hours} နာရီ ကာကွယ်ခဲ့သည်',
			'alerts.blockedTitle' => ({required Object name}) => '${name} ကို ဤနေရာတွင် ပိတ်ထားသည်',
			'alerts.blockedBody' => 'VPN မှတဆင့် တုံ့ပြန်သည်',
			'alerts.kinds.newDevice' => 'ကျွန်ုပ် Wi-Fi ရှိ စက်အသစ်များ',
			'alerts.kinds.openWifi' => 'ဖွင့်ထားသော သို့မဟုတ် အားနည်းသော Wi-Fi',
			'alerts.kinds.blocked' => 'ပိတ်ထားသော အက်ပ်များ',
			'alerts.kinds.report' => 'အပတ်စဉ် အစီရင်ခံစာ',
			'alerts.kinds.breach' => 'ပေါက်ကြားမှုများ',
			'alerts.newDeviceTitle' => ({required num n, required Object network}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${network} တွင် စက်အသစ် ${n} ခု', ), 
			'alerts.settings' => 'သတိပေးချက် ဆက်တင်များ',
			'alerts.look' => 'ကြည့်ရန်',
			'alerts.read' => 'ဖတ်ပြီး',
			'alerts.open' => 'ဖွင့်ရန်',
			'alerts.check' => 'စစ်ရန်',
			'alerts.today' => 'ယနေ့',
			'alerts.thisWeek' => 'ဤအပတ်',
			'alerts.earlier' => 'အရင်က',
			'alerts.all' => 'အားလုံး',
			'alerts.quiet' => 'အားလုံး ငြိမ်သက်',
			'alerts.quietSub' => 'မကြာသေးမီက သင့်ကို မလိုအပ်ခဲ့ပါ',
			'alerts.breachTitle' => ({required Object name}) => 'ပေါက်ကြားမှုအသစ်: ${name}',
			'alerts.status.background' => 'နာရီအနည်းငယ်တိုင်း',
			'alerts.status.checked' => ({required Object time}) => 'နောက်ဆုံးစစ်ခဲ့သည် ${time}',
			'alerts.status.wifi' => 'သင်ဝင်သော ကွန်ရက်တိုင်း',
			'alerts.status.blocked' => 'ဝန်ဆောင်မှု အခြေအနေ လည်ပတ်သည့်အခါ',
			'alerts.status.report' => 'တနင်္လာနေ့တိုင်း',
			'report.title' => 'အပတ်စဉ် အစီရင်ခံစာ',
			'report.share' => 'ပုံအဖြစ် မျှဝေရန်',
			'report.shareText' => 'G VPN နှင့် ကျွန်ုပ်၏အပတ်',
			'report.safer' => 'ပိုလုံခြုံသော အပတ်',
			'report.moreProtected' => 'ပြီးခဲ့သောအပတ်ထက် ပိုကာကွယ်ခဲ့',
			'report.yourWeek' => 'သင့်အပတ်',
			'report.soFar' => ({required Object range}) => '${range}၊ ယခုထိ',
			'report.protected' => 'ကာကွယ်ထား',
			'report.data' => 'ဒေတာ',
			'report.security' => 'လုံခြုံရေး',
			'report.speed' => 'အကောင်းဆုံး အမြန်နှုန်း',
			'report.noScore' => 'မစစ်ရသေး',
			'report.noTest' => 'စမ်းသပ်မှု မရှိ',
			'report.bestDirect' => 'တိုက်ရိုက် စမ်းသပ်မှု',
			'report.moreThan' => ({required Object d}) => 'ပြီးခဲ့သောအပတ်ထက် ${d} ပိုများ',
			'report.lessThan' => ({required Object d}) => 'ပြီးခဲ့သောအပတ်ထက် ${d} ပိုနည်း',
			'report.protectedTime' => 'ကာကွယ်ချိန်',
			'report.mostUsed' => ({required Object name}) => 'အသုံးအများဆုံး: ${name}',
			'report.quiet' => 'ငြိမ်သက်သော အပတ်- သင့်ကို ဘာမှ မလိုအပ်ခဲ့',
			'report.newDevices' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'စက်အသစ် ${n} ခု ဝင်ခဲ့', ), 
			'report.openWifi' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'ဖွင့်ထားသော Wi-Fi ${n} ခုသို့ ဝင်ခဲ့', ), 
			'report.blocked' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'အက်ပ် ${n} ခု ပိတ်ခံရ', ), 
			'report.breaches' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'ကြီးမားသော ပေါက်ကြားမှုအသစ် ${n} ခု', ), 
			'breaches.title' => 'ဒေတာပေါက်ကြားမှုများ',
			'breaches.info' => 'Have I Been Pwned ၏ အများသုံးစာရင်းမှ နောက်ဆုံး ဒေတာပေါက်ကြားမှုများ။ သင့်အကြောင်း ဘာမှမပို့ပါ- စာရင်းသည် လူတိုင်းအတွက် တူညီသည်။\n\nပေါက်ကြားခံရသော ဆိုက်တွင် အကောင့်ရှိခဲ့ပါက ထိုစကားဝှက်နှင့် ပြန်သုံးခဲ့သည့်နေရာတိုင်းတွင် ပြောင်းပါ။',
			'breaches.unavailable' => 'ပေါက်ကြားမှုစာရင်း မဖွင့်နိုင်ပါ။ ချိတ်ဆက်မှုကို စစ်ပါ။',
			'breaches.biggest' => 'ဤလ အကြီးဆုံး',
			'breaches.newest' => 'အသစ်ဆုံး',
			'breaches.biggestSort' => 'အကြီးဆုံး',
			'breaches.withPasswords' => 'စကားဝှက်များ ပါဝင်',
			'breaches.passwordsMark' => 'စကားဝှက်များ',
			'breaches.one' => 'ပေါက်ကြားမှု',
			_ => null,
		} ?? switch (path) {
			'breaches.checkPassword' => 'စကားဝှက် စစ်ရန်',
			'breaches.verified' => 'အတည်ပြုပြီး',
			'breaches.hasPasswords' => 'စကားဝှက်များ ပါသည်',
			'breaches.accountsLabel' => 'အကောင့်များ',
			'breaches.happened' => 'ဖြစ်ပွားခဲ့',
			'breaches.published' => 'ထုတ်ပြန်ခဲ့',
			'breaches.website' => 'ဝဘ်ဆိုက်',
			'breaches.leaked' => 'ဘာပေါက်ကြားခဲ့သလဲ',
			'breaches.ifUsed' => 'သင်သုံးခဲ့ပါက',
			'breaches.stepPassword' => 'ထိုနေရာတွင် သုံးခဲ့သော စကားဝှက်ကို ပြောင်းပါ',
			'breaches.stepReuse' => 'တူညီသောစကားဝှက် သုံးခဲ့သည့်နေရာတိုင်းတွင် ပြောင်းပါ',
			'breaches.stepTwoStep' => 'ရနိုင်သည့်နေရာတွင် နှစ်ဆင့်ဝင်ရောက်မှု ဖွင့်ပါ',
			'breaches.stepScams' => 'လိမ်လည်ဖုန်းခေါ်ဆိုမှုနှင့် စာတိုများကို မျှော်လင့်ထားပါ',
			'breaches.accounts' => ({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'အကောင့် ${count} ခု', ), 
			'breaches.worldwide' => ({required Object n}) => 'ကမ္ဘာတစ်ဝှမ်း · ${n}',
			'breaches.noneHere' => 'လတ်တလောစာရင်းတွင် ဤနေရာမှ ပေါက်ကြားမှု မရှိပါ။',
			'breaches.bigMap' => 'မြေပုံကြီး',
			'breaches.showInList' => 'စာရင်းတွင် ပြရန်',
			'breaches.mapTitle' => 'ပေါက်ကြားမှု မြေပုံ',
			'breaches.zoomIn' => 'ချဲ့ရန်',
			'breaches.zoomOut' => 'ချုံ့ရန်',
			'breaches.wholeWorld' => 'ကမ္ဘာတစ်ခုလုံး',
			'breaches.count' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'ပေါက်ကြားမှု ${n} ခု', ), 
			'breaches.findCountry' => 'နိုင်ငံ ရှာရန်',
			'breaches.seeAll' => 'အားလုံးကြည့်ရန်',
			'breaches.search' => 'ပေါက်ကြားမှုများ ရှာရန်',
			'blocked.title' => 'ဘာတွေ ပိတ်ထားသလဲ',
			'blocked.info' => 'လူသိများသော ဆိုက်များကို ဤဖုန်းမှ VPN မပါဘဲ စမ်းပြီး ဤကွန်ရက်က မည်သည်တို့ကို မည်သို့ပိတ်ထားကြောင်း ပြသည်။\n\nလိပ်စာမှား- ကွန်ရက်၏ အမည်ရှာဖွေမှုက အဖြေမှားပေးသည်။\n\nဖြတ်ချ- ချိတ်ဆက်မှုစစချင်း ပြန်သတ်မှတ်ခံရသည်။\n\nတုံ့ပြန်မှုမရှိ- ဘာမှ ပြန်မလာပါ။\n\nပိတ်ဆို့စာမျက်နှာ- ဆိုက်အစား အခြားတစ်ခုက တုံ့ပြန်သည်။\n\nစမ်းသပ်မှုသည် ဆိုက်ကို မည်သည့်နေရာတွင် ပိတ်ထားကြောင်း ပြသည်၊ မည်သူပိတ်ကြောင်း မဟုတ်ပါ။ ဘာမှ မသိမ်း၊ မပို့ပါ။',
			'blocked.thisNetwork' => 'ဤကွန်ရက်',
			'blocked.country' => 'သင့်နိုင်ငံ',
			'blocked.question' => 'ဤနေရာတွင် ဘာတွေ ပိတ်ထားသလဲ။',
			'blocked.testingOn' => 'စမ်းသပ်နေသည်',
			'blocked.vpnOn' => 'VPN ဖွင့်ထား',
			'blocked.turnOff' => 'စမ်းရန် G VPN ကို ပိတ်ပါ',
			'blocked.test' => 'ဤကွန်ရက်ကို စမ်းရန်',
			'blocked.stop' => 'ရပ်ရန်',
			'blocked.sitesToTest' => ({required Object n}) => 'စမ်းမည့်ဆိုက်များ · ${n}',
			'blocked.ofSites' => ({required Object n}) => 'ဆိုက် ${n} ခုအနက်',
			'blocked.blockedCount' => ({required Object n}) => 'ပိတ်ထား ${n}',
			'blocked.openCount' => ({required Object n}) => 'ဖွင့်ရ ${n}',
			'blocked.noneBlocked' => ({required Object network}) => '${network} တွင် ဘာမှ မပိတ်ထားပါ',
			'blocked.openOf' => ({required Object total, required Object open}) => '${total} အနက် ${open} ဖွင့်ရ',
			'blocked.allWork' => 'အားလုံး G VPN ဖြင့် အလုပ်လုပ်သည်',
			'blocked.blockedHeading' => 'ပိတ်ထား',
			'blocked.byKind' => 'အမျိုးအစားအလိုက်',
			'blocked.worksVpn' => 'VPN ဖြင့် အလုပ်လုပ်သည်',
			'blocked.failsVpn' => 'VPN ဖြင့်လည်း ပိတ်ထား',
			'blocked.checkVpn' => 'G VPN ဖြင့် စစ်ရန်',
			'blocked.connect' => 'G VPN ချိတ်ရန်',
			'blocked.again' => 'ထပ်စမ်းရန်',
			'blocked.withoutVpn' => 'VPN မပါ',
			'blocked.throughVpn' => 'G VPN ဖြင့်',
			'blocked.notChecked' => 'မစစ်ရသေး',
			'blocked.opens' => 'ဖွင့်ရသည်',
			'blocked.stillBlocked' => 'ပိတ်ထား',
			'blocked.whatHappened' => 'ဘာဖြစ်ခဲ့သလဲ',
			'blocked.countryBlocked' => ({required Object country}) => '${country} တွင် ပိတ်ထားသော ဆိုက်များ',
			'blocked.countrySub' => 'နောက်ဆုံး ရက် ၃၀ အတွင်း စေတနာ့ဝန်ထမ်းများ၏ စမ်းသပ်မှုမှ တွေ့ရှိ',
			'blocked.countryNone' => 'နောက်ဆုံး ရက် ၃၀ အတွင်း ပိတ်ထားသော ဆိုက် အစီရင်ခံမှု မရှိပါ။',
			'blocked.countryUnavailable' => 'နိုင်ငံ၏ ရလဒ်များ မဖွင့်နိုင်ပါ။ ချိတ်ဆက်မှုကို စစ်ပါ။',
			'blocked.confirmed' => 'ပိတ်ထား',
			'blocked.oftenFails' => 'မကြာခဏ မအောင်မြင်',
			'blocked.kinds.social' => 'လူမှုကွန်ရက်',
			'blocked.kinds.messaging' => 'မက်ဆေ့ချ်',
			'blocked.kinds.news' => 'သတင်း',
			'blocked.kinds.video' => 'ဗီဒီယိုနှင့် ဂီတ',
			'blocked.kinds.privacy' => 'ကိုယ်ရေးလုံခြုံမှု ကိရိယာများ',
			'blocked.how.dns' => 'လိပ်စာမှား',
			'blocked.how.reset' => 'ဖြတ်ချ',
			'blocked.how.timeout' => 'တုံ့ပြန်မှုမရှိ',
			'blocked.how.page' => 'ပိတ်ဆို့စာမျက်နှာ',
			'blocked.how.open' => 'ဖွင့်ရ',
			'blocked.fail.noAnswer' => 'တုံ့ပြန်မှုမရှိ',
			'blocked.fail.refused' => 'ငြင်းဆို',
			'blocked.fail.cutOff' => ({required Object s}) => '${s} စက္ကန့်အပြီး ဖြတ်ချ',
			'blocked.fail.wrongCert' => 'လက်မှတ်မှား',
			'blocked.steps.lookup' => 'အမည်ရှာဖွေမှု',
			'blocked.steps.connect' => 'ချိတ်ဆက်',
			'blocked.steps.handshake' => 'လုံခြုံသော လက်ဆွဲနှုတ်ဆက်ခြင်း',
			'blocked.consent.title' => 'ပထမဆုံး စမ်းသပ်မှုမတိုင်မီ',
			'blocked.consent.body' => 'စမ်းသပ်မှုသည် ဆိုက်တိုင်းကို ဤဖုန်းမှ VPN မပါဘဲ ဘရောက်ဇာကဲ့သို့ ဖွင့်သည်။',
			'blocked.consent.noticeTitle' => 'သတိထားမိနိုင်သည်',
			'blocked.consent.notice' => 'သင့်ဝန်ဆောင်မှုပေးသူက ဤဆိုက်များ ဖွင့်နေသည်ကို မြင်သည်။ နိုင်ငံအချို့တွင် စမ်းသပ်ရန်ပင် ဝင်ရောက်ခြင်းက အာရုံစိုက်ခံရနိုင်သည်။ လုံခြုံသည်ဟု ခံစားရသည့်နေရာတွင်သာ စမ်းပါ။',
			'blocked.consent.ok' => 'နားလည်ပါပြီ၊ စမ်းရန်',
			'blocked.someBlocked' => ({required num n, required Object network}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: '${network} တွင် ဆိုက် ${n} ခု ပိတ်ထား', ), 
			'blocked.tests' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, other: 'စမ်းသပ်မှု ${n} ကြိမ်', ), 
			'onion.tab' => 'Onion',
			'onion.title' => 'Onion မုဒ်',
			'onion.poweredBy' => 'Tor ဖြင့် လည်ပတ်',
			'onion.connect' => 'Tor မှတဆင့် ချိတ်ဆက်ရန်',
			'onion.you' => 'သင်',
			'onion.web' => 'ဝဘ်',
			'onion.free' => 'အခမဲ့',
			'onion.noAccount' => 'အကောင့်မလို',
			'onion.slower' => 'ပိုနှေး',
			'onion.waysIn' => 'ဝင်ပေါက်များ',
			'onion.exitCountry' => 'ထွက်ပေါက်နိုင်ငံ',
			'onion.appsDirect' => 'တိုက်ရိုက်အက်ပ်များ',
			'onion.anyCountry' => 'မည်သည့်နိုင်ငံမဆို',
			'onion.anyCountrySub' => 'အမြန်ဆုံး၊ အလျှို့ဝှက်ဆုံး',
			'onion.searchCountries' => 'နိုင်ငံ ရှာရန်',
			'onion.connecting' => 'Tor သို့ ချိတ်ဆက်နေသည်',
			'onion.stepReach' => 'ကွန်ရက်သို့ ရောက်ရန်',
			'onion.stepRelays' => 'relay စာရင်း ရယူရန်',
			'onion.stepCircuit' => 'circuit တည်ဆောက်ရန်',
			'onion.via' => ({required Object way}) => '${way} မှတဆင့်',
			'onion.hops' => 'Tor မှတဆင့် ၃ ဆင့်',
			'onion.bridge' => 'တံတား',
			'onion.relay' => 'Relay',
			'onion.exitHop' => ({required Object country}) => 'ထွက်ပေါက်၊ ${country}',
			'onion.newIdentity' => 'အထောက်အထား အသစ်',
			'onion.newIdentityDone' => 'circuit အသစ်၊ ထွက်ပေါက်အသစ်',
			'onion.disconnect' => 'ချိတ်ဆက်မှုဖြုတ်ရန်',
			'onion.cancel' => 'မလုပ်တော့ပါ',
			'onion.recommended' => 'အကြံပြု',
			'onion.lastWorked' => ({required Object way}) => 'ဤကွန်ရက်တွင် နောက်ဆုံးအလုပ်လုပ်ခဲ့သည်: ${way}',
			'onion.ways.auto' => 'အလိုအလျောက်',
			'onion.ways.autoSub' => 'ဤကွန်ရက်တွင် အလုပ်လုပ်သည်ကို ရွေးသည်',
			'onion.ways.direct' => 'တိုက်ရိုက်',
			'onion.ways.directSub' => 'အမြန်ဆုံး၊ Tor မပိတ်ထားသည့်နေရာတွင်',
			'onion.ways.snowflake' => 'Snowflake',
			'onion.ways.snowflakeSub' => 'ဗီဒီယိုခေါ်ဆိုမှုနှင့် တူသည်',
			'onion.ways.obfs4' => 'obfs4',
			'onion.ways.obfs4Sub' => 'ကျပန်းဒေတာနှင့် တူသည်',
			'onion.ways.meek' => 'meek',
			'onion.ways.meekSub' => 'သာမန်ဝဘ်ဒေတာနှင့် တူသည်',
			'onion.ways.custom' => 'စိတ်ကြိုက်တံတားများ',
			'onion.ways.customSub' => 'သင်ရခဲ့သော တံတားလိုင်းများကို ကူးထည့်ပါ',
			'onion.ways.customCount' => ({required Object n}) => 'စိတ်ကြိုက် (${n})',
			'onion.ways.webtunnel' => 'WebTunnel',
			'onion.ways.webtunnelSub' => 'သာမန်ဝဘ်ဆိုက်နှင့် တူသည်',
			'onion.customHint' => 'တစ်ကြောင်းလျှင် တံတားလိုင်း တစ်ခု',
			'onion.save' => 'သိမ်းရန်',
			'onion.failed' => 'Tor ချိတ်ဆက်၍ မရပါ။ အခြားဝင်ပေါက် စမ်းပါ။',
			'onion.info' => 'Onion မုဒ်သည် သင့်ဒေတာကို Tor ကွန်ရက်၏ စေတနာ့ဝန်ထမ်း relay သုံးခုမှတဆင့် ပို့သည်။ မည်သည့် relay မျှ သင်မည်သူဖြစ်ကြောင်းနှင့် သင်ဘာဖွင့်ကြောင်း နှစ်ခုလုံးကို မသိပါ။\n\nVPN ထက် နှေးပြီး ဝဘ်နှင့် အက်ပ်ဒေတာကို သယ်ဆောင်သော်လည်း ခေါ်ဆိုမှုနှင့် ဂိမ်းများကို မသယ်ပါ၊ အမြဲ အခမဲ့ဖြစ်သည်။\n\nဝင်ပေါက်များ- Tor ပိတ်ထားသည့်နေရာတွင် တံတားက ချိတ်ဆက်မှုကို ဖုံးကွယ်ပေးသဖြင့် ဖြတ်ကျော်နိုင်သည်။ အလိုအလျောက်သည် နည်းလမ်းတိုင်းကို စမ်းပြီး ကွန်ရက်တိုင်းတွင် အလုပ်လုပ်ခဲ့သည်ကို မှတ်ထားသည်။',
			'onion.exit' => 'ထွက်ပေါက်',
			'onion.fallback' => 'အခမဲ့ဆာဗာများ ဤနေရာတွင် မချိတ်ဆက်နိုင်ပါ။ Onion သို့ ပြောင်းလိုက်သည်။',
			_ => null,
		};
	}
}
