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
class TranslationsAz extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsAz({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.az,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <az>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsAz _root = this; // ignore: unused_field

	@override 
	TranslationsAz $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsAz(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$common$az common = _Translations$common$az._(_root);
	@override late final _Translations$nav$az nav = _Translations$nav$az._(_root);
	@override late final _Translations$home$az home = _Translations$home$az._(_root);
	@override late final _Translations$servers$az servers = _Translations$servers$az._(_root);
	@override late final _Translations$pro$az pro = _Translations$pro$az._(_root);
	@override late final _Translations$rules$az rules = _Translations$rules$az._(_root);
	@override late final _Translations$apps$az apps = _Translations$apps$az._(_root);
	@override late final _Translations$location$az location = _Translations$location$az._(_root);
	@override late final _Translations$addServer$az addServer = _Translations$addServer$az._(_root);
	@override late final _Translations$button$az button = _Translations$button$az._(_root);
	@override late final _Translations$wol$az wol = _Translations$wol$az._(_root);
	@override late final _Translations$speed$az speed = _Translations$speed$az._(_root);
	@override late final _Translations$router$az router = _Translations$router$az._(_root);
	@override late final _Translations$network$az network = _Translations$network$az._(_root);
	@override late final _Translations$devices$az devices = _Translations$devices$az._(_root);
	@override late final _Translations$ping$az ping = _Translations$ping$az._(_root);
	@override late final _Translations$status$az status = _Translations$status$az._(_root);
	@override late final _Translations$tools$az tools = _Translations$tools$az._(_root);
	@override late final _Translations$trace$az trace = _Translations$trace$az._(_root);
	@override late final _Translations$ports$az ports = _Translations$ports$az._(_root);
	@override late final _Translations$wifi$az wifi = _Translations$wifi$az._(_root);
	@override late final _Translations$errors$az errors = _Translations$errors$az._(_root);
	@override late final _Translations$scan$az scan = _Translations$scan$az._(_root);
	@override late final _Translations$legal$az legal = _Translations$legal$az._(_root);
	@override late final _Translations$update$az update = _Translations$update$az._(_root);
	@override late final _Translations$details$az details = _Translations$details$az._(_root);
	@override late final _Translations$share$az share = _Translations$share$az._(_root);
	@override late final _Translations$add$az add = _Translations$add$az._(_root);
	@override late final _Translations$backup$az backup = _Translations$backup$az._(_root);
	@override late final _Translations$gs$az gs = _Translations$gs$az._(_root);
	@override late final _Translations$map$az map = _Translations$map$az._(_root);
	@override late final _Translations$stats$az stats = _Translations$stats$az._(_root);
	@override late final _Translations$recents$az recents = _Translations$recents$az._(_root);
	@override late final _Translations$presets$az presets = _Translations$presets$az._(_root);
	@override late final _Translations$shield$az shield = _Translations$shield$az._(_root);
	@override late final _Translations$checks$az checks = _Translations$checks$az._(_root);
	@override late final _Translations$toolSettings$az toolSettings = _Translations$toolSettings$az._(_root);
	@override late final _Translations$security$az security = _Translations$security$az._(_root);
	@override late final _Translations$providers$az providers = _Translations$providers$az._(_root);
	@override late final _Translations$alerts$az alerts = _Translations$alerts$az._(_root);
	@override late final _Translations$report$az report = _Translations$report$az._(_root);
	@override late final _Translations$breaches$az breaches = _Translations$breaches$az._(_root);
	@override late final _Translations$blocked$az blocked = _Translations$blocked$az._(_root);
	@override late final _Translations$onion$az onion = _Translations$onion$az._(_root);
}

// Path: common
class _Translations$common$az extends Translations$common$en {
	_Translations$common$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get gotIt => 'Aydındır';
	@override String get about => 'Haqqında';
	@override String get connect => 'Qoşul';
	@override String get connected => 'Qoşulub';
	@override String get retry => 'Yenidən cəhd et';
	@override String get ok => 'OK';
	@override String get remove => 'Sil';
	@override String get cancel => 'Ləğv et';
	@override String get continueLabel => 'Davam et';
	@override String get notNow => 'İndi yox';
	@override String get openSettings => 'Ayarları aç';
	@override String get close => 'Bağla';
	@override String get off => 'Söndürülüb';
	@override String get changesReconnect => 'Dəyişikliklər VPN-i yenidən qoşur';
}

// Path: nav
class _Translations$nav$az extends Translations$nav$en {
	_Translations$nav$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get vpn => 'VPN';
	@override String get servers => 'Serverlər';
	@override String get tools => 'Alətlər';
	@override String get rules => 'Qaydalar';
	@override String get pro => 'Pro';
}

// Path: home
class _Translations$home$az extends Translations$home$en {
	_Translations$home$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override late final _Translations$home$status$az status = _Translations$home$status$az._(_root);
	@override String resumesAt({required Object time}) => '${time} radələrində davam edir · indi davam etmək üçün toxunun';
	@override String get ipFailed => 'IP ünvanınızı yoxlamaq olmadı';
	@override String get ipChecking => 'IP ünvanınız yoxlanılır';
	@override String get themeSystem => 'Mövzu: telefona uyğun';
	@override String get themeLight => 'Mövzu: açıq';
	@override String get themeDark => 'Mövzu: tünd';
	@override String get free => 'Pulsuz';
	@override String get pickServer => 'Server seçin';
	@override late final _Translations$home$network$az network = _Translations$home$network$az._(_root);
	@override late final _Translations$home$card$az card = _Translations$home$card$az._(_root);
	@override late final _Translations$home$tiles$az tiles = _Translations$home$tiles$az._(_root);
	@override late final _Translations$home$fastest$az fastest = _Translations$home$fastest$az._(_root);
	@override late final _Translations$home$ip$az ip = _Translations$home$ip$az._(_root);
}

// Path: servers
class _Translations$servers$az extends Translations$servers$en {
	_Translations$servers$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get title => 'Serverlər';
	@override String get aboutServers => 'Serverlər haqqında';
	@override late final _Translations$servers$tabs$az tabs = _Translations$servers$tabs$az._(_root);
	@override late final _Translations$servers$sheet$az sheet = _Translations$servers$sheet$az._(_root);
	@override late final _Translations$servers$badges$az badges = _Translations$servers$badges$az._(_root);
	@override late final _Translations$servers$filters$az filters = _Translations$servers$filters$az._(_root);
	@override String get loadFailed => 'Siyahını yükləmək olmadı';
	@override String get noServers => 'Hazırda server yoxdur';
	@override String get best => 'İNDİ SİZİN ÜÇÜN ƏN YAXŞISI';
	@override String get topRanked => 'Hazırda ən yüksək sırada';
	@override String get addHeading => 'SERVER ƏLAVƏ ET';
	@override String get scanQr => 'QR skan et';
	@override String get importFile => 'Fayl idxal et';
	@override String get paste => 'Yapışdır';
	@override late final _Translations$servers$own$az own = _Translations$servers$own$az._(_root);
	@override String get configBroken => 'Konfiqurasiyaya baxmaq lazımdır';
	@override String get connectedBadge => 'QOŞULUB';
	@override String get scannedServer => 'Skan edilmiş server';
	@override String get scanFailedTitle => 'Skan etmək olmadı';
	@override String get scanFailedBody => 'Bu telefonda skaner mövcud deyil.';
	@override String get importFailedTitle => 'İdxal etmək olmadı';
	@override String get importFailedBody => 'Bu faylı oxumaq olmadı.';
	@override String get renameTitle => 'Serverin adını dəyiş';
	@override String get nameHint => 'Ad, məsələn Ev routeri';
	@override String get save => 'Saxla';
	@override String get rename => 'Adını dəyiş';
	@override String get disconnect => 'Ayrıl';
	@override String get more => 'Digər seçimlər';
	@override String get justNow => 'indicə';
	@override String minutesAgo({required Object n}) => '${n} dəq əvvəl';
	@override String hoursAgo({required Object n}) => '${n} saat əvvəl';
	@override String daysAgo({required Object n}) => '${n} gün əvvəl';
	@override String get neverUsed => 'Hələ istifadə olunmayıb';
	@override String lastUsed({required Object when}) => 'Son istifadə ${when}';
	@override String get disconnectFirst => 'Silmək üçün əvvəlcə ayrılın';
	@override String get removeConfirm => 'Bu server G VPN-dən silinsin? Ayarları bu telefondan silinir; serverin özü dəyişmir.';
	@override String get gTab => 'G Servers';
	@override String get search => 'Ölkə axtar';
	@override String get noMatch => 'Uyğun server yoxdur.';
	@override String bestPing({required Object ms}) => 'ən yaxşı ${ms} ms';
	@override String get bestTag => 'ƏN YAXŞI';
	@override String get ownHero => 'Öz serverlərimiz';
	@override String get ownHeroSub => 'Daha sürətli, məxfi, hər telefonun öz açarı';
	@override String count({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} server',
		other: '${n} server',
	);
	@override String showAll({required Object n}) => 'Hamısını göstər (${n})';
	@override String get showFewer => 'Daha az göstər';
	@override String get fastTab => 'Sürətli';
	@override String get fastestFree => 'Ən sürətli pulsuz';
	@override String get pickedForYou => 'Şəbəkəniz üçün seçildi';
	@override String get bestNow => 'İndi ən yaxşı';
	@override String seeAll({required Object n}) => 'Hamısına bax (${n})';
	@override String get statSpeed => 'Mbps';
	@override String get statPing => 'ms ping';
	@override String get statQuality => 'Keyfiyyət';
	@override String get proTag => 'PRO';
	@override String savedList({required Object ago}) => 'Saxlanmış siyahı · ${ago}';
}

// Path: pro
class _Translations$pro$az extends Translations$pro$en {
	_Translations$pro$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get owned => 'Sizdə Pro var';
	@override String get waitingPlay => 'Google Play gözlənilir';
	@override String startTrial({required Object days}) => '${days} günlük pulsuz sınaq';
	@override String get restore => 'Bərpa et';
	@override String save({required Object pct}) => '${pct}% QƏNAƏT';
	@override String get yearly => 'İllik';
	@override String get monthly => 'Aylıq';
	@override String get billedMonthly => 'aylıq ödənilir';
	@override String daysFree({required Object days}) => '${days} gün pulsuz';
	@override String perMonth({required Object price}) => 'ayda ${price}';
	@override String get title => 'G VPN Pro';
	@override String get renewGeneric => 'Abunəliklər ləğv edilənə qədər avtomatik yenilənir. İstənilən vaxt Google Play-də ləğv edin.';
	@override String renewTrial({required Object days, required Object price, required Object period}) => '${days} gün pulsuz, sonra hər ${period} ${price}. Ləğv edilənə qədər avtomatik yenilənir; ödəniş tutulmaması üçün sınaq bitməzdən ən azı bir gün əvvəl Google Play-də ləğv edin.';
	@override String renew({required Object price, required Object period}) => 'Hər ${period} ${price}. Ləğv edilənə qədər avtomatik yenilənir; istənilən vaxt Google Play-də ləğv edin.';
	@override String get year => 'il';
	@override String get month => 'ay';
	@override String get manage => 'Abunəliyi idarə et';
	@override late final _Translations$pro$free$az free = _Translations$pro$free$az._(_root);
	@override String get heroLine => 'Öz sürətli serverlərimiz və limitsiz yoxlamalar';
	@override String get start => 'Pro-ya keç';
	@override String get compareFree => 'PULSUZ';
	@override String get comparePro => 'PRO';
	@override String get rowFreeServers => 'Pulsuz serverlər';
	@override String get rowTools => 'Sürət testi, alətlər, Wi-Fi yoxlamaları';
	@override String get rowGServers => 'G Servers, qeydsiz';
	@override String get rowLinks => 'Keçid yoxlamaları';
	@override String linksFree({required Object n}) => 'ayda ${n}';
	@override String get unlimited => 'Limitsiz';
}

// Path: rules
class _Translations$rules$az extends Translations$rules$en {
	_Translations$rules$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get title => 'Qaydalar';
	@override late final _Translations$rules$info$az info = _Translations$rules$info$az._(_root);
	@override String get protection => 'Qoruma';
	@override String get shield => 'Qalxan';
	@override String get privateDns => 'VPN-siz Qalxan';
	@override String get privateDnsSub => 'Şəxsi DNS üçün dns.quad9.net kopyalayın';
	@override String get privateDnsCopied => 'dns.quad9.net kopyalandı';
	@override String get privateDnsHow => 'Ayarları açın, Şəxsi DNS axtarın, "Şəxsi DNS provayderinin host adı" seçin və yapışdırın.';
	@override String get stay => 'Qoşulu qalın';
	@override String get alwaysOn => 'Həmişə aktiv VPN';
	@override String get alwaysOnSub => 'G VPN dayanarsa Android onu yenidən başladır';
	@override String get battery => 'Batareya';
	@override String get batteryOk => 'Məhdudiyyətsiz';
	@override String get batteryRestricted => 'Məhdud: arxa planda dayana bilər';
	@override String get autoConnect => 'Avto qoşulma';
	@override String get autoOff => 'Söndürülüb';
	@override String get autoOffSub => 'Yalnız toxunduqda';
	@override String get autoOpen => 'İctimai Wi-Fi';
	@override String get autoOpenSub => 'Açıq, WEP və ya girişli şəbəkələr';
	@override String get autoAny => 'Hər Wi-Fi';
	@override String get autoAnySub => 'İstənilən Wi-Fi şəbəkəsi';
	@override String get apps => 'Tətbiqlər';
	@override String get appsDirect => 'Birbaşa tətbiqlər';
	@override String get appsNone => 'Bütün tətbiqlər VPN-dən istifadə edir';
	@override String appsSome({required Object n}) => '${n} tətbiq VPN-dən kənar';
	@override String get appearance => 'Görünüş';
	@override String get themePhone => 'Telefon';
	@override String get themeLight => 'Açıq';
	@override String get themeDark => 'Tünd';
	@override String get about => 'Haqqında';
}

// Path: apps
class _Translations$apps$az extends Translations$apps$en {
	_Translations$apps$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get title => 'Birbaşa tətbiqlər';
	@override String get sheetSubtitle => 'Seçilmiş tətbiqlər VPN-siz qoşulur. Qalan hər şey qorunur.';
	@override String get whyTitle => 'Tətbiqi niyə kənarda saxlamaq';
	@override String get whyBody => 'Banklar və ödəniş tətbiqləri çox vaxt VPN ünvanlarını bloklayır, ona görə ödənişlər VPN ilə alınmaya bilər. Bəzi yerli xidmətlər yalnız öz ölkənizdən işləyir.';
	@override String get favouritesBody => 'Tez-tez dəyişdiyiniz tətbiqləri ulduzlayın; onlar yuxarıda qalır.';
	@override String get whileConnected => 'Qoşulu olarkən';
	@override String get whileConnectedBody => 'Bu siyahını dəyişmək VPN-i bir anlıq yenidən qoşur.';
	@override String search({required Object n}) => '${n} tətbiqdə axtar';
	@override String get skipping => 'VPN-dən kənar';
	@override String get skippingNone => 'Heç biri. Bütün tətbiqlər VPN-dən keçir.';
	@override String protectAgain({required Object app}) => '${app} tətbiqini yenidən qoru';
	@override String get banking => 'Bank və ödənişlər';
	@override String bankingFound({required Object n}) => 'VPN-i bloklaya bilən ${n} tətbiq tapıldı';
	@override String get addAll => 'Hamısını əlavə et';
	@override String get favourites => 'Seçilmişlər';
	@override String get all => 'Bütün tətbiqlər';
	@override String found({required Object n}) => '${n} tapıldı';
	@override String get noMatch => 'Uyğun tətbiq yoxdur.';
	@override String showAll({required Object n}) => 'Hamısını göstər (${n})';
	@override String get skips => 'VPN-dən kənar';
	@override String get unstar => 'Seçilmişlərdən çıxar';
	@override String get star => 'Seçilmişlərə əlavə et';
}

// Path: location
class _Translations$location$az extends Translations$location$en {
	_Translations$location$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get title => 'Wi-Fi üçün məkana icazə verin';
	@override String get useHome => 'Wi-Fi adınızı Əsas ekranda göstərin';
	@override String get useScan => 'Yaxındakı şəbəkələri və kanalları yoxlayın';
	@override String get private => 'Bu telefonda qalır. Məkanınız heç vaxt toplanmır.';
	@override String get switchTitle => 'Məkanı aktiv edin';
	@override String get switchBody => 'Məkan söndürüləndə Android Wi-Fi adlarını gizlədir';
}

// Path: addServer
class _Translations$addServer$az extends Translations$addServer$en {
	_Translations$addServer$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get clipboardEmpty => 'Mübadilə buferi boşdur.';
	@override String get title => 'Serverinizi əlavə edin';
	@override String get body => 'Router, VPS və ya ev serverinizdən WireGuard konfiqurasiyasını yapışdırın.';
	@override String get nameHint => 'Ad, məsələn Ev routeri';
	@override String get paste => 'Yapışdır';
	@override String get save => 'Serveri saxla';
	@override String notWireguard({required Object error}) => 'Bu WireGuard konfiqurasiyası deyil: ${error}';
}

// Path: button
class _Translations$button$az extends Translations$button$en {
	_Translations$button$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get stop => 'Dayandır';
	@override String get connecting => 'Qoşulur';
	@override String get stopping => 'Dayanır';
	@override String get connect => 'Qoşul';
	@override String get disconnect => 'Ayrıl';
}

// Path: wol
class _Translations$wol$az extends Translations$wol$en {
	_Translations$wol$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get info => 'Ayarlarında Wake on LAN aktivdirsə, bu Wi-Fi-dakı kompüteri və ya NAS-ı yandırır. Telefonunuz eyni şəbəkədə olmalıdır; əvvəlcə VPN-i söndürün.';
	@override String get badMac => 'Bu MAC ünvanı deyil. Belə görünür: AA:BB:CC:DD:EE:FF.';
	@override String get sent => 'Oyatma siqnalı göndərildi. Cihaz bir dəqiqə ərzində açılmalıdır.';
	@override String get title => 'Wake on LAN';
	@override String get mac => 'MAC ünvanı';
	@override String failed({required Object error}) => 'Göndərmək olmadı: ${error}';
	@override String get computer => 'Kompüter';
	@override String get pick => 'Oyadılacaq cihazı seçin';
	@override String waking({required Object name}) => '${name} oyadılır';
	@override String get yours => 'CİHAZLARINIZ';
	@override String wakeNamed({required Object name}) => '${name} oyat';
	@override String get removeHint => 'Silmək üçün cihazı basılı saxlayın';
	@override String get add => 'CİHAZ ƏLAVƏ ET';
	@override String get name => 'Ad';
	@override String get saveWake => 'Saxla və oyat';
}

// Path: speed
class _Translations$speed$az extends Translations$speed$en {
	_Translations$speed$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get download => 'Endirmə';
	@override String get upload => 'Yükləmə';
	@override String get finding => 'Server axtarılır';
	@override String get throughVpn => 'VPN vasitəsilə';
	@override String get directNoVpn => 'Birbaşa, VPN-siz';
	@override String get title => 'Sürət testi';
	@override String get stop => 'Dayandır';
	@override String get start => 'Testi başlat';
	@override String get again => 'Yenidən test et';
	@override String get viaVpn => 'VPN ilə';
	@override String get direct => 'Birbaşa';
	@override String get mbps => 'Mbps';
	@override String get ping => 'PİNG';
	@override String get vsDirect => 'BİRBAŞA İLƏ';
	@override String get compare => 'Yaxındakı provayderlərlə müqayisə et';
	@override String get compareSub => 'Yalnız sürətləri paylaşır, IP-nizi heç vaxt';
	@override String get tierTv => 'Böyük televizorlar';
	@override String get tierLaptopLarge => 'Böyük noutbuklar';
	@override String get tierTablet => 'Planşet və noutbuklar';
	@override String get tierPhone => 'Telefonlar';
	@override String get tierSmallPhone => 'Kiçik telefonlar';
	@override String get tierCalls => 'Zənglər və audio';
	@override String get messagingOnly => 'Yalnız mesajlaşma';
	@override String get videoQuality => 'Video keyfiyyəti';
	@override String get preview => 'ÖNİZLƏMƏ';
	@override String get history => 'Tarixçə';
	@override String get clear => 'Təmizlə';
	@override String get viaVpnLower => 'VPN ilə';
	@override String get directLower => 'birbaşa';
	@override String get gradeA => 'Eyni anda bir neçə 4K yayım və video zəng';
	@override String get gradeB => 'HD yayım və axıcı video zənglər';
	@override String get gradeC => 'Bir HD yayım; sıx vaxtlarda zənglər kəsilə bilər';
	@override String get gradeD => 'Gəzinti və mesajlaşma; video çətinlik çəkir';
	@override String get yourCountry => 'ölkəniz';
	@override String get median => 'Orta endirmə, son 30 gün';
	@override String get fromUsers => 'Mbps · G VPN istifadəçilərinin testlərindən';
	@override String get costLittle => 'VPN az sürət itirir';
	@override String get costNoticeable => 'Birbaşadan nəzərəçarpacaq dərəcədə yavaş';
	@override String get costMuch => 'Çox yavaş. Başqa server sınayın';
	@override String get ofDirect => 'birbaşa sürətinizdən';
	@override String get none => 'yoxdur';
	@override String ms({required Object n}) => '${n} ms';
	@override String previewTier({required Object tier}) => 'ÖNİZLƏMƏ · ${tier}';
	@override String streamsUpTo({required Object tier, required Object who}) => '${tier} keyfiyyətinə qədər · ${who}';
	@override String today({required Object time}) => 'Bu gün, ${time}';
	@override String tests({required Object n}) => '${n} test';
	@override String gradeVpn({required Object label}) => 'VPN ilə ${label}';
	@override String gradeIsp({required Object label, required Object isp}) => '${isp} şəbəkəsində ${label}';
	@override String notEnough({required Object isp}) => '${isp} üçün hələ kifayət qədər test yoxdur';
	@override String get yourProvider => 'provayderiniz';
	@override String rankLine({required Object isp, required Object where, required Object rank, required Object of}) => '${where} ərazisində ${isp}: ${of} arasında ${rank}';
	@override String costLine({required Object note, required Object mbps}) => '${note} · birbaşa ${mbps} Mbps';
	@override String mbpsValue({required Object v}) => '${v} Mbps';
	@override String get gradeExcellent => 'Əla';
	@override String get gradeVeryGood => 'Çox yaxşı';
	@override String get gradeGood => 'Yaxşı';
	@override String get gradeFair => 'Orta';
	@override String get gradeSlow => 'Yavaş';
	@override String get gradeVerySlow => 'Çox yavaş';
}

// Path: router
class _Translations$router$az extends Translations$router$en {
	_Translations$router$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get info => 'UPnP vasitəsilə routerinizdən cihazların internetə özləri port aça bilib-bilmədiyini soruşur və açdıqlarını göstərir. Yalnız oxuyur, heç nəyi dəyişmir. UPnP-yə ehtiyac yoxdursa (bəzi oyun konsollarına lazımdır), routerdə söndürmək daha təhlükəsizdir.';
	@override String get title => 'Router yoxlaması';
	@override String get asking => 'Routerdən soruşulur';
	@override String get again => 'Yenidən yoxla';
	@override String get check => 'Routeri yoxla';
	@override String get off => 'UPnP söndürülüb';
	@override String get offBody => 'Cihazlar özləri port aça bilməz.';
	@override String get onBody => 'Hazırda onun vasitəsilə açıq port yoxdur.';
	@override String get checkEach => 'Hər birini tanıdığınızı yoxlayın.';
	@override String get cgnat => 'Provayderin paylaşılan ünvanı: internetdən əlçatan deyil.';
	@override String get noDescription => 'Təsvir yoxdur';
	@override String opened({required Object n}) => 'Cihazların açdığı ${n} port';
	@override String mapping({required Object proto, required Object host}) => '${proto} → ${host}';
	@override String get upnpOn => 'UPnP aktivdir';
	@override String get routerLabel => 'Router';
	@override String get internetAddress => 'İnternet ünvanı';
	@override String get openedBy => 'Cihazların açdığı';
}

// Path: network
class _Translations$network$az extends Translations$network$en {
	_Translations$network$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get title => 'Bu şəbəkə';
	@override String get wifi => 'Wi-Fi';
	@override String get mobile => 'Mobil internet';
	@override String get ethernet => 'Ethernet';
	@override String get offline => 'Oflayn';
	@override String get risky => 'Riskli şəbəkə. Burada VPN-ə qoşulun.';
	@override String get review => 'Etibar etməzdən əvvəl baxmağa dəyər.';
	@override String get covered => 'VPN ilə qorunur.';
	@override String get safe => 'Bu şəbəkə təhlükəsiz görünür.';
	@override String get mobileSentence => 'Mobil internet.';
	@override String get notConnected => 'Qoşulmayıb.';
	@override String get showName => 'Adı göstər';
	@override String get sitesSee => 'Saytlar görür';
	@override String get provider => 'Provayder';
	@override String get location => 'Məkan';
	@override String get couldNotCheck => 'Yoxlamaq olmadı';
	@override String get checking => 'Yoxlanılır';
	@override String get signal => 'Siqnal';
	@override String get linkSpeed => 'Bağlantı sürəti';
	@override String get gateway => 'Şlüz';
	@override String get none => 'Yoxdur';
	@override String get privateDns => 'Şəxsi DNS';
	@override String get automatic => 'Avtomatik';
	@override String get off => 'Söndürülüb';
	@override String get metered => 'Limitli';
	@override String get yes => 'Bəli';
	@override String get no => 'Xeyr';
	@override String readFailed({required Object error}) => 'Şəbəkəni oxumaq olmadı: ${error}';
}

// Path: devices
class _Translations$devices$az extends Translations$devices$en {
	_Translations$devices$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get info => 'Wi-Fi şəbəkənizin diapazonundakı hər ünvanı yoxlayır və cihazlardan özlərini tanıtmağı xahiş edir. İmtina edən cihaz da sayılır: imtina onun orada olduğunu sübut edir.\n\nAdlar: cihazların yaydığı məlumatlardan (Bonjour, UPnP, Windows adları) və routerinizdən.\n\nNaməlum cihazlar: Android aparat ünvanlarını tətbiqlərdən gizlədir, ona görə adı olmayan susqun cihazı tanımaq olmur. Onlar üçün routerin cihaz siyahısına baxın.\n\nYeni: bu şəbəkənin son yoxlamasında görünməyən cihaz.';
	@override String get needWifi => 'Əvvəlcə Wi-Fi şəbəkəsinə qoşulun.';
	@override String get title => 'Cihazlar';
	@override String get again => 'Yenidən yoxla';
	@override String get looking => 'Cihazlar axtarılır';
	@override String get all => 'Hamısı';
	@override String get phones => 'Telefonlar';
	@override String get tvs => 'Televizorlar';
	@override String get computers => 'Kompüterlər';
	@override String get other => 'Digər';
	@override String get thisPhone => 'Bu telefon';
	@override String get router => 'Router';
	@override String get unknown => 'Naməlum cihaz';
	@override String get address => 'Ünvan';
	@override String get answersIn => 'Cavab müddəti';
	@override String get type => 'Növ';
	@override String get newBadge => 'YENİ';
	@override String scanning({required Object n}) => '254-dən ${n} yoxlanılır';
	@override String newSince({required Object n}) => 'Son yoxlamadan bəri ${n} yeni';
	@override String ms({required Object n}) => '${n} ms';
	@override String get cameras => 'Kameralar';
	@override String get device => 'Cihaz';
	@override String get online => 'Onlayn';
	@override String get model => 'Model';
	@override String get announced => 'Özünü belə tanıdır';
	@override String get services => 'AÇIQ XİDMƏTLƏR';
	@override String get checkingServices => 'Xidmətlər yoxlanılır';
	@override String get noServices => 'Ümumi xidmətlərdən heç biri cavab vermir';
	@override String get rename => 'Adını dəyiş';
	@override String get save => 'Saxla';
	@override late final _Translations$devices$kinds$az kinds = _Translations$devices$kinds$az._(_root);
	@override String get details => 'Şəbəkə təfərrüatları';
	@override String get listView => 'Siyahı';
	@override String get meshView => 'Şəbəkə xəritəsi';
	@override String get offlineHeading => 'Oflayn';
	@override String seen({required Object when}) => 'Görünüb ${when}';
	@override String agoMinutes({required Object n}) => '${n} dəq əvvəl';
	@override String agoHours({required Object n}) => '${n} saat əvvəl';
	@override String agoDays({required Object n}) => '${n} gün əvvəl';
	@override String get throughVpn => 'VPN vasitəsilə';
	@override String get closer => 'Yaxın = daha tez cavab verir';
	@override String get yours => 'Bu sizindir?';
	@override String get mine => 'Mənimdir';
	@override String get notMine => 'Mənim deyil';
	@override String get whatIsIt => 'Bu nədir?';
	@override String ourGuess({required Object kind}) => 'Təxminimiz: ${kind}';
	@override String get groupPersonal => 'Telefonlar və kompüterlər';
	@override String get groupHome => 'Ev və media';
	@override String get groupNetwork => 'Şəbəkə və ağıllı ev';
	@override String onlineCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} onlayn',
		other: '${n} onlayn',
	);
	@override String offlineCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} oflayn',
		other: '${n} oflayn',
	);
	@override String toConfirm({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} təsdiq gözləyir',
		other: '${n} təsdiq gözləyir',
	);
}

// Path: ping
class _Translations$ping$az extends Translations$ping$en {
	_Translations$ping$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get askTitle => 'Hosta ping göndər';
	@override String get askHint => 'example.com və ya 192.168.1.10';
	@override String get title => 'Ping';
	@override String get router => 'Router';
	@override String get pause => 'Fasilə';
	@override String get start => 'Başla';
	@override String get host => 'Host';
	@override String get live => 'Canlı';
	@override String get ago => '60 san əvvəl';
	@override String get min => 'MİN';
	@override String get avg => 'ORTA';
	@override String get jitter => 'JİTTER';
	@override String get loss => 'İTKİ';
	@override String get goodFor => 'Bunun üçün kifayətdir';
	@override String get calls => 'Video zənglər';
	@override String get games => 'Onlayn oyunlar';
	@override String get streaming => 'Yayım';
	@override String get great => 'Əla';
	@override String get okay => 'Normal';
	@override String get poor => 'Zəif';
	@override String get lost => 'itdi';
	@override String get now => 'indi';
}

// Path: status
class _Translations$status$az extends Translations$status$en {
	_Translations$status$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get info => 'Hər xidmətə üç dəfə qoşulur və ən sürətli cavabı göstərir.\n\nBurada bloklanıb: birbaşa cavab verməyən, amma VPN ilə işləyən xidmət şəbəkəniz və ya ölkəniz tərəfindən bloklanıb.\n\nTarixçə: bu telefondan son 24 saatın yoxlamaları, yalnız bu telefonda saxlanılır.';
	@override String get title => 'Xidmət vəziyyəti';
	@override String get checking => 'Yoxlanılır';
	@override String get again => 'Yenidən yoxla';
	@override String get viaVpn => 'VPN ilə yoxlanıldı';
	@override String get direct => 'Birbaşa yoxlanıldı';
	@override String get favourites => 'Seçilmişlər';
	@override String get edit => 'Redaktə et';
	@override String get last24 => 'Son 24 saat';
	@override String get ago => '24 saat əvvəl';
	@override String get all => 'Bütün xidmətlər';
	@override String get pickFour => 'Dördə qədər seçin';
	@override String get outage => 'VPN ilə də: çox güman ki, nasazlıq';
	@override String get blocked => 'Bu şəbəkədə bloklana bilər';
	@override String get connect => 'Qoşul';
	@override String get blockedShort => 'Bloklanıb';
	@override String get now => 'indi';
	@override String checks({required Object n}) => '${n} yoxlama';
	@override String andMore({required Object first, required Object n}) => '${first} və daha ${n}';
	@override String notReachable({required Object who}) => '${who} əlçatan deyil';
}

// Path: tools
class _Translations$tools$az extends Translations$tools$en {
	_Translations$tools$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get wifi => 'Wi-Fi';
	@override String get mobile => 'Mobil internet';
	@override String get ethernet => 'Ethernet';
	@override String get checking => 'Yoxlanılır';
	@override String get offline => 'Oflayn';
	@override String get title => 'Alətlər';
	@override String get networkDesc => 'Təhlükəsizlik yoxlaması, saytların gördüyü, siqnal, router və DNS.';
	@override String get internet => 'İnternet';
	@override String get speed => 'Sürət testi';
	@override String get speedDesc => 'Endirmə, yükləmə və video keyfiyyəti';
	@override String get ping => 'Ping';
	@override String get pingDesc => 'Canlı cavab müddəti və jitter';
	@override String get status => 'Xidmət vəziyyəti';
	@override String get statusDesc => 'Tətbiq burada əlçatandır, yoxsa bloklanıb?';
	@override String get trace => 'Traceroute';
	@override String get traceDesc => 'Sayta gedən yolda hər dayanacaq';
	@override String get security => 'Bu şəbəkə';
	@override String get devices => 'Bu şəbəkədəki cihazlar';
	@override String get devicesDesc => 'Wi-Fi-nizdə kim var';
	@override String get router => 'Router yoxlaması';
	@override String get routerDesc => 'Cihazlarınızın açdığı portlar';
	@override String get ports => 'Açıq portlar';
	@override String get portsDesc => 'Cihaz və ya serverdə riskli portlar';
	@override String get utilities => 'Köməkçi alətlər';
	@override String get wifiScanner => 'Wi-Fi skaneri';
	@override String get wifiDesc => 'Ətrafdakı şəbəkələr və ən boş kanal';
	@override String get wol => 'Wake on LAN';
	@override String get wolDesc => 'Bu şəbəkədəki kompüteri yandırın';
	@override String get passwordCheck => 'Parol yoxlaması';
	@override String get passwordCheckDesc => 'Sızdırılıbmı?';
	@override String get linkCheck => 'Keçid yoxlaması';
	@override String get linkCheckDesc => 'Açmaq təhlükəsizdirmi?';
	@override String get breaches => 'Məlumat sızmaları';
	@override String get breachesDesc => 'Son vaxtlar nə sızıb';
	@override String get blocked => 'Nə bloklanıb';
	@override String get blockedDesc => 'Bu şəbəkədə bloklanmış saytlar';
	@override String get helpTitle => 'Kiməsə qoşulmağa kömək edin';
	@override String get helpDesc => 'Bloklanmış ölkələrdəki insanlarla bir az trafik paylaşın';
	@override String get helpInfo => 'Telefonunuz Tor şəbəkəsi üçün könüllü körpü olan Snowflake-ə çevrilir. Tor-un bloklandığı ölkələrdəki insanlar azad internetə onun vasitəsilə qoşulur. Onlar trafikinizi və ya kontaktlarınızı görə bilməz, siz də onların nə açdığını görmürsünüz. Defolt olaraq yalnız limitsiz Wi-Fi-da və şarj olunarkən işləyir, aylıq limitinizdə dayanır. Kömək edilənlər telefonunuz vasitəsilə qoşulan insanları sayır; onlar haqqında başqa heç nə saxlanmır.';
	@override String get helpOnNow => 'İndi kömək edir';
	@override String get helpWaitingWifi => 'Wi-Fi gözlənilir';
	@override String get helpWaitingCharging => 'Şarj gözlənilir';
	@override String get helpLimitReached => 'Aylıq limitə çatıldı';
	@override String get helpStarting => 'Başlayır';
	@override String get helpedToday => 'Bu gün kömək';
	@override String get helpThisMonth => 'Bu ay';
	@override String get helpShared => 'Paylaşılıb';
	@override String get helpWifiOnly => 'Yalnız Wi-Fi-da';
	@override String get helpChargingOnly => 'Yalnız şarj olunarkən';
	@override String get helpDataLimit => 'Trafik limiti';
	@override String get helpNoLimit => 'Limitsiz';
}

// Path: trace
class _Translations$trace$az extends Translations$trace$en {
	_Translations$trace$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get info => 'Hər dayanacaq trafikinizin sayta gedərkən keçdiyi bir routerdir.\n\nSusqun dayanacaqlar: bir çox router bu sorğulara heç cavab vermir. Bu normaldır, nasazlıq deyil.\n\nVPN aktivdirsə: yol tunelin içindən başlayır, ona görə şəbəkəniz və provayderiniz gizlənir.\n\nNecə: tətbiqlər bu paketləri birbaşa göndərə bilmədiyindən Android-in öz ping alətindən dayanacaq limiti ilə istifadə edir.';
	@override String get title => 'Traceroute';
	@override String get stop => 'Dayandır';
	@override String get trace => 'İzlə';
	@override String get again => 'Yenidən izlə';
	@override String get destination => 'Təyinat';
	@override String get hops => 'DAYANACAQLAR';
	@override String get answered => 'CAVAB VERDİ';
	@override String get total => 'CƏMİ';
	@override String get thisPhone => 'Bu telefon';
	@override String get silentOne => '1 susqun dayanacaq';
	@override String get yourRouter => 'Routeriniz';
	@override String ms({required Object n}) => '${n} ms';
	@override String silentMany({required Object n}) => '${n} susqun dayanacaq';
	@override String hop({required Object n}) => 'Dayanacaq ${n}';
	@override String slowest({required Object ms, required Object hop}) => 'Gecikmənin çoxu, ${ms} ms, ${hop}-cü dayanacaqda əlavə olunur: adətən ölkələr arasındakı uzun kabel və ya sıx xətt.';
	@override String get popular => 'POPULYAR';
	@override String get recent => 'SON';
	@override String get clearRecent => 'Sonuncuları təmizlə';
	@override String hopsCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} dayanacaq',
		other: '${n} dayanacaq',
	);
}

// Path: ports
class _Translations$ports$az extends Translations$ports$en {
	_Translations$ports$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get ftpNote => 'Parolları şifrələmədən göndərir.';
	@override String get sshNote => 'Uzaqdan giriş. Siz quraşdırmısınızsa normaldır.';
	@override String get telnetNote => 'Şifrəsiz uzaqdan giriş; botnetlərin sevimlisi.';
	@override String get dnsNote => 'Routerdə normaldır.';
	@override String get web => 'Veb (HTTP)';
	@override String get webNote => 'Adətən routerin idarəetmə səhifəsi.';
	@override String get webTls => 'Veb (HTTPS)';
	@override String get smb => 'Windows fayl paylaşımı';
	@override String get smbNote => 'Heç vaxt internetə açıq olmamalıdır.';
	@override String get rtsp => 'RTSP kamera yayımı';
	@override String get rtspNote => 'Burada kamera yayım edə bilər.';
	@override String get upnpNote => 'Cihazlara router portlarını özləri açmağa imkan verir.';
	@override String get rdp => 'Uzaq iş masası';
	@override String get rdpNote => 'Geniş yayılmış müdaxilə yolu.';
	@override String get vncNote => 'Ekran paylaşımı, çox vaxt parolsuz.';
	@override String get tr069Note => 'Provayderin uzaqdan idarəetməsi.';
	@override String get webAlt => 'Veb (alt)';
	@override String get webAltTls => 'Veb (alt HTTPS)';
	@override String get title => 'Açıq portlar';
	@override String get check => 'Portları yoxla';
	@override String get address => 'Cihaz və ya server ünvanı';
	@override String get risky => 'RİSKLİ';
	@override String get review => 'BAXIN';
	@override String get normal => 'NORMAL';
	@override String info({required Object n}) => 'Ev routerləri və cihazlarında önəmli olan ${n} portu yoxlayır və hər açıq portu izah edir.\n\nYalnız sizə məxsus və ya idarə etdiyiniz cihaz və serverləri yoxlayın.';
	@override String checking({required Object n}) => '${n} port yoxlanılır';
	@override String yourRouter({required Object ip}) => 'Routeriniz ${ip}';
	@override String noneOpen({required Object host}) => '${host} üzərində ümumi port açıq deyil.';
	@override String summary({required Object open, required Object n}) => '${n} yoxlanılandan ${open} açıq';
	@override String riskyCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} riskli',
		other: '${n} riskli',
	);
	@override String get noneRisky => 'Riskli heç nə yoxdur';
}

// Path: wifi
class _Translations$wifi$az extends Translations$wifi$en {
	_Translations$wifi$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get title => 'Wi-Fi skaneri';
	@override String get allow => 'Wi-Fi yoxlamasına icazə ver';
	@override String get needsPermission => 'Məkan icazəsi tələb olunur.';
	@override String get scanning => 'Yoxlanılır';
	@override String get again => 'Yenidən yoxla';
	@override String get failed => 'Yoxlama alınmadı';
	@override String get none => 'Şəbəkə tapılmadı. Məkan xidmətləri söndürülmüş ola bilər.';
	@override String get hidden => 'Gizli şəbəkə';
	@override String nearby({required Object n}) => 'Yaxında ${n} şəbəkə';
	@override String get permissionInfo => 'Android yaxındakı Wi-Fi şəbəkələrini yalnız məkan icazəsi olan tətbiqlərə göstərir. G VPN ondan yalnız bu telefonda şəbəkələri siyahılamaq üçün istifadə edir.';
	@override String get info => 'Telefonun son yoxlamasındakı şəbəkələri göstərir. Android dəqiqədə yalnız bir neçə yoxlamaya icazə verir, ona görə tez təkrar yoxlama eyni siyahını göstərə bilər. Tövsiyə olunan kanal üst-üstə düşməyən 1, 6 və 11 kanallarından ən boşudur.';
	@override String get airMap => 'Efir xəritəsi';
	@override String get channels => 'Kanallar';
	@override String get list => 'Siyahı';
	@override String get secure => 'Qorunur';
	@override String get weakLabel => 'Zəif';
	@override String get openLabel => 'Açıq';
	@override String get sizeIsWidth => 'Ölçü = kanal eni';
	@override String get strongest => 'ƏN GÜCLÜ';
	@override String get openNearby => 'YAXINDA AÇIQ';
	@override String get onYourChannel => 'KANALINIZDA';
	@override String get noneNearby => 'Yoxdur';
	@override String get verdictOpen => 'Yaxında olan hər kəs göndəriləni oxuya bilər';
	@override String get verdictWep => 'Köhnə qoruma, asan qırılır';
	@override String get verdictWpa => 'Köhnə qoruma';
	@override String get verdictWps => 'WPS aktivdir: daxil olmaq daha asandır';
	@override String get verdictGood => 'Yaxşı qorunur';
	@override String get maker => 'İstehsalçı';
	@override String get address => 'Aparat ünvanı';
	@override String get privateAddress => 'Məxfilik üçün router tərəfindən uydurulub';
	@override String get you => 'Siz';
	@override String onClear({required Object name}) => '${name} boş kanaldadır';
	@override String move({required Object name, required Object n}) => '${name} şəbəkəsini ${n} kanalına keçirin';
	@override String get clear => 'Boş';
	@override String get busy => 'Məşğul';
	@override String get crowded => 'Sıx';
	@override String get allBands => 'Bütün diapazonlar';
	@override String get openOnly => 'Yalnız açıq';
	@override String count({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} şəbəkə',
		other: '${n} şəbəkə',
	);
}

// Path: errors
class _Translations$errors$az extends Translations$errors$en {
	_Translations$errors$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get notAuthorized => 'VPN icazəsi verilmədi.';
	@override String get turnedOff => 'VPN sistem və ya başqa tətbiq tərəfindən söndürüldü.';
	@override String get busy => 'İcazə sorğusu artıq açıqdır.';
	@override String get cancelled => 'Qoşulma ləğv edildi.';
	@override String badConfig({required Object error}) => 'Bu server konfiqurasiyası etibarsızdır: ${error}';
	@override String get timeout => 'Server cavab vermədi.';
	@override String get refused => 'Server qoşulmanı rədd etdi.';
	@override String failed({required Object error}) => 'Qoşulmaq olmadı: ${error}';
	@override String get tryAnother => 'İcma serverləri gəlib-gedir; başqasını sınayın.';
	@override String get downloadFailed => 'Bu serverin ayarlarını endirmək olmadı. Bağlantınızı yoxlayın və ya başqa server seçin.';
}

// Path: scan
class _Translations$scan$az extends Translations$scan$en {
	_Translations$scan$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get mobile => 'Mobil internet';
	@override String get ping => 'PİNG';
	@override String get noReply => 'Cavab yoxdur';
	@override String get dns => 'DNS';
	@override String get dnsQuad9 => 'Quad9, tunel';
	@override String get dnsTunnel => 'Tunelin içində';
	@override String get privateDns => 'Şəxsi DNS';
	@override String get dnsIsp => 'Provayder: görünür';
	@override String get network => 'ŞƏBƏKƏ';
	@override String get offline => 'Oflayn';
	@override String get open => 'Açıq, parolsuz';
	@override String get wep => 'WEP, sındırılıb';
	@override String get owe => 'Açıq, şifrəli';
	@override String get enterprise => 'Korporativ';
	@override String get unknown => 'Naməlum';
	@override String get wifi => 'WI-FI';
	@override String get signIn => 'Giriş səhifəsi';
	@override String ms({required Object n}) => '${n} ms';
	@override String covered({required Object what}) => '${what}, qorunur';
}

// Path: legal
class _Translations$legal$az extends Translations$legal$en {
	_Translations$legal$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get privacy => 'Məxfilik siyasəti';
	@override String get terms => 'İstifadə şərtləri';
	@override String get licences => 'Açıq mənbə lisenziyaları';
}

// Path: update
class _Translations$update$az extends Translations$update$en {
	_Translations$update$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get ready => 'Yeniləmə hazırdır';
	@override String get restart => 'Yenidən başlat';
}

// Path: details
class _Translations$details$az extends Translations$details$en {
	_Translations$details$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get share => 'Paylaş';
	@override String connectedFor({required Object n}) => 'QOŞULUB · ${n} DƏQ';
	@override String get notConnected => 'QOŞULMAYIB';
	@override String get downloaded => 'ENDİRİLİB';
	@override String get uploaded => 'YÜKLƏNİB';
	@override String get lastUsed => 'SON İSTİFADƏ';
	@override String get connection => 'Bağlantı';
	@override String get protocol => 'Protokol';
	@override String get address => 'Ünvanınız';
	@override String get dns => 'DNS';
	@override String get routes => 'Marşrutlar';
	@override String get allTraffic => 'Bütün trafik';
	@override String someRoutes({required Object n}) => '${n} şəbəkə';
	@override String get keepalive => 'Keepalive';
	@override String get serverKey => 'Server açarı';
	@override String get copy => 'Kopyala';
	@override String get copied => 'Kopyalandı';
	@override String get manage => 'İdarə et';
	@override String get export => 'Ehtiyat üçün ixrac et';
	@override String get exportSub => 'Bütün serverləriniz bir faylda';
}

// Path: share
class _Translations$share$az extends Translations$share$en {
	_Translations$share$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String title({required Object name}) => '${name} paylaş';
	@override String get sameKey => 'Bu, telefonun açarını paylaşır. Ona sahib olan hər kəs serverinizdən sizin adınızdan istifadə edə bilər və eyni anda yalnız bir cihaz qoşula bilər.';
	@override String get scanHint => 'Digər telefonda: G VPN, Serverlər, QR skan et. Saxlanmış şəkil də işləyir.';
	@override String get saveImage => 'Şəkli saxla';
	@override String get send => 'Göndər';
	@override String get appTitle => 'G VPN-i paylaş';
	@override String get appInfo => 'Google Play-ə çatmaq çətin olan yerlərdə tətbiqin özünü göndərin: Nearby Share və ya Bluetooth ilə telefondan telefona keçir, internet lazım deyil. Digər telefon bu mənbədən quraşdırmaya icazə istəyə bilər. Əks halda keçid göndərin və ya kodu skan etdirin.';
	@override String get appScanHint => 'Google Play-də açmaq üçün skan edin';
	@override String get appSendApp => 'Tətbiqi göndər';
	@override String appSendAppSub({required Object size}) => 'İnternet lazım deyil · ${size}';
	@override String get appDownload => 'Endirmə keçidi göndər';
	@override String get appDownloadSub => 'Google Play olmadan işləyir';
	@override String get appSendLink => 'Keçid göndər';
	@override String get appSendLinkSub => 'Google Play keçidi';
	@override String appMessage({required Object url}) => 'G VPN: pulsuz VPN və Onion rejimi. ${url}';
}

// Path: add
class _Translations$add$az extends Translations$add$en {
	_Translations$add$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get title => 'Server əlavə et';
	@override String get subtitle => 'İstənilən WireGuard serveri: router, VPS və ya ev serveri.';
	@override String get camera => 'Kamera ilə skan et';
	@override String get cameraSub => 'Başqa ekrandakı QR';
	@override String get image => 'Şəkildən';
	@override String get imageSub => 'Ekran görüntüsü və ya saxlanmış foto';
	@override String get noQr => 'Bu şəkildə QR kodu tapılmadı.';
	@override String get tip => 'QR-u WhatsApp və ya Telegram-da aldınız? Şəkildə Paylaş toxunun və G VPN seçin.';
}

// Path: backup
class _Translations$backup$az extends Translations$backup$en {
	_Translations$backup$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String restored({required Object n}) => '${n} server bərpa olundu';
	@override String get nothingNew => 'Bu serverlər artıq buradadır';
}

// Path: gs
class _Translations$gs$az extends Translations$gs$en {
	_Translations$gs$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get proRequired => 'G Servers G VPN Pro abunəçiləri üçündür.';
	@override String get off => 'G Servers hazırda söndürülüb.';
	@override String get network => 'G Servers-ə çatmaq olmadı. Bağlantınızı yoxlayın və yenidən cəhd edin.';
	@override String get active => 'AKTİV';
	@override String get servers => 'G Servers';
	@override String busy({required Object n}) => '${n}% məşğul';
	@override String get offline => 'Oflayn';
	@override String get devices => 'Cihazlarınız';
	@override String subtitle({required Object country}) => 'G Server · ${country} · WireGuard';
	@override String get busyLabel => 'MƏŞĞULLUQ';
	@override String get status => 'VƏZİYYƏT';
	@override String get online => 'Onlayn';
	@override String get onThisServer => 'Bu serverdə';
	@override String get thisPhone => 'Bu telefon';
	@override String get added => 'Əlavə olunub · açar burada yaradılıb';
	@override String get notAdded => 'Qoşulanda əlavə olunur';
	@override String get logs => 'Fəaliyyət qeydləri';
	@override String get noneKept => 'Saxlanmır';
	@override String get privacy => 'Server bu telefonu yalnız açıq açarına görə tanıyır. Ziyarət etdiyiniz saytların və göndərdiyiniz trafikin qeydini saxlamır.';
	@override String get stepPro1 => 'G VPN-i həmin Google hesabı ilə daxil olunmuş telefona quraşdırın.';
	@override String get stepPro2 => 'Pro bölməsini açın. Pro özü açılır, ya da Bərpa et toxunun.';
	@override String get step3 => 'Qoşul toxunun. Telefon açarını yaradır və G Servers-ə əlavə olunur. QR yox, kod yox.';
	@override String get stepFree1 => 'G VPN-i telefona quraşdırın.';
	@override String get stepFree2 => 'Pro bölməsini açın.';
	@override String get devicesIntroPro => 'Pro Google hesabınızla gəlir. Hər telefonun öz açarı var, ona görə bir-birini heç vaxt ayırmırlar.';
	@override String get devicesIntroFree => 'Hər telefonun öz açarı var, ona görə bir-birini heç vaxt ayırmırlar.';
	@override String get otherPhone => 'Başqa telefon';
	@override String lastConnected({required Object when}) => 'Son qoşulma ${when}';
	@override String get noDevices => 'Bir dəfə G Server-ə qoşulun, telefonlarınız burada görünəcək.';
	@override String get addTitle => 'Telefon əlavə et və ya yenidən quraşdır';
	@override String idle({required Object n}) => '${n} gün qoşulmayan telefon G Servers-dən avtomatik çıxarılır, ona görə köhnə və ya yenidən quraşdırılmış telefon yer tutmur.';
	@override String limitNote({required Object n}) => 'Plan üzrə ${n} telefona qədər.';
	@override String fullTitle({required Object n}) => 'Bütün ${n} yer doludur';
	@override String get fullBody => 'Artıq istifadə etmədiyiniz telefonu çıxarın, bu telefon dərhal qoşulacaq.';
	@override String get busyNow => 'Hazırda çox yeni telefon var. Bir azdan yenidən cəhd edin.';
	@override String get serverFull => 'Bu server doludur. Başqa G Server sınayın.';
	@override String get ping => 'PİNG';
	@override String get last24 => 'Məşğulluq, son 24 saat';
	@override String get noHistory => 'Server gün ərzində istifadə olunduqca qrafik dolur.';
	@override String chartLabel({required Object max}) => 'Son 24 saatda məşğulluq, ən çox ${max} faiz';
	@override String get hoursAgo => '24 saat əvvəl';
	@override String get now => 'İndi';
	@override String get included => 'Daxildir';
	@override String get perkServers => 'Sürətli, məxfi serverlər';
	@override String get perkServersSub => 'WireGuard, bizim tərəfimizdən, fəaliyyət qeydi olmadan';
	@override String get perkLinks => 'Limitsiz keçid yoxlamaları';
	@override String get perkLinksSub => 'Sizə göndərilən hər keçidi yoxlayın';
	@override String devicesOf({required Object used, required Object limit}) => 'Cihazlarınız · ${limit} yerdən ${used}';
	@override String get eachKey => 'Hər telefonun öz açarı var';
	@override String get connected => 'Qoşulub';
	@override String get bestNow => 'İNDİ SİZİN ÜÇÜN ƏN YAXŞISI';
	@override String get logsShort => 'QEYDLƏR';
	@override String get howConnects => 'Necə qoşulur';
	@override String get howConnectsInfo => 'Standart adi WireGuard-dır: ən sürətlisi.\n\nGizli bunun VPN olduğunu VPN-i bloklayan şəbəkələrdən gizlədir. Əvvəlcə məşhur sayta adi HTTPS kimi görünən Reality-ni, sonra izləri silinmiş WireGuard olan AmneziaWG-ni sınayır.\n\nAvto VPN-in geniş bloklandığı yerlərdə əvvəlcə Gizli, başqa yerlərdə Standart istifadə edir və Standart keçməsə özü Gizli rejimə keçir.';
	@override String get modeAuto => 'Avto';
	@override String get modeAutoSub => 'Burada ən yaxşı';
	@override String get modeStandard => 'Standart';
	@override String get modeStandardSub => 'Ən sürətli';
	@override String get modeStealth => 'Gizli';
	@override String get modeStealthSub => 'Bloklamaq çətindir';
	@override String stealthVia({required Object way}) => 'Gizli · ${way}';
}

// Path: map
class _Translations$map$az extends Translations$map$en {
	_Translations$map$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get open => 'Xəritəni aç';
	@override String get searchCountries => 'Ölkə axtar';
	@override String get noMatch => 'Uyğun ölkə yoxdur';
	@override String get locate => 'Məkanım';
	@override String get list => 'Siyahı';
	@override String get map => 'Xəritə';
	@override String freeServers({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} pulsuz server',
		other: '${n} pulsuz server',
	);
	@override late final _Translations$map$grade$az grade = _Translations$map$grade$az._(_root);
	@override String get switchTo => 'Keç';
	@override String freeServer({required Object n}) => 'Pulsuz server ${n}';
	@override String get best => 'ƏN YAXŞI';
	@override String gServers({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} G Server',
		other: '${n} G Server',
	);
}

// Path: stats
class _Translations$stats$az extends Translations$stats$en {
	_Translations$stats$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get thisWeek => 'Bu həftə';
	@override String get time => 'Vaxt';
	@override String get data => 'Trafik';
	@override String get protected => 'qorunub';
	@override String get throughVpn => 'VPN vasitəsilə';
	@override String get seeDetails => 'Təfərrüatlara bax';
	@override String get title => 'Statistika';
	@override String get week => 'Həftə';
	@override String get month => 'Ay';
	@override String get protectedLabel => 'QORUNUB';
	@override String get dataUsed => 'İSTİFADƏ OLUNAN TRAFİK';
	@override String get byServer => 'SERVERƏ GÖRƏ';
	@override String get onPhone => 'Yalnız bu telefonda saxlanılır';
	@override String get reset => 'Sıfırla';
	@override String get resetTitle => 'Statistika sıfırlansın?';
	@override String get resetBody => 'Bu telefondakı qorunma vaxtını və trafiki silir. Geri qaytarmaq olmaz.';
	@override String hm({required Object h, required Object m}) => '${h} saat ${m} dəq';
	@override String m({required Object m}) => '${m} dəq';
	@override String get empty => 'Saymağa başlamaq üçün qoşulun.';
}

// Path: recents
class _Translations$recents$az extends Translations$recents$en {
	_Translations$recents$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sonuncular';
	@override String get allServers => 'Bütün serverlər';
	@override String get free => 'Pulsuz server';
	@override String get yours => 'Serveriniz';
	@override String get gserver => 'G Server';
}

// Path: presets
class _Translations$presets$az extends Translations$presets$en {
	_Translations$presets$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get title => 'Hazır ayarlar';
	@override String get all => 'Hamısı';
	@override String get newPreset => 'Yeni hazır ayar';
	@override String get edit => 'Hazır ayarı redaktə et';
	@override String get name => 'Ad';
	@override String get namePlaceholder => 'Mənim ayarım';
	@override String get server => 'SERVER';
	@override String get fastestOption => 'Ən sürətli';
	@override String get countryOption => 'Ölkə';
	@override String get pickCountry => 'Ölkə seçin';
	@override String get skipMyCountry => 'Ölkəmi keç';
	@override String get notMine => 'mənim ölkəm deyil';
	@override String get protocol => 'PROTOKOL';
	@override String get auto => 'Avto';
	@override String get tryNext => 'Bloklansa, növbəti serveri sına';
	@override String get shield => 'QALXAN';
	@override String get followRules => 'Qaydalardakı kimi';
	@override String get allApps => 'Bütün tətbiqlər VPN-dən keçir';
	@override String get allAppsShort => 'bütün tətbiqlər';
	@override String get save => 'Saxla';
	@override String get delete => 'Sil';
	@override String get reset => 'Defolta qaytar';
	@override String get none => 'Hazırda bu ayara uyğun pulsuz server yoxdur.';
	@override late final _Translations$presets$names$az names = _Translations$presets$names$az._(_root);
	@override String get where => 'Harada';
	@override String get protection => 'Qoruma';
	@override String get connection => 'Bağlantı';
	@override String get newChip => 'Yeni';
}

// Path: shield
class _Translations$shield$az extends Translations$shield$en {
	_Translations$shield$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get title => 'Qalxan';
	@override String get sub => 'Qoşulu olarkən işləyir';
	@override String get off => 'Söndürülüb';
	@override String get offSub => 'Serverin öz DNS-i';
	@override String get malware => 'Zərərli proqram';
	@override String get malwareSub => 'Zərərli və fişinq saytlarını bloklayır';
	@override String get family => 'Zərərli və böyüklər üçün saytlar';
	@override String get familySub => 'Böyüklər üçün məzmunu da bloklayır';
	@override String get custom => 'Fərdi DNS';
	@override String get customSub => 'Öz DNS serverləriniz';
	@override String get customHint => 'IP ünvanı, məsələn 1.1.1.1';
	@override String get invalid => 'Bir və ya iki IP ünvanı daxil edin.';
}

// Path: checks
class _Translations$checks$az extends Translations$checks$en {
	_Translations$checks$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get title => 'Təhlükəsizlik yoxlamaları';
	@override String get password => 'Parol';
	@override String get link => 'Keçid';
	@override String get pwTitle => 'Sızdırılıbmı?';
	@override String get pwHint => 'Yoxlanılacaq parol';
	@override String get showPassword => 'Parolu göstər';
	@override String get hidePassword => 'Parolu gizlət';
	@override String get check => 'Yoxla';
	@override String get leaked => 'Sızmalarda tapıldı';
	@override String seen({required Object n}) => '${n} dəfə görünüb';
	@override String get leakedAdvice => 'İstifadə etdiyiniz hər yerdə dəyişin, e-poçt və bankdan başlayın.';
	@override String get notFound => 'Məlum sızmalarda yoxdur';
	@override String get notFoundAdvice => 'Yaxşı əlamətdir, amma zəmanət deyil. Hər hesab üçün fərqli parol istifadə edin.';
	@override String get failed => 'Yoxlamaq olmadı. Yenidən cəhd edin.';
	@override String get private => 'Parolunuz heç vaxt bu telefondan çıxmır';
	@override String get linkTitle => 'Bu keçid təhlükəsizdirmi?';
	@override String get linkHint => 'Yoxlanılacaq keçid';
	@override String get paste => 'Yapışdır';
	@override String get danger => 'Təhlükəli keçid';
	@override String get dangerAdvice => 'Açmayın və heç bir məlumat daxil etməyin.';
	@override String get clear => 'Məlum zərərli və fişinq siyahılarında yoxdur';
	@override String get clearAdvice => 'Hər yerdə daxil olmazdan əvvəl yenə də ünvana baxın.';
	@override String get goesTo => 'Aparır';
	@override String get redirects => 'Yönləndirmələr';
	@override String get invalid => 'Bu veb ünvanına oxşamır.';
	@override String get busy => 'Çox yoxlama. Bir azdan yenidən cəhd edin.';
	@override String get unavailable => 'Keçid yoxlaması hazırda mövcud deyil.';
	@override String get listed => 'Zərərli proqram və ya fişinqlə tanınır';
	@override String get missing => 'Bu ünvanda sayt yoxdur';
	@override String get missingAdvice => 'Yazılışı yoxlayın: fırıldaqlar çox vaxt oxşar ünvanlardan istifadə edir.';
	@override String left({required Object n, required Object total}) => 'Bu ay ${total} pulsuz yoxlamadan ${n} qalıb';
	@override String get usedUp => 'Bu ayın pulsuz keçid yoxlamalarını istifadə etdiniz';
	@override String get usedUpSub => 'Pro-da keçid yoxlamaları limitsizdir. Pulsuz yoxlamalarınız ayın 1-də qayıdır.';
	@override String get getPro => 'Pro əldə et';
}

// Path: toolSettings
class _Translations$toolSettings$az extends Translations$toolSettings$en {
	_Translations$toolSettings$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get title => 'Alət ayarları';
	@override String get askMobile => 'Mobil internetdə sürət testindən əvvəl soruş';
	@override String get askMobileSub => 'Sürətli bağlantıda test 100 MB-dan çox istifadə edə bilər';
	@override String get mobileTitle => 'Mobil internet istifadə edilsin?';
	@override String get mobileBody => 'Sürətli bağlantıda sürət testi 100 MB-dan çox istifadə edə bilər.';
	@override String get mobileGo => 'Test et';
	@override String get safe => 'Təhlükəsiz';
	@override String get unsafe => 'Təhlükəli';
	@override String devices({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} cihaz',
		other: '${n} cihaz',
	);
	@override String get hideMac => 'Aparat ünvanlarını gizlət';
	@override String get hideMacSub => 'MAC ünvanlarının yalnız istehsalçı hissəsini göstərir';
	@override String get names => 'Router və server adlarını göstər';
	@override String get namesSub => 'Traceroute-da ünvanların adlarını axtarır';
	@override String get remember => 'Son hostları yadda saxla';
	@override String get rememberSub => 'Traceroute üçün';
	@override String get clear => 'Alət tarixçəsini təmizlə';
	@override String get clearSub => 'Son hostları və hər şəbəkənin cihazlarını unudur';
	@override String get clearGo => 'Təmizlə';
}

// Path: security
class _Translations$security$az extends Translations$security$en {
	_Translations$security$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get tab => 'Təhlükəsizlik';
	@override String get good => 'Yaxşı';
	@override String get fair => 'Orta';
	@override String get atRisk => 'Risk altında';
	@override String get allClear => 'Düzəldiləcək heç nə yoxdur';
	@override String checked({required Object time}) => 'Yoxlanılıb ${time}';
	@override String get trend => 'SON İKİ HƏFTƏ';
	@override String get checking => 'Bu şəbəkə yoxlanılır';
	@override String get snoozed => 'Təxirə salınıb';
	@override String get remindLater => 'Sonra xatırlat';
	@override String get unsnooze => 'İndi xatırlat';
	@override String get review => 'Bax';
	@override String get confirmGo => 'Təsdiqlə';
	@override String get scanGo => 'Yoxla';
	@override String get look => 'Bax';
	@override String get connectGo => 'Qoşul';
	@override String get checkAgain => 'Yenidən yoxla';
	@override String get wifiOpen => 'Wi-Fi açıqdır';
	@override String get wifiOpenDetail => 'Yaxında olan hər kəs göndəriləni görə bilər';
	@override String get wifiWep => 'Wi-Fi WEP istifadə edir';
	@override String get wifiWepDetail => 'Köhnə qoruma, asan qırılır';
	@override String get wifiOwe => 'Wi-Fi Enhanced Open istifadə edir';
	@override String get wifiOweDetail => 'Şifrəlidir, amma hər kəs qoşula bilər';
	@override String get wifiSecure => 'Wi-Fi şifrələməsi';
	@override String get wifiUnknown => 'Wi-Fi qorunması naməlumdur';
	@override String get wifiUnknownDetail => 'Android necə qorunduğunu bildirmədi';
	@override String get wps => 'WPS aktivdir';
	@override String get wpsDetail => 'Routerin ayarlarında söndürün';
	@override String get upnpOff => 'Router portları bağlı saxlayır';
	@override String get upnpOffDetail => 'UPnP söndürülüb';
	@override String get upnpOn => 'Router cihazlara port açmağa icazə verir';
	@override String get upnpOnDetail => 'UPnP aktivdir';
	@override String get portsOk => 'Routerdə riskli port yoxdur';
	@override String get portsRisky => 'Routerdə riskli portlar açıqdır';
	@override String get scanFirst => 'Burada kim olduğunu görmək üçün yoxlayın';
	@override String get scanFirstDetail => 'Naməlum cihazlar balı azaldır';
	@override String get notMineDetail => 'Routerin cihaz siyahısına baxın';
	@override String get confirmDetail => 'Sizə məxsus olanları qeyd edin';
	@override String get devicesOk => 'Bütün cihazlar məlumdur';
	@override String get devicesOkDetail => 'Hər birini təsdiqlədiniz';
	@override String get camera => 'Bu şəbəkədə kamera var';
	@override String get dnsHijack => 'Naməlum adlar yönləndirilir';
	@override String get dnsHijackDetail => 'Provayderiniz və ya routeriniz sorğuları dəyişir';
	@override String get dnsOk => 'DNS normal cavab verir';
	@override String get dnsOkDetail => 'Yönləndirmə əlaməti yoxdur';
	@override String get vpnOn => 'VPN aktivdir';
	@override String get vpnOnDetail => 'Trafik tuneldən çıxır';
	@override String get vpnOff => 'VPN söndürülüb';
	@override String get vpnOffDetail => 'Provayderiniz hər saytı görür';
	@override String toFix({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'Düzəldiləcək ${n} şey',
		other: 'Düzəldiləcək ${n} şey',
	);
	@override String upnpOpened({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'Cihazların açdığı ${n} port',
		other: 'Cihazların açdığı ${n} port',
	);
	@override String portsChecked({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} port yoxlanıldı',
		other: '${n} port yoxlanıldı',
	);
	@override String notMine({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} cihaz sizin deyil',
		other: '${n} cihaz sizin deyil',
	);
	@override String confirm({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'Təsdiq gözləyən ${n} cihaz',
		other: 'Təsdiq gözləyən ${n} cihaz',
	);
}

// Path: providers
class _Translations$providers$az extends Translations$providers$en {
	_Translations$providers$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get tab => 'İnternet';
	@override String get unavailable => 'Provayder siyahısına çatmaq olmadı. Bağlantınızı yoxlayın.';
	@override String get cached => 'VPN-siz son yoxlamanıza görə';
	@override String get notEnough => 'Hələ kifayət qədər qiymət yoxdur';
	@override String get yourRating => 'Bu ayki qiymətiniz';
	@override String get yourSpeed => 'SÜRƏTİNİZ';
	@override String get runTest => 'Sürət testi apar';
	@override String get aboutAverage => 'Burada orta səviyyədə';
	@override String aboveAverage({required Object pct}) => 'Yerli ortadan ${pct}% yuxarı';
	@override String belowAverage({required Object pct}) => 'Yerli ortadan ${pct}% aşağı';
	@override String get call => 'Zəng et';
	@override String get website => 'Sayt';
	@override String get outages => 'Nasazlıqlar';
	@override String get rate => 'Qiymətləndir';
	@override String get changeRating => 'Qiyməti dəyiş';
	@override String get compare => 'Müqayisə et';
	@override String rateTitle({required Object name}) => '${name} qiymətləndir';
	@override String get oncePerMonth => 'Ayda bir qiymət';
	@override String get tapStars => 'Ulduzlara toxunun';
	@override String verified({required Object mbps}) => 'Sürət testinizlə təsdiqlənib: ${mbps} Mbps';
	@override String get busy => 'Buradan çox qiymət var. Sonra cəhd edin.';
	@override String get failed => 'Göndərmək olmadı. Yenidən cəhd edin.';
	@override String get post => 'Qiyməti göndər';
	@override String get nearTitle => 'Yaxınlıqdakı provayderlər';
	@override String slower({required Object pct}) => 'Endirmə sürətiniz burada provayderinizin ortasından ${pct}% aşağıdır';
	@override String inPlace({required Object place}) => '${place} ərazisində ev interneti';
	@override String get byRating => 'Qiymət';
	@override String get bySpeed => 'Sürət';
	@override String get footnote => 'Sürətlər G VPN sürət testlərinin ortalamasıdır';
	@override String get noneNearby => 'Yaxınlıqda hələ qiymət yoxdur. İlk siz olun.';
	@override String get you => 'Siz';
	@override String get topRated => 'Ən yüksək qiymət';
	@override String starsOf({required Object n}) => '5-dən ${n}';
	@override late final _Translations$providers$tags$az tags = _Translations$providers$tags$az._(_root);
	@override late final _Translations$providers$words$az words = _Translations$providers$words$az._(_root);
	@override String ratings({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} qiymət',
		other: '${n} qiymət',
	);
}

// Path: alerts
class _Translations$alerts$az extends Translations$alerts$en {
	_Translations$alerts$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get channel => 'Bildirişlər';
	@override String get title => 'Bildirişlər';
	@override String get markAllRead => 'Hamısını oxunmuş et';
	@override String get clearAll => 'Hamısını təmizlə';
	@override String get thisNetwork => 'bu şəbəkə';
	@override String openWifiTitle({required Object name}) => 'Açıq Wi-Fi-a qoşuldunuz: ${name}';
	@override String get openWifiBody => 'Yaxında olan hər kəs göndəriləni görə bilər. G VPN-i yandırın.';
	@override String get reportTitle => 'Həftəlik hesabatınız hazırdır';
	@override String reportBody({required Object hours}) => 'Keçən həftə ${hours} saat qorundu';
	@override String blockedTitle({required Object name}) => '${name} burada bloklanıb';
	@override String get blockedBody => 'VPN ilə cavab verir';
	@override late final _Translations$alerts$kinds$az kinds = _Translations$alerts$kinds$az._(_root);
	@override String newDeviceTitle({required num n, required Object network}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${network} şəbəkəsində yeni cihaz',
		other: '${network} şəbəkəsində ${n} yeni cihaz',
	);
	@override String get settings => 'Bildiriş ayarları';
	@override String get look => 'Bax';
	@override String get read => 'Oxundu';
	@override String get open => 'Aç';
	@override String get check => 'Yoxla';
	@override String get today => 'BU GÜN';
	@override String get thisWeek => 'BU HƏFTƏ';
	@override String get earlier => 'ƏVVƏL';
	@override String get all => 'Hamısı';
	@override String get quiet => 'Hər şey sakitdir';
	@override String get quietSub => 'Son vaxtlar sizə ehtiyac olmadı';
	@override String breachTitle({required Object name}) => 'Yeni sızma: ${name}';
	@override late final _Translations$alerts$status$az status = _Translations$alerts$status$az._(_root);
}

// Path: report
class _Translations$report$az extends Translations$report$en {
	_Translations$report$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get title => 'Həftəlik hesabat';
	@override String get share => 'Şəkil kimi paylaş';
	@override String get shareText => 'G VPN ilə həftəm';
	@override String get safer => 'Daha təhlükəsiz həftə';
	@override String get moreProtected => 'Keçən həftədən daha çox qorundu';
	@override String get yourWeek => 'Həftəniz';
	@override String soFar({required Object range}) => '${range}, indiyədək';
	@override String get protected => 'Qorunub';
	@override String get data => 'Trafik';
	@override String get security => 'Təhlükəsizlik';
	@override String get speed => 'Ən yaxşı sürət';
	@override String get noScore => 'Yoxlanılmayıb';
	@override String get noTest => 'Test yoxdur';
	@override String get bestDirect => 'Birbaşa test';
	@override String moreThan({required Object d}) => 'Keçən həftədən ${d} çox';
	@override String lessThan({required Object d}) => 'Keçən həftədən ${d} az';
	@override String get protectedTime => 'QORUNMA VAXTI';
	@override String mostUsed({required Object name}) => 'Ən çox istifadə olunan: ${name}';
	@override String get quiet => 'Sakit həftə: sizə ehtiyac olmadı';
	@override String newDevices({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} yeni cihaz qoşuldu',
		other: '${n} yeni cihaz qoşuldu',
	);
	@override String openWifi({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} açıq Wi-Fi-a qoşuldunuz',
		other: '${n} açıq Wi-Fi şəbəkəsinə qoşuldunuz',
	);
	@override String blocked({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} tətbiq bloklandı',
		other: '${n} tətbiq bloklandı',
	);
	@override String breaches({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} böyük yeni sızma',
		other: '${n} böyük yeni sızma',
	);
}

// Path: breaches
class _Translations$breaches$az extends Translations$breaches$en {
	_Translations$breaches$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get title => 'Məlumat sızmaları';
	@override String get info => 'Have I Been Pwned-in açıq siyahısından son məlumat sızmaları. Sizin haqqınızda heç nə göndərilmir: siyahı hamı üçün eynidir.\n\nSızma olan saytda hesabınız var idisə, həmin parolu və onu təkrar istifadə etdiyiniz hər yerdə dəyişin.';
	@override String get unavailable => 'Sızma siyahısını yükləmək olmadı. Bağlantınızı yoxlayın.';
	@override String get biggest => 'BU AYIN ƏN BÖYÜYÜ';
	@override String get newest => 'Ən yeni';
	@override String get biggestSort => 'Ən böyük';
	@override String get withPasswords => 'Parollarla';
	@override String get passwordsMark => 'PAROLLAR';
	@override String get one => 'Sızma';
	@override String get checkPassword => 'Parolu yoxla';
	@override String get verified => 'Təsdiqlənib';
	@override String get hasPasswords => 'Parollar var';
	@override String get accountsLabel => 'Hesablar';
	@override String get happened => 'Baş verib';
	@override String get published => 'Dərc olunub';
	@override String get website => 'Sayt';
	@override String get leaked => 'NƏ SIZIB';
	@override String get ifUsed => 'ONDAN İSTİFADƏ ETMİSİNİZSƏ';
	@override String get stepPassword => 'Orada istifadə etdiyiniz parolu dəyişin';
	@override String get stepReuse => 'Eyni parolu istifadə etdiyiniz hər yerdə dəyişin';
	@override String get stepTwoStep => 'Mümkün olan yerdə iki addımlı girişi aktiv edin';
	@override String get stepScams => 'Fırıldaq zəngləri və mesajları gözləyin';
	@override String accounts({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${count} hesab',
		other: '${count} hesab',
	);
	@override String worldwide({required Object n}) => 'Bütün dünya · ${n}';
	@override String get noneHere => 'Son siyahıda buradan sızma yoxdur.';
	@override String get bigMap => 'Böyük xəritə';
	@override String get showInList => 'Siyahıda göstər';
	@override String get mapTitle => 'Sızma xəritəsi';
	@override String get zoomIn => 'Yaxınlaşdır';
	@override String get zoomOut => 'Uzaqlaşdır';
	@override String get wholeWorld => 'Bütün dünya';
	@override String count({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} sızma',
		other: '${n} sızma',
	);
	@override String get findCountry => 'Ölkə tap';
	@override String get seeAll => 'Hamısına bax';
	@override String get search => 'Sızmaları axtar';
}

// Path: blocked
class _Translations$blocked$az extends Translations$blocked$en {
	_Translations$blocked$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get title => 'Nə bloklanıb';
	@override String get info => 'Məşhur saytları bu telefondan VPN-siz yoxlayır və bu şəbəkənin hansılarını necə blokladığını göstərir.\n\nYanlış ünvan: şəbəkənin ad sorğusu yalan cavab verir.\n\nKəsildi: bağlantı başlayan kimi sıfırlanır.\n\nCavab yoxdur: heç nə qayıtmır.\n\nBlok səhifəsi: saytın yerinə başqa bir şey cavab verir.\n\nTest saytın harada bloklandığını göstərir, kimin blokladığını yox. Heç nə saxlanmır və ya göndərilmir.';
	@override String get thisNetwork => 'Bu şəbəkə';
	@override String get country => 'Ölkəniz';
	@override String get question => 'Burada nə bloklanıb?';
	@override String get testingOn => 'TEST EDİLİR';
	@override String get vpnOn => 'VPN AKTİVDİR';
	@override String get turnOff => 'Test üçün G VPN-i söndürün';
	@override String get test => 'Bu şəbəkəni test et';
	@override String get stop => 'Dayandır';
	@override String sitesToTest({required Object n}) => 'TEST EDİLƏCƏK SAYTLAR · ${n}';
	@override String ofSites({required Object n}) => '${n} saytdan';
	@override String blockedCount({required Object n}) => '${n} BLOKLANIB';
	@override String openCount({required Object n}) => '${n} AÇIQ';
	@override String noneBlocked({required Object network}) => '${network} şəbəkəsində heç nə bloklanmayıb';
	@override String openOf({required Object open, required Object total}) => '${total} saytdan ${open} açıq';
	@override String get allWork => 'HAMISI G VPN İLƏ İŞLƏYİR';
	@override String get blockedHeading => 'BLOKLANIB';
	@override String get byKind => 'NÖVƏ GÖRƏ';
	@override String get worksVpn => 'VPN ilə işləyir';
	@override String get failsVpn => 'VPN ilə də bloklanıb';
	@override String get checkVpn => 'G VPN ilə yoxla';
	@override String get connect => 'G VPN-ə qoşul';
	@override String get again => 'Yenidən test et';
	@override String get withoutVpn => 'VPN-SİZ';
	@override String get throughVpn => 'G VPN İLƏ';
	@override String get notChecked => 'Yoxlanılmayıb';
	@override String get opens => 'Açılır';
	@override String get stillBlocked => 'Bloklanıb';
	@override String get whatHappened => 'NƏ BAŞ VERDİ';
	@override String countryBlocked({required Object country}) => '${country} ərazisində bloklanmış saytlar';
	@override String get countrySub => 'Son 30 gündə könüllülərin testləri ilə tapılıb';
	@override String get countryNone => 'Son 30 gündə bloklanmış sayt bildirilməyib.';
	@override String get countryUnavailable => 'Ölkənin nəticələrini yükləmək olmadı. Bağlantınızı yoxlayın.';
	@override String get confirmed => 'BLOKLANIB';
	@override String get oftenFails => 'TEZ-TEZ ALINMIR';
	@override late final _Translations$blocked$kinds$az kinds = _Translations$blocked$kinds$az._(_root);
	@override late final _Translations$blocked$how$az how = _Translations$blocked$how$az._(_root);
	@override late final _Translations$blocked$fail$az fail = _Translations$blocked$fail$az._(_root);
	@override late final _Translations$blocked$steps$az steps = _Translations$blocked$steps$az._(_root);
	@override late final _Translations$blocked$consent$az consent = _Translations$blocked$consent$az._(_root);
	@override String someBlocked({required num n, required Object network}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${network} şəbəkəsində ${n} sayt bloklanıb',
		other: '${network} şəbəkəsində ${n} sayt bloklanıb',
	);
	@override String tests({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} test',
		other: '${n} test',
	);
}

// Path: home.status
class _Translations$home$status$az extends Translations$home$status$en {
	_Translations$home$status$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get paused => 'Fasilədə';
	@override String get reconnecting => 'Yenidən qoşulur';
	@override String get protected => 'Qorunur';
	@override String get connecting => 'Qoşulur';
	@override String get stopping => 'Dayanır';
	@override String get notProtected => 'Qorunmur';
}

// Path: home.network
class _Translations$home$network$az extends Translations$home$network$en {
	_Translations$home$network$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get title => 'BU ŞƏBƏKƏ';
	@override String get wifi => 'Wi-Fi';
	@override String get offline => 'Oflayn';
	@override String get showName => 'Adı göstər';
	@override String get scanFailed => 'Yoxlama alınmadı. Şəbəkə dəyişəndə yenidən işləyəcək.';
	@override String get checking => 'Bu şəbəkə yoxlanılır';
	@override String get refresh => 'Yenilə';
	@override String get security => 'Təhlükəsizlik';
	@override String get ping => 'Ping';
	@override String get lookups => 'DNS sorğuları';
	@override String get securityNone => 'Yoxdur';
	@override String get lookupsVisible => 'Görünür';
	@override String get lookupsPrivate => 'Gizli';
	@override String get verdictOpen => 'Açıq Wi-Fi';
	@override String get verdictWeak => 'Zəif Wi-Fi qorunması';
	@override String get verdictSignIn => 'Giriş tələb olunur';
	@override String get verdictVisible => 'Sorğular görünür';
	@override String get verdictSafe => 'Təhlükəsiz görünür';
	@override String get coverIt => 'Qorumaq üçün qoşulun';
}

// Path: home.card
class _Translations$home$card$az extends Translations$home$card$en {
	_Translations$home$card$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get downloaded => 'ENDİRİLİB';
	@override String get uploaded => 'YÜKLƏNİB';
	@override String get wireguard => 'WireGuard';
	@override String openvpn({required Object proto}) => 'OpenVPN ${proto}';
	@override String get selected => 'SEÇİLİB';
	@override String get browsingFrom => 'BURADAN GƏZİRSİNİZ';
	@override String get disconnect => 'Ayrıl';
	@override String get change => 'Dəyiş';
	@override String get enabled => 'Aktiv';
	@override String get shield => 'QALXAN';
	@override String get stepRoute => 'Yolu tap';
	@override String get stepHandshake => 'Əl sıxma';
	@override String get stepEncrypt => 'Trafiki şifrələ';
}

// Path: home.tiles
class _Translations$home$tiles$az extends Translations$home$tiles$en {
	_Translations$home$tiles$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get shield => 'Qalxan';
	@override String get appsDirect => 'Birbaşa tətbiqlər';
	@override String get appsAll => 'Bütün tətbiqlər qorunur';
	@override String appsSkip({required Object n}) => '${n} tətbiq VPN-dən kənar';
	@override String get autoConnect => 'Avto qoşulma';
	@override String get autoOpen => 'İctimai Wi-Fi-da';
	@override String get autoAny => 'İstənilən Wi-Fi-da';
	@override String get speed => 'Sürət';
	@override String get speedTap => 'Test üçün toxunun';
	@override String speedDirect({required Object mbps}) => 'Birbaşa ${mbps} Mbps';
}

// Path: home.fastest
class _Translations$home$fastest$az extends Translations$home$fastest$en {
	_Translations$home$fastest$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ən sürətli pulsuz server';
	@override String get pickedFrom => 'Seçildiyi yer';
	@override String more({required Object n}) => '+${n}';
	@override String get finding => 'Ən sürətli server axtarılır';
	@override String get failed => 'Pulsuz serverlər yüklənmədi';
	@override String get how => 'Server necə seçilir';
	@override String get sheetBody => 'G VPN sizi hazırda sürət, yük və işləmə müddətinə görə ən yaxşı sıralanan pulsuz serverə qoşur. Serverlər gəlib getdikcə sıralama dəyişir.';
}

// Path: home.ip
class _Translations$home$ip$az extends Translations$home$ip$en {
	_Translations$home$ip$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get title => 'Saytlar nə görür';
	@override String get real => 'Əsl məkanınız';
	@override String get vpn => 'VPN məkanı';
	@override String get address => 'IP ünvanı';
	@override String get coordinates => 'Koordinatlar';
	@override String get note => 'IP ünvanınıza görə təxmin edilir. Heç vaxt saxlanmır.';
	@override String get hide => 'Məkanımı gizlət';
	@override String near({required Object place}) => '${place} yaxınlığında';
}

// Path: servers.tabs
class _Translations$servers$tabs$az extends Translations$servers$tabs$en {
	_Translations$servers$tabs$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get pro => 'Pro';
	@override String get free => 'Pulsuz';
	@override String get yours => 'Sizinki';
}

// Path: servers.sheet
class _Translations$servers$sheet$az extends Translations$servers$sheet$en {
	_Translations$servers$sheet$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get title => 'Serverlər haradan gəlir';
	@override String get subtitle => 'Üç növ, bir siyahı';
	@override String get free => 'Könüllü serverlər, hər iki saatdan bir yoxlanılır. Operatorları qoşulma qeydlərini təxminən iki həftə saxlayır.';
	@override String get pro => 'Bizim tərəfimizdən WireGuard üzərində idarə olunur. Fəaliyyət qeydi yoxdur, hesab tələb olunmur.';
	@override String get yours => 'İdarə etdiyiniz istənilən WireGuard serveri: router, VPS və ya ev serveri.';
}

// Path: servers.badges
class _Translations$servers$badges$az extends Translations$servers$badges$en {
	_Translations$servers$badges$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get mostUsed => 'ƏN ÇOX İSTİFADƏ';
	@override String get mostStable => 'ƏN STABİL';
	@override String get fastest => 'ƏN SÜRƏTLİ';
}

// Path: servers.filters
class _Translations$servers$filters$az extends Translations$servers$filters$en {
	_Translations$servers$filters$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get all => 'Hamısı';
	@override String get fastest => 'Ən sürətli';
	@override String get stable => 'Ən stabil';
	@override String get popular => 'Populyar';
}

// Path: servers.own
class _Translations$servers$own$az extends Translations$servers$own$en {
	_Translations$servers$own$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get title => 'Öz serverinizi işlədin';
	@override String get subtitle => 'İstənilən WireGuard serveri uyğundur';
	@override String get router => 'Router';
	@override String get routerBody => 'Bir çox routerdə WireGuard daxilidir. Müştəri konfiqurasiyasını ixrac edin və QR kodunu burada skan edin.';
	@override String get vps => 'VPS';
	@override String get vpsBody => 'İstənilən kiçik Linux serveri. WireGuard quraşdırın, müştəri yaradın və konfiqurasiya faylını idxal edin.';
	@override String get home => 'Ev serveri';
	@override String get homeBody => 'Öz şəbəkənizə hər yerdən eyni yolla daxil olun.';
	@override String get noneYet => 'Hələ serveriniz yoxdur?';
	@override String get addAnother => 'Başqasını əlavə et';
	@override String get hint => 'Router, VPS və ya ev serverində işlədin';
}

// Path: pro.free
class _Translations$pro$free$az extends Translations$pro$free$en {
	_Translations$pro$free$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get title => 'Planınız';
	@override String get headline => 'Hər şey pulsuzdur';
	@override String get body => 'Bütün serverlər və bütün alətlər, hesabsız və reklamsız.';
	@override String get included => 'Daxildir';
	@override String get servers => 'Pulsuz serverlər';
	@override String get serversSub => 'Onlarla ölkədə sürət və sabitliyə görə sıralanıb';
	@override String get own => 'Öz serverləriniz';
	@override String get ownSub => 'İstənilən WireGuard routeri, VPS və ya ev serverinə qoşulun';
	@override String get shield => 'Qalxan';
	@override String get shieldSub => 'Məlum zərərli və fişinq saytlarını bloklayır';
	@override String get auto => 'Avto qoşulma və tətbiq qaydaları';
	@override String get autoSub => 'İctimai Wi-Fi-ı qoruyun; bank tətbiqləri birbaşa getsin';
	@override String get pause => 'Fasilə və Sürətli ayarlar';
	@override String get pauseSub => 'Bildirişdən fasilə verin, plitədən açıb-söndürün';
	@override String get tools => 'Bütün şəbəkə alətləri';
	@override String get toolsSub => 'Sürət testi, ping, xidmət vəziyyəti, traceroute, cihazlar və daha çox';
	@override String get later => 'G VPN Pro bizim idarə etdiyimiz daha sürətli serverlər əlavə edəcək. Yuxarıdakıların hamısı pulsuz qalır.';
}

// Path: rules.info
class _Translations$rules$info$az extends Translations$rules$info$en {
	_Translations$rules$info$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get shield => 'Qalxan qoşulu olduğunuz müddətdə DNS sorğularını süzür: Quad9 zərərli proqram və fişinqi bloklayır, Cloudflare for Families həmçinin böyüklər üçün saytları bloklayır, ya da öz DNS-inizdən istifadə edin. Reklamları heç vaxt bloklamır.';
	@override String get autoConnect => 'Avto qoşulma: seçdiyiniz WireGuard serverindən istifadə edir. Əl ilə ayrılmaq onu başqa şəbəkəyə qoşulana qədər dayandırır.';
	@override String get apps => 'Birbaşa tətbiqlər: VPN-dən kənar tətbiqlər birbaşa qoşulur. Banklar çox vaxt VPN ünvanlarını bloklayır, ona görə ödənişlər VPN ilə alınmaya bilər.';
	@override String get reconnect => 'Qalxanı və ya tətbiqləri dəyişmək VPN-i bir anlıq yenidən qoşur.';
	@override String get stay => 'Qoşulu qalın: bəzi telefonlar batareyaya qənaət üçün arxa planda tətbiqləri dayandırır. Həmişə aktiv VPN və məhdudiyyətsiz batareya ayarı G VPN-i işlək saxlayır.';
}

// Path: devices.kinds
class _Translations$devices$kinds$az extends Translations$devices$kinds$en {
	_Translations$devices$kinds$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get phone => 'Telefon';
	@override String get computer => 'Kompüter';
	@override String get tv => 'Televizor';
	@override String get speaker => 'Dinamik';
	@override String get printer => 'Printer';
	@override String get camera => 'Kamera';
	@override String get smartHome => 'Ağıllı ev';
	@override String get router => 'Router';
	@override String get unknown => 'Tanıdılmayıb';
}

// Path: map.grade
class _Translations$map$grade$az extends Translations$map$grade$en {
	_Translations$map$grade$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get fast => 'Sürətli';
	@override String get good => 'Yaxşı';
	@override String get slow => 'Yavaş';
}

// Path: presets.names
class _Translations$presets$names$az extends Translations$presets$names$en {
	_Translations$presets$names$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get fastest => 'Ən sürətli';
	@override String get unblock => 'Blokdan çıxar';
	@override String get streaming => 'Yayım';
	@override String get privacy => 'Maksimum məxfilik';
}

// Path: providers.tags
class _Translations$providers$tags$az extends Translations$providers$tags$en {
	_Translations$providers$tags$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get fast => 'Sürətli';
	@override String get reliable => 'Etibarlı';
	@override String get support => 'Yaxşı dəstək';
	@override String get price => 'Münasib qiymət';
	@override String get slowEvenings => 'Axşamlar yavaş';
	@override String get drops => 'Tez-tez kəsilir';
	@override String get poorSupport => 'Zəif dəstək';
	@override String get pricey => 'Bahalı';
}

// Path: providers.words
class _Translations$providers$words$az extends Translations$providers$words$en {
	_Translations$providers$words$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get bad => 'Pis';
	@override String get poor => 'Zəif';
	@override String get okay => 'Normal';
	@override String get good => 'Yaxşı';
	@override String get great => 'Əla';
}

// Path: alerts.kinds
class _Translations$alerts$kinds$az extends Translations$alerts$kinds$en {
	_Translations$alerts$kinds$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get newDevice => 'Wi-Fi-mda yeni cihazlar';
	@override String get openWifi => 'Açıq və ya zəif Wi-Fi';
	@override String get blocked => 'Bloklanmış tətbiqlər';
	@override String get report => 'Həftəlik hesabat';
	@override String get breach => 'Sızmalar';
}

// Path: alerts.status
class _Translations$alerts$status$az extends Translations$alerts$status$en {
	_Translations$alerts$status$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get background => 'Hər bir neçə saatdan bir';
	@override String checked({required Object time}) => 'Son yoxlama ${time}';
	@override String get wifi => 'Qoşulduğunuz hər şəbəkə';
	@override String get blocked => 'Xidmət vəziyyəti işləyəndə';
	@override String get report => 'Hər bazar ertəsi';
}

// Path: blocked.kinds
class _Translations$blocked$kinds$az extends Translations$blocked$kinds$en {
	_Translations$blocked$kinds$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get social => 'Sosial şəbəkələr';
	@override String get messaging => 'Mesajlaşma';
	@override String get news => 'Xəbərlər';
	@override String get video => 'Video və musiqi';
	@override String get privacy => 'Məxfilik alətləri';
}

// Path: blocked.how
class _Translations$blocked$how$az extends Translations$blocked$how$en {
	_Translations$blocked$how$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get dns => 'Yanlış ünvan';
	@override String get reset => 'Kəsildi';
	@override String get timeout => 'Cavab yoxdur';
	@override String get page => 'Blok səhifəsi';
	@override String get open => 'Açıq';
}

// Path: blocked.fail
class _Translations$blocked$fail$az extends Translations$blocked$fail$en {
	_Translations$blocked$fail$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get noAnswer => 'cavab yoxdur';
	@override String get refused => 'rədd edildi';
	@override String cutOff({required Object s}) => '${s} san sonra kəsildi';
	@override String get wrongCert => 'yanlış sertifikat';
}

// Path: blocked.steps
class _Translations$blocked$steps$az extends Translations$blocked$steps$en {
	_Translations$blocked$steps$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get lookup => 'Ad sorğusu';
	@override String get connect => 'Qoşulma';
	@override String get handshake => 'Təhlükəsiz əl sıxma';
}

// Path: blocked.consent
class _Translations$blocked$consent$az extends Translations$blocked$consent$en {
	_Translations$blocked$consent$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get title => 'İlk testdən əvvəl';
	@override String get body => 'Test hər saytı bu telefondan VPN-siz, brauzer kimi açır.';
	@override String get noticeTitle => 'Bu nəzərə çarpa bilər';
	@override String get notice => 'Provayderiniz bu saytların açıldığını görür. Bəzi ölkələrdə onlara daxil olmaq, hətta test üçün belə, diqqət cəlb edə bilər. Yalnız özünüzü təhlükəsiz hiss etdiyiniz yerdə test edin.';
	@override String get ok => 'Başa düşürəm, test et';
}

// Path: onion
class _Translations$onion$az extends Translations$onion$en {
	_Translations$onion$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get tab => 'Onion';
	@override String get title => 'Onion rejimi';
	@override String get poweredBy => 'Tor əsasında';
	@override String get connect => 'Tor vasitəsilə qoşul';
	@override String get you => 'Siz';
	@override String get web => 'Veb';
	@override String get free => 'Pulsuz';
	@override String get noAccount => 'Hesabsız';
	@override String get slower => 'Daha yavaş';
	@override String get waysIn => 'Giriş yolları';
	@override String get exitCountry => 'Çıxış ölkəsi';
	@override String get appsDirect => 'Birbaşa tətbiqlər';
	@override String get anyCountry => 'İstənilən ölkə';
	@override String get anyCountrySub => 'Ən sürətli, ən məxfi';
	@override String get searchCountries => 'Ölkə axtar';
	@override String get connecting => 'Tor-a qoşulur';
	@override String get stepReach => 'Şəbəkəyə çat';
	@override String get stepRelays => 'Relay siyahısını al';
	@override String get stepCircuit => 'Zəncir qur';
	@override String via({required Object way}) => '${way} vasitəsilə';
	@override String get hops => 'Tor ilə 3 addım';
	@override String get bridge => 'Körpü';
	@override String get relay => 'Relay';
	@override String exitHop({required Object country}) => 'Çıxış, ${country}';
	@override String get newIdentity => 'Yeni kimlik';
	@override String get newIdentityDone => 'Yeni zəncir, yeni çıxış';
	@override String get disconnect => 'Ayrıl';
	@override String get cancel => 'Ləğv et';
	@override String get recommended => 'Tövsiyə olunur';
	@override String lastWorked({required Object way}) => 'Bu şəbəkədə son işləyən: ${way}';
	@override late final _Translations$onion$ways$az ways = _Translations$onion$ways$az._(_root);
	@override String get customHint => 'Hər sətirdə bir körpü';
	@override String get save => 'Saxla';
	@override String get failed => 'Tor qoşula bilmədi. Başqa giriş yolu sınayın.';
	@override String get info => 'Onion rejimi trafikinizi Tor şəbəkəsinin üç könüllü relay-indən keçirir. Heç bir relay həm kim olduğunuzu, həm də nə açdığınızı bilmir.\n\nVPN-dən yavaşdır, veb və tətbiq trafikini daşıyır, amma zəng və oyunları yox, və həmişə pulsuzdur.\n\nGiriş yolları: Tor bloklanan yerdə körpü bağlantını maskalayır ki, keçə bilsin. Avtomatik hər yolu sınayır və hər şəbəkədə nəyin işlədiyini yadda saxlayır.';
	@override String get exit => 'Çıxış';
	@override String get fallback => 'Pulsuz serverlər burada qoşulmadı. Onion rejiminə keçildi.';
}

// Path: onion.ways
class _Translations$onion$ways$az extends Translations$onion$ways$en {
	_Translations$onion$ways$az._(TranslationsAz root) : this._root = root, super.internal(root);

	final TranslationsAz _root; // ignore: unused_field

	// Translations
	@override String get auto => 'Avtomatik';
	@override String get autoSub => 'Bu şəbəkədə işləyəni seçir';
	@override String get direct => 'Birbaşa';
	@override String get directSub => 'Ən sürətli, Tor bloklanmayan yerdə';
	@override String get snowflake => 'Snowflake';
	@override String get snowflakeSub => 'Video zəngə oxşayır';
	@override String get obfs4 => 'obfs4';
	@override String get obfs4Sub => 'Təsadüfi məlumata oxşayır';
	@override String get meek => 'meek';
	@override String get meekSub => 'Adi veb trafikinə oxşayır';
	@override String get custom => 'Fərdi körpülər';
	@override String get customSub => 'Sizə verilən körpü sətirlərini yapışdırın';
	@override String customCount({required Object n}) => 'Fərdi (${n})';
	@override String get webtunnel => 'WebTunnel';
	@override String get webtunnelSub => 'Adi veb sayta oxşayır';
}

/// The flat map containing all translations for locale <az>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsAz {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'common.gotIt' => 'Aydındır',
			'common.about' => 'Haqqında',
			'common.connect' => 'Qoşul',
			'common.connected' => 'Qoşulub',
			'common.retry' => 'Yenidən cəhd et',
			'common.ok' => 'OK',
			'common.remove' => 'Sil',
			'common.cancel' => 'Ləğv et',
			'common.continueLabel' => 'Davam et',
			'common.notNow' => 'İndi yox',
			'common.openSettings' => 'Ayarları aç',
			'common.close' => 'Bağla',
			'common.off' => 'Söndürülüb',
			'common.changesReconnect' => 'Dəyişikliklər VPN-i yenidən qoşur',
			'nav.vpn' => 'VPN',
			'nav.servers' => 'Serverlər',
			'nav.tools' => 'Alətlər',
			'nav.rules' => 'Qaydalar',
			'nav.pro' => 'Pro',
			'home.status.paused' => 'Fasilədə',
			'home.status.reconnecting' => 'Yenidən qoşulur',
			'home.status.protected' => 'Qorunur',
			'home.status.connecting' => 'Qoşulur',
			'home.status.stopping' => 'Dayanır',
			'home.status.notProtected' => 'Qorunmur',
			'home.resumesAt' => ({required Object time}) => '${time} radələrində davam edir · indi davam etmək üçün toxunun',
			'home.ipFailed' => 'IP ünvanınızı yoxlamaq olmadı',
			'home.ipChecking' => 'IP ünvanınız yoxlanılır',
			'home.themeSystem' => 'Mövzu: telefona uyğun',
			'home.themeLight' => 'Mövzu: açıq',
			'home.themeDark' => 'Mövzu: tünd',
			'home.free' => 'Pulsuz',
			'home.pickServer' => 'Server seçin',
			'home.network.title' => 'BU ŞƏBƏKƏ',
			'home.network.wifi' => 'Wi-Fi',
			'home.network.offline' => 'Oflayn',
			'home.network.showName' => 'Adı göstər',
			'home.network.scanFailed' => 'Yoxlama alınmadı. Şəbəkə dəyişəndə yenidən işləyəcək.',
			'home.network.checking' => 'Bu şəbəkə yoxlanılır',
			'home.network.refresh' => 'Yenilə',
			'home.network.security' => 'Təhlükəsizlik',
			'home.network.ping' => 'Ping',
			'home.network.lookups' => 'DNS sorğuları',
			'home.network.securityNone' => 'Yoxdur',
			'home.network.lookupsVisible' => 'Görünür',
			'home.network.lookupsPrivate' => 'Gizli',
			'home.network.verdictOpen' => 'Açıq Wi-Fi',
			'home.network.verdictWeak' => 'Zəif Wi-Fi qorunması',
			'home.network.verdictSignIn' => 'Giriş tələb olunur',
			'home.network.verdictVisible' => 'Sorğular görünür',
			'home.network.verdictSafe' => 'Təhlükəsiz görünür',
			'home.network.coverIt' => 'Qorumaq üçün qoşulun',
			'home.card.downloaded' => 'ENDİRİLİB',
			'home.card.uploaded' => 'YÜKLƏNİB',
			'home.card.wireguard' => 'WireGuard',
			'home.card.openvpn' => ({required Object proto}) => 'OpenVPN ${proto}',
			'home.card.selected' => 'SEÇİLİB',
			'home.card.browsingFrom' => 'BURADAN GƏZİRSİNİZ',
			'home.card.disconnect' => 'Ayrıl',
			'home.card.change' => 'Dəyiş',
			'home.card.enabled' => 'Aktiv',
			'home.card.shield' => 'QALXAN',
			'home.card.stepRoute' => 'Yolu tap',
			'home.card.stepHandshake' => 'Əl sıxma',
			'home.card.stepEncrypt' => 'Trafiki şifrələ',
			'home.tiles.shield' => 'Qalxan',
			'home.tiles.appsDirect' => 'Birbaşa tətbiqlər',
			'home.tiles.appsAll' => 'Bütün tətbiqlər qorunur',
			'home.tiles.appsSkip' => ({required Object n}) => '${n} tətbiq VPN-dən kənar',
			'home.tiles.autoConnect' => 'Avto qoşulma',
			'home.tiles.autoOpen' => 'İctimai Wi-Fi-da',
			'home.tiles.autoAny' => 'İstənilən Wi-Fi-da',
			'home.tiles.speed' => 'Sürət',
			'home.tiles.speedTap' => 'Test üçün toxunun',
			'home.tiles.speedDirect' => ({required Object mbps}) => 'Birbaşa ${mbps} Mbps',
			'home.fastest.title' => 'Ən sürətli pulsuz server',
			'home.fastest.pickedFrom' => 'Seçildiyi yer',
			'home.fastest.more' => ({required Object n}) => '+${n}',
			'home.fastest.finding' => 'Ən sürətli server axtarılır',
			'home.fastest.failed' => 'Pulsuz serverlər yüklənmədi',
			'home.fastest.how' => 'Server necə seçilir',
			'home.fastest.sheetBody' => 'G VPN sizi hazırda sürət, yük və işləmə müddətinə görə ən yaxşı sıralanan pulsuz serverə qoşur. Serverlər gəlib getdikcə sıralama dəyişir.',
			'home.ip.title' => 'Saytlar nə görür',
			'home.ip.real' => 'Əsl məkanınız',
			'home.ip.vpn' => 'VPN məkanı',
			'home.ip.address' => 'IP ünvanı',
			'home.ip.coordinates' => 'Koordinatlar',
			'home.ip.note' => 'IP ünvanınıza görə təxmin edilir. Heç vaxt saxlanmır.',
			'home.ip.hide' => 'Məkanımı gizlət',
			'home.ip.near' => ({required Object place}) => '${place} yaxınlığında',
			'servers.title' => 'Serverlər',
			'servers.aboutServers' => 'Serverlər haqqında',
			'servers.tabs.pro' => 'Pro',
			'servers.tabs.free' => 'Pulsuz',
			'servers.tabs.yours' => 'Sizinki',
			'servers.sheet.title' => 'Serverlər haradan gəlir',
			'servers.sheet.subtitle' => 'Üç növ, bir siyahı',
			'servers.sheet.free' => 'Könüllü serverlər, hər iki saatdan bir yoxlanılır. Operatorları qoşulma qeydlərini təxminən iki həftə saxlayır.',
			'servers.sheet.pro' => 'Bizim tərəfimizdən WireGuard üzərində idarə olunur. Fəaliyyət qeydi yoxdur, hesab tələb olunmur.',
			'servers.sheet.yours' => 'İdarə etdiyiniz istənilən WireGuard serveri: router, VPS və ya ev serveri.',
			'servers.badges.mostUsed' => 'ƏN ÇOX İSTİFADƏ',
			'servers.badges.mostStable' => 'ƏN STABİL',
			'servers.badges.fastest' => 'ƏN SÜRƏTLİ',
			'servers.filters.all' => 'Hamısı',
			'servers.filters.fastest' => 'Ən sürətli',
			'servers.filters.stable' => 'Ən stabil',
			'servers.filters.popular' => 'Populyar',
			'servers.loadFailed' => 'Siyahını yükləmək olmadı',
			'servers.noServers' => 'Hazırda server yoxdur',
			'servers.best' => 'İNDİ SİZİN ÜÇÜN ƏN YAXŞISI',
			'servers.topRanked' => 'Hazırda ən yüksək sırada',
			'servers.addHeading' => 'SERVER ƏLAVƏ ET',
			'servers.scanQr' => 'QR skan et',
			'servers.importFile' => 'Fayl idxal et',
			'servers.paste' => 'Yapışdır',
			'servers.own.title' => 'Öz serverinizi işlədin',
			'servers.own.subtitle' => 'İstənilən WireGuard serveri uyğundur',
			'servers.own.router' => 'Router',
			'servers.own.routerBody' => 'Bir çox routerdə WireGuard daxilidir. Müştəri konfiqurasiyasını ixrac edin və QR kodunu burada skan edin.',
			'servers.own.vps' => 'VPS',
			'servers.own.vpsBody' => 'İstənilən kiçik Linux serveri. WireGuard quraşdırın, müştəri yaradın və konfiqurasiya faylını idxal edin.',
			'servers.own.home' => 'Ev serveri',
			'servers.own.homeBody' => 'Öz şəbəkənizə hər yerdən eyni yolla daxil olun.',
			'servers.own.noneYet' => 'Hələ serveriniz yoxdur?',
			'servers.own.addAnother' => 'Başqasını əlavə et',
			'servers.own.hint' => 'Router, VPS və ya ev serverində işlədin',
			'servers.configBroken' => 'Konfiqurasiyaya baxmaq lazımdır',
			'servers.connectedBadge' => 'QOŞULUB',
			'servers.scannedServer' => 'Skan edilmiş server',
			'servers.scanFailedTitle' => 'Skan etmək olmadı',
			'servers.scanFailedBody' => 'Bu telefonda skaner mövcud deyil.',
			'servers.importFailedTitle' => 'İdxal etmək olmadı',
			'servers.importFailedBody' => 'Bu faylı oxumaq olmadı.',
			'servers.renameTitle' => 'Serverin adını dəyiş',
			'servers.nameHint' => 'Ad, məsələn Ev routeri',
			'servers.save' => 'Saxla',
			'servers.rename' => 'Adını dəyiş',
			'servers.disconnect' => 'Ayrıl',
			'servers.more' => 'Digər seçimlər',
			'servers.justNow' => 'indicə',
			'servers.minutesAgo' => ({required Object n}) => '${n} dəq əvvəl',
			'servers.hoursAgo' => ({required Object n}) => '${n} saat əvvəl',
			'servers.daysAgo' => ({required Object n}) => '${n} gün əvvəl',
			'servers.neverUsed' => 'Hələ istifadə olunmayıb',
			'servers.lastUsed' => ({required Object when}) => 'Son istifadə ${when}',
			'servers.disconnectFirst' => 'Silmək üçün əvvəlcə ayrılın',
			'servers.removeConfirm' => 'Bu server G VPN-dən silinsin? Ayarları bu telefondan silinir; serverin özü dəyişmir.',
			'servers.gTab' => 'G Servers',
			'servers.search' => 'Ölkə axtar',
			'servers.noMatch' => 'Uyğun server yoxdur.',
			'servers.bestPing' => ({required Object ms}) => 'ən yaxşı ${ms} ms',
			'servers.bestTag' => 'ƏN YAXŞI',
			'servers.ownHero' => 'Öz serverlərimiz',
			'servers.ownHeroSub' => 'Daha sürətli, məxfi, hər telefonun öz açarı',
			'servers.count' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} server', other: '${n} server', ), 
			'servers.showAll' => ({required Object n}) => 'Hamısını göstər (${n})',
			'servers.showFewer' => 'Daha az göstər',
			'servers.fastTab' => 'Sürətli',
			'servers.fastestFree' => 'Ən sürətli pulsuz',
			'servers.pickedForYou' => 'Şəbəkəniz üçün seçildi',
			'servers.bestNow' => 'İndi ən yaxşı',
			'servers.seeAll' => ({required Object n}) => 'Hamısına bax (${n})',
			'servers.statSpeed' => 'Mbps',
			'servers.statPing' => 'ms ping',
			'servers.statQuality' => 'Keyfiyyət',
			'servers.proTag' => 'PRO',
			'servers.savedList' => ({required Object ago}) => 'Saxlanmış siyahı · ${ago}',
			'pro.owned' => 'Sizdə Pro var',
			'pro.waitingPlay' => 'Google Play gözlənilir',
			'pro.startTrial' => ({required Object days}) => '${days} günlük pulsuz sınaq',
			'pro.restore' => 'Bərpa et',
			'pro.save' => ({required Object pct}) => '${pct}% QƏNAƏT',
			'pro.yearly' => 'İllik',
			'pro.monthly' => 'Aylıq',
			'pro.billedMonthly' => 'aylıq ödənilir',
			'pro.daysFree' => ({required Object days}) => '${days} gün pulsuz',
			'pro.perMonth' => ({required Object price}) => 'ayda ${price}',
			'pro.title' => 'G VPN Pro',
			'pro.renewGeneric' => 'Abunəliklər ləğv edilənə qədər avtomatik yenilənir. İstənilən vaxt Google Play-də ləğv edin.',
			'pro.renewTrial' => ({required Object days, required Object price, required Object period}) => '${days} gün pulsuz, sonra hər ${period} ${price}. Ləğv edilənə qədər avtomatik yenilənir; ödəniş tutulmaması üçün sınaq bitməzdən ən azı bir gün əvvəl Google Play-də ləğv edin.',
			'pro.renew' => ({required Object price, required Object period}) => 'Hər ${period} ${price}. Ləğv edilənə qədər avtomatik yenilənir; istənilən vaxt Google Play-də ləğv edin.',
			'pro.year' => 'il',
			'pro.month' => 'ay',
			'pro.manage' => 'Abunəliyi idarə et',
			'pro.free.title' => 'Planınız',
			'pro.free.headline' => 'Hər şey pulsuzdur',
			'pro.free.body' => 'Bütün serverlər və bütün alətlər, hesabsız və reklamsız.',
			'pro.free.included' => 'Daxildir',
			'pro.free.servers' => 'Pulsuz serverlər',
			'pro.free.serversSub' => 'Onlarla ölkədə sürət və sabitliyə görə sıralanıb',
			'pro.free.own' => 'Öz serverləriniz',
			'pro.free.ownSub' => 'İstənilən WireGuard routeri, VPS və ya ev serverinə qoşulun',
			'pro.free.shield' => 'Qalxan',
			'pro.free.shieldSub' => 'Məlum zərərli və fişinq saytlarını bloklayır',
			'pro.free.auto' => 'Avto qoşulma və tətbiq qaydaları',
			'pro.free.autoSub' => 'İctimai Wi-Fi-ı qoruyun; bank tətbiqləri birbaşa getsin',
			'pro.free.pause' => 'Fasilə və Sürətli ayarlar',
			'pro.free.pauseSub' => 'Bildirişdən fasilə verin, plitədən açıb-söndürün',
			'pro.free.tools' => 'Bütün şəbəkə alətləri',
			'pro.free.toolsSub' => 'Sürət testi, ping, xidmət vəziyyəti, traceroute, cihazlar və daha çox',
			'pro.free.later' => 'G VPN Pro bizim idarə etdiyimiz daha sürətli serverlər əlavə edəcək. Yuxarıdakıların hamısı pulsuz qalır.',
			'pro.heroLine' => 'Öz sürətli serverlərimiz və limitsiz yoxlamalar',
			'pro.start' => 'Pro-ya keç',
			'pro.compareFree' => 'PULSUZ',
			'pro.comparePro' => 'PRO',
			'pro.rowFreeServers' => 'Pulsuz serverlər',
			'pro.rowTools' => 'Sürət testi, alətlər, Wi-Fi yoxlamaları',
			'pro.rowGServers' => 'G Servers, qeydsiz',
			'pro.rowLinks' => 'Keçid yoxlamaları',
			'pro.linksFree' => ({required Object n}) => 'ayda ${n}',
			'pro.unlimited' => 'Limitsiz',
			'rules.title' => 'Qaydalar',
			'rules.info.shield' => 'Qalxan qoşulu olduğunuz müddətdə DNS sorğularını süzür: Quad9 zərərli proqram və fişinqi bloklayır, Cloudflare for Families həmçinin böyüklər üçün saytları bloklayır, ya da öz DNS-inizdən istifadə edin. Reklamları heç vaxt bloklamır.',
			'rules.info.autoConnect' => 'Avto qoşulma: seçdiyiniz WireGuard serverindən istifadə edir. Əl ilə ayrılmaq onu başqa şəbəkəyə qoşulana qədər dayandırır.',
			'rules.info.apps' => 'Birbaşa tətbiqlər: VPN-dən kənar tətbiqlər birbaşa qoşulur. Banklar çox vaxt VPN ünvanlarını bloklayır, ona görə ödənişlər VPN ilə alınmaya bilər.',
			'rules.info.reconnect' => 'Qalxanı və ya tətbiqləri dəyişmək VPN-i bir anlıq yenidən qoşur.',
			'rules.info.stay' => 'Qoşulu qalın: bəzi telefonlar batareyaya qənaət üçün arxa planda tətbiqləri dayandırır. Həmişə aktiv VPN və məhdudiyyətsiz batareya ayarı G VPN-i işlək saxlayır.',
			'rules.protection' => 'Qoruma',
			'rules.shield' => 'Qalxan',
			'rules.privateDns' => 'VPN-siz Qalxan',
			'rules.privateDnsSub' => 'Şəxsi DNS üçün dns.quad9.net kopyalayın',
			'rules.privateDnsCopied' => 'dns.quad9.net kopyalandı',
			'rules.privateDnsHow' => 'Ayarları açın, Şəxsi DNS axtarın, "Şəxsi DNS provayderinin host adı" seçin və yapışdırın.',
			'rules.stay' => 'Qoşulu qalın',
			'rules.alwaysOn' => 'Həmişə aktiv VPN',
			'rules.alwaysOnSub' => 'G VPN dayanarsa Android onu yenidən başladır',
			'rules.battery' => 'Batareya',
			'rules.batteryOk' => 'Məhdudiyyətsiz',
			'rules.batteryRestricted' => 'Məhdud: arxa planda dayana bilər',
			'rules.autoConnect' => 'Avto qoşulma',
			'rules.autoOff' => 'Söndürülüb',
			'rules.autoOffSub' => 'Yalnız toxunduqda',
			'rules.autoOpen' => 'İctimai Wi-Fi',
			'rules.autoOpenSub' => 'Açıq, WEP və ya girişli şəbəkələr',
			'rules.autoAny' => 'Hər Wi-Fi',
			'rules.autoAnySub' => 'İstənilən Wi-Fi şəbəkəsi',
			'rules.apps' => 'Tətbiqlər',
			'rules.appsDirect' => 'Birbaşa tətbiqlər',
			'rules.appsNone' => 'Bütün tətbiqlər VPN-dən istifadə edir',
			'rules.appsSome' => ({required Object n}) => '${n} tətbiq VPN-dən kənar',
			'rules.appearance' => 'Görünüş',
			'rules.themePhone' => 'Telefon',
			'rules.themeLight' => 'Açıq',
			'rules.themeDark' => 'Tünd',
			'rules.about' => 'Haqqında',
			'apps.title' => 'Birbaşa tətbiqlər',
			'apps.sheetSubtitle' => 'Seçilmiş tətbiqlər VPN-siz qoşulur. Qalan hər şey qorunur.',
			'apps.whyTitle' => 'Tətbiqi niyə kənarda saxlamaq',
			'apps.whyBody' => 'Banklar və ödəniş tətbiqləri çox vaxt VPN ünvanlarını bloklayır, ona görə ödənişlər VPN ilə alınmaya bilər. Bəzi yerli xidmətlər yalnız öz ölkənizdən işləyir.',
			'apps.favouritesBody' => 'Tez-tez dəyişdiyiniz tətbiqləri ulduzlayın; onlar yuxarıda qalır.',
			'apps.whileConnected' => 'Qoşulu olarkən',
			'apps.whileConnectedBody' => 'Bu siyahını dəyişmək VPN-i bir anlıq yenidən qoşur.',
			'apps.search' => ({required Object n}) => '${n} tətbiqdə axtar',
			'apps.skipping' => 'VPN-dən kənar',
			'apps.skippingNone' => 'Heç biri. Bütün tətbiqlər VPN-dən keçir.',
			'apps.protectAgain' => ({required Object app}) => '${app} tətbiqini yenidən qoru',
			'apps.banking' => 'Bank və ödənişlər',
			'apps.bankingFound' => ({required Object n}) => 'VPN-i bloklaya bilən ${n} tətbiq tapıldı',
			'apps.addAll' => 'Hamısını əlavə et',
			'apps.favourites' => 'Seçilmişlər',
			'apps.all' => 'Bütün tətbiqlər',
			'apps.found' => ({required Object n}) => '${n} tapıldı',
			'apps.noMatch' => 'Uyğun tətbiq yoxdur.',
			'apps.showAll' => ({required Object n}) => 'Hamısını göstər (${n})',
			'apps.skips' => 'VPN-dən kənar',
			'apps.unstar' => 'Seçilmişlərdən çıxar',
			'apps.star' => 'Seçilmişlərə əlavə et',
			'location.title' => 'Wi-Fi üçün məkana icazə verin',
			'location.useHome' => 'Wi-Fi adınızı Əsas ekranda göstərin',
			'location.useScan' => 'Yaxındakı şəbəkələri və kanalları yoxlayın',
			'location.private' => 'Bu telefonda qalır. Məkanınız heç vaxt toplanmır.',
			'location.switchTitle' => 'Məkanı aktiv edin',
			'location.switchBody' => 'Məkan söndürüləndə Android Wi-Fi adlarını gizlədir',
			'addServer.clipboardEmpty' => 'Mübadilə buferi boşdur.',
			'addServer.title' => 'Serverinizi əlavə edin',
			'addServer.body' => 'Router, VPS və ya ev serverinizdən WireGuard konfiqurasiyasını yapışdırın.',
			'addServer.nameHint' => 'Ad, məsələn Ev routeri',
			'addServer.paste' => 'Yapışdır',
			'addServer.save' => 'Serveri saxla',
			'addServer.notWireguard' => ({required Object error}) => 'Bu WireGuard konfiqurasiyası deyil: ${error}',
			'button.stop' => 'Dayandır',
			'button.connecting' => 'Qoşulur',
			'button.stopping' => 'Dayanır',
			'button.connect' => 'Qoşul',
			'button.disconnect' => 'Ayrıl',
			'wol.info' => 'Ayarlarında Wake on LAN aktivdirsə, bu Wi-Fi-dakı kompüteri və ya NAS-ı yandırır. Telefonunuz eyni şəbəkədə olmalıdır; əvvəlcə VPN-i söndürün.',
			'wol.badMac' => 'Bu MAC ünvanı deyil. Belə görünür: AA:BB:CC:DD:EE:FF.',
			'wol.sent' => 'Oyatma siqnalı göndərildi. Cihaz bir dəqiqə ərzində açılmalıdır.',
			'wol.title' => 'Wake on LAN',
			'wol.mac' => 'MAC ünvanı',
			'wol.failed' => ({required Object error}) => 'Göndərmək olmadı: ${error}',
			'wol.computer' => 'Kompüter',
			'wol.pick' => 'Oyadılacaq cihazı seçin',
			'wol.waking' => ({required Object name}) => '${name} oyadılır',
			'wol.yours' => 'CİHAZLARINIZ',
			'wol.wakeNamed' => ({required Object name}) => '${name} oyat',
			'wol.removeHint' => 'Silmək üçün cihazı basılı saxlayın',
			'wol.add' => 'CİHAZ ƏLAVƏ ET',
			'wol.name' => 'Ad',
			'wol.saveWake' => 'Saxla və oyat',
			'speed.download' => 'Endirmə',
			'speed.upload' => 'Yükləmə',
			'speed.finding' => 'Server axtarılır',
			'speed.throughVpn' => 'VPN vasitəsilə',
			'speed.directNoVpn' => 'Birbaşa, VPN-siz',
			'speed.title' => 'Sürət testi',
			'speed.stop' => 'Dayandır',
			'speed.start' => 'Testi başlat',
			'speed.again' => 'Yenidən test et',
			'speed.viaVpn' => 'VPN ilə',
			'speed.direct' => 'Birbaşa',
			'speed.mbps' => 'Mbps',
			'speed.ping' => 'PİNG',
			'speed.vsDirect' => 'BİRBAŞA İLƏ',
			'speed.compare' => 'Yaxındakı provayderlərlə müqayisə et',
			'speed.compareSub' => 'Yalnız sürətləri paylaşır, IP-nizi heç vaxt',
			'speed.tierTv' => 'Böyük televizorlar',
			'speed.tierLaptopLarge' => 'Böyük noutbuklar',
			'speed.tierTablet' => 'Planşet və noutbuklar',
			'speed.tierPhone' => 'Telefonlar',
			'speed.tierSmallPhone' => 'Kiçik telefonlar',
			'speed.tierCalls' => 'Zənglər və audio',
			'speed.messagingOnly' => 'Yalnız mesajlaşma',
			'speed.videoQuality' => 'Video keyfiyyəti',
			'speed.preview' => 'ÖNİZLƏMƏ',
			'speed.history' => 'Tarixçə',
			'speed.clear' => 'Təmizlə',
			'speed.viaVpnLower' => 'VPN ilə',
			'speed.directLower' => 'birbaşa',
			'speed.gradeA' => 'Eyni anda bir neçə 4K yayım və video zəng',
			'speed.gradeB' => 'HD yayım və axıcı video zənglər',
			'speed.gradeC' => 'Bir HD yayım; sıx vaxtlarda zənglər kəsilə bilər',
			'speed.gradeD' => 'Gəzinti və mesajlaşma; video çətinlik çəkir',
			'speed.yourCountry' => 'ölkəniz',
			'speed.median' => 'Orta endirmə, son 30 gün',
			'speed.fromUsers' => 'Mbps · G VPN istifadəçilərinin testlərindən',
			'speed.costLittle' => 'VPN az sürət itirir',
			'speed.costNoticeable' => 'Birbaşadan nəzərəçarpacaq dərəcədə yavaş',
			'speed.costMuch' => 'Çox yavaş. Başqa server sınayın',
			'speed.ofDirect' => 'birbaşa sürətinizdən',
			'speed.none' => 'yoxdur',
			'speed.ms' => ({required Object n}) => '${n} ms',
			'speed.previewTier' => ({required Object tier}) => 'ÖNİZLƏMƏ · ${tier}',
			'speed.streamsUpTo' => ({required Object tier, required Object who}) => '${tier} keyfiyyətinə qədər · ${who}',
			'speed.today' => ({required Object time}) => 'Bu gün, ${time}',
			'speed.tests' => ({required Object n}) => '${n} test',
			'speed.gradeVpn' => ({required Object label}) => 'VPN ilə ${label}',
			'speed.gradeIsp' => ({required Object label, required Object isp}) => '${isp} şəbəkəsində ${label}',
			'speed.notEnough' => ({required Object isp}) => '${isp} üçün hələ kifayət qədər test yoxdur',
			'speed.yourProvider' => 'provayderiniz',
			'speed.rankLine' => ({required Object isp, required Object where, required Object rank, required Object of}) => '${where} ərazisində ${isp}: ${of} arasında ${rank}',
			'speed.costLine' => ({required Object note, required Object mbps}) => '${note} · birbaşa ${mbps} Mbps',
			'speed.mbpsValue' => ({required Object v}) => '${v} Mbps',
			'speed.gradeExcellent' => 'Əla',
			'speed.gradeVeryGood' => 'Çox yaxşı',
			'speed.gradeGood' => 'Yaxşı',
			'speed.gradeFair' => 'Orta',
			'speed.gradeSlow' => 'Yavaş',
			'speed.gradeVerySlow' => 'Çox yavaş',
			'router.info' => 'UPnP vasitəsilə routerinizdən cihazların internetə özləri port aça bilib-bilmədiyini soruşur və açdıqlarını göstərir. Yalnız oxuyur, heç nəyi dəyişmir. UPnP-yə ehtiyac yoxdursa (bəzi oyun konsollarına lazımdır), routerdə söndürmək daha təhlükəsizdir.',
			'router.title' => 'Router yoxlaması',
			'router.asking' => 'Routerdən soruşulur',
			'router.again' => 'Yenidən yoxla',
			'router.check' => 'Routeri yoxla',
			'router.off' => 'UPnP söndürülüb',
			'router.offBody' => 'Cihazlar özləri port aça bilməz.',
			'router.onBody' => 'Hazırda onun vasitəsilə açıq port yoxdur.',
			'router.checkEach' => 'Hər birini tanıdığınızı yoxlayın.',
			'router.cgnat' => 'Provayderin paylaşılan ünvanı: internetdən əlçatan deyil.',
			'router.noDescription' => 'Təsvir yoxdur',
			'router.opened' => ({required Object n}) => 'Cihazların açdığı ${n} port',
			'router.mapping' => ({required Object proto, required Object host}) => '${proto} → ${host}',
			'router.upnpOn' => 'UPnP aktivdir',
			'router.routerLabel' => 'Router',
			'router.internetAddress' => 'İnternet ünvanı',
			'router.openedBy' => 'Cihazların açdığı',
			'network.title' => 'Bu şəbəkə',
			'network.wifi' => 'Wi-Fi',
			'network.mobile' => 'Mobil internet',
			'network.ethernet' => 'Ethernet',
			'network.offline' => 'Oflayn',
			'network.risky' => 'Riskli şəbəkə. Burada VPN-ə qoşulun.',
			'network.review' => 'Etibar etməzdən əvvəl baxmağa dəyər.',
			'network.covered' => 'VPN ilə qorunur.',
			'network.safe' => 'Bu şəbəkə təhlükəsiz görünür.',
			'network.mobileSentence' => 'Mobil internet.',
			'network.notConnected' => 'Qoşulmayıb.',
			'network.showName' => 'Adı göstər',
			'network.sitesSee' => 'Saytlar görür',
			'network.provider' => 'Provayder',
			'network.location' => 'Məkan',
			'network.couldNotCheck' => 'Yoxlamaq olmadı',
			'network.checking' => 'Yoxlanılır',
			'network.signal' => 'Siqnal',
			'network.linkSpeed' => 'Bağlantı sürəti',
			'network.gateway' => 'Şlüz',
			'network.none' => 'Yoxdur',
			'network.privateDns' => 'Şəxsi DNS',
			'network.automatic' => 'Avtomatik',
			'network.off' => 'Söndürülüb',
			'network.metered' => 'Limitli',
			'network.yes' => 'Bəli',
			'network.no' => 'Xeyr',
			'network.readFailed' => ({required Object error}) => 'Şəbəkəni oxumaq olmadı: ${error}',
			'devices.info' => 'Wi-Fi şəbəkənizin diapazonundakı hər ünvanı yoxlayır və cihazlardan özlərini tanıtmağı xahiş edir. İmtina edən cihaz da sayılır: imtina onun orada olduğunu sübut edir.\n\nAdlar: cihazların yaydığı məlumatlardan (Bonjour, UPnP, Windows adları) və routerinizdən.\n\nNaməlum cihazlar: Android aparat ünvanlarını tətbiqlərdən gizlədir, ona görə adı olmayan susqun cihazı tanımaq olmur. Onlar üçün routerin cihaz siyahısına baxın.\n\nYeni: bu şəbəkənin son yoxlamasında görünməyən cihaz.',
			'devices.needWifi' => 'Əvvəlcə Wi-Fi şəbəkəsinə qoşulun.',
			'devices.title' => 'Cihazlar',
			'devices.again' => 'Yenidən yoxla',
			'devices.looking' => 'Cihazlar axtarılır',
			'devices.all' => 'Hamısı',
			'devices.phones' => 'Telefonlar',
			'devices.tvs' => 'Televizorlar',
			'devices.computers' => 'Kompüterlər',
			'devices.other' => 'Digər',
			'devices.thisPhone' => 'Bu telefon',
			'devices.router' => 'Router',
			'devices.unknown' => 'Naməlum cihaz',
			'devices.address' => 'Ünvan',
			'devices.answersIn' => 'Cavab müddəti',
			'devices.type' => 'Növ',
			'devices.newBadge' => 'YENİ',
			'devices.scanning' => ({required Object n}) => '254-dən ${n} yoxlanılır',
			'devices.newSince' => ({required Object n}) => 'Son yoxlamadan bəri ${n} yeni',
			'devices.ms' => ({required Object n}) => '${n} ms',
			'devices.cameras' => 'Kameralar',
			'devices.device' => 'Cihaz',
			'devices.online' => 'Onlayn',
			'devices.model' => 'Model',
			'devices.announced' => 'Özünü belə tanıdır',
			'devices.services' => 'AÇIQ XİDMƏTLƏR',
			'devices.checkingServices' => 'Xidmətlər yoxlanılır',
			'devices.noServices' => 'Ümumi xidmətlərdən heç biri cavab vermir',
			'devices.rename' => 'Adını dəyiş',
			'devices.save' => 'Saxla',
			'devices.kinds.phone' => 'Telefon',
			'devices.kinds.computer' => 'Kompüter',
			'devices.kinds.tv' => 'Televizor',
			'devices.kinds.speaker' => 'Dinamik',
			'devices.kinds.printer' => 'Printer',
			'devices.kinds.camera' => 'Kamera',
			'devices.kinds.smartHome' => 'Ağıllı ev',
			'devices.kinds.router' => 'Router',
			'devices.kinds.unknown' => 'Tanıdılmayıb',
			'devices.details' => 'Şəbəkə təfərrüatları',
			'devices.listView' => 'Siyahı',
			'devices.meshView' => 'Şəbəkə xəritəsi',
			'devices.offlineHeading' => 'Oflayn',
			'devices.seen' => ({required Object when}) => 'Görünüb ${when}',
			'devices.agoMinutes' => ({required Object n}) => '${n} dəq əvvəl',
			'devices.agoHours' => ({required Object n}) => '${n} saat əvvəl',
			'devices.agoDays' => ({required Object n}) => '${n} gün əvvəl',
			'devices.throughVpn' => 'VPN vasitəsilə',
			'devices.closer' => 'Yaxın = daha tez cavab verir',
			'devices.yours' => 'Bu sizindir?',
			'devices.mine' => 'Mənimdir',
			'devices.notMine' => 'Mənim deyil',
			'devices.whatIsIt' => 'Bu nədir?',
			'devices.ourGuess' => ({required Object kind}) => 'Təxminimiz: ${kind}',
			'devices.groupPersonal' => 'Telefonlar və kompüterlər',
			'devices.groupHome' => 'Ev və media',
			'devices.groupNetwork' => 'Şəbəkə və ağıllı ev',
			'devices.onlineCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} onlayn', other: '${n} onlayn', ), 
			'devices.offlineCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} oflayn', other: '${n} oflayn', ), 
			'devices.toConfirm' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} təsdiq gözləyir', other: '${n} təsdiq gözləyir', ), 
			'ping.askTitle' => 'Hosta ping göndər',
			'ping.askHint' => 'example.com və ya 192.168.1.10',
			'ping.title' => 'Ping',
			'ping.router' => 'Router',
			'ping.pause' => 'Fasilə',
			'ping.start' => 'Başla',
			'ping.host' => 'Host',
			'ping.live' => 'Canlı',
			'ping.ago' => '60 san əvvəl',
			'ping.min' => 'MİN',
			'ping.avg' => 'ORTA',
			'ping.jitter' => 'JİTTER',
			'ping.loss' => 'İTKİ',
			'ping.goodFor' => 'Bunun üçün kifayətdir',
			'ping.calls' => 'Video zənglər',
			'ping.games' => 'Onlayn oyunlar',
			'ping.streaming' => 'Yayım',
			'ping.great' => 'Əla',
			'ping.okay' => 'Normal',
			'ping.poor' => 'Zəif',
			'ping.lost' => 'itdi',
			'ping.now' => 'indi',
			'status.info' => 'Hər xidmətə üç dəfə qoşulur və ən sürətli cavabı göstərir.\n\nBurada bloklanıb: birbaşa cavab verməyən, amma VPN ilə işləyən xidmət şəbəkəniz və ya ölkəniz tərəfindən bloklanıb.\n\nTarixçə: bu telefondan son 24 saatın yoxlamaları, yalnız bu telefonda saxlanılır.',
			'status.title' => 'Xidmət vəziyyəti',
			'status.checking' => 'Yoxlanılır',
			'status.again' => 'Yenidən yoxla',
			'status.viaVpn' => 'VPN ilə yoxlanıldı',
			'status.direct' => 'Birbaşa yoxlanıldı',
			'status.favourites' => 'Seçilmişlər',
			'status.edit' => 'Redaktə et',
			'status.last24' => 'Son 24 saat',
			'status.ago' => '24 saat əvvəl',
			'status.all' => 'Bütün xidmətlər',
			'status.pickFour' => 'Dördə qədər seçin',
			'status.outage' => 'VPN ilə də: çox güman ki, nasazlıq',
			'status.blocked' => 'Bu şəbəkədə bloklana bilər',
			'status.connect' => 'Qoşul',
			'status.blockedShort' => 'Bloklanıb',
			'status.now' => 'indi',
			'status.checks' => ({required Object n}) => '${n} yoxlama',
			'status.andMore' => ({required Object first, required Object n}) => '${first} və daha ${n}',
			'status.notReachable' => ({required Object who}) => '${who} əlçatan deyil',
			'tools.wifi' => 'Wi-Fi',
			'tools.mobile' => 'Mobil internet',
			'tools.ethernet' => 'Ethernet',
			'tools.checking' => 'Yoxlanılır',
			'tools.offline' => 'Oflayn',
			'tools.title' => 'Alətlər',
			'tools.networkDesc' => 'Təhlükəsizlik yoxlaması, saytların gördüyü, siqnal, router və DNS.',
			'tools.internet' => 'İnternet',
			'tools.speed' => 'Sürət testi',
			'tools.speedDesc' => 'Endirmə, yükləmə və video keyfiyyəti',
			'tools.ping' => 'Ping',
			'tools.pingDesc' => 'Canlı cavab müddəti və jitter',
			'tools.status' => 'Xidmət vəziyyəti',
			'tools.statusDesc' => 'Tətbiq burada əlçatandır, yoxsa bloklanıb?',
			'tools.trace' => 'Traceroute',
			'tools.traceDesc' => 'Sayta gedən yolda hər dayanacaq',
			'tools.security' => 'Bu şəbəkə',
			'tools.devices' => 'Bu şəbəkədəki cihazlar',
			'tools.devicesDesc' => 'Wi-Fi-nizdə kim var',
			'tools.router' => 'Router yoxlaması',
			'tools.routerDesc' => 'Cihazlarınızın açdığı portlar',
			'tools.ports' => 'Açıq portlar',
			'tools.portsDesc' => 'Cihaz və ya serverdə riskli portlar',
			'tools.utilities' => 'Köməkçi alətlər',
			'tools.wifiScanner' => 'Wi-Fi skaneri',
			'tools.wifiDesc' => 'Ətrafdakı şəbəkələr və ən boş kanal',
			'tools.wol' => 'Wake on LAN',
			'tools.wolDesc' => 'Bu şəbəkədəki kompüteri yandırın',
			'tools.passwordCheck' => 'Parol yoxlaması',
			'tools.passwordCheckDesc' => 'Sızdırılıbmı?',
			'tools.linkCheck' => 'Keçid yoxlaması',
			_ => null,
		} ?? switch (path) {
			'tools.linkCheckDesc' => 'Açmaq təhlükəsizdirmi?',
			'tools.breaches' => 'Məlumat sızmaları',
			'tools.breachesDesc' => 'Son vaxtlar nə sızıb',
			'tools.blocked' => 'Nə bloklanıb',
			'tools.blockedDesc' => 'Bu şəbəkədə bloklanmış saytlar',
			'tools.helpTitle' => 'Kiməsə qoşulmağa kömək edin',
			'tools.helpDesc' => 'Bloklanmış ölkələrdəki insanlarla bir az trafik paylaşın',
			'tools.helpInfo' => 'Telefonunuz Tor şəbəkəsi üçün könüllü körpü olan Snowflake-ə çevrilir. Tor-un bloklandığı ölkələrdəki insanlar azad internetə onun vasitəsilə qoşulur. Onlar trafikinizi və ya kontaktlarınızı görə bilməz, siz də onların nə açdığını görmürsünüz. Defolt olaraq yalnız limitsiz Wi-Fi-da və şarj olunarkən işləyir, aylıq limitinizdə dayanır. Kömək edilənlər telefonunuz vasitəsilə qoşulan insanları sayır; onlar haqqında başqa heç nə saxlanmır.',
			'tools.helpOnNow' => 'İndi kömək edir',
			'tools.helpWaitingWifi' => 'Wi-Fi gözlənilir',
			'tools.helpWaitingCharging' => 'Şarj gözlənilir',
			'tools.helpLimitReached' => 'Aylıq limitə çatıldı',
			'tools.helpStarting' => 'Başlayır',
			'tools.helpedToday' => 'Bu gün kömək',
			'tools.helpThisMonth' => 'Bu ay',
			'tools.helpShared' => 'Paylaşılıb',
			'tools.helpWifiOnly' => 'Yalnız Wi-Fi-da',
			'tools.helpChargingOnly' => 'Yalnız şarj olunarkən',
			'tools.helpDataLimit' => 'Trafik limiti',
			'tools.helpNoLimit' => 'Limitsiz',
			'trace.info' => 'Hər dayanacaq trafikinizin sayta gedərkən keçdiyi bir routerdir.\n\nSusqun dayanacaqlar: bir çox router bu sorğulara heç cavab vermir. Bu normaldır, nasazlıq deyil.\n\nVPN aktivdirsə: yol tunelin içindən başlayır, ona görə şəbəkəniz və provayderiniz gizlənir.\n\nNecə: tətbiqlər bu paketləri birbaşa göndərə bilmədiyindən Android-in öz ping alətindən dayanacaq limiti ilə istifadə edir.',
			'trace.title' => 'Traceroute',
			'trace.stop' => 'Dayandır',
			'trace.trace' => 'İzlə',
			'trace.again' => 'Yenidən izlə',
			'trace.destination' => 'Təyinat',
			'trace.hops' => 'DAYANACAQLAR',
			'trace.answered' => 'CAVAB VERDİ',
			'trace.total' => 'CƏMİ',
			'trace.thisPhone' => 'Bu telefon',
			'trace.silentOne' => '1 susqun dayanacaq',
			'trace.yourRouter' => 'Routeriniz',
			'trace.ms' => ({required Object n}) => '${n} ms',
			'trace.silentMany' => ({required Object n}) => '${n} susqun dayanacaq',
			'trace.hop' => ({required Object n}) => 'Dayanacaq ${n}',
			'trace.slowest' => ({required Object ms, required Object hop}) => 'Gecikmənin çoxu, ${ms} ms, ${hop}-cü dayanacaqda əlavə olunur: adətən ölkələr arasındakı uzun kabel və ya sıx xətt.',
			'trace.popular' => 'POPULYAR',
			'trace.recent' => 'SON',
			'trace.clearRecent' => 'Sonuncuları təmizlə',
			'trace.hopsCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} dayanacaq', other: '${n} dayanacaq', ), 
			'ports.ftpNote' => 'Parolları şifrələmədən göndərir.',
			'ports.sshNote' => 'Uzaqdan giriş. Siz quraşdırmısınızsa normaldır.',
			'ports.telnetNote' => 'Şifrəsiz uzaqdan giriş; botnetlərin sevimlisi.',
			'ports.dnsNote' => 'Routerdə normaldır.',
			'ports.web' => 'Veb (HTTP)',
			'ports.webNote' => 'Adətən routerin idarəetmə səhifəsi.',
			'ports.webTls' => 'Veb (HTTPS)',
			'ports.smb' => 'Windows fayl paylaşımı',
			'ports.smbNote' => 'Heç vaxt internetə açıq olmamalıdır.',
			'ports.rtsp' => 'RTSP kamera yayımı',
			'ports.rtspNote' => 'Burada kamera yayım edə bilər.',
			'ports.upnpNote' => 'Cihazlara router portlarını özləri açmağa imkan verir.',
			'ports.rdp' => 'Uzaq iş masası',
			'ports.rdpNote' => 'Geniş yayılmış müdaxilə yolu.',
			'ports.vncNote' => 'Ekran paylaşımı, çox vaxt parolsuz.',
			'ports.tr069Note' => 'Provayderin uzaqdan idarəetməsi.',
			'ports.webAlt' => 'Veb (alt)',
			'ports.webAltTls' => 'Veb (alt HTTPS)',
			'ports.title' => 'Açıq portlar',
			'ports.check' => 'Portları yoxla',
			'ports.address' => 'Cihaz və ya server ünvanı',
			'ports.risky' => 'RİSKLİ',
			'ports.review' => 'BAXIN',
			'ports.normal' => 'NORMAL',
			'ports.info' => ({required Object n}) => 'Ev routerləri və cihazlarında önəmli olan ${n} portu yoxlayır və hər açıq portu izah edir.\n\nYalnız sizə məxsus və ya idarə etdiyiniz cihaz və serverləri yoxlayın.',
			'ports.checking' => ({required Object n}) => '${n} port yoxlanılır',
			'ports.yourRouter' => ({required Object ip}) => 'Routeriniz ${ip}',
			'ports.noneOpen' => ({required Object host}) => '${host} üzərində ümumi port açıq deyil.',
			'ports.summary' => ({required Object open, required Object n}) => '${n} yoxlanılandan ${open} açıq',
			'ports.riskyCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} riskli', other: '${n} riskli', ), 
			'ports.noneRisky' => 'Riskli heç nə yoxdur',
			'wifi.title' => 'Wi-Fi skaneri',
			'wifi.allow' => 'Wi-Fi yoxlamasına icazə ver',
			'wifi.needsPermission' => 'Məkan icazəsi tələb olunur.',
			'wifi.scanning' => 'Yoxlanılır',
			'wifi.again' => 'Yenidən yoxla',
			'wifi.failed' => 'Yoxlama alınmadı',
			'wifi.none' => 'Şəbəkə tapılmadı. Məkan xidmətləri söndürülmüş ola bilər.',
			'wifi.hidden' => 'Gizli şəbəkə',
			'wifi.nearby' => ({required Object n}) => 'Yaxında ${n} şəbəkə',
			'wifi.permissionInfo' => 'Android yaxındakı Wi-Fi şəbəkələrini yalnız məkan icazəsi olan tətbiqlərə göstərir. G VPN ondan yalnız bu telefonda şəbəkələri siyahılamaq üçün istifadə edir.',
			'wifi.info' => 'Telefonun son yoxlamasındakı şəbəkələri göstərir. Android dəqiqədə yalnız bir neçə yoxlamaya icazə verir, ona görə tez təkrar yoxlama eyni siyahını göstərə bilər. Tövsiyə olunan kanal üst-üstə düşməyən 1, 6 və 11 kanallarından ən boşudur.',
			'wifi.airMap' => 'Efir xəritəsi',
			'wifi.channels' => 'Kanallar',
			'wifi.list' => 'Siyahı',
			'wifi.secure' => 'Qorunur',
			'wifi.weakLabel' => 'Zəif',
			'wifi.openLabel' => 'Açıq',
			'wifi.sizeIsWidth' => 'Ölçü = kanal eni',
			'wifi.strongest' => 'ƏN GÜCLÜ',
			'wifi.openNearby' => 'YAXINDA AÇIQ',
			'wifi.onYourChannel' => 'KANALINIZDA',
			'wifi.noneNearby' => 'Yoxdur',
			'wifi.verdictOpen' => 'Yaxında olan hər kəs göndəriləni oxuya bilər',
			'wifi.verdictWep' => 'Köhnə qoruma, asan qırılır',
			'wifi.verdictWpa' => 'Köhnə qoruma',
			'wifi.verdictWps' => 'WPS aktivdir: daxil olmaq daha asandır',
			'wifi.verdictGood' => 'Yaxşı qorunur',
			'wifi.maker' => 'İstehsalçı',
			'wifi.address' => 'Aparat ünvanı',
			'wifi.privateAddress' => 'Məxfilik üçün router tərəfindən uydurulub',
			'wifi.you' => 'Siz',
			'wifi.onClear' => ({required Object name}) => '${name} boş kanaldadır',
			'wifi.move' => ({required Object name, required Object n}) => '${name} şəbəkəsini ${n} kanalına keçirin',
			'wifi.clear' => 'Boş',
			'wifi.busy' => 'Məşğul',
			'wifi.crowded' => 'Sıx',
			'wifi.allBands' => 'Bütün diapazonlar',
			'wifi.openOnly' => 'Yalnız açıq',
			'wifi.count' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} şəbəkə', other: '${n} şəbəkə', ), 
			'errors.notAuthorized' => 'VPN icazəsi verilmədi.',
			'errors.turnedOff' => 'VPN sistem və ya başqa tətbiq tərəfindən söndürüldü.',
			'errors.busy' => 'İcazə sorğusu artıq açıqdır.',
			'errors.cancelled' => 'Qoşulma ləğv edildi.',
			'errors.badConfig' => ({required Object error}) => 'Bu server konfiqurasiyası etibarsızdır: ${error}',
			'errors.timeout' => 'Server cavab vermədi.',
			'errors.refused' => 'Server qoşulmanı rədd etdi.',
			'errors.failed' => ({required Object error}) => 'Qoşulmaq olmadı: ${error}',
			'errors.tryAnother' => 'İcma serverləri gəlib-gedir; başqasını sınayın.',
			'errors.downloadFailed' => 'Bu serverin ayarlarını endirmək olmadı. Bağlantınızı yoxlayın və ya başqa server seçin.',
			'scan.mobile' => 'Mobil internet',
			'scan.ping' => 'PİNG',
			'scan.noReply' => 'Cavab yoxdur',
			'scan.dns' => 'DNS',
			'scan.dnsQuad9' => 'Quad9, tunel',
			'scan.dnsTunnel' => 'Tunelin içində',
			'scan.privateDns' => 'Şəxsi DNS',
			'scan.dnsIsp' => 'Provayder: görünür',
			'scan.network' => 'ŞƏBƏKƏ',
			'scan.offline' => 'Oflayn',
			'scan.open' => 'Açıq, parolsuz',
			'scan.wep' => 'WEP, sındırılıb',
			'scan.owe' => 'Açıq, şifrəli',
			'scan.enterprise' => 'Korporativ',
			'scan.unknown' => 'Naməlum',
			'scan.wifi' => 'WI-FI',
			'scan.signIn' => 'Giriş səhifəsi',
			'scan.ms' => ({required Object n}) => '${n} ms',
			'scan.covered' => ({required Object what}) => '${what}, qorunur',
			'legal.privacy' => 'Məxfilik siyasəti',
			'legal.terms' => 'İstifadə şərtləri',
			'legal.licences' => 'Açıq mənbə lisenziyaları',
			'update.ready' => 'Yeniləmə hazırdır',
			'update.restart' => 'Yenidən başlat',
			'details.share' => 'Paylaş',
			'details.connectedFor' => ({required Object n}) => 'QOŞULUB · ${n} DƏQ',
			'details.notConnected' => 'QOŞULMAYIB',
			'details.downloaded' => 'ENDİRİLİB',
			'details.uploaded' => 'YÜKLƏNİB',
			'details.lastUsed' => 'SON İSTİFADƏ',
			'details.connection' => 'Bağlantı',
			'details.protocol' => 'Protokol',
			'details.address' => 'Ünvanınız',
			'details.dns' => 'DNS',
			'details.routes' => 'Marşrutlar',
			'details.allTraffic' => 'Bütün trafik',
			'details.someRoutes' => ({required Object n}) => '${n} şəbəkə',
			'details.keepalive' => 'Keepalive',
			'details.serverKey' => 'Server açarı',
			'details.copy' => 'Kopyala',
			'details.copied' => 'Kopyalandı',
			'details.manage' => 'İdarə et',
			'details.export' => 'Ehtiyat üçün ixrac et',
			'details.exportSub' => 'Bütün serverləriniz bir faylda',
			'share.title' => ({required Object name}) => '${name} paylaş',
			'share.sameKey' => 'Bu, telefonun açarını paylaşır. Ona sahib olan hər kəs serverinizdən sizin adınızdan istifadə edə bilər və eyni anda yalnız bir cihaz qoşula bilər.',
			'share.scanHint' => 'Digər telefonda: G VPN, Serverlər, QR skan et. Saxlanmış şəkil də işləyir.',
			'share.saveImage' => 'Şəkli saxla',
			'share.send' => 'Göndər',
			'share.appTitle' => 'G VPN-i paylaş',
			'share.appInfo' => 'Google Play-ə çatmaq çətin olan yerlərdə tətbiqin özünü göndərin: Nearby Share və ya Bluetooth ilə telefondan telefona keçir, internet lazım deyil. Digər telefon bu mənbədən quraşdırmaya icazə istəyə bilər. Əks halda keçid göndərin və ya kodu skan etdirin.',
			'share.appScanHint' => 'Google Play-də açmaq üçün skan edin',
			'share.appSendApp' => 'Tətbiqi göndər',
			'share.appSendAppSub' => ({required Object size}) => 'İnternet lazım deyil · ${size}',
			'share.appDownload' => 'Endirmə keçidi göndər',
			'share.appDownloadSub' => 'Google Play olmadan işləyir',
			'share.appSendLink' => 'Keçid göndər',
			'share.appSendLinkSub' => 'Google Play keçidi',
			'share.appMessage' => ({required Object url}) => 'G VPN: pulsuz VPN və Onion rejimi. ${url}',
			'add.title' => 'Server əlavə et',
			'add.subtitle' => 'İstənilən WireGuard serveri: router, VPS və ya ev serveri.',
			'add.camera' => 'Kamera ilə skan et',
			'add.cameraSub' => 'Başqa ekrandakı QR',
			'add.image' => 'Şəkildən',
			'add.imageSub' => 'Ekran görüntüsü və ya saxlanmış foto',
			'add.noQr' => 'Bu şəkildə QR kodu tapılmadı.',
			'add.tip' => 'QR-u WhatsApp və ya Telegram-da aldınız? Şəkildə Paylaş toxunun və G VPN seçin.',
			'backup.restored' => ({required Object n}) => '${n} server bərpa olundu',
			'backup.nothingNew' => 'Bu serverlər artıq buradadır',
			'gs.proRequired' => 'G Servers G VPN Pro abunəçiləri üçündür.',
			'gs.off' => 'G Servers hazırda söndürülüb.',
			'gs.network' => 'G Servers-ə çatmaq olmadı. Bağlantınızı yoxlayın və yenidən cəhd edin.',
			'gs.active' => 'AKTİV',
			'gs.servers' => 'G Servers',
			'gs.busy' => ({required Object n}) => '${n}% məşğul',
			'gs.offline' => 'Oflayn',
			'gs.devices' => 'Cihazlarınız',
			'gs.subtitle' => ({required Object country}) => 'G Server · ${country} · WireGuard',
			'gs.busyLabel' => 'MƏŞĞULLUQ',
			'gs.status' => 'VƏZİYYƏT',
			'gs.online' => 'Onlayn',
			'gs.onThisServer' => 'Bu serverdə',
			'gs.thisPhone' => 'Bu telefon',
			'gs.added' => 'Əlavə olunub · açar burada yaradılıb',
			'gs.notAdded' => 'Qoşulanda əlavə olunur',
			'gs.logs' => 'Fəaliyyət qeydləri',
			'gs.noneKept' => 'Saxlanmır',
			'gs.privacy' => 'Server bu telefonu yalnız açıq açarına görə tanıyır. Ziyarət etdiyiniz saytların və göndərdiyiniz trafikin qeydini saxlamır.',
			'gs.stepPro1' => 'G VPN-i həmin Google hesabı ilə daxil olunmuş telefona quraşdırın.',
			'gs.stepPro2' => 'Pro bölməsini açın. Pro özü açılır, ya da Bərpa et toxunun.',
			'gs.step3' => 'Qoşul toxunun. Telefon açarını yaradır və G Servers-ə əlavə olunur. QR yox, kod yox.',
			'gs.stepFree1' => 'G VPN-i telefona quraşdırın.',
			'gs.stepFree2' => 'Pro bölməsini açın.',
			'gs.devicesIntroPro' => 'Pro Google hesabınızla gəlir. Hər telefonun öz açarı var, ona görə bir-birini heç vaxt ayırmırlar.',
			'gs.devicesIntroFree' => 'Hər telefonun öz açarı var, ona görə bir-birini heç vaxt ayırmırlar.',
			'gs.otherPhone' => 'Başqa telefon',
			'gs.lastConnected' => ({required Object when}) => 'Son qoşulma ${when}',
			'gs.noDevices' => 'Bir dəfə G Server-ə qoşulun, telefonlarınız burada görünəcək.',
			'gs.addTitle' => 'Telefon əlavə et və ya yenidən quraşdır',
			'gs.idle' => ({required Object n}) => '${n} gün qoşulmayan telefon G Servers-dən avtomatik çıxarılır, ona görə köhnə və ya yenidən quraşdırılmış telefon yer tutmur.',
			'gs.limitNote' => ({required Object n}) => 'Plan üzrə ${n} telefona qədər.',
			'gs.fullTitle' => ({required Object n}) => 'Bütün ${n} yer doludur',
			'gs.fullBody' => 'Artıq istifadə etmədiyiniz telefonu çıxarın, bu telefon dərhal qoşulacaq.',
			'gs.busyNow' => 'Hazırda çox yeni telefon var. Bir azdan yenidən cəhd edin.',
			'gs.serverFull' => 'Bu server doludur. Başqa G Server sınayın.',
			'gs.ping' => 'PİNG',
			'gs.last24' => 'Məşğulluq, son 24 saat',
			'gs.noHistory' => 'Server gün ərzində istifadə olunduqca qrafik dolur.',
			'gs.chartLabel' => ({required Object max}) => 'Son 24 saatda məşğulluq, ən çox ${max} faiz',
			'gs.hoursAgo' => '24 saat əvvəl',
			'gs.now' => 'İndi',
			'gs.included' => 'Daxildir',
			'gs.perkServers' => 'Sürətli, məxfi serverlər',
			'gs.perkServersSub' => 'WireGuard, bizim tərəfimizdən, fəaliyyət qeydi olmadan',
			'gs.perkLinks' => 'Limitsiz keçid yoxlamaları',
			'gs.perkLinksSub' => 'Sizə göndərilən hər keçidi yoxlayın',
			'gs.devicesOf' => ({required Object used, required Object limit}) => 'Cihazlarınız · ${limit} yerdən ${used}',
			'gs.eachKey' => 'Hər telefonun öz açarı var',
			'gs.connected' => 'Qoşulub',
			'gs.bestNow' => 'İNDİ SİZİN ÜÇÜN ƏN YAXŞISI',
			'gs.logsShort' => 'QEYDLƏR',
			'gs.howConnects' => 'Necə qoşulur',
			'gs.howConnectsInfo' => 'Standart adi WireGuard-dır: ən sürətlisi.\n\nGizli bunun VPN olduğunu VPN-i bloklayan şəbəkələrdən gizlədir. Əvvəlcə məşhur sayta adi HTTPS kimi görünən Reality-ni, sonra izləri silinmiş WireGuard olan AmneziaWG-ni sınayır.\n\nAvto VPN-in geniş bloklandığı yerlərdə əvvəlcə Gizli, başqa yerlərdə Standart istifadə edir və Standart keçməsə özü Gizli rejimə keçir.',
			'gs.modeAuto' => 'Avto',
			'gs.modeAutoSub' => 'Burada ən yaxşı',
			'gs.modeStandard' => 'Standart',
			'gs.modeStandardSub' => 'Ən sürətli',
			'gs.modeStealth' => 'Gizli',
			'gs.modeStealthSub' => 'Bloklamaq çətindir',
			'gs.stealthVia' => ({required Object way}) => 'Gizli · ${way}',
			'map.open' => 'Xəritəni aç',
			'map.searchCountries' => 'Ölkə axtar',
			'map.noMatch' => 'Uyğun ölkə yoxdur',
			'map.locate' => 'Məkanım',
			'map.list' => 'Siyahı',
			'map.map' => 'Xəritə',
			'map.freeServers' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} pulsuz server', other: '${n} pulsuz server', ), 
			'map.grade.fast' => 'Sürətli',
			'map.grade.good' => 'Yaxşı',
			'map.grade.slow' => 'Yavaş',
			'map.switchTo' => 'Keç',
			'map.freeServer' => ({required Object n}) => 'Pulsuz server ${n}',
			'map.best' => 'ƏN YAXŞI',
			'map.gServers' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} G Server', other: '${n} G Server', ), 
			'stats.thisWeek' => 'Bu həftə',
			'stats.time' => 'Vaxt',
			'stats.data' => 'Trafik',
			'stats.protected' => 'qorunub',
			'stats.throughVpn' => 'VPN vasitəsilə',
			'stats.seeDetails' => 'Təfərrüatlara bax',
			'stats.title' => 'Statistika',
			'stats.week' => 'Həftə',
			'stats.month' => 'Ay',
			'stats.protectedLabel' => 'QORUNUB',
			'stats.dataUsed' => 'İSTİFADƏ OLUNAN TRAFİK',
			'stats.byServer' => 'SERVERƏ GÖRƏ',
			'stats.onPhone' => 'Yalnız bu telefonda saxlanılır',
			'stats.reset' => 'Sıfırla',
			'stats.resetTitle' => 'Statistika sıfırlansın?',
			'stats.resetBody' => 'Bu telefondakı qorunma vaxtını və trafiki silir. Geri qaytarmaq olmaz.',
			'stats.hm' => ({required Object h, required Object m}) => '${h} saat ${m} dəq',
			'stats.m' => ({required Object m}) => '${m} dəq',
			'stats.empty' => 'Saymağa başlamaq üçün qoşulun.',
			'recents.title' => 'Sonuncular',
			'recents.allServers' => 'Bütün serverlər',
			'recents.free' => 'Pulsuz server',
			'recents.yours' => 'Serveriniz',
			'recents.gserver' => 'G Server',
			'presets.title' => 'Hazır ayarlar',
			'presets.all' => 'Hamısı',
			'presets.newPreset' => 'Yeni hazır ayar',
			'presets.edit' => 'Hazır ayarı redaktə et',
			'presets.name' => 'Ad',
			'presets.namePlaceholder' => 'Mənim ayarım',
			'presets.server' => 'SERVER',
			'presets.fastestOption' => 'Ən sürətli',
			'presets.countryOption' => 'Ölkə',
			'presets.pickCountry' => 'Ölkə seçin',
			'presets.skipMyCountry' => 'Ölkəmi keç',
			'presets.notMine' => 'mənim ölkəm deyil',
			'presets.protocol' => 'PROTOKOL',
			'presets.auto' => 'Avto',
			'presets.tryNext' => 'Bloklansa, növbəti serveri sına',
			'presets.shield' => 'QALXAN',
			'presets.followRules' => 'Qaydalardakı kimi',
			'presets.allApps' => 'Bütün tətbiqlər VPN-dən keçir',
			'presets.allAppsShort' => 'bütün tətbiqlər',
			'presets.save' => 'Saxla',
			'presets.delete' => 'Sil',
			'presets.reset' => 'Defolta qaytar',
			'presets.none' => 'Hazırda bu ayara uyğun pulsuz server yoxdur.',
			'presets.where' => 'Harada',
			'presets.protection' => 'Qoruma',
			'presets.connection' => 'Bağlantı',
			'presets.newChip' => 'Yeni',
			'presets.names.fastest' => 'Ən sürətli',
			'presets.names.unblock' => 'Blokdan çıxar',
			'presets.names.streaming' => 'Yayım',
			'presets.names.privacy' => 'Maksimum məxfilik',
			'shield.title' => 'Qalxan',
			'shield.sub' => 'Qoşulu olarkən işləyir',
			'shield.off' => 'Söndürülüb',
			'shield.offSub' => 'Serverin öz DNS-i',
			'shield.malware' => 'Zərərli proqram',
			'shield.malwareSub' => 'Zərərli və fişinq saytlarını bloklayır',
			'shield.family' => 'Zərərli və böyüklər üçün saytlar',
			'shield.familySub' => 'Böyüklər üçün məzmunu da bloklayır',
			'shield.custom' => 'Fərdi DNS',
			'shield.customSub' => 'Öz DNS serverləriniz',
			'shield.customHint' => 'IP ünvanı, məsələn 1.1.1.1',
			'shield.invalid' => 'Bir və ya iki IP ünvanı daxil edin.',
			'checks.title' => 'Təhlükəsizlik yoxlamaları',
			'checks.password' => 'Parol',
			'checks.link' => 'Keçid',
			'checks.pwTitle' => 'Sızdırılıbmı?',
			'checks.pwHint' => 'Yoxlanılacaq parol',
			'checks.showPassword' => 'Parolu göstər',
			'checks.hidePassword' => 'Parolu gizlət',
			'checks.check' => 'Yoxla',
			'checks.leaked' => 'Sızmalarda tapıldı',
			'checks.seen' => ({required Object n}) => '${n} dəfə görünüb',
			'checks.leakedAdvice' => 'İstifadə etdiyiniz hər yerdə dəyişin, e-poçt və bankdan başlayın.',
			'checks.notFound' => 'Məlum sızmalarda yoxdur',
			'checks.notFoundAdvice' => 'Yaxşı əlamətdir, amma zəmanət deyil. Hər hesab üçün fərqli parol istifadə edin.',
			'checks.failed' => 'Yoxlamaq olmadı. Yenidən cəhd edin.',
			'checks.private' => 'Parolunuz heç vaxt bu telefondan çıxmır',
			'checks.linkTitle' => 'Bu keçid təhlükəsizdirmi?',
			'checks.linkHint' => 'Yoxlanılacaq keçid',
			'checks.paste' => 'Yapışdır',
			'checks.danger' => 'Təhlükəli keçid',
			'checks.dangerAdvice' => 'Açmayın və heç bir məlumat daxil etməyin.',
			'checks.clear' => 'Məlum zərərli və fişinq siyahılarında yoxdur',
			'checks.clearAdvice' => 'Hər yerdə daxil olmazdan əvvəl yenə də ünvana baxın.',
			'checks.goesTo' => 'Aparır',
			'checks.redirects' => 'Yönləndirmələr',
			'checks.invalid' => 'Bu veb ünvanına oxşamır.',
			'checks.busy' => 'Çox yoxlama. Bir azdan yenidən cəhd edin.',
			'checks.unavailable' => 'Keçid yoxlaması hazırda mövcud deyil.',
			'checks.listed' => 'Zərərli proqram və ya fişinqlə tanınır',
			'checks.missing' => 'Bu ünvanda sayt yoxdur',
			'checks.missingAdvice' => 'Yazılışı yoxlayın: fırıldaqlar çox vaxt oxşar ünvanlardan istifadə edir.',
			'checks.left' => ({required Object n, required Object total}) => 'Bu ay ${total} pulsuz yoxlamadan ${n} qalıb',
			'checks.usedUp' => 'Bu ayın pulsuz keçid yoxlamalarını istifadə etdiniz',
			'checks.usedUpSub' => 'Pro-da keçid yoxlamaları limitsizdir. Pulsuz yoxlamalarınız ayın 1-də qayıdır.',
			'checks.getPro' => 'Pro əldə et',
			'toolSettings.title' => 'Alət ayarları',
			'toolSettings.askMobile' => 'Mobil internetdə sürət testindən əvvəl soruş',
			'toolSettings.askMobileSub' => 'Sürətli bağlantıda test 100 MB-dan çox istifadə edə bilər',
			'toolSettings.mobileTitle' => 'Mobil internet istifadə edilsin?',
			'toolSettings.mobileBody' => 'Sürətli bağlantıda sürət testi 100 MB-dan çox istifadə edə bilər.',
			'toolSettings.mobileGo' => 'Test et',
			'toolSettings.safe' => 'Təhlükəsiz',
			'toolSettings.unsafe' => 'Təhlükəli',
			'toolSettings.devices' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} cihaz', other: '${n} cihaz', ), 
			'toolSettings.hideMac' => 'Aparat ünvanlarını gizlət',
			'toolSettings.hideMacSub' => 'MAC ünvanlarının yalnız istehsalçı hissəsini göstərir',
			'toolSettings.names' => 'Router və server adlarını göstər',
			'toolSettings.namesSub' => 'Traceroute-da ünvanların adlarını axtarır',
			'toolSettings.remember' => 'Son hostları yadda saxla',
			'toolSettings.rememberSub' => 'Traceroute üçün',
			'toolSettings.clear' => 'Alət tarixçəsini təmizlə',
			'toolSettings.clearSub' => 'Son hostları və hər şəbəkənin cihazlarını unudur',
			'toolSettings.clearGo' => 'Təmizlə',
			'security.tab' => 'Təhlükəsizlik',
			'security.good' => 'Yaxşı',
			'security.fair' => 'Orta',
			'security.atRisk' => 'Risk altında',
			'security.allClear' => 'Düzəldiləcək heç nə yoxdur',
			'security.checked' => ({required Object time}) => 'Yoxlanılıb ${time}',
			'security.trend' => 'SON İKİ HƏFTƏ',
			'security.checking' => 'Bu şəbəkə yoxlanılır',
			'security.snoozed' => 'Təxirə salınıb',
			'security.remindLater' => 'Sonra xatırlat',
			'security.unsnooze' => 'İndi xatırlat',
			'security.review' => 'Bax',
			'security.confirmGo' => 'Təsdiqlə',
			'security.scanGo' => 'Yoxla',
			'security.look' => 'Bax',
			'security.connectGo' => 'Qoşul',
			'security.checkAgain' => 'Yenidən yoxla',
			'security.wifiOpen' => 'Wi-Fi açıqdır',
			'security.wifiOpenDetail' => 'Yaxında olan hər kəs göndəriləni görə bilər',
			'security.wifiWep' => 'Wi-Fi WEP istifadə edir',
			'security.wifiWepDetail' => 'Köhnə qoruma, asan qırılır',
			'security.wifiOwe' => 'Wi-Fi Enhanced Open istifadə edir',
			'security.wifiOweDetail' => 'Şifrəlidir, amma hər kəs qoşula bilər',
			'security.wifiSecure' => 'Wi-Fi şifrələməsi',
			'security.wifiUnknown' => 'Wi-Fi qorunması naməlumdur',
			'security.wifiUnknownDetail' => 'Android necə qorunduğunu bildirmədi',
			'security.wps' => 'WPS aktivdir',
			'security.wpsDetail' => 'Routerin ayarlarında söndürün',
			'security.upnpOff' => 'Router portları bağlı saxlayır',
			'security.upnpOffDetail' => 'UPnP söndürülüb',
			'security.upnpOn' => 'Router cihazlara port açmağa icazə verir',
			'security.upnpOnDetail' => 'UPnP aktivdir',
			'security.portsOk' => 'Routerdə riskli port yoxdur',
			'security.portsRisky' => 'Routerdə riskli portlar açıqdır',
			'security.scanFirst' => 'Burada kim olduğunu görmək üçün yoxlayın',
			'security.scanFirstDetail' => 'Naməlum cihazlar balı azaldır',
			'security.notMineDetail' => 'Routerin cihaz siyahısına baxın',
			'security.confirmDetail' => 'Sizə məxsus olanları qeyd edin',
			'security.devicesOk' => 'Bütün cihazlar məlumdur',
			'security.devicesOkDetail' => 'Hər birini təsdiqlədiniz',
			'security.camera' => 'Bu şəbəkədə kamera var',
			'security.dnsHijack' => 'Naməlum adlar yönləndirilir',
			'security.dnsHijackDetail' => 'Provayderiniz və ya routeriniz sorğuları dəyişir',
			'security.dnsOk' => 'DNS normal cavab verir',
			'security.dnsOkDetail' => 'Yönləndirmə əlaməti yoxdur',
			'security.vpnOn' => 'VPN aktivdir',
			'security.vpnOnDetail' => 'Trafik tuneldən çıxır',
			'security.vpnOff' => 'VPN söndürülüb',
			'security.vpnOffDetail' => 'Provayderiniz hər saytı görür',
			'security.toFix' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'Düzəldiləcək ${n} şey', other: 'Düzəldiləcək ${n} şey', ), 
			'security.upnpOpened' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'Cihazların açdığı ${n} port', other: 'Cihazların açdığı ${n} port', ), 
			'security.portsChecked' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} port yoxlanıldı', other: '${n} port yoxlanıldı', ), 
			'security.notMine' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} cihaz sizin deyil', other: '${n} cihaz sizin deyil', ), 
			'security.confirm' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'Təsdiq gözləyən ${n} cihaz', other: 'Təsdiq gözləyən ${n} cihaz', ), 
			'providers.tab' => 'İnternet',
			'providers.unavailable' => 'Provayder siyahısına çatmaq olmadı. Bağlantınızı yoxlayın.',
			'providers.cached' => 'VPN-siz son yoxlamanıza görə',
			'providers.notEnough' => 'Hələ kifayət qədər qiymət yoxdur',
			'providers.yourRating' => 'Bu ayki qiymətiniz',
			'providers.yourSpeed' => 'SÜRƏTİNİZ',
			'providers.runTest' => 'Sürət testi apar',
			'providers.aboutAverage' => 'Burada orta səviyyədə',
			'providers.aboveAverage' => ({required Object pct}) => 'Yerli ortadan ${pct}% yuxarı',
			'providers.belowAverage' => ({required Object pct}) => 'Yerli ortadan ${pct}% aşağı',
			'providers.call' => 'Zəng et',
			'providers.website' => 'Sayt',
			'providers.outages' => 'Nasazlıqlar',
			'providers.rate' => 'Qiymətləndir',
			'providers.changeRating' => 'Qiyməti dəyiş',
			'providers.compare' => 'Müqayisə et',
			'providers.rateTitle' => ({required Object name}) => '${name} qiymətləndir',
			'providers.oncePerMonth' => 'Ayda bir qiymət',
			'providers.tapStars' => 'Ulduzlara toxunun',
			'providers.verified' => ({required Object mbps}) => 'Sürət testinizlə təsdiqlənib: ${mbps} Mbps',
			'providers.busy' => 'Buradan çox qiymət var. Sonra cəhd edin.',
			'providers.failed' => 'Göndərmək olmadı. Yenidən cəhd edin.',
			'providers.post' => 'Qiyməti göndər',
			'providers.nearTitle' => 'Yaxınlıqdakı provayderlər',
			'providers.slower' => ({required Object pct}) => 'Endirmə sürətiniz burada provayderinizin ortasından ${pct}% aşağıdır',
			'providers.inPlace' => ({required Object place}) => '${place} ərazisində ev interneti',
			'providers.byRating' => 'Qiymət',
			'providers.bySpeed' => 'Sürət',
			'providers.footnote' => 'Sürətlər G VPN sürət testlərinin ortalamasıdır',
			'providers.noneNearby' => 'Yaxınlıqda hələ qiymət yoxdur. İlk siz olun.',
			'providers.you' => 'Siz',
			'providers.topRated' => 'Ən yüksək qiymət',
			'providers.starsOf' => ({required Object n}) => '5-dən ${n}',
			'providers.tags.fast' => 'Sürətli',
			'providers.tags.reliable' => 'Etibarlı',
			'providers.tags.support' => 'Yaxşı dəstək',
			'providers.tags.price' => 'Münasib qiymət',
			'providers.tags.slowEvenings' => 'Axşamlar yavaş',
			'providers.tags.drops' => 'Tez-tez kəsilir',
			'providers.tags.poorSupport' => 'Zəif dəstək',
			'providers.tags.pricey' => 'Bahalı',
			'providers.words.bad' => 'Pis',
			'providers.words.poor' => 'Zəif',
			'providers.words.okay' => 'Normal',
			'providers.words.good' => 'Yaxşı',
			'providers.words.great' => 'Əla',
			'providers.ratings' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} qiymət', other: '${n} qiymət', ), 
			'alerts.channel' => 'Bildirişlər',
			'alerts.title' => 'Bildirişlər',
			'alerts.markAllRead' => 'Hamısını oxunmuş et',
			'alerts.clearAll' => 'Hamısını təmizlə',
			'alerts.thisNetwork' => 'bu şəbəkə',
			'alerts.openWifiTitle' => ({required Object name}) => 'Açıq Wi-Fi-a qoşuldunuz: ${name}',
			'alerts.openWifiBody' => 'Yaxında olan hər kəs göndəriləni görə bilər. G VPN-i yandırın.',
			'alerts.reportTitle' => 'Həftəlik hesabatınız hazırdır',
			'alerts.reportBody' => ({required Object hours}) => 'Keçən həftə ${hours} saat qorundu',
			'alerts.blockedTitle' => ({required Object name}) => '${name} burada bloklanıb',
			'alerts.blockedBody' => 'VPN ilə cavab verir',
			'alerts.kinds.newDevice' => 'Wi-Fi-mda yeni cihazlar',
			'alerts.kinds.openWifi' => 'Açıq və ya zəif Wi-Fi',
			'alerts.kinds.blocked' => 'Bloklanmış tətbiqlər',
			'alerts.kinds.report' => 'Həftəlik hesabat',
			'alerts.kinds.breach' => 'Sızmalar',
			'alerts.newDeviceTitle' => ({required num n, required Object network}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${network} şəbəkəsində yeni cihaz', other: '${network} şəbəkəsində ${n} yeni cihaz', ), 
			'alerts.settings' => 'Bildiriş ayarları',
			'alerts.look' => 'Bax',
			'alerts.read' => 'Oxundu',
			'alerts.open' => 'Aç',
			'alerts.check' => 'Yoxla',
			'alerts.today' => 'BU GÜN',
			'alerts.thisWeek' => 'BU HƏFTƏ',
			'alerts.earlier' => 'ƏVVƏL',
			'alerts.all' => 'Hamısı',
			'alerts.quiet' => 'Hər şey sakitdir',
			'alerts.quietSub' => 'Son vaxtlar sizə ehtiyac olmadı',
			'alerts.breachTitle' => ({required Object name}) => 'Yeni sızma: ${name}',
			'alerts.status.background' => 'Hər bir neçə saatdan bir',
			'alerts.status.checked' => ({required Object time}) => 'Son yoxlama ${time}',
			'alerts.status.wifi' => 'Qoşulduğunuz hər şəbəkə',
			'alerts.status.blocked' => 'Xidmət vəziyyəti işləyəndə',
			'alerts.status.report' => 'Hər bazar ertəsi',
			'report.title' => 'Həftəlik hesabat',
			'report.share' => 'Şəkil kimi paylaş',
			'report.shareText' => 'G VPN ilə həftəm',
			'report.safer' => 'Daha təhlükəsiz həftə',
			'report.moreProtected' => 'Keçən həftədən daha çox qorundu',
			'report.yourWeek' => 'Həftəniz',
			'report.soFar' => ({required Object range}) => '${range}, indiyədək',
			'report.protected' => 'Qorunub',
			'report.data' => 'Trafik',
			'report.security' => 'Təhlükəsizlik',
			'report.speed' => 'Ən yaxşı sürət',
			'report.noScore' => 'Yoxlanılmayıb',
			'report.noTest' => 'Test yoxdur',
			'report.bestDirect' => 'Birbaşa test',
			'report.moreThan' => ({required Object d}) => 'Keçən həftədən ${d} çox',
			'report.lessThan' => ({required Object d}) => 'Keçən həftədən ${d} az',
			'report.protectedTime' => 'QORUNMA VAXTI',
			'report.mostUsed' => ({required Object name}) => 'Ən çox istifadə olunan: ${name}',
			'report.quiet' => 'Sakit həftə: sizə ehtiyac olmadı',
			'report.newDevices' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} yeni cihaz qoşuldu', other: '${n} yeni cihaz qoşuldu', ), 
			'report.openWifi' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} açıq Wi-Fi-a qoşuldunuz', other: '${n} açıq Wi-Fi şəbəkəsinə qoşuldunuz', ), 
			'report.blocked' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} tətbiq bloklandı', other: '${n} tətbiq bloklandı', ), 
			'report.breaches' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} böyük yeni sızma', other: '${n} böyük yeni sızma', ), 
			'breaches.title' => 'Məlumat sızmaları',
			'breaches.info' => 'Have I Been Pwned-in açıq siyahısından son məlumat sızmaları. Sizin haqqınızda heç nə göndərilmir: siyahı hamı üçün eynidir.\n\nSızma olan saytda hesabınız var idisə, həmin parolu və onu təkrar istifadə etdiyiniz hər yerdə dəyişin.',
			'breaches.unavailable' => 'Sızma siyahısını yükləmək olmadı. Bağlantınızı yoxlayın.',
			'breaches.biggest' => 'BU AYIN ƏN BÖYÜYÜ',
			'breaches.newest' => 'Ən yeni',
			'breaches.biggestSort' => 'Ən böyük',
			'breaches.withPasswords' => 'Parollarla',
			'breaches.passwordsMark' => 'PAROLLAR',
			'breaches.one' => 'Sızma',
			_ => null,
		} ?? switch (path) {
			'breaches.checkPassword' => 'Parolu yoxla',
			'breaches.verified' => 'Təsdiqlənib',
			'breaches.hasPasswords' => 'Parollar var',
			'breaches.accountsLabel' => 'Hesablar',
			'breaches.happened' => 'Baş verib',
			'breaches.published' => 'Dərc olunub',
			'breaches.website' => 'Sayt',
			'breaches.leaked' => 'NƏ SIZIB',
			'breaches.ifUsed' => 'ONDAN İSTİFADƏ ETMİSİNİZSƏ',
			'breaches.stepPassword' => 'Orada istifadə etdiyiniz parolu dəyişin',
			'breaches.stepReuse' => 'Eyni parolu istifadə etdiyiniz hər yerdə dəyişin',
			'breaches.stepTwoStep' => 'Mümkün olan yerdə iki addımlı girişi aktiv edin',
			'breaches.stepScams' => 'Fırıldaq zəngləri və mesajları gözləyin',
			'breaches.accounts' => ({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${count} hesab', other: '${count} hesab', ), 
			'breaches.worldwide' => ({required Object n}) => 'Bütün dünya · ${n}',
			'breaches.noneHere' => 'Son siyahıda buradan sızma yoxdur.',
			'breaches.bigMap' => 'Böyük xəritə',
			'breaches.showInList' => 'Siyahıda göstər',
			'breaches.mapTitle' => 'Sızma xəritəsi',
			'breaches.zoomIn' => 'Yaxınlaşdır',
			'breaches.zoomOut' => 'Uzaqlaşdır',
			'breaches.wholeWorld' => 'Bütün dünya',
			'breaches.count' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} sızma', other: '${n} sızma', ), 
			'breaches.findCountry' => 'Ölkə tap',
			'breaches.seeAll' => 'Hamısına bax',
			'breaches.search' => 'Sızmaları axtar',
			'blocked.title' => 'Nə bloklanıb',
			'blocked.info' => 'Məşhur saytları bu telefondan VPN-siz yoxlayır və bu şəbəkənin hansılarını necə blokladığını göstərir.\n\nYanlış ünvan: şəbəkənin ad sorğusu yalan cavab verir.\n\nKəsildi: bağlantı başlayan kimi sıfırlanır.\n\nCavab yoxdur: heç nə qayıtmır.\n\nBlok səhifəsi: saytın yerinə başqa bir şey cavab verir.\n\nTest saytın harada bloklandığını göstərir, kimin blokladığını yox. Heç nə saxlanmır və ya göndərilmir.',
			'blocked.thisNetwork' => 'Bu şəbəkə',
			'blocked.country' => 'Ölkəniz',
			'blocked.question' => 'Burada nə bloklanıb?',
			'blocked.testingOn' => 'TEST EDİLİR',
			'blocked.vpnOn' => 'VPN AKTİVDİR',
			'blocked.turnOff' => 'Test üçün G VPN-i söndürün',
			'blocked.test' => 'Bu şəbəkəni test et',
			'blocked.stop' => 'Dayandır',
			'blocked.sitesToTest' => ({required Object n}) => 'TEST EDİLƏCƏK SAYTLAR · ${n}',
			'blocked.ofSites' => ({required Object n}) => '${n} saytdan',
			'blocked.blockedCount' => ({required Object n}) => '${n} BLOKLANIB',
			'blocked.openCount' => ({required Object n}) => '${n} AÇIQ',
			'blocked.noneBlocked' => ({required Object network}) => '${network} şəbəkəsində heç nə bloklanmayıb',
			'blocked.openOf' => ({required Object open, required Object total}) => '${total} saytdan ${open} açıq',
			'blocked.allWork' => 'HAMISI G VPN İLƏ İŞLƏYİR',
			'blocked.blockedHeading' => 'BLOKLANIB',
			'blocked.byKind' => 'NÖVƏ GÖRƏ',
			'blocked.worksVpn' => 'VPN ilə işləyir',
			'blocked.failsVpn' => 'VPN ilə də bloklanıb',
			'blocked.checkVpn' => 'G VPN ilə yoxla',
			'blocked.connect' => 'G VPN-ə qoşul',
			'blocked.again' => 'Yenidən test et',
			'blocked.withoutVpn' => 'VPN-SİZ',
			'blocked.throughVpn' => 'G VPN İLƏ',
			'blocked.notChecked' => 'Yoxlanılmayıb',
			'blocked.opens' => 'Açılır',
			'blocked.stillBlocked' => 'Bloklanıb',
			'blocked.whatHappened' => 'NƏ BAŞ VERDİ',
			'blocked.countryBlocked' => ({required Object country}) => '${country} ərazisində bloklanmış saytlar',
			'blocked.countrySub' => 'Son 30 gündə könüllülərin testləri ilə tapılıb',
			'blocked.countryNone' => 'Son 30 gündə bloklanmış sayt bildirilməyib.',
			'blocked.countryUnavailable' => 'Ölkənin nəticələrini yükləmək olmadı. Bağlantınızı yoxlayın.',
			'blocked.confirmed' => 'BLOKLANIB',
			'blocked.oftenFails' => 'TEZ-TEZ ALINMIR',
			'blocked.kinds.social' => 'Sosial şəbəkələr',
			'blocked.kinds.messaging' => 'Mesajlaşma',
			'blocked.kinds.news' => 'Xəbərlər',
			'blocked.kinds.video' => 'Video və musiqi',
			'blocked.kinds.privacy' => 'Məxfilik alətləri',
			'blocked.how.dns' => 'Yanlış ünvan',
			'blocked.how.reset' => 'Kəsildi',
			'blocked.how.timeout' => 'Cavab yoxdur',
			'blocked.how.page' => 'Blok səhifəsi',
			'blocked.how.open' => 'Açıq',
			'blocked.fail.noAnswer' => 'cavab yoxdur',
			'blocked.fail.refused' => 'rədd edildi',
			'blocked.fail.cutOff' => ({required Object s}) => '${s} san sonra kəsildi',
			'blocked.fail.wrongCert' => 'yanlış sertifikat',
			'blocked.steps.lookup' => 'Ad sorğusu',
			'blocked.steps.connect' => 'Qoşulma',
			'blocked.steps.handshake' => 'Təhlükəsiz əl sıxma',
			'blocked.consent.title' => 'İlk testdən əvvəl',
			'blocked.consent.body' => 'Test hər saytı bu telefondan VPN-siz, brauzer kimi açır.',
			'blocked.consent.noticeTitle' => 'Bu nəzərə çarpa bilər',
			'blocked.consent.notice' => 'Provayderiniz bu saytların açıldığını görür. Bəzi ölkələrdə onlara daxil olmaq, hətta test üçün belə, diqqət cəlb edə bilər. Yalnız özünüzü təhlükəsiz hiss etdiyiniz yerdə test edin.',
			'blocked.consent.ok' => 'Başa düşürəm, test et',
			'blocked.someBlocked' => ({required num n, required Object network}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${network} şəbəkəsində ${n} sayt bloklanıb', other: '${network} şəbəkəsində ${n} sayt bloklanıb', ), 
			'blocked.tests' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} test', other: '${n} test', ), 
			'onion.tab' => 'Onion',
			'onion.title' => 'Onion rejimi',
			'onion.poweredBy' => 'Tor əsasında',
			'onion.connect' => 'Tor vasitəsilə qoşul',
			'onion.you' => 'Siz',
			'onion.web' => 'Veb',
			'onion.free' => 'Pulsuz',
			'onion.noAccount' => 'Hesabsız',
			'onion.slower' => 'Daha yavaş',
			'onion.waysIn' => 'Giriş yolları',
			'onion.exitCountry' => 'Çıxış ölkəsi',
			'onion.appsDirect' => 'Birbaşa tətbiqlər',
			'onion.anyCountry' => 'İstənilən ölkə',
			'onion.anyCountrySub' => 'Ən sürətli, ən məxfi',
			'onion.searchCountries' => 'Ölkə axtar',
			'onion.connecting' => 'Tor-a qoşulur',
			'onion.stepReach' => 'Şəbəkəyə çat',
			'onion.stepRelays' => 'Relay siyahısını al',
			'onion.stepCircuit' => 'Zəncir qur',
			'onion.via' => ({required Object way}) => '${way} vasitəsilə',
			'onion.hops' => 'Tor ilə 3 addım',
			'onion.bridge' => 'Körpü',
			'onion.relay' => 'Relay',
			'onion.exitHop' => ({required Object country}) => 'Çıxış, ${country}',
			'onion.newIdentity' => 'Yeni kimlik',
			'onion.newIdentityDone' => 'Yeni zəncir, yeni çıxış',
			'onion.disconnect' => 'Ayrıl',
			'onion.cancel' => 'Ləğv et',
			'onion.recommended' => 'Tövsiyə olunur',
			'onion.lastWorked' => ({required Object way}) => 'Bu şəbəkədə son işləyən: ${way}',
			'onion.ways.auto' => 'Avtomatik',
			'onion.ways.autoSub' => 'Bu şəbəkədə işləyəni seçir',
			'onion.ways.direct' => 'Birbaşa',
			'onion.ways.directSub' => 'Ən sürətli, Tor bloklanmayan yerdə',
			'onion.ways.snowflake' => 'Snowflake',
			'onion.ways.snowflakeSub' => 'Video zəngə oxşayır',
			'onion.ways.obfs4' => 'obfs4',
			'onion.ways.obfs4Sub' => 'Təsadüfi məlumata oxşayır',
			'onion.ways.meek' => 'meek',
			'onion.ways.meekSub' => 'Adi veb trafikinə oxşayır',
			'onion.ways.custom' => 'Fərdi körpülər',
			'onion.ways.customSub' => 'Sizə verilən körpü sətirlərini yapışdırın',
			'onion.ways.customCount' => ({required Object n}) => 'Fərdi (${n})',
			'onion.ways.webtunnel' => 'WebTunnel',
			'onion.ways.webtunnelSub' => 'Adi veb sayta oxşayır',
			'onion.customHint' => 'Hər sətirdə bir körpü',
			'onion.save' => 'Saxla',
			'onion.failed' => 'Tor qoşula bilmədi. Başqa giriş yolu sınayın.',
			'onion.info' => 'Onion rejimi trafikinizi Tor şəbəkəsinin üç könüllü relay-indən keçirir. Heç bir relay həm kim olduğunuzu, həm də nə açdığınızı bilmir.\n\nVPN-dən yavaşdır, veb və tətbiq trafikini daşıyır, amma zəng və oyunları yox, və həmişə pulsuzdur.\n\nGiriş yolları: Tor bloklanan yerdə körpü bağlantını maskalayır ki, keçə bilsin. Avtomatik hər yolu sınayır və hər şəbəkədə nəyin işlədiyini yadda saxlayır.',
			'onion.exit' => 'Çıxış',
			'onion.fallback' => 'Pulsuz serverlər burada qoşulmadı. Onion rejiminə keçildi.',
			_ => null,
		};
	}
}
