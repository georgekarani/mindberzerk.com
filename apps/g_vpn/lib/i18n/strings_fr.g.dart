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
class TranslationsFr extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsFr({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.fr,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <fr>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsFr _root = this; // ignore: unused_field

	@override 
	TranslationsFr $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsFr(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$common$fr common = _Translations$common$fr._(_root);
	@override late final _Translations$nav$fr nav = _Translations$nav$fr._(_root);
	@override late final _Translations$home$fr home = _Translations$home$fr._(_root);
	@override late final _Translations$servers$fr servers = _Translations$servers$fr._(_root);
	@override late final _Translations$pro$fr pro = _Translations$pro$fr._(_root);
	@override late final _Translations$rules$fr rules = _Translations$rules$fr._(_root);
	@override late final _Translations$apps$fr apps = _Translations$apps$fr._(_root);
	@override late final _Translations$location$fr location = _Translations$location$fr._(_root);
	@override late final _Translations$addServer$fr addServer = _Translations$addServer$fr._(_root);
	@override late final _Translations$button$fr button = _Translations$button$fr._(_root);
	@override late final _Translations$wol$fr wol = _Translations$wol$fr._(_root);
	@override late final _Translations$speed$fr speed = _Translations$speed$fr._(_root);
	@override late final _Translations$router$fr router = _Translations$router$fr._(_root);
	@override late final _Translations$network$fr network = _Translations$network$fr._(_root);
	@override late final _Translations$devices$fr devices = _Translations$devices$fr._(_root);
	@override late final _Translations$ping$fr ping = _Translations$ping$fr._(_root);
	@override late final _Translations$status$fr status = _Translations$status$fr._(_root);
	@override late final _Translations$tools$fr tools = _Translations$tools$fr._(_root);
	@override late final _Translations$trace$fr trace = _Translations$trace$fr._(_root);
	@override late final _Translations$ports$fr ports = _Translations$ports$fr._(_root);
	@override late final _Translations$wifi$fr wifi = _Translations$wifi$fr._(_root);
	@override late final _Translations$errors$fr errors = _Translations$errors$fr._(_root);
	@override late final _Translations$scan$fr scan = _Translations$scan$fr._(_root);
	@override late final _Translations$legal$fr legal = _Translations$legal$fr._(_root);
	@override late final _Translations$update$fr update = _Translations$update$fr._(_root);
	@override late final _Translations$details$fr details = _Translations$details$fr._(_root);
	@override late final _Translations$share$fr share = _Translations$share$fr._(_root);
	@override late final _Translations$add$fr add = _Translations$add$fr._(_root);
	@override late final _Translations$backup$fr backup = _Translations$backup$fr._(_root);
	@override late final _Translations$gs$fr gs = _Translations$gs$fr._(_root);
	@override late final _Translations$map$fr map = _Translations$map$fr._(_root);
	@override late final _Translations$stats$fr stats = _Translations$stats$fr._(_root);
	@override late final _Translations$recents$fr recents = _Translations$recents$fr._(_root);
	@override late final _Translations$presets$fr presets = _Translations$presets$fr._(_root);
	@override late final _Translations$shield$fr shield = _Translations$shield$fr._(_root);
	@override late final _Translations$checks$fr checks = _Translations$checks$fr._(_root);
	@override late final _Translations$toolSettings$fr toolSettings = _Translations$toolSettings$fr._(_root);
	@override late final _Translations$security$fr security = _Translations$security$fr._(_root);
	@override late final _Translations$providers$fr providers = _Translations$providers$fr._(_root);
	@override late final _Translations$alerts$fr alerts = _Translations$alerts$fr._(_root);
	@override late final _Translations$report$fr report = _Translations$report$fr._(_root);
	@override late final _Translations$breaches$fr breaches = _Translations$breaches$fr._(_root);
	@override late final _Translations$blocked$fr blocked = _Translations$blocked$fr._(_root);
	@override late final _Translations$onion$fr onion = _Translations$onion$fr._(_root);
}

// Path: common
class _Translations$common$fr extends Translations$common$en {
	_Translations$common$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get gotIt => 'Compris';
	@override String get about => 'À propos';
	@override String get connect => 'Se connecter';
	@override String get connected => 'Connecté';
	@override String get retry => 'Réessayer';
	@override String get ok => 'OK';
	@override String get remove => 'Supprimer';
	@override String get cancel => 'Annuler';
	@override String get continueLabel => 'Continuer';
	@override String get notNow => 'Plus tard';
	@override String get openSettings => 'Ouvrir les réglages';
	@override String get close => 'Fermer';
	@override String get off => 'Désactivé';
	@override String get changesReconnect => 'Les modifications reconnectent le VPN';
}

// Path: nav
class _Translations$nav$fr extends Translations$nav$en {
	_Translations$nav$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get vpn => 'VPN';
	@override String get servers => 'Serveurs';
	@override String get tools => 'Outils';
	@override String get rules => 'Règles';
	@override String get pro => 'Pro';
}

// Path: home
class _Translations$home$fr extends Translations$home$en {
	_Translations$home$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override late final _Translations$home$status$fr status = _Translations$home$status$fr._(_root);
	@override String resumesAt({required Object time}) => 'Reprise à ${time} · touchez pour reprendre';
	@override String get ipFailed => 'Impossible de vérifier votre IP';
	@override String get ipChecking => 'Vérification de votre IP';
	@override String get themeSystem => 'Thème : comme le téléphone';
	@override String get themeLight => 'Thème : clair';
	@override String get themeDark => 'Thème : sombre';
	@override String get free => 'Gratuit';
	@override String get pickServer => 'Choisir un serveur';
	@override late final _Translations$home$network$fr network = _Translations$home$network$fr._(_root);
	@override late final _Translations$home$card$fr card = _Translations$home$card$fr._(_root);
	@override late final _Translations$home$tiles$fr tiles = _Translations$home$tiles$fr._(_root);
	@override late final _Translations$home$fastest$fr fastest = _Translations$home$fastest$fr._(_root);
	@override late final _Translations$home$ip$fr ip = _Translations$home$ip$fr._(_root);
}

// Path: servers
class _Translations$servers$fr extends Translations$servers$en {
	_Translations$servers$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Serveurs';
	@override String get aboutServers => 'À propos des serveurs';
	@override late final _Translations$servers$tabs$fr tabs = _Translations$servers$tabs$fr._(_root);
	@override late final _Translations$servers$sheet$fr sheet = _Translations$servers$sheet$fr._(_root);
	@override late final _Translations$servers$badges$fr badges = _Translations$servers$badges$fr._(_root);
	@override late final _Translations$servers$filters$fr filters = _Translations$servers$filters$fr._(_root);
	@override String get loadFailed => 'Impossible de charger la liste';
	@override String get noServers => 'Aucun serveur pour l\'instant';
	@override String get best => 'LE MEILLEUR POUR VOUS';
	@override String get topRanked => 'En tête du classement';
	@override String get addHeading => 'AJOUTER UN SERVEUR';
	@override String get scanQr => 'Scanner un QR';
	@override String get importFile => 'Importer un fichier';
	@override String get paste => 'Coller';
	@override late final _Translations$servers$own$fr own = _Translations$servers$own$fr._(_root);
	@override String get configBroken => 'Configuration à vérifier';
	@override String get connectedBadge => 'CONNECTÉ';
	@override String get scannedServer => 'Serveur scanné';
	@override String get scanFailedTitle => 'Scan impossible';
	@override String get scanFailedBody => 'Le scanner n\'est pas disponible sur ce téléphone.';
	@override String get importFailedTitle => 'Import impossible';
	@override String get importFailedBody => 'Ce fichier n\'a pas pu être lu.';
	@override String get renameTitle => 'Renommer le serveur';
	@override String get nameHint => 'Nom, par exemple Routeur maison';
	@override String get save => 'Enregistrer';
	@override String get rename => 'Renommer';
	@override String get disconnect => 'Se déconnecter';
	@override String get more => 'Plus d\'options';
	@override String get justNow => 'à l\'instant';
	@override String minutesAgo({required Object n}) => 'il y a ${n} min';
	@override String hoursAgo({required Object n}) => 'il y a ${n} h';
	@override String daysAgo({required Object n}) => 'il y a ${n} j';
	@override String get neverUsed => 'Pas encore utilisé';
	@override String lastUsed({required Object when}) => 'Utilisé ${when}';
	@override String get disconnectFirst => 'Déconnectez-vous d\'abord pour le supprimer';
	@override String get removeConfirm => 'Supprimer ce serveur de G VPN ? Ses réglages sont effacés de ce téléphone ; le serveur lui-même n\'est pas modifié.';
	@override String get gTab => 'G Servers';
	@override String get search => 'Rechercher un pays';
	@override String get noMatch => 'Aucun serveur ne correspond.';
	@override String bestPing({required Object ms}) => 'meilleur ${ms} ms';
	@override String get bestTag => 'TOP';
	@override String get ownHero => 'Nos propres serveurs';
	@override String get ownHeroSub => 'Plus rapides, privés, une clé par téléphone';
	@override String count({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} serveur',
		other: '${n} serveurs',
	);
	@override String showAll({required Object n}) => 'Tout afficher (${n})';
	@override String get showFewer => 'Afficher moins';
	@override String get fastTab => 'Rapides';
	@override String get fastestFree => 'Gratuits les plus rapides';
	@override String get pickedForYou => 'Choisi pour votre réseau';
	@override String get bestNow => 'Le meilleur';
	@override String seeAll({required Object n}) => 'Tout voir (${n})';
	@override String get statSpeed => 'Mbps';
	@override String get statPing => 'ms de ping';
	@override String get statQuality => 'Qualité';
	@override String get proTag => 'PRO';
	@override String savedList({required Object ago}) => 'Liste enregistrée · ${ago}';
}

// Path: pro
class _Translations$pro$fr extends Translations$pro$en {
	_Translations$pro$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get owned => 'Vous avez Pro';
	@override String get waitingPlay => 'En attente de Google Play';
	@override String startTrial({required Object days}) => 'Essai gratuit de ${days} jours';
	@override String get restore => 'Restaurer';
	@override String save({required Object pct}) => '-${pct} %';
	@override String get yearly => 'Annuel';
	@override String get monthly => 'Mensuel';
	@override String get billedMonthly => 'facturé chaque mois';
	@override String daysFree({required Object days}) => '${days} jours gratuits';
	@override String perMonth({required Object price}) => '${price} par mois';
	@override String get title => 'G VPN Pro';
	@override String get renewGeneric => 'Les abonnements se renouvellent automatiquement jusqu\'à résiliation. Résiliez à tout moment dans Google Play.';
	@override String renewTrial({required Object days, required Object price, required Object period}) => '${days} jours gratuits, puis ${price} par ${period}. Renouvellement automatique jusqu\'à résiliation ; résiliez à tout moment dans Google Play, au moins un jour avant la fin de l\'essai pour ne pas être facturé.';
	@override String renew({required Object price, required Object period}) => '${price} par ${period}. Renouvellement automatique jusqu\'à résiliation ; résiliez à tout moment dans Google Play.';
	@override String get year => 'an';
	@override String get month => 'mois';
	@override String get manage => 'Gérer l\'abonnement';
	@override late final _Translations$pro$free$fr free = _Translations$pro$free$fr._(_root);
	@override String get heroLine => 'Nos serveurs rapides, et toutes les vérifications sans limite';
	@override String get start => 'Passer à Pro';
	@override String get compareFree => 'GRATUIT';
	@override String get comparePro => 'PRO';
	@override String get rowFreeServers => 'Serveurs gratuits';
	@override String get rowTools => 'Test de débit, outils, vérifs Wi-Fi';
	@override String get rowGServers => 'G Servers, sans journaux';
	@override String get rowLinks => 'Vérification de liens';
	@override String linksFree({required Object n}) => '${n} par mois';
	@override String get unlimited => 'Illimité';
}

// Path: rules
class _Translations$rules$fr extends Translations$rules$en {
	_Translations$rules$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Règles';
	@override late final _Translations$rules$info$fr info = _Translations$rules$info$fr._(_root);
	@override String get protection => 'Protection';
	@override String get shield => 'Bouclier';
	@override String get privateDns => 'Bouclier sans le VPN';
	@override String get privateDnsSub => 'Copier dns.quad9.net pour le DNS privé';
	@override String get privateDnsCopied => 'dns.quad9.net copié';
	@override String get privateDnsHow => 'Ouvrez les Réglages, cherchez DNS privé, choisissez « Nom d\'hôte du fournisseur DNS privé » et collez-le.';
	@override String get stay => 'Rester connecté';
	@override String get alwaysOn => 'VPN permanent';
	@override String get alwaysOnSub => 'Android relance G VPN s\'il s\'arrête';
	@override String get battery => 'Batterie';
	@override String get batteryOk => 'Sans restriction';
	@override String get batteryRestricted => 'Restreinte : peut s\'arrêter en arrière-plan';
	@override String get autoConnect => 'Connexion auto';
	@override String get autoOff => 'Désactivée';
	@override String get autoOffSub => 'Seulement quand vous touchez';
	@override String get autoOpen => 'Wi-Fi public';
	@override String get autoOpenSub => 'Réseaux ouverts, WEP ou avec connexion';
	@override String get autoAny => 'Tout Wi-Fi';
	@override String get autoAnySub => 'N\'importe quel réseau Wi-Fi';
	@override String get apps => 'Apps';
	@override String get appsDirect => 'Apps en direct';
	@override String get appsNone => 'Toutes les apps utilisent le VPN';
	@override String appsSome({required Object n}) => '${n} apps hors du VPN';
	@override String get appearance => 'Apparence';
	@override String get themePhone => 'Téléphone';
	@override String get themeLight => 'Clair';
	@override String get themeDark => 'Sombre';
	@override String get about => 'À propos';
}

// Path: apps
class _Translations$apps$fr extends Translations$apps$en {
	_Translations$apps$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Apps en direct';
	@override String get sheetSubtitle => 'Les apps choisies se connectent sans le VPN. Tout le reste reste protégé.';
	@override String get whyTitle => 'Pourquoi exclure une app';
	@override String get whyBody => 'Les banques et apps de paiement bloquent souvent les adresses VPN, les paiements peuvent donc échouer via un VPN. Certains services locaux ne marchent que depuis votre pays.';
	@override String get favouritesBody => 'Mettez en favori les apps que vous changez souvent ; elles restent en haut.';
	@override String get whileConnected => 'Pendant la connexion';
	@override String get whileConnectedBody => 'Modifier cette liste reconnecte brièvement le VPN.';
	@override String search({required Object n}) => 'Rechercher parmi ${n} apps';
	@override String get skipping => 'Hors du VPN';
	@override String get skippingNone => 'Aucune. Toutes les apps passent par le VPN.';
	@override String protectAgain({required Object app}) => 'Protéger à nouveau ${app}';
	@override String get banking => 'Banque et paiements';
	@override String bankingFound({required Object n}) => '${n} trouvées qui peuvent bloquer les VPN';
	@override String get addAll => 'Tout ajouter';
	@override String get favourites => 'Favoris';
	@override String get all => 'Toutes les apps';
	@override String found({required Object n}) => '${n} trouvées';
	@override String get noMatch => 'Aucune app ne correspond.';
	@override String showAll({required Object n}) => 'Tout afficher (${n})';
	@override String get skips => 'Hors du VPN';
	@override String get unstar => 'Retirer des favoris';
	@override String get star => 'Ajouter aux favoris';
}

// Path: location
class _Translations$location$fr extends Translations$location$en {
	_Translations$location$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Autoriser la position pour le Wi-Fi';
	@override String get useHome => 'Afficher le nom de votre Wi-Fi sur l\'accueil';
	@override String get useScan => 'Analyser les réseaux et canaux proches';
	@override String get private => 'Reste sur ce téléphone. Votre position n\'est jamais collectée.';
	@override String get switchTitle => 'Activer la localisation';
	@override String get switchBody => 'Android masque les noms Wi-Fi quand la localisation est désactivée';
}

// Path: addServer
class _Translations$addServer$fr extends Translations$addServer$en {
	_Translations$addServer$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get clipboardEmpty => 'Le presse-papiers est vide.';
	@override String get title => 'Ajouter votre serveur';
	@override String get body => 'Collez une configuration WireGuard de votre routeur, VPS ou serveur à la maison.';
	@override String get nameHint => 'Nom, par exemple Routeur maison';
	@override String get paste => 'Coller';
	@override String get save => 'Enregistrer le serveur';
	@override String notWireguard({required Object error}) => 'Ce n\'est pas une configuration WireGuard : ${error}';
}

// Path: button
class _Translations$button$fr extends Translations$button$en {
	_Translations$button$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get stop => 'Arrêter';
	@override String get connecting => 'Connexion';
	@override String get stopping => 'Arrêt';
	@override String get connect => 'Se connecter';
	@override String get disconnect => 'Se déconnecter';
}

// Path: wol
class _Translations$wol$fr extends Translations$wol$en {
	_Translations$wol$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get info => 'Allume un ordinateur ou un NAS de ce Wi-Fi si le Wake on LAN est activé dans ses réglages. Votre téléphone doit être sur le même réseau ; coupez d\'abord le VPN.';
	@override String get badMac => 'Ce n\'est pas une adresse MAC. Elle ressemble à AA:BB:CC:DD:EE:FF.';
	@override String get sent => 'Signal de réveil envoyé. L\'appareil devrait démarrer dans la minute.';
	@override String get title => 'Wake on LAN';
	@override String get mac => 'Adresse MAC';
	@override String failed({required Object error}) => 'Envoi impossible : ${error}';
	@override String get computer => 'Ordinateur';
	@override String get pick => 'Choisissez un appareil à réveiller';
	@override String waking({required Object name}) => 'Réveil de ${name}';
	@override String get yours => 'VOS APPAREILS';
	@override String wakeNamed({required Object name}) => 'Réveiller ${name}';
	@override String get removeHint => 'Maintenez un appareil pour le supprimer';
	@override String get add => 'AJOUTER UN APPAREIL';
	@override String get name => 'Nom';
	@override String get saveWake => 'Enregistrer et réveiller';
}

// Path: speed
class _Translations$speed$fr extends Translations$speed$en {
	_Translations$speed$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get download => 'Réception';
	@override String get upload => 'Envoi';
	@override String get finding => 'Recherche d\'un serveur';
	@override String get throughVpn => 'Via le VPN';
	@override String get directNoVpn => 'Direct, sans VPN';
	@override String get title => 'Test de débit';
	@override String get stop => 'Arrêter';
	@override String get start => 'Lancer le test';
	@override String get again => 'Refaire le test';
	@override String get viaVpn => 'Via VPN';
	@override String get direct => 'Direct';
	@override String get mbps => 'Mbps';
	@override String get ping => 'PING';
	@override String get vsDirect => 'VS DIRECT';
	@override String get compare => 'Comparer avec les fournisseurs proches';
	@override String get compareSub => 'Partage uniquement les débits, jamais votre IP';
	@override String get tierTv => 'Grands téléviseurs';
	@override String get tierLaptopLarge => 'Grands ordinateurs portables';
	@override String get tierTablet => 'Tablettes et portables';
	@override String get tierPhone => 'Téléphones';
	@override String get tierSmallPhone => 'Petits téléphones';
	@override String get tierCalls => 'Appels et audio';
	@override String get messagingOnly => 'Messagerie seulement';
	@override String get videoQuality => 'Qualité vidéo';
	@override String get preview => 'APERÇU';
	@override String get history => 'Historique';
	@override String get clear => 'Effacer';
	@override String get viaVpnLower => 'via VPN';
	@override String get directLower => 'direct';
	@override String get gradeA => 'Plusieurs flux 4K et appels vidéo en même temps';
	@override String get gradeB => 'Streaming HD et appels vidéo fluides';
	@override String get gradeC => 'Un flux HD ; les appels peuvent saccader aux heures chargées';
	@override String get gradeD => 'Navigation et messagerie ; la vidéo a du mal';
	@override String get yourCountry => 'votre pays';
	@override String get median => 'Débit médian, 30 derniers jours';
	@override String get fromUsers => 'Mbps · tests des utilisateurs de G VPN';
	@override String get costLittle => 'Peu de débit perdu avec le VPN';
	@override String get costNoticeable => 'Nettement plus lent qu\'en direct';
	@override String get costMuch => 'Beaucoup plus lent. Essayez un autre serveur';
	@override String get ofDirect => 'de votre débit direct';
	@override String get none => 'aucun';
	@override String ms({required Object n}) => '${n} ms';
	@override String previewTier({required Object tier}) => 'APERÇU · ${tier}';
	@override String streamsUpTo({required Object tier, required Object who}) => 'Diffuse jusqu\'à ${tier} · ${who}';
	@override String today({required Object time}) => 'Aujourd\'hui, ${time}';
	@override String tests({required Object n}) => '${n} tests';
	@override String gradeVpn({required Object label}) => '${label} via le VPN';
	@override String gradeIsp({required Object label, required Object isp}) => '${label} chez ${isp}';
	@override String notEnough({required Object isp}) => 'Pas encore assez de tests pour ${isp}';
	@override String get yourProvider => 'votre fournisseur';
	@override String rankLine({required Object isp, required Object where, required Object rank, required Object of}) => '${isp} à ${where} : ${rank} sur ${of}';
	@override String costLine({required Object note, required Object mbps}) => '${note} · direct ${mbps} Mbps';
	@override String mbpsValue({required Object v}) => '${v} Mbps';
	@override String get gradeExcellent => 'Excellent';
	@override String get gradeVeryGood => 'Très bon';
	@override String get gradeGood => 'Bon';
	@override String get gradeFair => 'Moyen';
	@override String get gradeSlow => 'Lent';
	@override String get gradeVerySlow => 'Très lent';
}

// Path: router
class _Translations$router$fr extends Translations$router$en {
	_Translations$router$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get info => 'Demande à votre routeur, via UPnP, si les appareils peuvent ouvrir eux-mêmes des ports vers internet, et liste ceux qu\'ils ont ouverts. Il ne fait que lire et ne change rien. Si rien n\'a besoin d\'UPnP (certaines consoles si), le désactiver dans le routeur est plus sûr.';
	@override String get title => 'Vérification du routeur';
	@override String get asking => 'Interrogation du routeur';
	@override String get again => 'Vérifier à nouveau';
	@override String get check => 'Vérifier le routeur';
	@override String get off => 'UPnP désactivé';
	@override String get offBody => 'Les appareils ne peuvent pas ouvrir de ports eux-mêmes.';
	@override String get onBody => 'Aucun port ouvert par ce biais pour l\'instant.';
	@override String get checkEach => 'Vérifiez que vous les reconnaissez tous.';
	@override String get cgnat => 'Adresse partagée du fournisseur : inaccessible depuis internet.';
	@override String get noDescription => 'Aucune description';
	@override String opened({required Object n}) => '${n} ports ouverts par des appareils';
	@override String mapping({required Object proto, required Object host}) => '${proto} vers ${host}';
	@override String get upnpOn => 'UPnP activé';
	@override String get routerLabel => 'Routeur';
	@override String get internetAddress => 'Adresse internet';
	@override String get openedBy => 'Ouverts par des appareils';
}

// Path: network
class _Translations$network$fr extends Translations$network$en {
	_Translations$network$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ce réseau';
	@override String get wifi => 'Wi-Fi';
	@override String get mobile => 'Données mobiles';
	@override String get ethernet => 'Ethernet';
	@override String get offline => 'Hors ligne';
	@override String get risky => 'Réseau risqué. Connectez le VPN ici.';
	@override String get review => 'À vérifier avant de lui faire confiance.';
	@override String get covered => 'Protégé par le VPN.';
	@override String get safe => 'Ce réseau semble sûr.';
	@override String get mobileSentence => 'Données mobiles.';
	@override String get notConnected => 'Non connecté.';
	@override String get showName => 'Afficher le nom';
	@override String get sitesSee => 'Les sites voient';
	@override String get provider => 'Fournisseur';
	@override String get location => 'Position';
	@override String get couldNotCheck => 'Vérification impossible';
	@override String get checking => 'Vérification';
	@override String get signal => 'Signal';
	@override String get linkSpeed => 'Vitesse de liaison';
	@override String get gateway => 'Passerelle';
	@override String get none => 'Aucune';
	@override String get privateDns => 'DNS privé';
	@override String get automatic => 'Automatique';
	@override String get off => 'Désactivé';
	@override String get metered => 'Facturé à l\'usage';
	@override String get yes => 'Oui';
	@override String get no => 'Non';
	@override String readFailed({required Object error}) => 'Impossible de lire le réseau : ${error}';
}

// Path: devices
class _Translations$devices$fr extends Translations$devices$en {
	_Translations$devices$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get info => 'Frappe à chaque adresse de la plage de votre Wi-Fi et demande aux appareils de se présenter. Un appareil qui refuse compte quand même : un refus prouve qu\'il est là.\n\nNoms : d\'après ce que les appareils publient (Bonjour, UPnP, noms Windows) et votre routeur.\n\nAppareils inconnus : Android cache les adresses matérielles aux apps, un appareil silencieux sans nom ne peut donc pas être identifié. Consultez la liste des appareils de votre routeur.\n\nNouveau : un appareil absent de votre dernière analyse de ce réseau.';
	@override String get needWifi => 'Connectez-vous d\'abord à un réseau Wi-Fi.';
	@override String get title => 'Appareils';
	@override String get again => 'Analyser à nouveau';
	@override String get looking => 'Recherche d\'appareils';
	@override String get all => 'Tous';
	@override String get phones => 'Téléphones';
	@override String get tvs => 'Téléviseurs';
	@override String get computers => 'Ordinateurs';
	@override String get other => 'Autres';
	@override String get thisPhone => 'Ce téléphone';
	@override String get router => 'Routeur';
	@override String get unknown => 'Appareil inconnu';
	@override String get address => 'Adresse';
	@override String get answersIn => 'Répond en';
	@override String get type => 'Type';
	@override String get newBadge => 'NOUVEAU';
	@override String scanning({required Object n}) => 'Analyse ${n} sur 254';
	@override String newSince({required Object n}) => '${n} nouveaux depuis la dernière analyse';
	@override String ms({required Object n}) => '${n} ms';
	@override String get cameras => 'Caméras';
	@override String get device => 'Appareil';
	@override String get online => 'En ligne';
	@override String get model => 'Modèle';
	@override String get announced => 'Se présente comme';
	@override String get services => 'SERVICES OUVERTS';
	@override String get checkingServices => 'Vérification des services';
	@override String get noServices => 'Aucun service courant ne répond';
	@override String get rename => 'Renommer';
	@override String get save => 'Enregistrer';
	@override late final _Translations$devices$kinds$fr kinds = _Translations$devices$kinds$fr._(_root);
	@override String get details => 'Détails du réseau';
	@override String get listView => 'Liste';
	@override String get meshView => 'Maillage';
	@override String get offlineHeading => 'Hors ligne';
	@override String seen({required Object when}) => 'Vu ${when}';
	@override String agoMinutes({required Object n}) => 'il y a ${n} min';
	@override String agoHours({required Object n}) => 'il y a ${n} h';
	@override String agoDays({required Object n}) => 'il y a ${n} j';
	@override String get throughVpn => 'Via le VPN';
	@override String get closer => 'Plus proche = répond plus vite';
	@override String get yours => 'Est-ce le vôtre ?';
	@override String get mine => 'À moi';
	@override String get notMine => 'Pas à moi';
	@override String get whatIsIt => 'Qu\'est-ce que c\'est ?';
	@override String ourGuess({required Object kind}) => 'Notre hypothèse : ${kind}';
	@override String get groupPersonal => 'Téléphones et ordinateurs';
	@override String get groupHome => 'Maison et multimédia';
	@override String get groupNetwork => 'Réseau et maison connectée';
	@override String onlineCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} en ligne',
		other: '${n} en ligne',
	);
	@override String offlineCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} hors ligne',
		other: '${n} hors ligne',
	);
	@override String toConfirm({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} à confirmer',
		other: '${n} à confirmer',
	);
}

// Path: ping
class _Translations$ping$fr extends Translations$ping$en {
	_Translations$ping$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get askTitle => 'Pinguer un hôte';
	@override String get askHint => 'example.com ou 192.168.1.10';
	@override String get title => 'Ping';
	@override String get router => 'Routeur';
	@override String get pause => 'Pause';
	@override String get start => 'Démarrer';
	@override String get host => 'Hôte';
	@override String get live => 'En direct';
	@override String get ago => 'il y a 60 s';
	@override String get min => 'MIN';
	@override String get avg => 'MOY';
	@override String get jitter => 'GIGUE';
	@override String get loss => 'PERTE';
	@override String get goodFor => 'Suffisant pour';
	@override String get calls => 'Appels vidéo';
	@override String get games => 'Jeux en ligne';
	@override String get streaming => 'Streaming';
	@override String get great => 'Très bien';
	@override String get okay => 'Correct';
	@override String get poor => 'Faible';
	@override String get lost => 'perdu';
	@override String get now => 'maintenant';
}

// Path: status
class _Translations$status$fr extends Translations$status$en {
	_Translations$status$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get info => 'Se connecte trois fois à chaque service et affiche la réponse la plus rapide.\n\nBloqué ici : un service qui ne répond pas en direct mais fonctionne via le VPN est bloqué par votre réseau ou votre pays.\n\nHistorique : les vérifications des dernières 24 heures depuis ce téléphone, conservées seulement sur ce téléphone.';
	@override String get title => 'État des services';
	@override String get checking => 'Vérification';
	@override String get again => 'Vérifier à nouveau';
	@override String get viaVpn => 'Vérifié via le VPN';
	@override String get direct => 'Vérifié en direct';
	@override String get favourites => 'Favoris';
	@override String get edit => 'Modifier';
	@override String get last24 => 'Dernières 24 heures';
	@override String get ago => 'il y a 24 h';
	@override String get all => 'Tous les services';
	@override String get pickFour => 'Choisissez jusqu\'à quatre';
	@override String get outage => 'Même via le VPN : probablement une panne';
	@override String get blocked => 'Peut être bloqué sur ce réseau';
	@override String get connect => 'Se connecter';
	@override String get blockedShort => 'Bloqué';
	@override String get now => 'maintenant';
	@override String checks({required Object n}) => '${n} vérifications';
	@override String andMore({required Object first, required Object n}) => '${first} et ${n} autres';
	@override String notReachable({required Object who}) => '${who} inaccessible';
}

// Path: tools
class _Translations$tools$fr extends Translations$tools$en {
	_Translations$tools$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get wifi => 'Wi-Fi';
	@override String get mobile => 'Données mobiles';
	@override String get ethernet => 'Ethernet';
	@override String get checking => 'Vérification';
	@override String get offline => 'Hors ligne';
	@override String get title => 'Outils';
	@override String get networkDesc => 'Contrôle de sécurité, ce que voient les sites, signal, routeur et DNS.';
	@override String get internet => 'Internet';
	@override String get speed => 'Test de débit';
	@override String get speedDesc => 'Réception, envoi et qualité vidéo';
	@override String get ping => 'Ping';
	@override String get pingDesc => 'Temps de réponse et gigue en direct';
	@override String get status => 'État des services';
	@override String get statusDesc => 'Une app est-elle accessible ou bloquée ici ?';
	@override String get trace => 'Traceroute';
	@override String get traceDesc => 'Chaque étape jusqu\'à un site';
	@override String get security => 'Ce réseau';
	@override String get devices => 'Appareils sur ce réseau';
	@override String get devicesDesc => 'Qui est sur votre Wi-Fi';
	@override String get router => 'Vérification du routeur';
	@override String get routerDesc => 'Ports ouverts par vos appareils';
	@override String get ports => 'Ports ouverts';
	@override String get portsDesc => 'Ports risqués sur un appareil ou un serveur';
	@override String get utilities => 'Utilitaires';
	@override String get wifiScanner => 'Scanner Wi-Fi';
	@override String get wifiDesc => 'Réseaux autour de vous et le canal le plus libre';
	@override String get wol => 'Wake on LAN';
	@override String get wolDesc => 'Allumer un ordinateur de ce réseau';
	@override String get passwordCheck => 'Vérifier un mot de passe';
	@override String get passwordCheckDesc => 'A-t-il fuité ?';
	@override String get linkCheck => 'Vérifier un lien';
	@override String get linkCheckDesc => 'Peut-on l\'ouvrir sans risque ?';
	@override String get breaches => 'Fuites de données';
	@override String get breachesDesc => 'Ce qui a fuité récemment';
	@override String get blocked => 'Ce qui est bloqué';
	@override String get blockedDesc => 'Sites bloqués sur ce réseau';
	@override String get helpTitle => 'Aidez quelqu\'un à se connecter';
	@override String get helpDesc => 'Partagez un peu de bande passante avec des personnes dans des pays bloqués';
	@override String get helpInfo => 'Votre téléphone devient un Snowflake, un pont bénévole du réseau Tor. Les personnes dans les pays qui bloquent Tor s\'y connectent pour atteindre l\'internet libre. Elles ne voient ni votre trafic ni vos contacts, et vous ne voyez pas ce qu\'elles ouvrent. Par défaut, il ne fonctionne que sur Wi-Fi sans limite de données et pendant la charge, et s\'arrête à votre limite mensuelle. Aidées compte les personnes connectées via votre téléphone ; rien d\'autre n\'est conservé à leur sujet.';
	@override String get helpOnNow => 'Aide en cours';
	@override String get helpWaitingWifi => 'En attente du Wi-Fi';
	@override String get helpWaitingCharging => 'En attente de la charge';
	@override String get helpLimitReached => 'Limite mensuelle atteinte';
	@override String get helpStarting => 'Démarrage';
	@override String get helpedToday => 'Aidées aujourd\'hui';
	@override String get helpThisMonth => 'Ce mois-ci';
	@override String get helpShared => 'Partagé';
	@override String get helpWifiOnly => 'Seulement en Wi-Fi';
	@override String get helpChargingOnly => 'Seulement en charge';
	@override String get helpDataLimit => 'Limite de données';
	@override String get helpNoLimit => 'Sans limite';
}

// Path: trace
class _Translations$trace$fr extends Translations$trace$en {
	_Translations$trace$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get info => 'Chaque étape est un routeur traversé par votre trafic jusqu\'au site.\n\nÉtapes silencieuses : beaucoup de routeurs ne répondent jamais à ces sondes. C\'est normal, pas une panne.\n\nAvec le VPN : le chemin commence dans le tunnel, votre réseau et votre fournisseur sont donc masqués.\n\nComment : il utilise l\'outil ping d\'Android avec une limite de sauts, les apps ne pouvant pas envoyer ces paquets directement.';
	@override String get title => 'Traceroute';
	@override String get stop => 'Arrêter';
	@override String get trace => 'Tracer';
	@override String get again => 'Tracer à nouveau';
	@override String get destination => 'Destination';
	@override String get hops => 'ÉTAPES';
	@override String get answered => 'RÉPONDU';
	@override String get total => 'TOTAL';
	@override String get thisPhone => 'Ce téléphone';
	@override String get silentOne => '1 étape silencieuse';
	@override String get yourRouter => 'Votre routeur';
	@override String ms({required Object n}) => '${n} ms';
	@override String silentMany({required Object n}) => '${n} étapes silencieuses';
	@override String hop({required Object n}) => 'Étape ${n}';
	@override String slowest({required Object ms, required Object hop}) => 'L\'essentiel du délai, ${ms} ms, est ajouté à l\'étape ${hop} : souvent un long câble entre pays, ou un lien chargé.';
	@override String get popular => 'POPULAIRES';
	@override String get recent => 'RÉCENTS';
	@override String get clearRecent => 'Effacer les récents';
	@override String hopsCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} étape',
		other: '${n} étapes',
	);
}

// Path: ports
class _Translations$ports$fr extends Translations$ports$en {
	_Translations$ports$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get ftpNote => 'Envoie les mots de passe en clair.';
	@override String get sshNote => 'Connexion à distance. Normal si vous l\'avez configurée.';
	@override String get telnetNote => 'Connexion à distance non chiffrée ; prisée des botnets.';
	@override String get dnsNote => 'Normal sur un routeur.';
	@override String get web => 'Web (HTTP)';
	@override String get webNote => 'Souvent la page d\'administration du routeur.';
	@override String get webTls => 'Web (HTTPS)';
	@override String get smb => 'Partage de fichiers Windows';
	@override String get smbNote => 'Ne devrait jamais être exposé à internet.';
	@override String get rtsp => 'Flux caméra RTSP';
	@override String get rtspNote => 'Une caméra diffuse peut-être ici.';
	@override String get upnpNote => 'Permet aux appareils d\'ouvrir eux-mêmes des ports du routeur.';
	@override String get rdp => 'Bureau à distance';
	@override String get rdpNote => 'Une voie d\'intrusion courante.';
	@override String get vncNote => 'Partage d\'écran, souvent sans mot de passe.';
	@override String get tr069Note => 'Gestion à distance par le fournisseur.';
	@override String get webAlt => 'Web (alt)';
	@override String get webAltTls => 'Web (HTTPS alt)';
	@override String get title => 'Ports ouverts';
	@override String get check => 'Vérifier les ports';
	@override String get address => 'Adresse de l\'appareil ou du serveur';
	@override String get risky => 'RISQUÉ';
	@override String get review => 'À VÉRIFIER';
	@override String get normal => 'NORMAL';
	@override String info({required Object n}) => 'Vérifie les ${n} ports importants des routeurs et appareils domestiques, et explique chaque port ouvert.\n\nNe vérifiez que les appareils et serveurs que vous possédez ou gérez.';
	@override String checking({required Object n}) => 'Vérification de ${n} ports';
	@override String yourRouter({required Object ip}) => 'Votre routeur est ${ip}';
	@override String noneOpen({required Object host}) => 'Aucun port courant ouvert sur ${host}.';
	@override String summary({required Object open, required Object n}) => '${open} ouverts sur ${n} vérifiés';
	@override String riskyCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} risqué',
		other: '${n} risqués',
	);
	@override String get noneRisky => 'Rien de risqué';
}

// Path: wifi
class _Translations$wifi$fr extends Translations$wifi$en {
	_Translations$wifi$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Scanner Wi-Fi';
	@override String get allow => 'Autoriser l\'analyse Wi-Fi';
	@override String get needsPermission => 'Nécessite l\'autorisation de localisation.';
	@override String get scanning => 'Analyse';
	@override String get again => 'Analyser à nouveau';
	@override String get failed => 'Échec de l\'analyse';
	@override String get none => 'Aucun réseau trouvé. La localisation est peut-être désactivée.';
	@override String get hidden => 'Réseau masqué';
	@override String nearby({required Object n}) => '${n} réseaux à proximité';
	@override String get permissionInfo => 'Android ne montre les réseaux Wi-Fi proches qu\'aux apps ayant l\'autorisation de localisation. G VPN l\'utilise pour lister les réseaux sur ce téléphone, rien d\'autre.';
	@override String get info => 'Liste les réseaux de la dernière analyse du téléphone. Android n\'autorise que quelques analyses par minute, une nouvelle analyse rapide peut donc afficher la même liste. Le canal suggéré est le moins encombré parmi 1, 6 et 11, les trois qui ne se chevauchent pas.';
	@override String get airMap => 'Carte des ondes';
	@override String get channels => 'Canaux';
	@override String get list => 'Liste';
	@override String get secure => 'Sécurisé';
	@override String get weakLabel => 'Faible';
	@override String get openLabel => 'Ouvert';
	@override String get sizeIsWidth => 'Taille = largeur du canal';
	@override String get strongest => 'LE PLUS FORT';
	@override String get openNearby => 'OUVERTS À PROXIMITÉ';
	@override String get onYourChannel => 'SUR VOTRE CANAL';
	@override String get noneNearby => 'Aucun';
	@override String get verdictOpen => 'N\'importe qui à proximité peut lire ce qui est envoyé';
	@override String get verdictWep => 'Sécurité ancienne, facile à casser';
	@override String get verdictWpa => 'Sécurité ancienne';
	@override String get verdictWps => 'WPS activé : plus facile à pénétrer';
	@override String get verdictGood => 'Bien protégé';
	@override String get maker => 'Fabricant';
	@override String get address => 'Adresse matérielle';
	@override String get privateAddress => 'Inventée par le routeur pour la confidentialité';
	@override String get you => 'Vous';
	@override String onClear({required Object name}) => '${name} est sur un canal libre';
	@override String move({required Object name, required Object n}) => 'Passez ${name} sur le canal ${n}';
	@override String get clear => 'Libre';
	@override String get busy => 'Occupé';
	@override String get crowded => 'Encombré';
	@override String get allBands => 'Toutes les bandes';
	@override String get openOnly => 'Ouverts seulement';
	@override String count({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} réseau',
		other: '${n} réseaux',
	);
}

// Path: errors
class _Translations$errors$fr extends Translations$errors$en {
	_Translations$errors$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get notAuthorized => 'L\'autorisation VPN n\'a pas été accordée.';
	@override String get turnedOff => 'Le VPN a été désactivé par le système ou une autre app.';
	@override String get busy => 'Une demande d\'autorisation est déjà ouverte.';
	@override String get cancelled => 'Connexion annulée.';
	@override String badConfig({required Object error}) => 'Cette configuration de serveur est invalide : ${error}';
	@override String get timeout => 'Le serveur n\'a pas répondu.';
	@override String get refused => 'Le serveur a refusé la connexion.';
	@override String failed({required Object error}) => 'Connexion impossible : ${error}';
	@override String get tryAnother => 'Les serveurs communautaires vont et viennent ; essayez-en un autre.';
	@override String get downloadFailed => 'Impossible de télécharger les réglages de ce serveur. Vérifiez votre connexion ou choisissez un autre serveur.';
}

// Path: scan
class _Translations$scan$fr extends Translations$scan$en {
	_Translations$scan$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get mobile => 'Données mobiles';
	@override String get ping => 'PING';
	@override String get noReply => 'Pas de réponse';
	@override String get dns => 'DNS';
	@override String get dnsQuad9 => 'Quad9, tunnel';
	@override String get dnsTunnel => 'Dans le tunnel';
	@override String get privateDns => 'DNS privé';
	@override String get dnsIsp => 'FAI : visible';
	@override String get network => 'RÉSEAU';
	@override String get offline => 'Hors ligne';
	@override String get open => 'Ouvert, sans mot de passe';
	@override String get wep => 'WEP, cassé';
	@override String get owe => 'Ouvert, chiffré';
	@override String get enterprise => 'Entreprise';
	@override String get unknown => 'Inconnu';
	@override String get wifi => 'WI-FI';
	@override String get signIn => 'Page de connexion';
	@override String ms({required Object n}) => '${n} ms';
	@override String covered({required Object what}) => '${what}, protégé';
}

// Path: legal
class _Translations$legal$fr extends Translations$legal$en {
	_Translations$legal$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get privacy => 'Politique de confidentialité';
	@override String get terms => 'Conditions d\'utilisation';
	@override String get licences => 'Licences open source';
}

// Path: update
class _Translations$update$fr extends Translations$update$en {
	_Translations$update$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get ready => 'Une mise à jour est prête';
	@override String get restart => 'Redémarrer';
}

// Path: details
class _Translations$details$fr extends Translations$details$en {
	_Translations$details$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get share => 'Partager';
	@override String connectedFor({required Object n}) => 'CONNECTÉ · ${n} MIN';
	@override String get notConnected => 'NON CONNECTÉ';
	@override String get downloaded => 'REÇU';
	@override String get uploaded => 'ENVOYÉ';
	@override String get lastUsed => 'DERNIÈRE UTILISATION';
	@override String get connection => 'Connexion';
	@override String get protocol => 'Protocole';
	@override String get address => 'Votre adresse';
	@override String get dns => 'DNS';
	@override String get routes => 'Routes';
	@override String get allTraffic => 'Tout le trafic';
	@override String someRoutes({required Object n}) => '${n} réseaux';
	@override String get keepalive => 'Keepalive';
	@override String get serverKey => 'Clé du serveur';
	@override String get copy => 'Copier';
	@override String get copied => 'Copié';
	@override String get manage => 'Gérer';
	@override String get export => 'Exporter pour sauvegarde';
	@override String get exportSub => 'Tous vos serveurs dans un fichier';
}

// Path: share
class _Translations$share$fr extends Translations$share$en {
	_Translations$share$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String title({required Object name}) => 'Partager ${name}';
	@override String get sameKey => 'Ceci partage la clé de ce téléphone. Quiconque l\'a peut utiliser votre serveur à votre place, et un seul appareil peut être connecté avec à la fois.';
	@override String get scanHint => 'Sur l\'autre téléphone : G VPN, Serveurs, Scanner un QR. Une image enregistrée fonctionne aussi.';
	@override String get saveImage => 'Enregistrer l\'image';
	@override String get send => 'Envoyer';
	@override String get appTitle => 'Partager G VPN';
	@override String get appInfo => 'Là où Google Play est difficile d\'accès, envoyez l\'app elle-même : elle passe de téléphone à téléphone par Nearby Share ou Bluetooth, sans internet. L\'autre téléphone peut demander d\'autoriser l\'installation depuis cette source. Sinon, envoyez un lien ou faites scanner le code.';
	@override String get appScanHint => 'Scannez pour ouvrir dans Google Play';
	@override String get appSendApp => 'Envoyer l\'app';
	@override String appSendAppSub({required Object size}) => 'Sans internet · ${size}';
	@override String get appDownload => 'Envoyer un lien de téléchargement';
	@override String get appDownloadSub => 'Fonctionne sans Google Play';
	@override String get appSendLink => 'Envoyer un lien';
	@override String get appSendLinkSub => 'Lien Google Play';
	@override String appMessage({required Object url}) => 'G VPN : VPN gratuit et mode Onion. ${url}';
}

// Path: add
class _Translations$add$fr extends Translations$add$en {
	_Translations$add$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ajouter un serveur';
	@override String get subtitle => 'Tout serveur WireGuard : un routeur, un VPS ou un serveur à la maison.';
	@override String get camera => 'Scanner avec l\'appareil photo';
	@override String get cameraSub => 'QR sur un autre écran';
	@override String get image => 'Depuis une image';
	@override String get imageSub => 'Capture d\'écran ou photo enregistrée';
	@override String get noQr => 'Aucun code QR trouvé dans cette image.';
	@override String get tip => 'Reçu le QR sur WhatsApp ou Telegram ? Touchez Partager sur l\'image et choisissez G VPN.';
}

// Path: backup
class _Translations$backup$fr extends Translations$backup$en {
	_Translations$backup$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String restored({required Object n}) => '${n} serveurs restaurés';
	@override String get nothingNew => 'Ces serveurs sont déjà là';
}

// Path: gs
class _Translations$gs$fr extends Translations$gs$en {
	_Translations$gs$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get proRequired => 'Les G Servers sont réservés aux abonnés G VPN Pro.';
	@override String get off => 'Les G Servers sont désactivés pour le moment.';
	@override String get network => 'Impossible de joindre les G Servers. Vérifiez votre connexion et réessayez.';
	@override String get active => 'ACTIF';
	@override String get servers => 'G Servers';
	@override String busy({required Object n}) => '${n} % occupé';
	@override String get offline => 'Hors ligne';
	@override String get devices => 'Vos appareils';
	@override String subtitle({required Object country}) => 'G Server · ${country} · WireGuard';
	@override String get busyLabel => 'OCCUPATION';
	@override String get status => 'ÉTAT';
	@override String get online => 'En ligne';
	@override String get onThisServer => 'Sur ce serveur';
	@override String get thisPhone => 'Ce téléphone';
	@override String get added => 'Ajouté · clé créée ici';
	@override String get notAdded => 'Ajouté à la connexion';
	@override String get logs => 'Journaux d\'activité';
	@override String get noneKept => 'Aucun conservé';
	@override String get privacy => 'Le serveur ne connaît ce téléphone que par sa clé publique. Il ne garde aucune trace des sites visités ni du trafic envoyé.';
	@override String get stepPro1 => 'Installez G VPN sur le téléphone, connecté au même compte Google.';
	@override String get stepPro2 => 'Ouvrez l\'onglet Pro. Pro se débloque seul, ou touchez Restaurer.';
	@override String get step3 => 'Touchez Se connecter. Le téléphone crée sa clé et est ajouté aux G Servers. Ni QR, ni code.';
	@override String get stepFree1 => 'Installez G VPN sur le téléphone.';
	@override String get stepFree2 => 'Ouvrez l\'onglet Pro.';
	@override String get devicesIntroPro => 'Pro suit votre compte Google. Chaque téléphone a sa propre clé, ils ne se déconnectent donc jamais l\'un l\'autre.';
	@override String get devicesIntroFree => 'Chaque téléphone a sa propre clé, ils ne se déconnectent donc jamais l\'un l\'autre.';
	@override String get otherPhone => 'Un autre téléphone';
	@override String lastConnected({required Object when}) => 'Dernière connexion ${when}';
	@override String get noDevices => 'Connectez-vous une fois à un G Server et vos téléphones apparaîtront ici.';
	@override String get addTitle => 'Ajouter un téléphone ou réinstaller';
	@override String idle({required Object n}) => 'Un téléphone qui ne s\'est pas connecté depuis ${n} jours est retiré des G Servers automatiquement, un ancien téléphone ne prend donc jamais de place.';
	@override String limitNote({required Object n}) => 'Jusqu\'à ${n} téléphones par forfait.';
	@override String fullTitle({required Object n}) => 'Les ${n} places sont prises';
	@override String get fullBody => 'Retirez un téléphone que vous n\'utilisez plus et celui-ci se connectera aussitôt.';
	@override String get busyNow => 'Trop de nouveaux téléphones en ce moment. Réessayez un peu plus tard.';
	@override String get serverFull => 'Ce serveur est plein. Essayez un autre G Server.';
	@override String get ping => 'PING';
	@override String get last24 => 'Occupation, dernières 24 heures';
	@override String get noHistory => 'Le graphique se remplit au fil de l\'utilisation du serveur.';
	@override String chartLabel({required Object max}) => 'Occupation sur 24 heures, au plus ${max} pour cent';
	@override String get hoursAgo => 'il y a 24 h';
	@override String get now => 'Maintenant';
	@override String get included => 'Inclus';
	@override String get perkServers => 'Serveurs rapides et privés';
	@override String get perkServersSub => 'WireGuard, gérés par nous, sans journaux d\'activité';
	@override String get perkLinks => 'Vérification de liens illimitée';
	@override String get perkLinksSub => 'Vérifiez chaque lien qu\'on vous envoie';
	@override String devicesOf({required Object used, required Object limit}) => 'Vos appareils · ${used} sur ${limit}';
	@override String get eachKey => 'Chaque téléphone a sa propre clé';
	@override String get connected => 'Connecté';
	@override String get bestNow => 'LE MEILLEUR POUR VOUS';
	@override String get logsShort => 'JOURNAUX';
	@override String get howConnects => 'Mode de connexion';
	@override String get howConnectsInfo => 'Standard, c\'est WireGuard simple : le plus rapide.\n\nFurtif cache qu\'il s\'agit d\'un VPN, pour les réseaux qui bloquent les VPN. Il essaie d\'abord Reality, qui ressemble à du HTTPS ordinaire vers un site connu, puis AmneziaWG, un WireGuard sans ses signes distinctifs.\n\nAuto utilise d\'abord Furtif là où les VPN sont souvent bloqués, et Standard ailleurs, en passant seul en Furtif si Standard ne passe pas.';
	@override String get modeAuto => 'Auto';
	@override String get modeAutoSub => 'Le mieux ici';
	@override String get modeStandard => 'Standard';
	@override String get modeStandardSub => 'Le plus rapide';
	@override String get modeStealth => 'Furtif';
	@override String get modeStealthSub => 'Difficile à bloquer';
	@override String stealthVia({required Object way}) => 'Furtif · ${way}';
}

// Path: map
class _Translations$map$fr extends Translations$map$en {
	_Translations$map$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get open => 'Ouvrir la carte';
	@override String get searchCountries => 'Rechercher un pays';
	@override String get noMatch => 'Aucun pays ne correspond';
	@override String get locate => 'Ma position';
	@override String get list => 'Liste';
	@override String get map => 'Carte';
	@override String freeServers({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} serveur gratuit',
		other: '${n} serveurs gratuits',
	);
	@override late final _Translations$map$grade$fr grade = _Translations$map$grade$fr._(_root);
	@override String get switchTo => 'Changer';
	@override String freeServer({required Object n}) => 'Serveur gratuit ${n}';
	@override String get best => 'TOP';
	@override String gServers({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} G Server',
		other: '${n} G Servers',
	);
}

// Path: stats
class _Translations$stats$fr extends Translations$stats$en {
	_Translations$stats$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get thisWeek => 'Cette semaine';
	@override String get time => 'Temps';
	@override String get data => 'Données';
	@override String get protected => 'protégé';
	@override String get throughVpn => 'via le VPN';
	@override String get seeDetails => 'Voir les détails';
	@override String get title => 'Statistiques';
	@override String get week => 'Semaine';
	@override String get month => 'Mois';
	@override String get protectedLabel => 'PROTÉGÉ';
	@override String get dataUsed => 'DONNÉES UTILISÉES';
	@override String get byServer => 'PAR SERVEUR';
	@override String get onPhone => 'Conservé uniquement sur ce téléphone';
	@override String get reset => 'Réinitialiser';
	@override String get resetTitle => 'Réinitialiser les statistiques ?';
	@override String get resetBody => 'Efface le temps protégé et les données sur ce téléphone. Action irréversible.';
	@override String hm({required Object h, required Object m}) => '${h} h ${m} min';
	@override String m({required Object m}) => '${m} min';
	@override String get empty => 'Connectez-vous pour commencer à compter.';
}

// Path: recents
class _Translations$recents$fr extends Translations$recents$en {
	_Translations$recents$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Récents';
	@override String get allServers => 'Tous les serveurs';
	@override String get free => 'Serveur gratuit';
	@override String get yours => 'Votre serveur';
	@override String get gserver => 'G Server';
}

// Path: presets
class _Translations$presets$fr extends Translations$presets$en {
	_Translations$presets$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Préréglages';
	@override String get all => 'Tous';
	@override String get newPreset => 'Nouveau préréglage';
	@override String get edit => 'Modifier le préréglage';
	@override String get name => 'Nom';
	@override String get namePlaceholder => 'Mon préréglage';
	@override String get server => 'SERVEUR';
	@override String get fastestOption => 'Le plus rapide';
	@override String get countryOption => 'Pays';
	@override String get pickCountry => 'Choisir un pays';
	@override String get skipMyCountry => 'Éviter mon pays';
	@override String get notMine => 'pas mon pays';
	@override String get protocol => 'PROTOCOLE';
	@override String get auto => 'Auto';
	@override String get tryNext => 'Si bloqué, essayer le serveur suivant';
	@override String get shield => 'BOUCLIER';
	@override String get followRules => 'Comme dans Règles';
	@override String get allApps => 'Toutes les apps via le VPN';
	@override String get allAppsShort => 'toutes les apps';
	@override String get save => 'Enregistrer';
	@override String get delete => 'Supprimer';
	@override String get reset => 'Rétablir par défaut';
	@override String get none => 'Aucun serveur gratuit ne convient à ce préréglage pour l\'instant.';
	@override late final _Translations$presets$names$fr names = _Translations$presets$names$fr._(_root);
	@override String get where => 'Où';
	@override String get protection => 'Protection';
	@override String get connection => 'Connexion';
	@override String get newChip => 'Nouveau';
}

// Path: shield
class _Translations$shield$fr extends Translations$shield$en {
	_Translations$shield$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Bouclier';
	@override String get sub => 'Actif pendant la connexion';
	@override String get off => 'Désactivé';
	@override String get offSub => 'Le DNS du serveur';
	@override String get malware => 'Logiciels malveillants';
	@override String get malwareSub => 'Bloque les sites dangereux et d\'hameçonnage';
	@override String get family => 'Malveillants et adultes';
	@override String get familySub => 'Bloque aussi les contenus pour adultes';
	@override String get custom => 'DNS personnalisé';
	@override String get customSub => 'Vos propres serveurs DNS';
	@override String get customHint => 'Adresse IP, par exemple 1.1.1.1';
	@override String get invalid => 'Saisissez une ou deux adresses IP.';
}

// Path: checks
class _Translations$checks$fr extends Translations$checks$en {
	_Translations$checks$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Vérifications de sécurité';
	@override String get password => 'Mot de passe';
	@override String get link => 'Lien';
	@override String get pwTitle => 'A-t-il fuité ?';
	@override String get pwHint => 'Mot de passe à vérifier';
	@override String get showPassword => 'Afficher le mot de passe';
	@override String get hidePassword => 'Masquer le mot de passe';
	@override String get check => 'Vérifier';
	@override String get leaked => 'Trouvé dans des fuites';
	@override String seen({required Object n}) => 'Vu ${n} fois';
	@override String get leakedAdvice => 'Changez-le partout où vous l\'utilisez, en commençant par l\'e-mail et la banque.';
	@override String get notFound => 'Absent des fuites connues';
	@override String get notFoundAdvice => 'Bon signe, mais pas une garantie. Utilisez un mot de passe différent pour chaque compte.';
	@override String get failed => 'Vérification impossible. Réessayez.';
	@override String get private => 'Votre mot de passe ne quitte jamais ce téléphone';
	@override String get linkTitle => 'Ce lien est-il sûr ?';
	@override String get linkHint => 'Lien à vérifier';
	@override String get paste => 'Coller';
	@override String get danger => 'Lien dangereux';
	@override String get dangerAdvice => 'Ne l\'ouvrez pas et ne saisissez aucune information.';
	@override String get clear => 'Absent des listes de malveillance ou d\'hameçonnage connues';
	@override String get clearAdvice => 'Regardez quand même l\'adresse avant de vous connecter quelque part.';
	@override String get goesTo => 'Mène à';
	@override String get redirects => 'Redirections';
	@override String get invalid => 'Cela ne ressemble pas à une adresse web.';
	@override String get busy => 'Trop de vérifications. Réessayez dans un moment.';
	@override String get unavailable => 'La vérification de liens n\'est pas disponible pour le moment.';
	@override String get listed => 'Connu pour malveillance ou hameçonnage';
	@override String get missing => 'Aucun site à cette adresse';
	@override String get missingAdvice => 'Vérifiez l\'orthographe : les arnaques utilisent souvent des adresses ressemblantes.';
	@override String left({required Object n, required Object total}) => '${n} vérifications gratuites sur ${total} restantes ce mois-ci';
	@override String get usedUp => 'Vous avez utilisé les vérifications de liens gratuites du mois';
	@override String get usedUpSub => 'Pro offre des vérifications illimitées. Vos vérifications gratuites reviennent le 1er.';
	@override String get getPro => 'Passer à Pro';
}

// Path: toolSettings
class _Translations$toolSettings$fr extends Translations$toolSettings$en {
	_Translations$toolSettings$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Réglages des outils';
	@override String get askMobile => 'Demander avant un test de débit en données mobiles';
	@override String get askMobileSub => 'Un test peut utiliser plus de 100 Mo sur une connexion rapide';
	@override String get mobileTitle => 'Utiliser les données mobiles ?';
	@override String get mobileBody => 'Un test de débit peut utiliser plus de 100 Mo sur une connexion rapide.';
	@override String get mobileGo => 'Tester';
	@override String get safe => 'Sûr';
	@override String get unsafe => 'Risqué';
	@override String devices({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} appareil',
		other: '${n} appareils',
	);
	@override String get hideMac => 'Masquer les adresses matérielles';
	@override String get hideMacSub => 'N\'affiche que la partie fabricant des adresses MAC';
	@override String get names => 'Afficher les noms des routeurs et serveurs';
	@override String get namesSub => 'Recherche les noms des adresses dans Traceroute';
	@override String get remember => 'Mémoriser les hôtes récents';
	@override String get rememberSub => 'Pour Traceroute';
	@override String get clear => 'Effacer l\'historique des outils';
	@override String get clearSub => 'Oublie les hôtes récents et les appareils de chaque réseau';
	@override String get clearGo => 'Effacer';
}

// Path: security
class _Translations$security$fr extends Translations$security$en {
	_Translations$security$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get tab => 'Sécurité';
	@override String get good => 'Bon';
	@override String get fair => 'Moyen';
	@override String get atRisk => 'À risque';
	@override String get allClear => 'Rien à corriger';
	@override String checked({required Object time}) => 'Vérifié ${time}';
	@override String get trend => 'DEUX DERNIÈRES SEMAINES';
	@override String get checking => 'Vérification de ce réseau';
	@override String get snoozed => 'Reporté';
	@override String get remindLater => 'Me le rappeler plus tard';
	@override String get unsnooze => 'Me le rappeler maintenant';
	@override String get review => 'Vérifier';
	@override String get confirmGo => 'Confirmer';
	@override String get scanGo => 'Analyser';
	@override String get look => 'Voir';
	@override String get connectGo => 'Se connecter';
	@override String get checkAgain => 'Vérifier à nouveau';
	@override String get wifiOpen => 'Le Wi-Fi est ouvert';
	@override String get wifiOpenDetail => 'N\'importe qui à proximité peut voir ce qui est envoyé';
	@override String get wifiWep => 'Le Wi-Fi utilise WEP';
	@override String get wifiWepDetail => 'Sécurité ancienne, facile à casser';
	@override String get wifiOwe => 'Le Wi-Fi utilise Enhanced Open';
	@override String get wifiOweDetail => 'Chiffré, mais tout le monde peut s\'y joindre';
	@override String get wifiSecure => 'Chiffrement Wi-Fi';
	@override String get wifiUnknown => 'Sécurité Wi-Fi inconnue';
	@override String get wifiUnknownDetail => 'Android n\'a pas indiqué sa protection';
	@override String get wps => 'WPS est activé';
	@override String get wpsDetail => 'Désactivez-le dans les réglages du routeur';
	@override String get upnpOff => 'Le routeur garde les ports fermés';
	@override String get upnpOffDetail => 'UPnP est désactivé';
	@override String get upnpOn => 'Le routeur laisse les appareils ouvrir des ports';
	@override String get upnpOnDetail => 'UPnP est activé';
	@override String get portsOk => 'Aucun port risqué sur le routeur';
	@override String get portsRisky => 'Ports risqués ouverts sur le routeur';
	@override String get scanFirst => 'Analysez pour voir qui est là';
	@override String get scanFirstDetail => 'Les appareils inconnus font baisser le score';
	@override String get notMineDetail => 'Consultez la liste des appareils du routeur';
	@override String get confirmDetail => 'Marquez ceux qui vous appartiennent';
	@override String get devicesOk => 'Tous les appareils sont connus';
	@override String get devicesOkDetail => 'Vous les avez tous confirmés';
	@override String get camera => 'Une caméra est sur ce réseau';
	@override String get dnsHijack => 'Les noms inconnus sont redirigés';
	@override String get dnsHijackDetail => 'Votre fournisseur ou routeur réécrit les requêtes';
	@override String get dnsOk => 'Le DNS répond normalement';
	@override String get dnsOkDetail => 'Aucun signe de redirection';
	@override String get vpnOn => 'Le VPN est activé';
	@override String get vpnOnDetail => 'Le trafic sort par le tunnel';
	@override String get vpnOff => 'Le VPN est désactivé';
	@override String get vpnOffDetail => 'Votre fournisseur voit chaque site';
	@override String toFix({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} chose à corriger',
		other: '${n} choses à corriger',
	);
	@override String upnpOpened({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} port ouvert par des appareils',
		other: '${n} ports ouverts par des appareils',
	);
	@override String portsChecked({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} port vérifié',
		other: '${n} ports vérifiés',
	);
	@override String notMine({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} appareil n\'est pas à vous',
		other: '${n} appareils ne sont pas à vous',
	);
	@override String confirm({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} appareil à confirmer',
		other: '${n} appareils à confirmer',
	);
}

// Path: providers
class _Translations$providers$fr extends Translations$providers$en {
	_Translations$providers$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get tab => 'Internet';
	@override String get unavailable => 'Impossible de joindre la liste des fournisseurs. Vérifiez votre connexion.';
	@override String get cached => 'D\'après votre dernière vérification sans VPN';
	@override String get notEnough => 'Pas encore assez d\'avis';
	@override String get yourRating => 'Votre note ce mois-ci';
	@override String get yourSpeed => 'VOTRE DÉBIT';
	@override String get runTest => 'Lancer un test de débit';
	@override String get aboutAverage => 'Dans la moyenne locale';
	@override String aboveAverage({required Object pct}) => '${pct} % au-dessus de la moyenne locale';
	@override String belowAverage({required Object pct}) => '${pct} % en dessous de la moyenne locale';
	@override String get call => 'Appeler';
	@override String get website => 'Site web';
	@override String get outages => 'Pannes';
	@override String get rate => 'Noter';
	@override String get changeRating => 'Modifier la note';
	@override String get compare => 'Comparer';
	@override String rateTitle({required Object name}) => 'Noter ${name}';
	@override String get oncePerMonth => 'Une note par mois';
	@override String get tapStars => 'Touchez les étoiles';
	@override String verified({required Object mbps}) => 'Vérifié par votre test de débit : ${mbps} Mbps';
	@override String get busy => 'Trop de notes depuis ici. Réessayez plus tard.';
	@override String get failed => 'Publication impossible. Réessayez.';
	@override String get post => 'Publier la note';
	@override String get nearTitle => 'Fournisseurs près de chez vous';
	@override String slower({required Object pct}) => 'Votre débit est ${pct} % sous la moyenne de votre fournisseur ici';
	@override String inPlace({required Object place}) => 'Internet à domicile à ${place}';
	@override String get byRating => 'Note';
	@override String get bySpeed => 'Débit';
	@override String get footnote => 'Les débits sont des moyennes des tests G VPN';
	@override String get noneNearby => 'Pas encore d\'avis près de vous. Soyez le premier.';
	@override String get you => 'Vous';
	@override String get topRated => 'Les mieux notés';
	@override String starsOf({required Object n}) => '${n} sur 5';
	@override late final _Translations$providers$tags$fr tags = _Translations$providers$tags$fr._(_root);
	@override late final _Translations$providers$words$fr words = _Translations$providers$words$fr._(_root);
	@override String ratings({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} avis',
		other: '${n} avis',
	);
}

// Path: alerts
class _Translations$alerts$fr extends Translations$alerts$en {
	_Translations$alerts$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get channel => 'Alertes';
	@override String get title => 'Alertes';
	@override String get markAllRead => 'Tout marquer comme lu';
	@override String get clearAll => 'Tout effacer';
	@override String get thisNetwork => 'ce réseau';
	@override String openWifiTitle({required Object name}) => 'Vous avez rejoint un Wi-Fi ouvert : ${name}';
	@override String get openWifiBody => 'N\'importe qui à proximité peut voir ce qui est envoyé. Activez G VPN.';
	@override String get reportTitle => 'Votre rapport hebdomadaire est prêt';
	@override String reportBody({required Object hours}) => '${hours} heures protégées la semaine dernière';
	@override String blockedTitle({required Object name}) => '${name} est bloqué ici';
	@override String get blockedBody => 'Il répond via le VPN';
	@override late final _Translations$alerts$kinds$fr kinds = _Translations$alerts$kinds$fr._(_root);
	@override String newDeviceTitle({required num n, required Object network}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Nouvel appareil sur ${network}',
		other: '${n} nouveaux appareils sur ${network}',
	);
	@override String get settings => 'Réglages des alertes';
	@override String get look => 'Voir';
	@override String get read => 'Lu';
	@override String get open => 'Ouvrir';
	@override String get check => 'Vérifier';
	@override String get today => 'AUJOURD\'HUI';
	@override String get thisWeek => 'CETTE SEMAINE';
	@override String get earlier => 'PLUS TÔT';
	@override String get all => 'Toutes';
	@override String get quiet => 'Tout est calme';
	@override String get quietSub => 'Rien n\'a eu besoin de vous récemment';
	@override String breachTitle({required Object name}) => 'Nouvelle fuite : ${name}';
	@override late final _Translations$alerts$status$fr status = _Translations$alerts$status$fr._(_root);
}

// Path: report
class _Translations$report$fr extends Translations$report$en {
	_Translations$report$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Rapport hebdomadaire';
	@override String get share => 'Partager en image';
	@override String get shareText => 'Ma semaine avec G VPN';
	@override String get safer => 'Une semaine plus sûre';
	@override String get moreProtected => 'Plus protégé que la semaine dernière';
	@override String get yourWeek => 'Votre semaine';
	@override String soFar({required Object range}) => '${range}, jusqu\'ici';
	@override String get protected => 'Protégé';
	@override String get data => 'Données';
	@override String get security => 'Sécurité';
	@override String get speed => 'Meilleur débit';
	@override String get noScore => 'Non vérifié';
	@override String get noTest => 'Aucun test';
	@override String get bestDirect => 'Test direct';
	@override String moreThan({required Object d}) => '${d} de plus que la semaine dernière';
	@override String lessThan({required Object d}) => '${d} de moins que la semaine dernière';
	@override String get protectedTime => 'TEMPS PROTÉGÉ';
	@override String mostUsed({required Object name}) => 'Le plus utilisé : ${name}';
	@override String get quiet => 'Une semaine calme : rien n\'a eu besoin de vous';
	@override String newDevices({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} nouvel appareil s\'est connecté',
		other: '${n} nouveaux appareils se sont connectés',
	);
	@override String openWifi({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} Wi-Fi ouvert rejoint',
		other: '${n} Wi-Fi ouverts rejoints',
	);
	@override String blocked({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} app bloquée',
		other: '${n} apps bloquées',
	);
	@override String breaches({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} grosse nouvelle fuite',
		other: '${n} grosses nouvelles fuites',
	);
}

// Path: breaches
class _Translations$breaches$fr extends Translations$breaches$en {
	_Translations$breaches$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Fuites de données';
	@override String get info => 'Les dernières fuites de données, d\'après la liste publique de Have I Been Pwned. Rien vous concernant n\'est envoyé : la liste est la même pour tous.\n\nSi vous aviez un compte sur un site touché, changez ce mot de passe, et partout où vous l\'avez réutilisé.';
	@override String get unavailable => 'Impossible de charger la liste des fuites. Vérifiez votre connexion.';
	@override String get biggest => 'LA PLUS GROSSE DU MOIS';
	@override String get newest => 'Récentes';
	@override String get biggestSort => 'Plus grosses';
	@override String get withPasswords => 'Avec mots de passe';
	@override String get passwordsMark => 'MOTS DE PASSE';
	@override String get one => 'Fuite';
	@override String get checkPassword => 'Vérifier un mot de passe';
	@override String get verified => 'Vérifiée';
	@override String get hasPasswords => 'Contient des mots de passe';
	@override String get accountsLabel => 'Comptes';
	@override String get happened => 'Survenue';
	@override String get published => 'Publiée';
	@override String get website => 'Site web';
	@override String get leaked => 'CE QUI A FUITÉ';
	@override String get ifUsed => 'SI VOUS L\'UTILISIEZ';
	@override String get stepPassword => 'Changez le mot de passe utilisé là-bas';
	@override String get stepReuse => 'Changez-le partout où vous avez utilisé le même';
	@override String get stepTwoStep => 'Activez la validation en deux étapes quand c\'est possible';
	@override String get stepScams => 'Attendez-vous à des appels et SMS frauduleux';
	@override String accounts({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${count} compte',
		other: '${count} comptes',
	);
	@override String worldwide({required Object n}) => 'Monde entier · ${n}';
	@override String get noneHere => 'Aucune fuite d\'ici dans la liste récente.';
	@override String get bigMap => 'Carte plus grande';
	@override String get showInList => 'Afficher dans la liste';
	@override String get mapTitle => 'Carte des fuites';
	@override String get zoomIn => 'Zoom avant';
	@override String get zoomOut => 'Zoom arrière';
	@override String get wholeWorld => 'Monde entier';
	@override String count({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} fuite',
		other: '${n} fuites',
	);
	@override String get findCountry => 'Trouver un pays';
	@override String get seeAll => 'Tout voir';
	@override String get search => 'Rechercher des fuites';
}

// Path: blocked
class _Translations$blocked$fr extends Translations$blocked$en {
	_Translations$blocked$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ce qui est bloqué';
	@override String get info => 'Teste des sites connus depuis ce téléphone, sans le VPN, et montre lesquels ce réseau bloque et comment.\n\nMauvaise adresse : la résolution de nom du réseau donne une fausse réponse.\n\nCoupé : la connexion est réinitialisée dès le début.\n\nPas de réponse : rien ne revient.\n\nPage de blocage : autre chose répond à la place du site.\n\nLe test montre où un site est bloqué, pas qui l\'a bloqué. Rien n\'est conservé ni envoyé.';
	@override String get thisNetwork => 'Ce réseau';
	@override String get country => 'Votre pays';
	@override String get question => 'Qu\'est-ce qui est bloqué ici ?';
	@override String get testingOn => 'TEST SUR';
	@override String get vpnOn => 'VPN ACTIVÉ';
	@override String get turnOff => 'Désactivez G VPN pour tester';
	@override String get test => 'Tester ce réseau';
	@override String get stop => 'Arrêter';
	@override String sitesToTest({required Object n}) => 'SITES À TESTER · ${n}';
	@override String ofSites({required Object n}) => 'sur ${n} sites';
	@override String blockedCount({required Object n}) => '${n} BLOQUÉS';
	@override String openCount({required Object n}) => '${n} ACCESSIBLES';
	@override String noneBlocked({required Object network}) => 'Rien n\'est bloqué sur ${network}';
	@override String openOf({required Object open, required Object total}) => '${open} sur ${total} accessibles';
	@override String get allWork => 'TOUS MARCHENT AVEC G VPN';
	@override String get blockedHeading => 'BLOQUÉS';
	@override String get byKind => 'PAR TYPE';
	@override String get worksVpn => 'Marche avec le VPN';
	@override String get failsVpn => 'Bloqué même via le VPN';
	@override String get checkVpn => 'Vérifier via G VPN';
	@override String get connect => 'Connecter G VPN';
	@override String get again => 'Tester à nouveau';
	@override String get withoutVpn => 'SANS VPN';
	@override String get throughVpn => 'VIA G VPN';
	@override String get notChecked => 'Non vérifié';
	@override String get opens => 'S\'ouvre';
	@override String get stillBlocked => 'Bloqué';
	@override String get whatHappened => 'CE QUI S\'EST PASSÉ';
	@override String countryBlocked({required Object country}) => 'sites bloqués en ${country}';
	@override String get countrySub => 'Trouvés par des tests bénévoles ces 30 derniers jours';
	@override String get countryNone => 'Aucun site bloqué signalé ces 30 derniers jours.';
	@override String get countryUnavailable => 'Impossible de charger les résultats du pays. Vérifiez votre connexion.';
	@override String get confirmed => 'BLOQUÉ';
	@override String get oftenFails => 'ÉCHOUE SOUVENT';
	@override late final _Translations$blocked$kinds$fr kinds = _Translations$blocked$kinds$fr._(_root);
	@override late final _Translations$blocked$how$fr how = _Translations$blocked$how$fr._(_root);
	@override late final _Translations$blocked$fail$fr fail = _Translations$blocked$fail$fr._(_root);
	@override late final _Translations$blocked$steps$fr steps = _Translations$blocked$steps$fr._(_root);
	@override late final _Translations$blocked$consent$fr consent = _Translations$blocked$consent$fr._(_root);
	@override String someBlocked({required num n, required Object network}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} site bloqué sur ${network}',
		other: '${n} sites bloqués sur ${network}',
	);
	@override String tests({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} test',
		other: '${n} tests',
	);
}

// Path: home.status
class _Translations$home$status$fr extends Translations$home$status$en {
	_Translations$home$status$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get paused => 'En pause';
	@override String get reconnecting => 'Reconnexion';
	@override String get protected => 'Protégé';
	@override String get connecting => 'Connexion';
	@override String get stopping => 'Arrêt';
	@override String get notProtected => 'Non protégé';
}

// Path: home.network
class _Translations$home$network$fr extends Translations$home$network$en {
	_Translations$home$network$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'CE RÉSEAU';
	@override String get wifi => 'Wi-Fi';
	@override String get offline => 'Hors ligne';
	@override String get showName => 'Afficher le nom';
	@override String get scanFailed => 'Échec de l\'analyse. Elle reprendra quand le réseau changera.';
	@override String get checking => 'Vérification de ce réseau';
	@override String get refresh => 'Actualiser';
	@override String get security => 'Sécurité';
	@override String get ping => 'Ping';
	@override String get lookups => 'Requêtes DNS';
	@override String get securityNone => 'Aucune';
	@override String get lookupsVisible => 'Visibles';
	@override String get lookupsPrivate => 'Privées';
	@override String get verdictOpen => 'Wi-Fi ouvert';
	@override String get verdictWeak => 'Sécurité Wi-Fi faible';
	@override String get verdictSignIn => 'Connexion requise';
	@override String get verdictVisible => 'Requêtes visibles';
	@override String get verdictSafe => 'Semble sûr';
	@override String get coverIt => 'Se connecter pour le protéger';
}

// Path: home.card
class _Translations$home$card$fr extends Translations$home$card$en {
	_Translations$home$card$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get downloaded => 'REÇU';
	@override String get uploaded => 'ENVOYÉ';
	@override String get wireguard => 'WireGuard';
	@override String openvpn({required Object proto}) => 'OpenVPN ${proto}';
	@override String get selected => 'SÉLECTIONNÉ';
	@override String get browsingFrom => 'NAVIGATION DEPUIS';
	@override String get disconnect => 'Se déconnecter';
	@override String get change => 'Changer';
	@override String get enabled => 'Activé';
	@override String get shield => 'BOUCLIER';
	@override String get stepRoute => 'Trouver la route';
	@override String get stepHandshake => 'Négociation';
	@override String get stepEncrypt => 'Chiffrer le trafic';
}

// Path: home.tiles
class _Translations$home$tiles$fr extends Translations$home$tiles$en {
	_Translations$home$tiles$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get shield => 'Bouclier';
	@override String get appsDirect => 'Apps en direct';
	@override String get appsAll => 'Toutes les apps protégées';
	@override String appsSkip({required Object n}) => '${n} hors du VPN';
	@override String get autoConnect => 'Connexion auto';
	@override String get autoOpen => 'Sur Wi-Fi public';
	@override String get autoAny => 'Sur tout Wi-Fi';
	@override String get speed => 'Débit';
	@override String get speedTap => 'Touchez pour tester';
	@override String speedDirect({required Object mbps}) => 'Direct ${mbps} Mbps';
}

// Path: home.fastest
class _Translations$home$fastest$fr extends Translations$home$fastest$en {
	_Translations$home$fastest$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Serveur gratuit le plus rapide';
	@override String get pickedFrom => 'Choisi parmi';
	@override String more({required Object n}) => '+${n}';
	@override String get finding => 'Recherche du serveur le plus rapide';
	@override String get failed => 'Les serveurs gratuits n\'ont pas pu charger';
	@override String get how => 'Comment le serveur est choisi';
	@override String get sheetBody => 'G VPN vous connecte au serveur gratuit le mieux classé en ce moment, selon le débit, la charge et la durée de fonctionnement. Le classement change au fil des serveurs.';
}

// Path: home.ip
class _Translations$home$ip$fr extends Translations$home$ip$en {
	_Translations$home$ip$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ce que voient les sites';
	@override String get real => 'Votre vraie position';
	@override String get vpn => 'Position du VPN';
	@override String get address => 'Adresse IP';
	@override String get coordinates => 'Coordonnées';
	@override String get note => 'Estimée d\'après votre IP. Jamais conservée.';
	@override String get hide => 'Masquer ma position';
	@override String near({required Object place}) => 'Près de ${place}';
}

// Path: servers.tabs
class _Translations$servers$tabs$fr extends Translations$servers$tabs$en {
	_Translations$servers$tabs$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get pro => 'Pro';
	@override String get free => 'Gratuits';
	@override String get yours => 'Les vôtres';
}

// Path: servers.sheet
class _Translations$servers$sheet$fr extends Translations$servers$sheet$en {
	_Translations$servers$sheet$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'D\'où viennent les serveurs';
	@override String get subtitle => 'Trois types, une seule liste';
	@override String get free => 'Serveurs bénévoles, vérifiés toutes les deux heures. Leurs opérateurs conservent les journaux de connexion environ deux semaines.';
	@override String get pro => 'Gérés par nous sur WireGuard. Aucun journal d\'activité, aucun compte.';
	@override String get yours => 'Tout serveur WireGuard que vous gérez : un routeur, un VPS ou un serveur à la maison.';
}

// Path: servers.badges
class _Translations$servers$badges$fr extends Translations$servers$badges$en {
	_Translations$servers$badges$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get mostUsed => 'LE PLUS UTILISÉ';
	@override String get mostStable => 'LE PLUS STABLE';
	@override String get fastest => 'LE PLUS RAPIDE';
}

// Path: servers.filters
class _Translations$servers$filters$fr extends Translations$servers$filters$en {
	_Translations$servers$filters$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get all => 'Tous';
	@override String get fastest => 'Plus rapides';
	@override String get stable => 'Plus stables';
	@override String get popular => 'Populaires';
}

// Path: servers.own
class _Translations$servers$own$fr extends Translations$servers$own$en {
	_Translations$servers$own$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Gérez votre propre serveur';
	@override String get subtitle => 'Tout serveur WireGuard convient';
	@override String get router => 'Un routeur';
	@override String get routerBody => 'Beaucoup de routeurs intègrent WireGuard. Exportez la configuration client et scannez son code QR ici.';
	@override String get vps => 'Un VPS';
	@override String get vpsBody => 'N\'importe quel petit serveur Linux. Installez WireGuard, créez un client et importez son fichier de configuration.';
	@override String get home => 'Un serveur à la maison';
	@override String get homeBody => 'Accédez à votre propre réseau de partout, de la même façon.';
	@override String get noneYet => 'Pas encore de serveur ?';
	@override String get addAnother => 'En ajouter un';
	@override String get hint => 'Sur un routeur, un VPS ou un serveur à la maison';
}

// Path: pro.free
class _Translations$pro$free$fr extends Translations$pro$free$en {
	_Translations$pro$free$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Votre forfait';
	@override String get headline => 'Tout est gratuit';
	@override String get body => 'Tous les serveurs et tous les outils, sans compte ni publicité.';
	@override String get included => 'Inclus';
	@override String get servers => 'Serveurs gratuits';
	@override String get serversSub => 'Classés par débit et stabilité dans des dizaines de pays';
	@override String get own => 'Vos propres serveurs';
	@override String get ownSub => 'Connectez-vous à tout routeur, VPS ou serveur WireGuard';
	@override String get shield => 'Bouclier';
	@override String get shieldSub => 'Bloque les sites malveillants et d\'hameçonnage connus';
	@override String get auto => 'Connexion auto et règles d\'apps';
	@override String get autoSub => 'Protégez le Wi-Fi public ; laissez les apps bancaires en direct';
	@override String get pause => 'Pause et Réglages rapides';
	@override String get pauseSub => 'Pause depuis la notification, bascule depuis la tuile';
	@override String get tools => 'Tous les outils réseau';
	@override String get toolsSub => 'Test de débit, ping, état des services, traceroute, appareils et plus';
	@override String get later => 'G VPN Pro ajoutera des serveurs plus rapides gérés par nous. Tout ce qui précède reste gratuit.';
}

// Path: rules.info
class _Translations$rules$info$fr extends Translations$rules$info$en {
	_Translations$rules$info$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get shield => 'Le Bouclier filtre les requêtes DNS pendant la connexion : Quad9 bloque les logiciels malveillants et l\'hameçonnage, Cloudflare for Families bloque aussi les sites pour adultes, ou utilisez votre propre DNS. Il ne bloque jamais les publicités.';
	@override String get autoConnect => 'Connexion auto : utilise le serveur WireGuard choisi. Une déconnexion manuelle la met en pause jusqu\'au prochain réseau.';
	@override String get apps => 'Apps en direct : les apps hors VPN se connectent directement. Les banques bloquent souvent les adresses VPN, les paiements peuvent donc échouer via un VPN.';
	@override String get reconnect => 'Modifier le Bouclier ou les apps reconnecte brièvement le VPN.';
	@override String get stay => 'Rester connecté : certains téléphones arrêtent les apps en arrière-plan pour économiser la batterie. Le VPN permanent et une batterie sans restriction gardent G VPN actif.';
}

// Path: devices.kinds
class _Translations$devices$kinds$fr extends Translations$devices$kinds$en {
	_Translations$devices$kinds$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get phone => 'Téléphone';
	@override String get computer => 'Ordinateur';
	@override String get tv => 'Téléviseur';
	@override String get speaker => 'Enceinte';
	@override String get printer => 'Imprimante';
	@override String get camera => 'Caméra';
	@override String get smartHome => 'Maison connectée';
	@override String get router => 'Routeur';
	@override String get unknown => 'Non annoncé';
}

// Path: map.grade
class _Translations$map$grade$fr extends Translations$map$grade$en {
	_Translations$map$grade$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get fast => 'Rapide';
	@override String get good => 'Bon';
	@override String get slow => 'Lent';
}

// Path: presets.names
class _Translations$presets$names$fr extends Translations$presets$names$en {
	_Translations$presets$names$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get fastest => 'Le plus rapide';
	@override String get unblock => 'Débloquer';
	@override String get streaming => 'Streaming';
	@override String get privacy => 'Confidentialité max';
}

// Path: providers.tags
class _Translations$providers$tags$fr extends Translations$providers$tags$en {
	_Translations$providers$tags$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get fast => 'Rapide';
	@override String get reliable => 'Fiable';
	@override String get support => 'Bon support';
	@override String get price => 'Prix correct';
	@override String get slowEvenings => 'Lent le soir';
	@override String get drops => 'Coupe souvent';
	@override String get poorSupport => 'Support médiocre';
	@override String get pricey => 'Cher';
}

// Path: providers.words
class _Translations$providers$words$fr extends Translations$providers$words$en {
	_Translations$providers$words$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get bad => 'Mauvais';
	@override String get poor => 'Faible';
	@override String get okay => 'Correct';
	@override String get good => 'Bon';
	@override String get great => 'Excellent';
}

// Path: alerts.kinds
class _Translations$alerts$kinds$fr extends Translations$alerts$kinds$en {
	_Translations$alerts$kinds$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get newDevice => 'Nouveaux appareils sur mon Wi-Fi';
	@override String get openWifi => 'Wi-Fi ouvert ou faible';
	@override String get blocked => 'Apps bloquées';
	@override String get report => 'Rapport hebdomadaire';
	@override String get breach => 'Fuites';
}

// Path: alerts.status
class _Translations$alerts$status$fr extends Translations$alerts$status$en {
	_Translations$alerts$status$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get background => 'Toutes les quelques heures';
	@override String checked({required Object time}) => 'Dernière vérification ${time}';
	@override String get wifi => 'Chaque réseau rejoint';
	@override String get blocked => 'Quand l\'état des services s\'exécute';
	@override String get report => 'Chaque lundi';
}

// Path: blocked.kinds
class _Translations$blocked$kinds$fr extends Translations$blocked$kinds$en {
	_Translations$blocked$kinds$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get social => 'Réseaux sociaux';
	@override String get messaging => 'Messagerie';
	@override String get news => 'Actualités';
	@override String get video => 'Vidéo et musique';
	@override String get privacy => 'Outils de confidentialité';
}

// Path: blocked.how
class _Translations$blocked$how$fr extends Translations$blocked$how$en {
	_Translations$blocked$how$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get dns => 'Mauvaise adresse';
	@override String get reset => 'Coupé';
	@override String get timeout => 'Pas de réponse';
	@override String get page => 'Page de blocage';
	@override String get open => 'Accessible';
}

// Path: blocked.fail
class _Translations$blocked$fail$fr extends Translations$blocked$fail$en {
	_Translations$blocked$fail$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get noAnswer => 'pas de réponse';
	@override String get refused => 'refusé';
	@override String cutOff({required Object s}) => 'coupé après ${s} s';
	@override String get wrongCert => 'mauvais certificat';
}

// Path: blocked.steps
class _Translations$blocked$steps$fr extends Translations$blocked$steps$en {
	_Translations$blocked$steps$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get lookup => 'Résolution de nom';
	@override String get connect => 'Connexion';
	@override String get handshake => 'Négociation sécurisée';
}

// Path: blocked.consent
class _Translations$blocked$consent$fr extends Translations$blocked$consent$en {
	_Translations$blocked$consent$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Avant le premier test';
	@override String get body => 'Le test ouvre chaque site depuis ce téléphone, sans le VPN, comme le ferait un navigateur.';
	@override String get noticeTitle => 'Cela peut se remarquer';
	@override String get notice => 'Votre fournisseur voit ces sites s\'ouvrir. Dans certains pays, les visiter, même pour un test, peut attirer l\'attention. Ne testez que là où vous vous sentez en sécurité.';
	@override String get ok => 'Je comprends, tester';
}

// Path: onion
class _Translations$onion$fr extends Translations$onion$en {
	_Translations$onion$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get tab => 'Onion';
	@override String get title => 'Mode Onion';
	@override String get poweredBy => 'Propulsé par Tor';
	@override String get connect => 'Se connecter via Tor';
	@override String get you => 'Vous';
	@override String get web => 'Web';
	@override String get free => 'Gratuit';
	@override String get noAccount => 'Sans compte';
	@override String get slower => 'Plus lent';
	@override String get waysIn => 'Moyens d\'accès';
	@override String get exitCountry => 'Pays de sortie';
	@override String get appsDirect => 'Apps en direct';
	@override String get anyCountry => 'N\'importe quel pays';
	@override String get anyCountrySub => 'Le plus rapide et le plus privé';
	@override String get searchCountries => 'Rechercher un pays';
	@override String get connecting => 'Connexion à Tor';
	@override String get stepReach => 'Atteindre le réseau';
	@override String get stepRelays => 'Obtenir la liste des relais';
	@override String get stepCircuit => 'Construire un circuit';
	@override String via({required Object way}) => 'via ${way}';
	@override String get hops => '3 sauts via Tor';
	@override String get bridge => 'Pont';
	@override String get relay => 'Relais';
	@override String exitHop({required Object country}) => 'Sortie, ${country}';
	@override String get newIdentity => 'Nouvelle identité';
	@override String get newIdentityDone => 'Nouveau circuit, nouvelle sortie';
	@override String get disconnect => 'Se déconnecter';
	@override String get cancel => 'Annuler';
	@override String get recommended => 'Recommandé';
	@override String lastWorked({required Object way}) => 'A fonctionné en dernier sur ce réseau : ${way}';
	@override late final _Translations$onion$ways$fr ways = _Translations$onion$ways$fr._(_root);
	@override String get customHint => 'Une ligne de pont par ligne';
	@override String get save => 'Enregistrer';
	@override String get failed => 'Tor n\'a pas pu se connecter. Essayez un autre moyen d\'accès.';
	@override String get info => 'Le mode Onion fait passer votre trafic par trois relais bénévoles du réseau Tor. Aucun relais ne sait à la fois qui vous êtes et ce que vous ouvrez.\n\nIl est plus lent qu\'un VPN, transporte le web et les apps mais pas les appels ni les jeux, et il est toujours gratuit.\n\nMoyens d\'accès : là où Tor est bloqué, un pont déguise la connexion pour qu\'elle passe. Automatique essaie chaque moyen et retient ce qui a marché sur chaque réseau.';
	@override String get exit => 'Sortie';
	@override String get fallback => 'Les serveurs gratuits ne se connectent pas ici. Passage en mode Onion.';
}

// Path: onion.ways
class _Translations$onion$ways$fr extends Translations$onion$ways$en {
	_Translations$onion$ways$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get auto => 'Automatique';
	@override String get autoSub => 'Choisit ce qui marche sur ce réseau';
	@override String get direct => 'Direct';
	@override String get directSub => 'Le plus rapide, là où Tor n\'est pas bloqué';
	@override String get snowflake => 'Snowflake';
	@override String get snowflakeSub => 'Ressemble à un appel vidéo';
	@override String get obfs4 => 'obfs4';
	@override String get obfs4Sub => 'Ressemble à des données aléatoires';
	@override String get meek => 'meek';
	@override String get meekSub => 'Ressemble à du trafic web ordinaire';
	@override String get custom => 'Ponts personnalisés';
	@override String get customSub => 'Collez les lignes de pont reçues';
	@override String customCount({required Object n}) => 'Personnalisés (${n})';
	@override String get webtunnel => 'WebTunnel';
	@override String get webtunnelSub => 'Ressemble à un site web ordinaire';
}

/// The flat map containing all translations for locale <fr>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsFr {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'common.gotIt' => 'Compris',
			'common.about' => 'À propos',
			'common.connect' => 'Se connecter',
			'common.connected' => 'Connecté',
			'common.retry' => 'Réessayer',
			'common.ok' => 'OK',
			'common.remove' => 'Supprimer',
			'common.cancel' => 'Annuler',
			'common.continueLabel' => 'Continuer',
			'common.notNow' => 'Plus tard',
			'common.openSettings' => 'Ouvrir les réglages',
			'common.close' => 'Fermer',
			'common.off' => 'Désactivé',
			'common.changesReconnect' => 'Les modifications reconnectent le VPN',
			'nav.vpn' => 'VPN',
			'nav.servers' => 'Serveurs',
			'nav.tools' => 'Outils',
			'nav.rules' => 'Règles',
			'nav.pro' => 'Pro',
			'home.status.paused' => 'En pause',
			'home.status.reconnecting' => 'Reconnexion',
			'home.status.protected' => 'Protégé',
			'home.status.connecting' => 'Connexion',
			'home.status.stopping' => 'Arrêt',
			'home.status.notProtected' => 'Non protégé',
			'home.resumesAt' => ({required Object time}) => 'Reprise à ${time} · touchez pour reprendre',
			'home.ipFailed' => 'Impossible de vérifier votre IP',
			'home.ipChecking' => 'Vérification de votre IP',
			'home.themeSystem' => 'Thème : comme le téléphone',
			'home.themeLight' => 'Thème : clair',
			'home.themeDark' => 'Thème : sombre',
			'home.free' => 'Gratuit',
			'home.pickServer' => 'Choisir un serveur',
			'home.network.title' => 'CE RÉSEAU',
			'home.network.wifi' => 'Wi-Fi',
			'home.network.offline' => 'Hors ligne',
			'home.network.showName' => 'Afficher le nom',
			'home.network.scanFailed' => 'Échec de l\'analyse. Elle reprendra quand le réseau changera.',
			'home.network.checking' => 'Vérification de ce réseau',
			'home.network.refresh' => 'Actualiser',
			'home.network.security' => 'Sécurité',
			'home.network.ping' => 'Ping',
			'home.network.lookups' => 'Requêtes DNS',
			'home.network.securityNone' => 'Aucune',
			'home.network.lookupsVisible' => 'Visibles',
			'home.network.lookupsPrivate' => 'Privées',
			'home.network.verdictOpen' => 'Wi-Fi ouvert',
			'home.network.verdictWeak' => 'Sécurité Wi-Fi faible',
			'home.network.verdictSignIn' => 'Connexion requise',
			'home.network.verdictVisible' => 'Requêtes visibles',
			'home.network.verdictSafe' => 'Semble sûr',
			'home.network.coverIt' => 'Se connecter pour le protéger',
			'home.card.downloaded' => 'REÇU',
			'home.card.uploaded' => 'ENVOYÉ',
			'home.card.wireguard' => 'WireGuard',
			'home.card.openvpn' => ({required Object proto}) => 'OpenVPN ${proto}',
			'home.card.selected' => 'SÉLECTIONNÉ',
			'home.card.browsingFrom' => 'NAVIGATION DEPUIS',
			'home.card.disconnect' => 'Se déconnecter',
			'home.card.change' => 'Changer',
			'home.card.enabled' => 'Activé',
			'home.card.shield' => 'BOUCLIER',
			'home.card.stepRoute' => 'Trouver la route',
			'home.card.stepHandshake' => 'Négociation',
			'home.card.stepEncrypt' => 'Chiffrer le trafic',
			'home.tiles.shield' => 'Bouclier',
			'home.tiles.appsDirect' => 'Apps en direct',
			'home.tiles.appsAll' => 'Toutes les apps protégées',
			'home.tiles.appsSkip' => ({required Object n}) => '${n} hors du VPN',
			'home.tiles.autoConnect' => 'Connexion auto',
			'home.tiles.autoOpen' => 'Sur Wi-Fi public',
			'home.tiles.autoAny' => 'Sur tout Wi-Fi',
			'home.tiles.speed' => 'Débit',
			'home.tiles.speedTap' => 'Touchez pour tester',
			'home.tiles.speedDirect' => ({required Object mbps}) => 'Direct ${mbps} Mbps',
			'home.fastest.title' => 'Serveur gratuit le plus rapide',
			'home.fastest.pickedFrom' => 'Choisi parmi',
			'home.fastest.more' => ({required Object n}) => '+${n}',
			'home.fastest.finding' => 'Recherche du serveur le plus rapide',
			'home.fastest.failed' => 'Les serveurs gratuits n\'ont pas pu charger',
			'home.fastest.how' => 'Comment le serveur est choisi',
			'home.fastest.sheetBody' => 'G VPN vous connecte au serveur gratuit le mieux classé en ce moment, selon le débit, la charge et la durée de fonctionnement. Le classement change au fil des serveurs.',
			'home.ip.title' => 'Ce que voient les sites',
			'home.ip.real' => 'Votre vraie position',
			'home.ip.vpn' => 'Position du VPN',
			'home.ip.address' => 'Adresse IP',
			'home.ip.coordinates' => 'Coordonnées',
			'home.ip.note' => 'Estimée d\'après votre IP. Jamais conservée.',
			'home.ip.hide' => 'Masquer ma position',
			'home.ip.near' => ({required Object place}) => 'Près de ${place}',
			'servers.title' => 'Serveurs',
			'servers.aboutServers' => 'À propos des serveurs',
			'servers.tabs.pro' => 'Pro',
			'servers.tabs.free' => 'Gratuits',
			'servers.tabs.yours' => 'Les vôtres',
			'servers.sheet.title' => 'D\'où viennent les serveurs',
			'servers.sheet.subtitle' => 'Trois types, une seule liste',
			'servers.sheet.free' => 'Serveurs bénévoles, vérifiés toutes les deux heures. Leurs opérateurs conservent les journaux de connexion environ deux semaines.',
			'servers.sheet.pro' => 'Gérés par nous sur WireGuard. Aucun journal d\'activité, aucun compte.',
			'servers.sheet.yours' => 'Tout serveur WireGuard que vous gérez : un routeur, un VPS ou un serveur à la maison.',
			'servers.badges.mostUsed' => 'LE PLUS UTILISÉ',
			'servers.badges.mostStable' => 'LE PLUS STABLE',
			'servers.badges.fastest' => 'LE PLUS RAPIDE',
			'servers.filters.all' => 'Tous',
			'servers.filters.fastest' => 'Plus rapides',
			'servers.filters.stable' => 'Plus stables',
			'servers.filters.popular' => 'Populaires',
			'servers.loadFailed' => 'Impossible de charger la liste',
			'servers.noServers' => 'Aucun serveur pour l\'instant',
			'servers.best' => 'LE MEILLEUR POUR VOUS',
			'servers.topRanked' => 'En tête du classement',
			'servers.addHeading' => 'AJOUTER UN SERVEUR',
			'servers.scanQr' => 'Scanner un QR',
			'servers.importFile' => 'Importer un fichier',
			'servers.paste' => 'Coller',
			'servers.own.title' => 'Gérez votre propre serveur',
			'servers.own.subtitle' => 'Tout serveur WireGuard convient',
			'servers.own.router' => 'Un routeur',
			'servers.own.routerBody' => 'Beaucoup de routeurs intègrent WireGuard. Exportez la configuration client et scannez son code QR ici.',
			'servers.own.vps' => 'Un VPS',
			'servers.own.vpsBody' => 'N\'importe quel petit serveur Linux. Installez WireGuard, créez un client et importez son fichier de configuration.',
			'servers.own.home' => 'Un serveur à la maison',
			'servers.own.homeBody' => 'Accédez à votre propre réseau de partout, de la même façon.',
			'servers.own.noneYet' => 'Pas encore de serveur ?',
			'servers.own.addAnother' => 'En ajouter un',
			'servers.own.hint' => 'Sur un routeur, un VPS ou un serveur à la maison',
			'servers.configBroken' => 'Configuration à vérifier',
			'servers.connectedBadge' => 'CONNECTÉ',
			'servers.scannedServer' => 'Serveur scanné',
			'servers.scanFailedTitle' => 'Scan impossible',
			'servers.scanFailedBody' => 'Le scanner n\'est pas disponible sur ce téléphone.',
			'servers.importFailedTitle' => 'Import impossible',
			'servers.importFailedBody' => 'Ce fichier n\'a pas pu être lu.',
			'servers.renameTitle' => 'Renommer le serveur',
			'servers.nameHint' => 'Nom, par exemple Routeur maison',
			'servers.save' => 'Enregistrer',
			'servers.rename' => 'Renommer',
			'servers.disconnect' => 'Se déconnecter',
			'servers.more' => 'Plus d\'options',
			'servers.justNow' => 'à l\'instant',
			'servers.minutesAgo' => ({required Object n}) => 'il y a ${n} min',
			'servers.hoursAgo' => ({required Object n}) => 'il y a ${n} h',
			'servers.daysAgo' => ({required Object n}) => 'il y a ${n} j',
			'servers.neverUsed' => 'Pas encore utilisé',
			'servers.lastUsed' => ({required Object when}) => 'Utilisé ${when}',
			'servers.disconnectFirst' => 'Déconnectez-vous d\'abord pour le supprimer',
			'servers.removeConfirm' => 'Supprimer ce serveur de G VPN ? Ses réglages sont effacés de ce téléphone ; le serveur lui-même n\'est pas modifié.',
			'servers.gTab' => 'G Servers',
			'servers.search' => 'Rechercher un pays',
			'servers.noMatch' => 'Aucun serveur ne correspond.',
			'servers.bestPing' => ({required Object ms}) => 'meilleur ${ms} ms',
			'servers.bestTag' => 'TOP',
			'servers.ownHero' => 'Nos propres serveurs',
			'servers.ownHeroSub' => 'Plus rapides, privés, une clé par téléphone',
			'servers.count' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} serveur', other: '${n} serveurs', ), 
			'servers.showAll' => ({required Object n}) => 'Tout afficher (${n})',
			'servers.showFewer' => 'Afficher moins',
			'servers.fastTab' => 'Rapides',
			'servers.fastestFree' => 'Gratuits les plus rapides',
			'servers.pickedForYou' => 'Choisi pour votre réseau',
			'servers.bestNow' => 'Le meilleur',
			'servers.seeAll' => ({required Object n}) => 'Tout voir (${n})',
			'servers.statSpeed' => 'Mbps',
			'servers.statPing' => 'ms de ping',
			'servers.statQuality' => 'Qualité',
			'servers.proTag' => 'PRO',
			'servers.savedList' => ({required Object ago}) => 'Liste enregistrée · ${ago}',
			'pro.owned' => 'Vous avez Pro',
			'pro.waitingPlay' => 'En attente de Google Play',
			'pro.startTrial' => ({required Object days}) => 'Essai gratuit de ${days} jours',
			'pro.restore' => 'Restaurer',
			'pro.save' => ({required Object pct}) => '-${pct} %',
			'pro.yearly' => 'Annuel',
			'pro.monthly' => 'Mensuel',
			'pro.billedMonthly' => 'facturé chaque mois',
			'pro.daysFree' => ({required Object days}) => '${days} jours gratuits',
			'pro.perMonth' => ({required Object price}) => '${price} par mois',
			'pro.title' => 'G VPN Pro',
			'pro.renewGeneric' => 'Les abonnements se renouvellent automatiquement jusqu\'à résiliation. Résiliez à tout moment dans Google Play.',
			'pro.renewTrial' => ({required Object days, required Object price, required Object period}) => '${days} jours gratuits, puis ${price} par ${period}. Renouvellement automatique jusqu\'à résiliation ; résiliez à tout moment dans Google Play, au moins un jour avant la fin de l\'essai pour ne pas être facturé.',
			'pro.renew' => ({required Object price, required Object period}) => '${price} par ${period}. Renouvellement automatique jusqu\'à résiliation ; résiliez à tout moment dans Google Play.',
			'pro.year' => 'an',
			'pro.month' => 'mois',
			'pro.manage' => 'Gérer l\'abonnement',
			'pro.free.title' => 'Votre forfait',
			'pro.free.headline' => 'Tout est gratuit',
			'pro.free.body' => 'Tous les serveurs et tous les outils, sans compte ni publicité.',
			'pro.free.included' => 'Inclus',
			'pro.free.servers' => 'Serveurs gratuits',
			'pro.free.serversSub' => 'Classés par débit et stabilité dans des dizaines de pays',
			'pro.free.own' => 'Vos propres serveurs',
			'pro.free.ownSub' => 'Connectez-vous à tout routeur, VPS ou serveur WireGuard',
			'pro.free.shield' => 'Bouclier',
			'pro.free.shieldSub' => 'Bloque les sites malveillants et d\'hameçonnage connus',
			'pro.free.auto' => 'Connexion auto et règles d\'apps',
			'pro.free.autoSub' => 'Protégez le Wi-Fi public ; laissez les apps bancaires en direct',
			'pro.free.pause' => 'Pause et Réglages rapides',
			'pro.free.pauseSub' => 'Pause depuis la notification, bascule depuis la tuile',
			'pro.free.tools' => 'Tous les outils réseau',
			'pro.free.toolsSub' => 'Test de débit, ping, état des services, traceroute, appareils et plus',
			'pro.free.later' => 'G VPN Pro ajoutera des serveurs plus rapides gérés par nous. Tout ce qui précède reste gratuit.',
			'pro.heroLine' => 'Nos serveurs rapides, et toutes les vérifications sans limite',
			'pro.start' => 'Passer à Pro',
			'pro.compareFree' => 'GRATUIT',
			'pro.comparePro' => 'PRO',
			'pro.rowFreeServers' => 'Serveurs gratuits',
			'pro.rowTools' => 'Test de débit, outils, vérifs Wi-Fi',
			'pro.rowGServers' => 'G Servers, sans journaux',
			'pro.rowLinks' => 'Vérification de liens',
			'pro.linksFree' => ({required Object n}) => '${n} par mois',
			'pro.unlimited' => 'Illimité',
			'rules.title' => 'Règles',
			'rules.info.shield' => 'Le Bouclier filtre les requêtes DNS pendant la connexion : Quad9 bloque les logiciels malveillants et l\'hameçonnage, Cloudflare for Families bloque aussi les sites pour adultes, ou utilisez votre propre DNS. Il ne bloque jamais les publicités.',
			'rules.info.autoConnect' => 'Connexion auto : utilise le serveur WireGuard choisi. Une déconnexion manuelle la met en pause jusqu\'au prochain réseau.',
			'rules.info.apps' => 'Apps en direct : les apps hors VPN se connectent directement. Les banques bloquent souvent les adresses VPN, les paiements peuvent donc échouer via un VPN.',
			'rules.info.reconnect' => 'Modifier le Bouclier ou les apps reconnecte brièvement le VPN.',
			'rules.info.stay' => 'Rester connecté : certains téléphones arrêtent les apps en arrière-plan pour économiser la batterie. Le VPN permanent et une batterie sans restriction gardent G VPN actif.',
			'rules.protection' => 'Protection',
			'rules.shield' => 'Bouclier',
			'rules.privateDns' => 'Bouclier sans le VPN',
			'rules.privateDnsSub' => 'Copier dns.quad9.net pour le DNS privé',
			'rules.privateDnsCopied' => 'dns.quad9.net copié',
			'rules.privateDnsHow' => 'Ouvrez les Réglages, cherchez DNS privé, choisissez « Nom d\'hôte du fournisseur DNS privé » et collez-le.',
			'rules.stay' => 'Rester connecté',
			'rules.alwaysOn' => 'VPN permanent',
			'rules.alwaysOnSub' => 'Android relance G VPN s\'il s\'arrête',
			'rules.battery' => 'Batterie',
			'rules.batteryOk' => 'Sans restriction',
			'rules.batteryRestricted' => 'Restreinte : peut s\'arrêter en arrière-plan',
			'rules.autoConnect' => 'Connexion auto',
			'rules.autoOff' => 'Désactivée',
			'rules.autoOffSub' => 'Seulement quand vous touchez',
			'rules.autoOpen' => 'Wi-Fi public',
			'rules.autoOpenSub' => 'Réseaux ouverts, WEP ou avec connexion',
			'rules.autoAny' => 'Tout Wi-Fi',
			'rules.autoAnySub' => 'N\'importe quel réseau Wi-Fi',
			'rules.apps' => 'Apps',
			'rules.appsDirect' => 'Apps en direct',
			'rules.appsNone' => 'Toutes les apps utilisent le VPN',
			'rules.appsSome' => ({required Object n}) => '${n} apps hors du VPN',
			'rules.appearance' => 'Apparence',
			'rules.themePhone' => 'Téléphone',
			'rules.themeLight' => 'Clair',
			'rules.themeDark' => 'Sombre',
			'rules.about' => 'À propos',
			'apps.title' => 'Apps en direct',
			'apps.sheetSubtitle' => 'Les apps choisies se connectent sans le VPN. Tout le reste reste protégé.',
			'apps.whyTitle' => 'Pourquoi exclure une app',
			'apps.whyBody' => 'Les banques et apps de paiement bloquent souvent les adresses VPN, les paiements peuvent donc échouer via un VPN. Certains services locaux ne marchent que depuis votre pays.',
			'apps.favouritesBody' => 'Mettez en favori les apps que vous changez souvent ; elles restent en haut.',
			'apps.whileConnected' => 'Pendant la connexion',
			'apps.whileConnectedBody' => 'Modifier cette liste reconnecte brièvement le VPN.',
			'apps.search' => ({required Object n}) => 'Rechercher parmi ${n} apps',
			'apps.skipping' => 'Hors du VPN',
			'apps.skippingNone' => 'Aucune. Toutes les apps passent par le VPN.',
			'apps.protectAgain' => ({required Object app}) => 'Protéger à nouveau ${app}',
			'apps.banking' => 'Banque et paiements',
			'apps.bankingFound' => ({required Object n}) => '${n} trouvées qui peuvent bloquer les VPN',
			'apps.addAll' => 'Tout ajouter',
			'apps.favourites' => 'Favoris',
			'apps.all' => 'Toutes les apps',
			'apps.found' => ({required Object n}) => '${n} trouvées',
			'apps.noMatch' => 'Aucune app ne correspond.',
			'apps.showAll' => ({required Object n}) => 'Tout afficher (${n})',
			'apps.skips' => 'Hors du VPN',
			'apps.unstar' => 'Retirer des favoris',
			'apps.star' => 'Ajouter aux favoris',
			'location.title' => 'Autoriser la position pour le Wi-Fi',
			'location.useHome' => 'Afficher le nom de votre Wi-Fi sur l\'accueil',
			'location.useScan' => 'Analyser les réseaux et canaux proches',
			'location.private' => 'Reste sur ce téléphone. Votre position n\'est jamais collectée.',
			'location.switchTitle' => 'Activer la localisation',
			'location.switchBody' => 'Android masque les noms Wi-Fi quand la localisation est désactivée',
			'addServer.clipboardEmpty' => 'Le presse-papiers est vide.',
			'addServer.title' => 'Ajouter votre serveur',
			'addServer.body' => 'Collez une configuration WireGuard de votre routeur, VPS ou serveur à la maison.',
			'addServer.nameHint' => 'Nom, par exemple Routeur maison',
			'addServer.paste' => 'Coller',
			'addServer.save' => 'Enregistrer le serveur',
			'addServer.notWireguard' => ({required Object error}) => 'Ce n\'est pas une configuration WireGuard : ${error}',
			'button.stop' => 'Arrêter',
			'button.connecting' => 'Connexion',
			'button.stopping' => 'Arrêt',
			'button.connect' => 'Se connecter',
			'button.disconnect' => 'Se déconnecter',
			'wol.info' => 'Allume un ordinateur ou un NAS de ce Wi-Fi si le Wake on LAN est activé dans ses réglages. Votre téléphone doit être sur le même réseau ; coupez d\'abord le VPN.',
			'wol.badMac' => 'Ce n\'est pas une adresse MAC. Elle ressemble à AA:BB:CC:DD:EE:FF.',
			'wol.sent' => 'Signal de réveil envoyé. L\'appareil devrait démarrer dans la minute.',
			'wol.title' => 'Wake on LAN',
			'wol.mac' => 'Adresse MAC',
			'wol.failed' => ({required Object error}) => 'Envoi impossible : ${error}',
			'wol.computer' => 'Ordinateur',
			'wol.pick' => 'Choisissez un appareil à réveiller',
			'wol.waking' => ({required Object name}) => 'Réveil de ${name}',
			'wol.yours' => 'VOS APPAREILS',
			'wol.wakeNamed' => ({required Object name}) => 'Réveiller ${name}',
			'wol.removeHint' => 'Maintenez un appareil pour le supprimer',
			'wol.add' => 'AJOUTER UN APPAREIL',
			'wol.name' => 'Nom',
			'wol.saveWake' => 'Enregistrer et réveiller',
			'speed.download' => 'Réception',
			'speed.upload' => 'Envoi',
			'speed.finding' => 'Recherche d\'un serveur',
			'speed.throughVpn' => 'Via le VPN',
			'speed.directNoVpn' => 'Direct, sans VPN',
			'speed.title' => 'Test de débit',
			'speed.stop' => 'Arrêter',
			'speed.start' => 'Lancer le test',
			'speed.again' => 'Refaire le test',
			'speed.viaVpn' => 'Via VPN',
			'speed.direct' => 'Direct',
			'speed.mbps' => 'Mbps',
			'speed.ping' => 'PING',
			'speed.vsDirect' => 'VS DIRECT',
			'speed.compare' => 'Comparer avec les fournisseurs proches',
			'speed.compareSub' => 'Partage uniquement les débits, jamais votre IP',
			'speed.tierTv' => 'Grands téléviseurs',
			'speed.tierLaptopLarge' => 'Grands ordinateurs portables',
			'speed.tierTablet' => 'Tablettes et portables',
			'speed.tierPhone' => 'Téléphones',
			'speed.tierSmallPhone' => 'Petits téléphones',
			'speed.tierCalls' => 'Appels et audio',
			'speed.messagingOnly' => 'Messagerie seulement',
			'speed.videoQuality' => 'Qualité vidéo',
			'speed.preview' => 'APERÇU',
			'speed.history' => 'Historique',
			'speed.clear' => 'Effacer',
			'speed.viaVpnLower' => 'via VPN',
			'speed.directLower' => 'direct',
			'speed.gradeA' => 'Plusieurs flux 4K et appels vidéo en même temps',
			'speed.gradeB' => 'Streaming HD et appels vidéo fluides',
			'speed.gradeC' => 'Un flux HD ; les appels peuvent saccader aux heures chargées',
			'speed.gradeD' => 'Navigation et messagerie ; la vidéo a du mal',
			'speed.yourCountry' => 'votre pays',
			'speed.median' => 'Débit médian, 30 derniers jours',
			'speed.fromUsers' => 'Mbps · tests des utilisateurs de G VPN',
			'speed.costLittle' => 'Peu de débit perdu avec le VPN',
			'speed.costNoticeable' => 'Nettement plus lent qu\'en direct',
			'speed.costMuch' => 'Beaucoup plus lent. Essayez un autre serveur',
			'speed.ofDirect' => 'de votre débit direct',
			'speed.none' => 'aucun',
			'speed.ms' => ({required Object n}) => '${n} ms',
			'speed.previewTier' => ({required Object tier}) => 'APERÇU · ${tier}',
			'speed.streamsUpTo' => ({required Object tier, required Object who}) => 'Diffuse jusqu\'à ${tier} · ${who}',
			'speed.today' => ({required Object time}) => 'Aujourd\'hui, ${time}',
			'speed.tests' => ({required Object n}) => '${n} tests',
			'speed.gradeVpn' => ({required Object label}) => '${label} via le VPN',
			'speed.gradeIsp' => ({required Object label, required Object isp}) => '${label} chez ${isp}',
			'speed.notEnough' => ({required Object isp}) => 'Pas encore assez de tests pour ${isp}',
			'speed.yourProvider' => 'votre fournisseur',
			'speed.rankLine' => ({required Object isp, required Object where, required Object rank, required Object of}) => '${isp} à ${where} : ${rank} sur ${of}',
			'speed.costLine' => ({required Object note, required Object mbps}) => '${note} · direct ${mbps} Mbps',
			'speed.mbpsValue' => ({required Object v}) => '${v} Mbps',
			'speed.gradeExcellent' => 'Excellent',
			'speed.gradeVeryGood' => 'Très bon',
			'speed.gradeGood' => 'Bon',
			'speed.gradeFair' => 'Moyen',
			'speed.gradeSlow' => 'Lent',
			'speed.gradeVerySlow' => 'Très lent',
			'router.info' => 'Demande à votre routeur, via UPnP, si les appareils peuvent ouvrir eux-mêmes des ports vers internet, et liste ceux qu\'ils ont ouverts. Il ne fait que lire et ne change rien. Si rien n\'a besoin d\'UPnP (certaines consoles si), le désactiver dans le routeur est plus sûr.',
			'router.title' => 'Vérification du routeur',
			'router.asking' => 'Interrogation du routeur',
			'router.again' => 'Vérifier à nouveau',
			'router.check' => 'Vérifier le routeur',
			'router.off' => 'UPnP désactivé',
			'router.offBody' => 'Les appareils ne peuvent pas ouvrir de ports eux-mêmes.',
			'router.onBody' => 'Aucun port ouvert par ce biais pour l\'instant.',
			'router.checkEach' => 'Vérifiez que vous les reconnaissez tous.',
			'router.cgnat' => 'Adresse partagée du fournisseur : inaccessible depuis internet.',
			'router.noDescription' => 'Aucune description',
			'router.opened' => ({required Object n}) => '${n} ports ouverts par des appareils',
			'router.mapping' => ({required Object proto, required Object host}) => '${proto} vers ${host}',
			'router.upnpOn' => 'UPnP activé',
			'router.routerLabel' => 'Routeur',
			'router.internetAddress' => 'Adresse internet',
			'router.openedBy' => 'Ouverts par des appareils',
			'network.title' => 'Ce réseau',
			'network.wifi' => 'Wi-Fi',
			'network.mobile' => 'Données mobiles',
			'network.ethernet' => 'Ethernet',
			'network.offline' => 'Hors ligne',
			'network.risky' => 'Réseau risqué. Connectez le VPN ici.',
			'network.review' => 'À vérifier avant de lui faire confiance.',
			'network.covered' => 'Protégé par le VPN.',
			'network.safe' => 'Ce réseau semble sûr.',
			'network.mobileSentence' => 'Données mobiles.',
			'network.notConnected' => 'Non connecté.',
			'network.showName' => 'Afficher le nom',
			'network.sitesSee' => 'Les sites voient',
			'network.provider' => 'Fournisseur',
			'network.location' => 'Position',
			'network.couldNotCheck' => 'Vérification impossible',
			'network.checking' => 'Vérification',
			'network.signal' => 'Signal',
			'network.linkSpeed' => 'Vitesse de liaison',
			'network.gateway' => 'Passerelle',
			'network.none' => 'Aucune',
			'network.privateDns' => 'DNS privé',
			'network.automatic' => 'Automatique',
			'network.off' => 'Désactivé',
			'network.metered' => 'Facturé à l\'usage',
			'network.yes' => 'Oui',
			'network.no' => 'Non',
			'network.readFailed' => ({required Object error}) => 'Impossible de lire le réseau : ${error}',
			'devices.info' => 'Frappe à chaque adresse de la plage de votre Wi-Fi et demande aux appareils de se présenter. Un appareil qui refuse compte quand même : un refus prouve qu\'il est là.\n\nNoms : d\'après ce que les appareils publient (Bonjour, UPnP, noms Windows) et votre routeur.\n\nAppareils inconnus : Android cache les adresses matérielles aux apps, un appareil silencieux sans nom ne peut donc pas être identifié. Consultez la liste des appareils de votre routeur.\n\nNouveau : un appareil absent de votre dernière analyse de ce réseau.',
			'devices.needWifi' => 'Connectez-vous d\'abord à un réseau Wi-Fi.',
			'devices.title' => 'Appareils',
			'devices.again' => 'Analyser à nouveau',
			'devices.looking' => 'Recherche d\'appareils',
			'devices.all' => 'Tous',
			'devices.phones' => 'Téléphones',
			'devices.tvs' => 'Téléviseurs',
			'devices.computers' => 'Ordinateurs',
			'devices.other' => 'Autres',
			'devices.thisPhone' => 'Ce téléphone',
			'devices.router' => 'Routeur',
			'devices.unknown' => 'Appareil inconnu',
			'devices.address' => 'Adresse',
			'devices.answersIn' => 'Répond en',
			'devices.type' => 'Type',
			'devices.newBadge' => 'NOUVEAU',
			'devices.scanning' => ({required Object n}) => 'Analyse ${n} sur 254',
			'devices.newSince' => ({required Object n}) => '${n} nouveaux depuis la dernière analyse',
			'devices.ms' => ({required Object n}) => '${n} ms',
			'devices.cameras' => 'Caméras',
			'devices.device' => 'Appareil',
			'devices.online' => 'En ligne',
			'devices.model' => 'Modèle',
			'devices.announced' => 'Se présente comme',
			'devices.services' => 'SERVICES OUVERTS',
			'devices.checkingServices' => 'Vérification des services',
			'devices.noServices' => 'Aucun service courant ne répond',
			'devices.rename' => 'Renommer',
			'devices.save' => 'Enregistrer',
			'devices.kinds.phone' => 'Téléphone',
			'devices.kinds.computer' => 'Ordinateur',
			'devices.kinds.tv' => 'Téléviseur',
			'devices.kinds.speaker' => 'Enceinte',
			'devices.kinds.printer' => 'Imprimante',
			'devices.kinds.camera' => 'Caméra',
			'devices.kinds.smartHome' => 'Maison connectée',
			'devices.kinds.router' => 'Routeur',
			'devices.kinds.unknown' => 'Non annoncé',
			'devices.details' => 'Détails du réseau',
			'devices.listView' => 'Liste',
			'devices.meshView' => 'Maillage',
			'devices.offlineHeading' => 'Hors ligne',
			'devices.seen' => ({required Object when}) => 'Vu ${when}',
			'devices.agoMinutes' => ({required Object n}) => 'il y a ${n} min',
			'devices.agoHours' => ({required Object n}) => 'il y a ${n} h',
			'devices.agoDays' => ({required Object n}) => 'il y a ${n} j',
			'devices.throughVpn' => 'Via le VPN',
			'devices.closer' => 'Plus proche = répond plus vite',
			'devices.yours' => 'Est-ce le vôtre ?',
			'devices.mine' => 'À moi',
			'devices.notMine' => 'Pas à moi',
			'devices.whatIsIt' => 'Qu\'est-ce que c\'est ?',
			'devices.ourGuess' => ({required Object kind}) => 'Notre hypothèse : ${kind}',
			'devices.groupPersonal' => 'Téléphones et ordinateurs',
			'devices.groupHome' => 'Maison et multimédia',
			'devices.groupNetwork' => 'Réseau et maison connectée',
			'devices.onlineCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} en ligne', other: '${n} en ligne', ), 
			'devices.offlineCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} hors ligne', other: '${n} hors ligne', ), 
			'devices.toConfirm' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} à confirmer', other: '${n} à confirmer', ), 
			'ping.askTitle' => 'Pinguer un hôte',
			'ping.askHint' => 'example.com ou 192.168.1.10',
			'ping.title' => 'Ping',
			'ping.router' => 'Routeur',
			'ping.pause' => 'Pause',
			'ping.start' => 'Démarrer',
			'ping.host' => 'Hôte',
			'ping.live' => 'En direct',
			'ping.ago' => 'il y a 60 s',
			'ping.min' => 'MIN',
			'ping.avg' => 'MOY',
			'ping.jitter' => 'GIGUE',
			'ping.loss' => 'PERTE',
			'ping.goodFor' => 'Suffisant pour',
			'ping.calls' => 'Appels vidéo',
			'ping.games' => 'Jeux en ligne',
			'ping.streaming' => 'Streaming',
			'ping.great' => 'Très bien',
			'ping.okay' => 'Correct',
			'ping.poor' => 'Faible',
			'ping.lost' => 'perdu',
			'ping.now' => 'maintenant',
			'status.info' => 'Se connecte trois fois à chaque service et affiche la réponse la plus rapide.\n\nBloqué ici : un service qui ne répond pas en direct mais fonctionne via le VPN est bloqué par votre réseau ou votre pays.\n\nHistorique : les vérifications des dernières 24 heures depuis ce téléphone, conservées seulement sur ce téléphone.',
			'status.title' => 'État des services',
			'status.checking' => 'Vérification',
			'status.again' => 'Vérifier à nouveau',
			'status.viaVpn' => 'Vérifié via le VPN',
			'status.direct' => 'Vérifié en direct',
			'status.favourites' => 'Favoris',
			'status.edit' => 'Modifier',
			'status.last24' => 'Dernières 24 heures',
			'status.ago' => 'il y a 24 h',
			'status.all' => 'Tous les services',
			'status.pickFour' => 'Choisissez jusqu\'à quatre',
			'status.outage' => 'Même via le VPN : probablement une panne',
			'status.blocked' => 'Peut être bloqué sur ce réseau',
			'status.connect' => 'Se connecter',
			'status.blockedShort' => 'Bloqué',
			'status.now' => 'maintenant',
			'status.checks' => ({required Object n}) => '${n} vérifications',
			'status.andMore' => ({required Object first, required Object n}) => '${first} et ${n} autres',
			'status.notReachable' => ({required Object who}) => '${who} inaccessible',
			'tools.wifi' => 'Wi-Fi',
			'tools.mobile' => 'Données mobiles',
			'tools.ethernet' => 'Ethernet',
			'tools.checking' => 'Vérification',
			'tools.offline' => 'Hors ligne',
			'tools.title' => 'Outils',
			'tools.networkDesc' => 'Contrôle de sécurité, ce que voient les sites, signal, routeur et DNS.',
			'tools.internet' => 'Internet',
			'tools.speed' => 'Test de débit',
			'tools.speedDesc' => 'Réception, envoi et qualité vidéo',
			'tools.ping' => 'Ping',
			'tools.pingDesc' => 'Temps de réponse et gigue en direct',
			'tools.status' => 'État des services',
			'tools.statusDesc' => 'Une app est-elle accessible ou bloquée ici ?',
			'tools.trace' => 'Traceroute',
			'tools.traceDesc' => 'Chaque étape jusqu\'à un site',
			'tools.security' => 'Ce réseau',
			'tools.devices' => 'Appareils sur ce réseau',
			'tools.devicesDesc' => 'Qui est sur votre Wi-Fi',
			'tools.router' => 'Vérification du routeur',
			'tools.routerDesc' => 'Ports ouverts par vos appareils',
			'tools.ports' => 'Ports ouverts',
			'tools.portsDesc' => 'Ports risqués sur un appareil ou un serveur',
			'tools.utilities' => 'Utilitaires',
			'tools.wifiScanner' => 'Scanner Wi-Fi',
			'tools.wifiDesc' => 'Réseaux autour de vous et le canal le plus libre',
			'tools.wol' => 'Wake on LAN',
			'tools.wolDesc' => 'Allumer un ordinateur de ce réseau',
			'tools.passwordCheck' => 'Vérifier un mot de passe',
			'tools.passwordCheckDesc' => 'A-t-il fuité ?',
			'tools.linkCheck' => 'Vérifier un lien',
			_ => null,
		} ?? switch (path) {
			'tools.linkCheckDesc' => 'Peut-on l\'ouvrir sans risque ?',
			'tools.breaches' => 'Fuites de données',
			'tools.breachesDesc' => 'Ce qui a fuité récemment',
			'tools.blocked' => 'Ce qui est bloqué',
			'tools.blockedDesc' => 'Sites bloqués sur ce réseau',
			'tools.helpTitle' => 'Aidez quelqu\'un à se connecter',
			'tools.helpDesc' => 'Partagez un peu de bande passante avec des personnes dans des pays bloqués',
			'tools.helpInfo' => 'Votre téléphone devient un Snowflake, un pont bénévole du réseau Tor. Les personnes dans les pays qui bloquent Tor s\'y connectent pour atteindre l\'internet libre. Elles ne voient ni votre trafic ni vos contacts, et vous ne voyez pas ce qu\'elles ouvrent. Par défaut, il ne fonctionne que sur Wi-Fi sans limite de données et pendant la charge, et s\'arrête à votre limite mensuelle. Aidées compte les personnes connectées via votre téléphone ; rien d\'autre n\'est conservé à leur sujet.',
			'tools.helpOnNow' => 'Aide en cours',
			'tools.helpWaitingWifi' => 'En attente du Wi-Fi',
			'tools.helpWaitingCharging' => 'En attente de la charge',
			'tools.helpLimitReached' => 'Limite mensuelle atteinte',
			'tools.helpStarting' => 'Démarrage',
			'tools.helpedToday' => 'Aidées aujourd\'hui',
			'tools.helpThisMonth' => 'Ce mois-ci',
			'tools.helpShared' => 'Partagé',
			'tools.helpWifiOnly' => 'Seulement en Wi-Fi',
			'tools.helpChargingOnly' => 'Seulement en charge',
			'tools.helpDataLimit' => 'Limite de données',
			'tools.helpNoLimit' => 'Sans limite',
			'trace.info' => 'Chaque étape est un routeur traversé par votre trafic jusqu\'au site.\n\nÉtapes silencieuses : beaucoup de routeurs ne répondent jamais à ces sondes. C\'est normal, pas une panne.\n\nAvec le VPN : le chemin commence dans le tunnel, votre réseau et votre fournisseur sont donc masqués.\n\nComment : il utilise l\'outil ping d\'Android avec une limite de sauts, les apps ne pouvant pas envoyer ces paquets directement.',
			'trace.title' => 'Traceroute',
			'trace.stop' => 'Arrêter',
			'trace.trace' => 'Tracer',
			'trace.again' => 'Tracer à nouveau',
			'trace.destination' => 'Destination',
			'trace.hops' => 'ÉTAPES',
			'trace.answered' => 'RÉPONDU',
			'trace.total' => 'TOTAL',
			'trace.thisPhone' => 'Ce téléphone',
			'trace.silentOne' => '1 étape silencieuse',
			'trace.yourRouter' => 'Votre routeur',
			'trace.ms' => ({required Object n}) => '${n} ms',
			'trace.silentMany' => ({required Object n}) => '${n} étapes silencieuses',
			'trace.hop' => ({required Object n}) => 'Étape ${n}',
			'trace.slowest' => ({required Object ms, required Object hop}) => 'L\'essentiel du délai, ${ms} ms, est ajouté à l\'étape ${hop} : souvent un long câble entre pays, ou un lien chargé.',
			'trace.popular' => 'POPULAIRES',
			'trace.recent' => 'RÉCENTS',
			'trace.clearRecent' => 'Effacer les récents',
			'trace.hopsCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} étape', other: '${n} étapes', ), 
			'ports.ftpNote' => 'Envoie les mots de passe en clair.',
			'ports.sshNote' => 'Connexion à distance. Normal si vous l\'avez configurée.',
			'ports.telnetNote' => 'Connexion à distance non chiffrée ; prisée des botnets.',
			'ports.dnsNote' => 'Normal sur un routeur.',
			'ports.web' => 'Web (HTTP)',
			'ports.webNote' => 'Souvent la page d\'administration du routeur.',
			'ports.webTls' => 'Web (HTTPS)',
			'ports.smb' => 'Partage de fichiers Windows',
			'ports.smbNote' => 'Ne devrait jamais être exposé à internet.',
			'ports.rtsp' => 'Flux caméra RTSP',
			'ports.rtspNote' => 'Une caméra diffuse peut-être ici.',
			'ports.upnpNote' => 'Permet aux appareils d\'ouvrir eux-mêmes des ports du routeur.',
			'ports.rdp' => 'Bureau à distance',
			'ports.rdpNote' => 'Une voie d\'intrusion courante.',
			'ports.vncNote' => 'Partage d\'écran, souvent sans mot de passe.',
			'ports.tr069Note' => 'Gestion à distance par le fournisseur.',
			'ports.webAlt' => 'Web (alt)',
			'ports.webAltTls' => 'Web (HTTPS alt)',
			'ports.title' => 'Ports ouverts',
			'ports.check' => 'Vérifier les ports',
			'ports.address' => 'Adresse de l\'appareil ou du serveur',
			'ports.risky' => 'RISQUÉ',
			'ports.review' => 'À VÉRIFIER',
			'ports.normal' => 'NORMAL',
			'ports.info' => ({required Object n}) => 'Vérifie les ${n} ports importants des routeurs et appareils domestiques, et explique chaque port ouvert.\n\nNe vérifiez que les appareils et serveurs que vous possédez ou gérez.',
			'ports.checking' => ({required Object n}) => 'Vérification de ${n} ports',
			'ports.yourRouter' => ({required Object ip}) => 'Votre routeur est ${ip}',
			'ports.noneOpen' => ({required Object host}) => 'Aucun port courant ouvert sur ${host}.',
			'ports.summary' => ({required Object open, required Object n}) => '${open} ouverts sur ${n} vérifiés',
			'ports.riskyCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} risqué', other: '${n} risqués', ), 
			'ports.noneRisky' => 'Rien de risqué',
			'wifi.title' => 'Scanner Wi-Fi',
			'wifi.allow' => 'Autoriser l\'analyse Wi-Fi',
			'wifi.needsPermission' => 'Nécessite l\'autorisation de localisation.',
			'wifi.scanning' => 'Analyse',
			'wifi.again' => 'Analyser à nouveau',
			'wifi.failed' => 'Échec de l\'analyse',
			'wifi.none' => 'Aucun réseau trouvé. La localisation est peut-être désactivée.',
			'wifi.hidden' => 'Réseau masqué',
			'wifi.nearby' => ({required Object n}) => '${n} réseaux à proximité',
			'wifi.permissionInfo' => 'Android ne montre les réseaux Wi-Fi proches qu\'aux apps ayant l\'autorisation de localisation. G VPN l\'utilise pour lister les réseaux sur ce téléphone, rien d\'autre.',
			'wifi.info' => 'Liste les réseaux de la dernière analyse du téléphone. Android n\'autorise que quelques analyses par minute, une nouvelle analyse rapide peut donc afficher la même liste. Le canal suggéré est le moins encombré parmi 1, 6 et 11, les trois qui ne se chevauchent pas.',
			'wifi.airMap' => 'Carte des ondes',
			'wifi.channels' => 'Canaux',
			'wifi.list' => 'Liste',
			'wifi.secure' => 'Sécurisé',
			'wifi.weakLabel' => 'Faible',
			'wifi.openLabel' => 'Ouvert',
			'wifi.sizeIsWidth' => 'Taille = largeur du canal',
			'wifi.strongest' => 'LE PLUS FORT',
			'wifi.openNearby' => 'OUVERTS À PROXIMITÉ',
			'wifi.onYourChannel' => 'SUR VOTRE CANAL',
			'wifi.noneNearby' => 'Aucun',
			'wifi.verdictOpen' => 'N\'importe qui à proximité peut lire ce qui est envoyé',
			'wifi.verdictWep' => 'Sécurité ancienne, facile à casser',
			'wifi.verdictWpa' => 'Sécurité ancienne',
			'wifi.verdictWps' => 'WPS activé : plus facile à pénétrer',
			'wifi.verdictGood' => 'Bien protégé',
			'wifi.maker' => 'Fabricant',
			'wifi.address' => 'Adresse matérielle',
			'wifi.privateAddress' => 'Inventée par le routeur pour la confidentialité',
			'wifi.you' => 'Vous',
			'wifi.onClear' => ({required Object name}) => '${name} est sur un canal libre',
			'wifi.move' => ({required Object name, required Object n}) => 'Passez ${name} sur le canal ${n}',
			'wifi.clear' => 'Libre',
			'wifi.busy' => 'Occupé',
			'wifi.crowded' => 'Encombré',
			'wifi.allBands' => 'Toutes les bandes',
			'wifi.openOnly' => 'Ouverts seulement',
			'wifi.count' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} réseau', other: '${n} réseaux', ), 
			'errors.notAuthorized' => 'L\'autorisation VPN n\'a pas été accordée.',
			'errors.turnedOff' => 'Le VPN a été désactivé par le système ou une autre app.',
			'errors.busy' => 'Une demande d\'autorisation est déjà ouverte.',
			'errors.cancelled' => 'Connexion annulée.',
			'errors.badConfig' => ({required Object error}) => 'Cette configuration de serveur est invalide : ${error}',
			'errors.timeout' => 'Le serveur n\'a pas répondu.',
			'errors.refused' => 'Le serveur a refusé la connexion.',
			'errors.failed' => ({required Object error}) => 'Connexion impossible : ${error}',
			'errors.tryAnother' => 'Les serveurs communautaires vont et viennent ; essayez-en un autre.',
			'errors.downloadFailed' => 'Impossible de télécharger les réglages de ce serveur. Vérifiez votre connexion ou choisissez un autre serveur.',
			'scan.mobile' => 'Données mobiles',
			'scan.ping' => 'PING',
			'scan.noReply' => 'Pas de réponse',
			'scan.dns' => 'DNS',
			'scan.dnsQuad9' => 'Quad9, tunnel',
			'scan.dnsTunnel' => 'Dans le tunnel',
			'scan.privateDns' => 'DNS privé',
			'scan.dnsIsp' => 'FAI : visible',
			'scan.network' => 'RÉSEAU',
			'scan.offline' => 'Hors ligne',
			'scan.open' => 'Ouvert, sans mot de passe',
			'scan.wep' => 'WEP, cassé',
			'scan.owe' => 'Ouvert, chiffré',
			'scan.enterprise' => 'Entreprise',
			'scan.unknown' => 'Inconnu',
			'scan.wifi' => 'WI-FI',
			'scan.signIn' => 'Page de connexion',
			'scan.ms' => ({required Object n}) => '${n} ms',
			'scan.covered' => ({required Object what}) => '${what}, protégé',
			'legal.privacy' => 'Politique de confidentialité',
			'legal.terms' => 'Conditions d\'utilisation',
			'legal.licences' => 'Licences open source',
			'update.ready' => 'Une mise à jour est prête',
			'update.restart' => 'Redémarrer',
			'details.share' => 'Partager',
			'details.connectedFor' => ({required Object n}) => 'CONNECTÉ · ${n} MIN',
			'details.notConnected' => 'NON CONNECTÉ',
			'details.downloaded' => 'REÇU',
			'details.uploaded' => 'ENVOYÉ',
			'details.lastUsed' => 'DERNIÈRE UTILISATION',
			'details.connection' => 'Connexion',
			'details.protocol' => 'Protocole',
			'details.address' => 'Votre adresse',
			'details.dns' => 'DNS',
			'details.routes' => 'Routes',
			'details.allTraffic' => 'Tout le trafic',
			'details.someRoutes' => ({required Object n}) => '${n} réseaux',
			'details.keepalive' => 'Keepalive',
			'details.serverKey' => 'Clé du serveur',
			'details.copy' => 'Copier',
			'details.copied' => 'Copié',
			'details.manage' => 'Gérer',
			'details.export' => 'Exporter pour sauvegarde',
			'details.exportSub' => 'Tous vos serveurs dans un fichier',
			'share.title' => ({required Object name}) => 'Partager ${name}',
			'share.sameKey' => 'Ceci partage la clé de ce téléphone. Quiconque l\'a peut utiliser votre serveur à votre place, et un seul appareil peut être connecté avec à la fois.',
			'share.scanHint' => 'Sur l\'autre téléphone : G VPN, Serveurs, Scanner un QR. Une image enregistrée fonctionne aussi.',
			'share.saveImage' => 'Enregistrer l\'image',
			'share.send' => 'Envoyer',
			'share.appTitle' => 'Partager G VPN',
			'share.appInfo' => 'Là où Google Play est difficile d\'accès, envoyez l\'app elle-même : elle passe de téléphone à téléphone par Nearby Share ou Bluetooth, sans internet. L\'autre téléphone peut demander d\'autoriser l\'installation depuis cette source. Sinon, envoyez un lien ou faites scanner le code.',
			'share.appScanHint' => 'Scannez pour ouvrir dans Google Play',
			'share.appSendApp' => 'Envoyer l\'app',
			'share.appSendAppSub' => ({required Object size}) => 'Sans internet · ${size}',
			'share.appDownload' => 'Envoyer un lien de téléchargement',
			'share.appDownloadSub' => 'Fonctionne sans Google Play',
			'share.appSendLink' => 'Envoyer un lien',
			'share.appSendLinkSub' => 'Lien Google Play',
			'share.appMessage' => ({required Object url}) => 'G VPN : VPN gratuit et mode Onion. ${url}',
			'add.title' => 'Ajouter un serveur',
			'add.subtitle' => 'Tout serveur WireGuard : un routeur, un VPS ou un serveur à la maison.',
			'add.camera' => 'Scanner avec l\'appareil photo',
			'add.cameraSub' => 'QR sur un autre écran',
			'add.image' => 'Depuis une image',
			'add.imageSub' => 'Capture d\'écran ou photo enregistrée',
			'add.noQr' => 'Aucun code QR trouvé dans cette image.',
			'add.tip' => 'Reçu le QR sur WhatsApp ou Telegram ? Touchez Partager sur l\'image et choisissez G VPN.',
			'backup.restored' => ({required Object n}) => '${n} serveurs restaurés',
			'backup.nothingNew' => 'Ces serveurs sont déjà là',
			'gs.proRequired' => 'Les G Servers sont réservés aux abonnés G VPN Pro.',
			'gs.off' => 'Les G Servers sont désactivés pour le moment.',
			'gs.network' => 'Impossible de joindre les G Servers. Vérifiez votre connexion et réessayez.',
			'gs.active' => 'ACTIF',
			'gs.servers' => 'G Servers',
			'gs.busy' => ({required Object n}) => '${n} % occupé',
			'gs.offline' => 'Hors ligne',
			'gs.devices' => 'Vos appareils',
			'gs.subtitle' => ({required Object country}) => 'G Server · ${country} · WireGuard',
			'gs.busyLabel' => 'OCCUPATION',
			'gs.status' => 'ÉTAT',
			'gs.online' => 'En ligne',
			'gs.onThisServer' => 'Sur ce serveur',
			'gs.thisPhone' => 'Ce téléphone',
			'gs.added' => 'Ajouté · clé créée ici',
			'gs.notAdded' => 'Ajouté à la connexion',
			'gs.logs' => 'Journaux d\'activité',
			'gs.noneKept' => 'Aucun conservé',
			'gs.privacy' => 'Le serveur ne connaît ce téléphone que par sa clé publique. Il ne garde aucune trace des sites visités ni du trafic envoyé.',
			'gs.stepPro1' => 'Installez G VPN sur le téléphone, connecté au même compte Google.',
			'gs.stepPro2' => 'Ouvrez l\'onglet Pro. Pro se débloque seul, ou touchez Restaurer.',
			'gs.step3' => 'Touchez Se connecter. Le téléphone crée sa clé et est ajouté aux G Servers. Ni QR, ni code.',
			'gs.stepFree1' => 'Installez G VPN sur le téléphone.',
			'gs.stepFree2' => 'Ouvrez l\'onglet Pro.',
			'gs.devicesIntroPro' => 'Pro suit votre compte Google. Chaque téléphone a sa propre clé, ils ne se déconnectent donc jamais l\'un l\'autre.',
			'gs.devicesIntroFree' => 'Chaque téléphone a sa propre clé, ils ne se déconnectent donc jamais l\'un l\'autre.',
			'gs.otherPhone' => 'Un autre téléphone',
			'gs.lastConnected' => ({required Object when}) => 'Dernière connexion ${when}',
			'gs.noDevices' => 'Connectez-vous une fois à un G Server et vos téléphones apparaîtront ici.',
			'gs.addTitle' => 'Ajouter un téléphone ou réinstaller',
			'gs.idle' => ({required Object n}) => 'Un téléphone qui ne s\'est pas connecté depuis ${n} jours est retiré des G Servers automatiquement, un ancien téléphone ne prend donc jamais de place.',
			'gs.limitNote' => ({required Object n}) => 'Jusqu\'à ${n} téléphones par forfait.',
			'gs.fullTitle' => ({required Object n}) => 'Les ${n} places sont prises',
			'gs.fullBody' => 'Retirez un téléphone que vous n\'utilisez plus et celui-ci se connectera aussitôt.',
			'gs.busyNow' => 'Trop de nouveaux téléphones en ce moment. Réessayez un peu plus tard.',
			'gs.serverFull' => 'Ce serveur est plein. Essayez un autre G Server.',
			'gs.ping' => 'PING',
			'gs.last24' => 'Occupation, dernières 24 heures',
			'gs.noHistory' => 'Le graphique se remplit au fil de l\'utilisation du serveur.',
			'gs.chartLabel' => ({required Object max}) => 'Occupation sur 24 heures, au plus ${max} pour cent',
			'gs.hoursAgo' => 'il y a 24 h',
			'gs.now' => 'Maintenant',
			'gs.included' => 'Inclus',
			'gs.perkServers' => 'Serveurs rapides et privés',
			'gs.perkServersSub' => 'WireGuard, gérés par nous, sans journaux d\'activité',
			'gs.perkLinks' => 'Vérification de liens illimitée',
			'gs.perkLinksSub' => 'Vérifiez chaque lien qu\'on vous envoie',
			'gs.devicesOf' => ({required Object used, required Object limit}) => 'Vos appareils · ${used} sur ${limit}',
			'gs.eachKey' => 'Chaque téléphone a sa propre clé',
			'gs.connected' => 'Connecté',
			'gs.bestNow' => 'LE MEILLEUR POUR VOUS',
			'gs.logsShort' => 'JOURNAUX',
			'gs.howConnects' => 'Mode de connexion',
			'gs.howConnectsInfo' => 'Standard, c\'est WireGuard simple : le plus rapide.\n\nFurtif cache qu\'il s\'agit d\'un VPN, pour les réseaux qui bloquent les VPN. Il essaie d\'abord Reality, qui ressemble à du HTTPS ordinaire vers un site connu, puis AmneziaWG, un WireGuard sans ses signes distinctifs.\n\nAuto utilise d\'abord Furtif là où les VPN sont souvent bloqués, et Standard ailleurs, en passant seul en Furtif si Standard ne passe pas.',
			'gs.modeAuto' => 'Auto',
			'gs.modeAutoSub' => 'Le mieux ici',
			'gs.modeStandard' => 'Standard',
			'gs.modeStandardSub' => 'Le plus rapide',
			'gs.modeStealth' => 'Furtif',
			'gs.modeStealthSub' => 'Difficile à bloquer',
			'gs.stealthVia' => ({required Object way}) => 'Furtif · ${way}',
			'map.open' => 'Ouvrir la carte',
			'map.searchCountries' => 'Rechercher un pays',
			'map.noMatch' => 'Aucun pays ne correspond',
			'map.locate' => 'Ma position',
			'map.list' => 'Liste',
			'map.map' => 'Carte',
			'map.freeServers' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} serveur gratuit', other: '${n} serveurs gratuits', ), 
			'map.grade.fast' => 'Rapide',
			'map.grade.good' => 'Bon',
			'map.grade.slow' => 'Lent',
			'map.switchTo' => 'Changer',
			'map.freeServer' => ({required Object n}) => 'Serveur gratuit ${n}',
			'map.best' => 'TOP',
			'map.gServers' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} G Server', other: '${n} G Servers', ), 
			'stats.thisWeek' => 'Cette semaine',
			'stats.time' => 'Temps',
			'stats.data' => 'Données',
			'stats.protected' => 'protégé',
			'stats.throughVpn' => 'via le VPN',
			'stats.seeDetails' => 'Voir les détails',
			'stats.title' => 'Statistiques',
			'stats.week' => 'Semaine',
			'stats.month' => 'Mois',
			'stats.protectedLabel' => 'PROTÉGÉ',
			'stats.dataUsed' => 'DONNÉES UTILISÉES',
			'stats.byServer' => 'PAR SERVEUR',
			'stats.onPhone' => 'Conservé uniquement sur ce téléphone',
			'stats.reset' => 'Réinitialiser',
			'stats.resetTitle' => 'Réinitialiser les statistiques ?',
			'stats.resetBody' => 'Efface le temps protégé et les données sur ce téléphone. Action irréversible.',
			'stats.hm' => ({required Object h, required Object m}) => '${h} h ${m} min',
			'stats.m' => ({required Object m}) => '${m} min',
			'stats.empty' => 'Connectez-vous pour commencer à compter.',
			'recents.title' => 'Récents',
			'recents.allServers' => 'Tous les serveurs',
			'recents.free' => 'Serveur gratuit',
			'recents.yours' => 'Votre serveur',
			'recents.gserver' => 'G Server',
			'presets.title' => 'Préréglages',
			'presets.all' => 'Tous',
			'presets.newPreset' => 'Nouveau préréglage',
			'presets.edit' => 'Modifier le préréglage',
			'presets.name' => 'Nom',
			'presets.namePlaceholder' => 'Mon préréglage',
			'presets.server' => 'SERVEUR',
			'presets.fastestOption' => 'Le plus rapide',
			'presets.countryOption' => 'Pays',
			'presets.pickCountry' => 'Choisir un pays',
			'presets.skipMyCountry' => 'Éviter mon pays',
			'presets.notMine' => 'pas mon pays',
			'presets.protocol' => 'PROTOCOLE',
			'presets.auto' => 'Auto',
			'presets.tryNext' => 'Si bloqué, essayer le serveur suivant',
			'presets.shield' => 'BOUCLIER',
			'presets.followRules' => 'Comme dans Règles',
			'presets.allApps' => 'Toutes les apps via le VPN',
			'presets.allAppsShort' => 'toutes les apps',
			'presets.save' => 'Enregistrer',
			'presets.delete' => 'Supprimer',
			'presets.reset' => 'Rétablir par défaut',
			'presets.none' => 'Aucun serveur gratuit ne convient à ce préréglage pour l\'instant.',
			'presets.where' => 'Où',
			'presets.protection' => 'Protection',
			'presets.connection' => 'Connexion',
			'presets.newChip' => 'Nouveau',
			'presets.names.fastest' => 'Le plus rapide',
			'presets.names.unblock' => 'Débloquer',
			'presets.names.streaming' => 'Streaming',
			'presets.names.privacy' => 'Confidentialité max',
			'shield.title' => 'Bouclier',
			'shield.sub' => 'Actif pendant la connexion',
			'shield.off' => 'Désactivé',
			'shield.offSub' => 'Le DNS du serveur',
			'shield.malware' => 'Logiciels malveillants',
			'shield.malwareSub' => 'Bloque les sites dangereux et d\'hameçonnage',
			'shield.family' => 'Malveillants et adultes',
			'shield.familySub' => 'Bloque aussi les contenus pour adultes',
			'shield.custom' => 'DNS personnalisé',
			'shield.customSub' => 'Vos propres serveurs DNS',
			'shield.customHint' => 'Adresse IP, par exemple 1.1.1.1',
			'shield.invalid' => 'Saisissez une ou deux adresses IP.',
			'checks.title' => 'Vérifications de sécurité',
			'checks.password' => 'Mot de passe',
			'checks.link' => 'Lien',
			'checks.pwTitle' => 'A-t-il fuité ?',
			'checks.pwHint' => 'Mot de passe à vérifier',
			'checks.showPassword' => 'Afficher le mot de passe',
			'checks.hidePassword' => 'Masquer le mot de passe',
			'checks.check' => 'Vérifier',
			'checks.leaked' => 'Trouvé dans des fuites',
			'checks.seen' => ({required Object n}) => 'Vu ${n} fois',
			'checks.leakedAdvice' => 'Changez-le partout où vous l\'utilisez, en commençant par l\'e-mail et la banque.',
			'checks.notFound' => 'Absent des fuites connues',
			'checks.notFoundAdvice' => 'Bon signe, mais pas une garantie. Utilisez un mot de passe différent pour chaque compte.',
			'checks.failed' => 'Vérification impossible. Réessayez.',
			'checks.private' => 'Votre mot de passe ne quitte jamais ce téléphone',
			'checks.linkTitle' => 'Ce lien est-il sûr ?',
			'checks.linkHint' => 'Lien à vérifier',
			'checks.paste' => 'Coller',
			'checks.danger' => 'Lien dangereux',
			'checks.dangerAdvice' => 'Ne l\'ouvrez pas et ne saisissez aucune information.',
			'checks.clear' => 'Absent des listes de malveillance ou d\'hameçonnage connues',
			'checks.clearAdvice' => 'Regardez quand même l\'adresse avant de vous connecter quelque part.',
			'checks.goesTo' => 'Mène à',
			'checks.redirects' => 'Redirections',
			'checks.invalid' => 'Cela ne ressemble pas à une adresse web.',
			'checks.busy' => 'Trop de vérifications. Réessayez dans un moment.',
			'checks.unavailable' => 'La vérification de liens n\'est pas disponible pour le moment.',
			'checks.listed' => 'Connu pour malveillance ou hameçonnage',
			'checks.missing' => 'Aucun site à cette adresse',
			'checks.missingAdvice' => 'Vérifiez l\'orthographe : les arnaques utilisent souvent des adresses ressemblantes.',
			'checks.left' => ({required Object n, required Object total}) => '${n} vérifications gratuites sur ${total} restantes ce mois-ci',
			'checks.usedUp' => 'Vous avez utilisé les vérifications de liens gratuites du mois',
			'checks.usedUpSub' => 'Pro offre des vérifications illimitées. Vos vérifications gratuites reviennent le 1er.',
			'checks.getPro' => 'Passer à Pro',
			'toolSettings.title' => 'Réglages des outils',
			'toolSettings.askMobile' => 'Demander avant un test de débit en données mobiles',
			'toolSettings.askMobileSub' => 'Un test peut utiliser plus de 100 Mo sur une connexion rapide',
			'toolSettings.mobileTitle' => 'Utiliser les données mobiles ?',
			'toolSettings.mobileBody' => 'Un test de débit peut utiliser plus de 100 Mo sur une connexion rapide.',
			'toolSettings.mobileGo' => 'Tester',
			'toolSettings.safe' => 'Sûr',
			'toolSettings.unsafe' => 'Risqué',
			'toolSettings.devices' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} appareil', other: '${n} appareils', ), 
			'toolSettings.hideMac' => 'Masquer les adresses matérielles',
			'toolSettings.hideMacSub' => 'N\'affiche que la partie fabricant des adresses MAC',
			'toolSettings.names' => 'Afficher les noms des routeurs et serveurs',
			'toolSettings.namesSub' => 'Recherche les noms des adresses dans Traceroute',
			'toolSettings.remember' => 'Mémoriser les hôtes récents',
			'toolSettings.rememberSub' => 'Pour Traceroute',
			'toolSettings.clear' => 'Effacer l\'historique des outils',
			'toolSettings.clearSub' => 'Oublie les hôtes récents et les appareils de chaque réseau',
			'toolSettings.clearGo' => 'Effacer',
			'security.tab' => 'Sécurité',
			'security.good' => 'Bon',
			'security.fair' => 'Moyen',
			'security.atRisk' => 'À risque',
			'security.allClear' => 'Rien à corriger',
			'security.checked' => ({required Object time}) => 'Vérifié ${time}',
			'security.trend' => 'DEUX DERNIÈRES SEMAINES',
			'security.checking' => 'Vérification de ce réseau',
			'security.snoozed' => 'Reporté',
			'security.remindLater' => 'Me le rappeler plus tard',
			'security.unsnooze' => 'Me le rappeler maintenant',
			'security.review' => 'Vérifier',
			'security.confirmGo' => 'Confirmer',
			'security.scanGo' => 'Analyser',
			'security.look' => 'Voir',
			'security.connectGo' => 'Se connecter',
			'security.checkAgain' => 'Vérifier à nouveau',
			'security.wifiOpen' => 'Le Wi-Fi est ouvert',
			'security.wifiOpenDetail' => 'N\'importe qui à proximité peut voir ce qui est envoyé',
			'security.wifiWep' => 'Le Wi-Fi utilise WEP',
			'security.wifiWepDetail' => 'Sécurité ancienne, facile à casser',
			'security.wifiOwe' => 'Le Wi-Fi utilise Enhanced Open',
			'security.wifiOweDetail' => 'Chiffré, mais tout le monde peut s\'y joindre',
			'security.wifiSecure' => 'Chiffrement Wi-Fi',
			'security.wifiUnknown' => 'Sécurité Wi-Fi inconnue',
			'security.wifiUnknownDetail' => 'Android n\'a pas indiqué sa protection',
			'security.wps' => 'WPS est activé',
			'security.wpsDetail' => 'Désactivez-le dans les réglages du routeur',
			'security.upnpOff' => 'Le routeur garde les ports fermés',
			'security.upnpOffDetail' => 'UPnP est désactivé',
			'security.upnpOn' => 'Le routeur laisse les appareils ouvrir des ports',
			'security.upnpOnDetail' => 'UPnP est activé',
			'security.portsOk' => 'Aucun port risqué sur le routeur',
			'security.portsRisky' => 'Ports risqués ouverts sur le routeur',
			'security.scanFirst' => 'Analysez pour voir qui est là',
			'security.scanFirstDetail' => 'Les appareils inconnus font baisser le score',
			'security.notMineDetail' => 'Consultez la liste des appareils du routeur',
			'security.confirmDetail' => 'Marquez ceux qui vous appartiennent',
			'security.devicesOk' => 'Tous les appareils sont connus',
			'security.devicesOkDetail' => 'Vous les avez tous confirmés',
			'security.camera' => 'Une caméra est sur ce réseau',
			'security.dnsHijack' => 'Les noms inconnus sont redirigés',
			'security.dnsHijackDetail' => 'Votre fournisseur ou routeur réécrit les requêtes',
			'security.dnsOk' => 'Le DNS répond normalement',
			'security.dnsOkDetail' => 'Aucun signe de redirection',
			'security.vpnOn' => 'Le VPN est activé',
			'security.vpnOnDetail' => 'Le trafic sort par le tunnel',
			'security.vpnOff' => 'Le VPN est désactivé',
			'security.vpnOffDetail' => 'Votre fournisseur voit chaque site',
			'security.toFix' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} chose à corriger', other: '${n} choses à corriger', ), 
			'security.upnpOpened' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} port ouvert par des appareils', other: '${n} ports ouverts par des appareils', ), 
			'security.portsChecked' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} port vérifié', other: '${n} ports vérifiés', ), 
			'security.notMine' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} appareil n\'est pas à vous', other: '${n} appareils ne sont pas à vous', ), 
			'security.confirm' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} appareil à confirmer', other: '${n} appareils à confirmer', ), 
			'providers.tab' => 'Internet',
			'providers.unavailable' => 'Impossible de joindre la liste des fournisseurs. Vérifiez votre connexion.',
			'providers.cached' => 'D\'après votre dernière vérification sans VPN',
			'providers.notEnough' => 'Pas encore assez d\'avis',
			'providers.yourRating' => 'Votre note ce mois-ci',
			'providers.yourSpeed' => 'VOTRE DÉBIT',
			'providers.runTest' => 'Lancer un test de débit',
			'providers.aboutAverage' => 'Dans la moyenne locale',
			'providers.aboveAverage' => ({required Object pct}) => '${pct} % au-dessus de la moyenne locale',
			'providers.belowAverage' => ({required Object pct}) => '${pct} % en dessous de la moyenne locale',
			'providers.call' => 'Appeler',
			'providers.website' => 'Site web',
			'providers.outages' => 'Pannes',
			'providers.rate' => 'Noter',
			'providers.changeRating' => 'Modifier la note',
			'providers.compare' => 'Comparer',
			'providers.rateTitle' => ({required Object name}) => 'Noter ${name}',
			'providers.oncePerMonth' => 'Une note par mois',
			'providers.tapStars' => 'Touchez les étoiles',
			'providers.verified' => ({required Object mbps}) => 'Vérifié par votre test de débit : ${mbps} Mbps',
			'providers.busy' => 'Trop de notes depuis ici. Réessayez plus tard.',
			'providers.failed' => 'Publication impossible. Réessayez.',
			'providers.post' => 'Publier la note',
			'providers.nearTitle' => 'Fournisseurs près de chez vous',
			'providers.slower' => ({required Object pct}) => 'Votre débit est ${pct} % sous la moyenne de votre fournisseur ici',
			'providers.inPlace' => ({required Object place}) => 'Internet à domicile à ${place}',
			'providers.byRating' => 'Note',
			'providers.bySpeed' => 'Débit',
			'providers.footnote' => 'Les débits sont des moyennes des tests G VPN',
			'providers.noneNearby' => 'Pas encore d\'avis près de vous. Soyez le premier.',
			'providers.you' => 'Vous',
			'providers.topRated' => 'Les mieux notés',
			'providers.starsOf' => ({required Object n}) => '${n} sur 5',
			'providers.tags.fast' => 'Rapide',
			'providers.tags.reliable' => 'Fiable',
			'providers.tags.support' => 'Bon support',
			'providers.tags.price' => 'Prix correct',
			'providers.tags.slowEvenings' => 'Lent le soir',
			'providers.tags.drops' => 'Coupe souvent',
			'providers.tags.poorSupport' => 'Support médiocre',
			'providers.tags.pricey' => 'Cher',
			'providers.words.bad' => 'Mauvais',
			'providers.words.poor' => 'Faible',
			'providers.words.okay' => 'Correct',
			'providers.words.good' => 'Bon',
			'providers.words.great' => 'Excellent',
			'providers.ratings' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} avis', other: '${n} avis', ), 
			'alerts.channel' => 'Alertes',
			'alerts.title' => 'Alertes',
			'alerts.markAllRead' => 'Tout marquer comme lu',
			'alerts.clearAll' => 'Tout effacer',
			'alerts.thisNetwork' => 'ce réseau',
			'alerts.openWifiTitle' => ({required Object name}) => 'Vous avez rejoint un Wi-Fi ouvert : ${name}',
			'alerts.openWifiBody' => 'N\'importe qui à proximité peut voir ce qui est envoyé. Activez G VPN.',
			'alerts.reportTitle' => 'Votre rapport hebdomadaire est prêt',
			'alerts.reportBody' => ({required Object hours}) => '${hours} heures protégées la semaine dernière',
			'alerts.blockedTitle' => ({required Object name}) => '${name} est bloqué ici',
			'alerts.blockedBody' => 'Il répond via le VPN',
			'alerts.kinds.newDevice' => 'Nouveaux appareils sur mon Wi-Fi',
			'alerts.kinds.openWifi' => 'Wi-Fi ouvert ou faible',
			'alerts.kinds.blocked' => 'Apps bloquées',
			'alerts.kinds.report' => 'Rapport hebdomadaire',
			'alerts.kinds.breach' => 'Fuites',
			'alerts.newDeviceTitle' => ({required num n, required Object network}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Nouvel appareil sur ${network}', other: '${n} nouveaux appareils sur ${network}', ), 
			'alerts.settings' => 'Réglages des alertes',
			'alerts.look' => 'Voir',
			'alerts.read' => 'Lu',
			'alerts.open' => 'Ouvrir',
			'alerts.check' => 'Vérifier',
			'alerts.today' => 'AUJOURD\'HUI',
			'alerts.thisWeek' => 'CETTE SEMAINE',
			'alerts.earlier' => 'PLUS TÔT',
			'alerts.all' => 'Toutes',
			'alerts.quiet' => 'Tout est calme',
			'alerts.quietSub' => 'Rien n\'a eu besoin de vous récemment',
			'alerts.breachTitle' => ({required Object name}) => 'Nouvelle fuite : ${name}',
			'alerts.status.background' => 'Toutes les quelques heures',
			'alerts.status.checked' => ({required Object time}) => 'Dernière vérification ${time}',
			'alerts.status.wifi' => 'Chaque réseau rejoint',
			'alerts.status.blocked' => 'Quand l\'état des services s\'exécute',
			'alerts.status.report' => 'Chaque lundi',
			'report.title' => 'Rapport hebdomadaire',
			'report.share' => 'Partager en image',
			'report.shareText' => 'Ma semaine avec G VPN',
			'report.safer' => 'Une semaine plus sûre',
			'report.moreProtected' => 'Plus protégé que la semaine dernière',
			'report.yourWeek' => 'Votre semaine',
			'report.soFar' => ({required Object range}) => '${range}, jusqu\'ici',
			'report.protected' => 'Protégé',
			'report.data' => 'Données',
			'report.security' => 'Sécurité',
			'report.speed' => 'Meilleur débit',
			'report.noScore' => 'Non vérifié',
			'report.noTest' => 'Aucun test',
			'report.bestDirect' => 'Test direct',
			'report.moreThan' => ({required Object d}) => '${d} de plus que la semaine dernière',
			'report.lessThan' => ({required Object d}) => '${d} de moins que la semaine dernière',
			'report.protectedTime' => 'TEMPS PROTÉGÉ',
			'report.mostUsed' => ({required Object name}) => 'Le plus utilisé : ${name}',
			'report.quiet' => 'Une semaine calme : rien n\'a eu besoin de vous',
			'report.newDevices' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} nouvel appareil s\'est connecté', other: '${n} nouveaux appareils se sont connectés', ), 
			'report.openWifi' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} Wi-Fi ouvert rejoint', other: '${n} Wi-Fi ouverts rejoints', ), 
			'report.blocked' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} app bloquée', other: '${n} apps bloquées', ), 
			'report.breaches' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} grosse nouvelle fuite', other: '${n} grosses nouvelles fuites', ), 
			'breaches.title' => 'Fuites de données',
			'breaches.info' => 'Les dernières fuites de données, d\'après la liste publique de Have I Been Pwned. Rien vous concernant n\'est envoyé : la liste est la même pour tous.\n\nSi vous aviez un compte sur un site touché, changez ce mot de passe, et partout où vous l\'avez réutilisé.',
			'breaches.unavailable' => 'Impossible de charger la liste des fuites. Vérifiez votre connexion.',
			'breaches.biggest' => 'LA PLUS GROSSE DU MOIS',
			'breaches.newest' => 'Récentes',
			'breaches.biggestSort' => 'Plus grosses',
			'breaches.withPasswords' => 'Avec mots de passe',
			'breaches.passwordsMark' => 'MOTS DE PASSE',
			'breaches.one' => 'Fuite',
			_ => null,
		} ?? switch (path) {
			'breaches.checkPassword' => 'Vérifier un mot de passe',
			'breaches.verified' => 'Vérifiée',
			'breaches.hasPasswords' => 'Contient des mots de passe',
			'breaches.accountsLabel' => 'Comptes',
			'breaches.happened' => 'Survenue',
			'breaches.published' => 'Publiée',
			'breaches.website' => 'Site web',
			'breaches.leaked' => 'CE QUI A FUITÉ',
			'breaches.ifUsed' => 'SI VOUS L\'UTILISIEZ',
			'breaches.stepPassword' => 'Changez le mot de passe utilisé là-bas',
			'breaches.stepReuse' => 'Changez-le partout où vous avez utilisé le même',
			'breaches.stepTwoStep' => 'Activez la validation en deux étapes quand c\'est possible',
			'breaches.stepScams' => 'Attendez-vous à des appels et SMS frauduleux',
			'breaches.accounts' => ({required num n, required Object count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${count} compte', other: '${count} comptes', ), 
			'breaches.worldwide' => ({required Object n}) => 'Monde entier · ${n}',
			'breaches.noneHere' => 'Aucune fuite d\'ici dans la liste récente.',
			'breaches.bigMap' => 'Carte plus grande',
			'breaches.showInList' => 'Afficher dans la liste',
			'breaches.mapTitle' => 'Carte des fuites',
			'breaches.zoomIn' => 'Zoom avant',
			'breaches.zoomOut' => 'Zoom arrière',
			'breaches.wholeWorld' => 'Monde entier',
			'breaches.count' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} fuite', other: '${n} fuites', ), 
			'breaches.findCountry' => 'Trouver un pays',
			'breaches.seeAll' => 'Tout voir',
			'breaches.search' => 'Rechercher des fuites',
			'blocked.title' => 'Ce qui est bloqué',
			'blocked.info' => 'Teste des sites connus depuis ce téléphone, sans le VPN, et montre lesquels ce réseau bloque et comment.\n\nMauvaise adresse : la résolution de nom du réseau donne une fausse réponse.\n\nCoupé : la connexion est réinitialisée dès le début.\n\nPas de réponse : rien ne revient.\n\nPage de blocage : autre chose répond à la place du site.\n\nLe test montre où un site est bloqué, pas qui l\'a bloqué. Rien n\'est conservé ni envoyé.',
			'blocked.thisNetwork' => 'Ce réseau',
			'blocked.country' => 'Votre pays',
			'blocked.question' => 'Qu\'est-ce qui est bloqué ici ?',
			'blocked.testingOn' => 'TEST SUR',
			'blocked.vpnOn' => 'VPN ACTIVÉ',
			'blocked.turnOff' => 'Désactivez G VPN pour tester',
			'blocked.test' => 'Tester ce réseau',
			'blocked.stop' => 'Arrêter',
			'blocked.sitesToTest' => ({required Object n}) => 'SITES À TESTER · ${n}',
			'blocked.ofSites' => ({required Object n}) => 'sur ${n} sites',
			'blocked.blockedCount' => ({required Object n}) => '${n} BLOQUÉS',
			'blocked.openCount' => ({required Object n}) => '${n} ACCESSIBLES',
			'blocked.noneBlocked' => ({required Object network}) => 'Rien n\'est bloqué sur ${network}',
			'blocked.openOf' => ({required Object open, required Object total}) => '${open} sur ${total} accessibles',
			'blocked.allWork' => 'TOUS MARCHENT AVEC G VPN',
			'blocked.blockedHeading' => 'BLOQUÉS',
			'blocked.byKind' => 'PAR TYPE',
			'blocked.worksVpn' => 'Marche avec le VPN',
			'blocked.failsVpn' => 'Bloqué même via le VPN',
			'blocked.checkVpn' => 'Vérifier via G VPN',
			'blocked.connect' => 'Connecter G VPN',
			'blocked.again' => 'Tester à nouveau',
			'blocked.withoutVpn' => 'SANS VPN',
			'blocked.throughVpn' => 'VIA G VPN',
			'blocked.notChecked' => 'Non vérifié',
			'blocked.opens' => 'S\'ouvre',
			'blocked.stillBlocked' => 'Bloqué',
			'blocked.whatHappened' => 'CE QUI S\'EST PASSÉ',
			'blocked.countryBlocked' => ({required Object country}) => 'sites bloqués en ${country}',
			'blocked.countrySub' => 'Trouvés par des tests bénévoles ces 30 derniers jours',
			'blocked.countryNone' => 'Aucun site bloqué signalé ces 30 derniers jours.',
			'blocked.countryUnavailable' => 'Impossible de charger les résultats du pays. Vérifiez votre connexion.',
			'blocked.confirmed' => 'BLOQUÉ',
			'blocked.oftenFails' => 'ÉCHOUE SOUVENT',
			'blocked.kinds.social' => 'Réseaux sociaux',
			'blocked.kinds.messaging' => 'Messagerie',
			'blocked.kinds.news' => 'Actualités',
			'blocked.kinds.video' => 'Vidéo et musique',
			'blocked.kinds.privacy' => 'Outils de confidentialité',
			'blocked.how.dns' => 'Mauvaise adresse',
			'blocked.how.reset' => 'Coupé',
			'blocked.how.timeout' => 'Pas de réponse',
			'blocked.how.page' => 'Page de blocage',
			'blocked.how.open' => 'Accessible',
			'blocked.fail.noAnswer' => 'pas de réponse',
			'blocked.fail.refused' => 'refusé',
			'blocked.fail.cutOff' => ({required Object s}) => 'coupé après ${s} s',
			'blocked.fail.wrongCert' => 'mauvais certificat',
			'blocked.steps.lookup' => 'Résolution de nom',
			'blocked.steps.connect' => 'Connexion',
			'blocked.steps.handshake' => 'Négociation sécurisée',
			'blocked.consent.title' => 'Avant le premier test',
			'blocked.consent.body' => 'Le test ouvre chaque site depuis ce téléphone, sans le VPN, comme le ferait un navigateur.',
			'blocked.consent.noticeTitle' => 'Cela peut se remarquer',
			'blocked.consent.notice' => 'Votre fournisseur voit ces sites s\'ouvrir. Dans certains pays, les visiter, même pour un test, peut attirer l\'attention. Ne testez que là où vous vous sentez en sécurité.',
			'blocked.consent.ok' => 'Je comprends, tester',
			'blocked.someBlocked' => ({required num n, required Object network}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} site bloqué sur ${network}', other: '${n} sites bloqués sur ${network}', ), 
			'blocked.tests' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} test', other: '${n} tests', ), 
			'onion.tab' => 'Onion',
			'onion.title' => 'Mode Onion',
			'onion.poweredBy' => 'Propulsé par Tor',
			'onion.connect' => 'Se connecter via Tor',
			'onion.you' => 'Vous',
			'onion.web' => 'Web',
			'onion.free' => 'Gratuit',
			'onion.noAccount' => 'Sans compte',
			'onion.slower' => 'Plus lent',
			'onion.waysIn' => 'Moyens d\'accès',
			'onion.exitCountry' => 'Pays de sortie',
			'onion.appsDirect' => 'Apps en direct',
			'onion.anyCountry' => 'N\'importe quel pays',
			'onion.anyCountrySub' => 'Le plus rapide et le plus privé',
			'onion.searchCountries' => 'Rechercher un pays',
			'onion.connecting' => 'Connexion à Tor',
			'onion.stepReach' => 'Atteindre le réseau',
			'onion.stepRelays' => 'Obtenir la liste des relais',
			'onion.stepCircuit' => 'Construire un circuit',
			'onion.via' => ({required Object way}) => 'via ${way}',
			'onion.hops' => '3 sauts via Tor',
			'onion.bridge' => 'Pont',
			'onion.relay' => 'Relais',
			'onion.exitHop' => ({required Object country}) => 'Sortie, ${country}',
			'onion.newIdentity' => 'Nouvelle identité',
			'onion.newIdentityDone' => 'Nouveau circuit, nouvelle sortie',
			'onion.disconnect' => 'Se déconnecter',
			'onion.cancel' => 'Annuler',
			'onion.recommended' => 'Recommandé',
			'onion.lastWorked' => ({required Object way}) => 'A fonctionné en dernier sur ce réseau : ${way}',
			'onion.ways.auto' => 'Automatique',
			'onion.ways.autoSub' => 'Choisit ce qui marche sur ce réseau',
			'onion.ways.direct' => 'Direct',
			'onion.ways.directSub' => 'Le plus rapide, là où Tor n\'est pas bloqué',
			'onion.ways.snowflake' => 'Snowflake',
			'onion.ways.snowflakeSub' => 'Ressemble à un appel vidéo',
			'onion.ways.obfs4' => 'obfs4',
			'onion.ways.obfs4Sub' => 'Ressemble à des données aléatoires',
			'onion.ways.meek' => 'meek',
			'onion.ways.meekSub' => 'Ressemble à du trafic web ordinaire',
			'onion.ways.custom' => 'Ponts personnalisés',
			'onion.ways.customSub' => 'Collez les lignes de pont reçues',
			'onion.ways.customCount' => ({required Object n}) => 'Personnalisés (${n})',
			'onion.ways.webtunnel' => 'WebTunnel',
			'onion.ways.webtunnelSub' => 'Ressemble à un site web ordinaire',
			'onion.customHint' => 'Une ligne de pont par ligne',
			'onion.save' => 'Enregistrer',
			'onion.failed' => 'Tor n\'a pas pu se connecter. Essayez un autre moyen d\'accès.',
			'onion.info' => 'Le mode Onion fait passer votre trafic par trois relais bénévoles du réseau Tor. Aucun relais ne sait à la fois qui vous êtes et ce que vous ouvrez.\n\nIl est plus lent qu\'un VPN, transporte le web et les apps mais pas les appels ni les jeux, et il est toujours gratuit.\n\nMoyens d\'accès : là où Tor est bloqué, un pont déguise la connexion pour qu\'elle passe. Automatique essaie chaque moyen et retient ce qui a marché sur chaque réseau.',
			'onion.exit' => 'Sortie',
			'onion.fallback' => 'Les serveurs gratuits ne se connectent pas ici. Passage en mode Onion.',
			_ => null,
		};
	}
}
