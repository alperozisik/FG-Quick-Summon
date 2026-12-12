# Quick Summon

[English](README.md) · [Son sürümü indir](https://github.com/alperozisik/FG-Quick-Summon/releases/latest) · [Değişiklik günlüğü](CHANGELOG.md)

**Quick Summon**, Fantasy Grounds Unity **5E Legacy (2014)** karakter sayfasındaki **Actions → Cast** düğmesinden başlayan bir çağırma eklentisidir. 36 büyü ve desteklenen sınıf özellikleri için yaratık seçimini, kaynak tüketimini, Combat Tracker kaydını ve ölçeklenen değerleri yönetir.

## Kurulum

1. [Releases](https://github.com/alperozisik/FG-Quick-Summon/releases) bölümündeki `QuickSummon.ext` dosyasını FG veri dizininin `extensions/` klasörüne kopyala.
2. Aynı sürümdeki PNG token dosyalarını FG veri dizinindeki `tokens/QuickSummon/` klasörüne koy.
3. Kampanya başlatıcısında **Quick Summon**’ı etkinleştir. GM tarafında kullanılacak NPC modüllerini yükle.

Yüklemede chat’te eklenti ikonuyla **Quick Summon v0.1.27 loaded.** mesajı görünür. Açık kampanyada güncelleme için [Chat komutları](#chat-komutları) bölümüne bak.

## Uyumlu eklentiler

Quick Summon tek başına çalışır. Bu entegrasyonlar ilgili CT, sahiplik veya efekt akışını kullanan bütün aksiyonlarda devreye girer.

| Eklenti | Ne yapar? |
| --- | --- |
| [Initiative Nanny](https://forge.fantasygrounds.com/shop/items/2089/view) | Quick Summon’ın bağladığı initiative sırasını uygular. `AFTERTURN` sahibin hemen ardından oynatır. `SHARETURN` ortak tur kullanan companion’ları bağlar. |
| [Pets](https://forge.fantasygrounds.com/shop/items/1960/view) | Otomatik atama açıkken yeni dost summon ve companion’ı sahibinin Pets listesine CT’ye bağlı kayıt olarak ekler. CT’den kaldırılınca kayıt da gider. Düşmana dönen yaratık listeden çıkar ve DM kontrolünde kalır. Geri alma, erişilebilir bağlantıyı geri kurabilir. |
| [Polymorphism](https://forge.fantasygrounds.com/shop/items/156/view) | Wild Shape sırasında CT kaydı değişse bile summon’ı aynı konsantrasyon kullanımına bağlı tutar. |
| [5e Undo Last Damage/Heal](https://forge.fantasygrounds.com/shop/items/719/view) | Mevcut formdaki hasar geri alınırken Wild Shape efektini korur. |
| [AoE Effects](https://forge.fantasygrounds.com/shop/items/32/view) | Wildfire patlamasının 10 ft. aurasını gösterebilir. İlk save ve hasar Quick Summon tarafından çözülür. |

## Çağırma akışı

- **Actions → Cast** düğmesine bas. Eklenti büyü adını ve varsa kayıtlı taban seviyesini eşleştirir.
- Slot seçimi açılırsa en düşük kullanılabilir slot seçili gelir. Dolu ve tükenmiş slotlar arasındaki fark düğmelerde görünür. Upcast notu hangi seviyenin ek fayda sağladığını belirtir.
- Oyuncunun seçtiği form veya CR/adet kombinasyonundan sonra, büyü gerektiriyorsa GM uygun yaratığı seçer. Tek geçerli sonuç varsa akış otomatik ilerleyebilir.
- GM adayın adının solundaki bağlantıyla kaynak NPC sayfasını açabilir. Oyuncunun listesinde ad, tür ve CR görünür. Kataloğa GM’e açık modüller de girer ve bu modüllerdeki aday adları oyuncuya görünebilir.
- **Refresh**, modülleri ve slot durumunu yeniden okur. Penceredeki aday seçimleri sıfırlanır. **Select randomly**, en az iki geçerli aday arasından seçim yapar. **Animate Objects** için mümkün olan en yüksek boyut bütçesini doldurur.
- **Confirm** ile yaratıklar CT’ye eklenir ve kullanılan slot chat’te bildirilir. Uygunsa konsantrasyon veya süre efekti eklenir. GM token’ı CT’den haritaya sürükler.
- **Cancel** veya pencereyi kapatma, bekleyen çağırmayı iptal eder. Counterspell’i masanın normal akışında yönet.

**Conjure Elemental**, DM listesini oyuncunun seçtiği Air/Earth/Fire/Water elementine ve slotun CR sınırına göre filtreler. Element etiketi, adında element geçen kayıtlar ve bilinen Legacy aileleri desteklenir. Elementi belirlenemeyen özel kayıtlar gösterilmez; bunlara `Elemental (air)` gibi bir type etiketi verilebilir. Conjure Minor Elementals bundan etkilenmez.

**Show Templates**, adı **(Template)** içeren uygun NPC kayıtlarını gösterir. Her summon için başlangıçta kapalıdır. Rastgele seçim yalnızca görünen seçenekleri kullanır.

## Combat Tracker

- **Options → Quick Summon → Auto Assign Summoned NPC**, varsayılan **On** ayarıyla dost summon’ı caster’ı kontrol eden oyuncuya verir; CT’deki NPC sayfasını o oyuncuyla paylaşır ve oyuncunun ekranında **kilitli** açar.
- Caster’ın initiative’i varsa büyünün kuralına göre bireysel zar, grup zarı veya caster’ın initiative değeri kullanılır.
- **Find Familiar** ile gelen kayda `Familiar` efekti eklenir.
- **Spiritual Weapon**, `SHARETURN` ile caster’ın turunu paylaşır. **Spiritual Weapon Strike** bonus action’ı NPC sayfası ve CT’de saldırı ve force hasarı atışları sunar. Üzerinde `Incapacitated` ve `NOREACTION` bulunur. `Incapacitated`, FG’nin silahı yakındaki bir düşman sayıp bitişiğindeki düşmanın ranged attack zarına dezavantaj vermesini önler. Slot 2 ve 3 mesajları aynı temel 1d8 hasarı gösterir; slot 4, 6 ve 8’de birer d8 eklenir.
- Ölçeklenen ruhlar AC, HP, caster spell attack, save DC ve proficiency değerlerini kullanır. Yüklü modüldeki stat bloğunun metin yapısı, aksiyon metninin ne kadarının otomatik ölçeklenebildiğini belirler.

## Unsummon ve geri alma

- **Warn before auto unsummon** varsayılan olarak **Yes**. DM yaratığı, caster’ı ve kaldırma nedenini görür. Görsel sırası portre, 2D token ve FG harf token’ıdır. Grupta birden fazla yaratık varsa oklarla gezilir. **Unsummon** grubu kaldırır. **Ignore** grubu tutar ve silinen konsantrasyonla bağlı sayacı kalan tur, initiative, kaynak ve hedefleriyle geri getirir. Yeni konsantrasyon varsa pencere etkilenecek efekti adlandırır ve **Restore** onayını bekler. Ayardaki **No** pencereyi atlar.
- Geri alma için [Chat komutları](#chat-komutları) bölümüne bak. Elle silinen CT kayıtları kapsam dışıdır. Süresi bitmiş konsantrasyon ve summon sayaçları atlanır.

## Chat komutları

| Komut | Yetki | Ne yapar? |
| --- | --- | --- |
| `/undounsummon` | GM | Quick Summon’ın son kaldırma işlemindeki bütün yaratıkları HP, condition, initiative ve erişilebilir harita ve companion bağlantılarıyla geri getirir. Geri alma belleği açık GM oturumuna aittir. |
| `/reload` | GM | Fantasy Grounds’un yerleşik komutu. Eklenti dosyasını değiştirdikten sonra bağlı oyuncu yokken kampanyayı yeniden yükler. Quick Summon’ın geri alma belleği temizlenir. [Fantasy Grounds chat komutları](https://fantasygroundsunity.atlassian.net/wiki/spaces/FGCP/pages/996640083/Using%2Bthe%2BChat%2BWindow) |

## Actions satırından büyüyü bitirme

Başarılı çağırmanın ardından, konsantrasyon sürerken büyü satırında **End concentration** görünür. Büyünün kendi bitiş kuralları uygulanır. Find Familiar, Find Steed, Find Greater Steed ve Phantom Steed için **Dismiss summon** görünür. Familiar’ı geçici olarak cep boyutuna alma işlemini masada yönet.

## Legacy alt sınıf özellikleri

Aşağıdaki kitap bağlantıları Fantasy Grounds’un resmî ürün sayfalarını açar. Legacy koleksiyonuna [Fantasy Grounds Online Library](https://www.fantasygrounds.com/library/) üzerinden de ulaşabilirsin.

- **Wizard · Focused Conjuration (10).** Konsantrasyondaki büyünün Conjuration olduğu belirlenirse hasardan kaynaklanan otomatik konsantrasyon zarı atlanır. Eklenti kendi efektlerinde okulu saklar. Diğer büyüler için efekti karakterin Actions kaydıyla eşleştirir. Okulu belirlenemeyen veya karışık efektlerde normal zar atılır. 0 HP, incapacitated, isteyerek sonlandırma ve yeni konsantrasyon normal kurallara tabidir.
- **Wizard · Durable Summons (14).** Conjuration büyüsüyle çağrılan her yaratık CT’ye 30 geçici HP ile eklenir.
- **Wizard · Undead Thralls (6).** Animate Dead bir ek yaratık seçimine izin verir. Animate Dead, Create Undead ve Danse Macabre ile yaratılan undead’ler Wizard seviyesi kadar maksimum HP ve silah hasarına caster’ın proficiency bonusunu alır. Animate Dead’in spellbook kaydı karakter sayfasından yönetilir.
- **Creation Bard · Animating Performance (6).** Actions’ta **Animating Performance** kullanıldığında Dancing Item eklenir. HP, Bard seviyesinden hesaplanır. Slam, Bard’ın büyü saldırısı ve proficiency değerlerini kullanır. Bard’ın ardından oynar ve süre sayacı bir saattir. Yeni item eskisinin yerini alır. Kullanım hakkını ve tekrar kullanımda harcanan slotu karakter sayfasında takip et.
- **Battle Smith Artificer · Steel Defender (3).** Actions’ta **Steel Defender** kullanıldığında Artificer seviyesi, Intelligence ve proficiency değerlerine göre hesaplanan NPC eklenir. Rend ve Repair için FG zarları vardır. Deflect Attack’ı tetikleyen saldırıda masada uygula. Artificer’ın ardından oynar. Yeni Defender eskisinin yerini alır. İnşa, canlandırma ve Repair’in günlük kullanımları masada takip edilir. Yüklü modüldeki geçerli token tercih edilir. Gerektiğinde paketteki orijinal 512 × 512 token kullanılır. [Steel Defender kuralları ve errata](https://www.dndbeyond.com/sources/dnd/sae/eberron-rising-from-the-last-war#SteelDefender)

### Diğer Legacy sınıf aksiyonları

Özelliğin adıyla bir **Actions** satırı açıp Cast veya kullanım düğmesine bas. Seviyeler ilgili sınıfa aittir. Karakterin alt sınıfı veya özelliği sayfasında yer almalı. İlgili aktörleri önce CT’ye ekle.

- **Shepherd Druid.** *Mighty Summoner* büyüyle çağrılan veya yaratılan beast/fey’e yazılı Hit Die başına +2 maksimum HP verir ve tanınan doğal saldırı hasarını büyülü işaretler. Hit Dice yazmıyorsa HP eklenmez. **Spirit Totem** işaretçisini haritaya koy. *Guardian Spirit*, uygun summon turunu toteme 30 ft. içinde bitirince iyileştirir. Diğer Bear/Hawk/Unicorn etkilerini masada uygula. **Faithful Summons**, 0 HP’de veya istemsiz incapacitated durumunda seçtiğin dört CR 2 veya altı beast’i bir saatliğine çağırır. Slot veya konsantrasyon kullanmaz. Long rest başına bir kez kullanılabilir ve erken sonlandırılabilir. [Xanathar’s Guide to Everything](https://www.fantasygrounds.com/store/product.php?id=WOTC5EXGTE)
- **Wild Companion.** **Wild Shape** satırında bir hakkın varken **Wild Companion** kullan. Başarılı çağrıda bir Wild Shape hakkı harcanır. Çağrılan fey familiar, Druid seviyesinin yarısı kadar saat kalır. [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/store/product.php?id=WOTC5ETCE)
- **Pact of the Chain.** **Find Familiar** veya **Pact of the Chain** kullan. Yüklü kaynaklardaki Imp, Pseudodragon, Quasit ve Sprite seçenekleri açılır. *Investment of the Chain Master* hız seçtirir, Warlock’un spell save DC’sini ve büyülü silah hasarını uygular. Komutları ve hasar direnci reaksiyonunu masada uygula. *Voice of the Chain Master* için **Find Familiar** satırındaki **Familiar** düğmesi haritayı açar ve token’i seçer. Görüş FG’nin token izinlerine bağlıdır. [Player’s Handbook (2014)](https://www.fantasygrounds.com/store/product.php?id=WOTC5EPHBDELUXE) · [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/store/product.php?id=WOTC5ETCE)
- **Undying Servitude, Minions of Chaos, Limited Wish.** İlki *Animate Dead*’i taban seviyesinde slotsuz kullanır. İkincisi *Conjure Elemental* için Pact Magic slotu harcar. Her ikisi long rest’te yenilenir. **Limited Wish**, desteklenen, bir aksiyonluk ve en fazla 6. seviye bir summon büyüsünü taban seviyesinde slotsuz kullanır. Başarılı kullanım 1d4 long rest bekleme süresini başlatır. [Player’s Handbook (2014)](https://www.fantasygrounds.com/store/product.php?id=WOTC5EPHBDELUXE) · [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/store/product.php?id=WOTC5ETCE)
- **Arcane Abeyance.** Boncuğu alacak PC’yi hedefle veya kendinde tutmak için hedefleri temizle. **Arcane Abeyance** kullanıp ardından desteklenen bir summon büyüsünü 4. seviye veya daha düşük slotla yap. Hazırlığı iptal etmek için özelliğe tekrar bas. Alıcı bir saat içinde **Release Arcane Abeyance** kullanır. İkinci slot harcanmaz. Kontrol ve konsantrasyon alıcıya geçer. Büyünün attack bonusu ve save DC’si Wizard’dan gelir. Boncuk kırılırsa ilgili efekti sil. [Explorer’s Guide to Wildemount](https://www.fantasygrounds.com/store/product.php?id=WOTC5EEGTW)
- **Eldritch Cannon.** Boyut ve Flamethrower, Force Ballista veya Protector seç. İlk kullanım ücretsiz, sonraki kullanımlar slot harcar. Seviye 15’ten itibaren iki cannon için ayrı ayrı oluşturma düğmesine basılabilir. **Fire** seçili hedeflere saldırı/save başlatır veya Protector ile yakındaki müttefiklere temp HP dağıtır. **DMG** hasar düğmesidir. Hareketi, elde taşımayı, koniyi, geri itmeyi, Detonation ve Fortified Position’ı masada yönet. [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/store/product.php?id=WOTC5ETCE)
- **Manifest Echo.** Fighter’ın tokeniyle 1 HP ve 14 + proficiency bonus AC’li bir Echo oluşturur. **Swap**, aynı haritada konumları değiştirir. **Origin**, Fighter’ın sıradaki silah saldırısının menzilini Echo’dan ölçer. 18. seviyede ikinci Echo eklenebilir. Hareket ve aksiyon bedellerini masada takip et. [Explorer’s Guide to Wildemount](https://www.fantasygrounds.com/store/product.php?id=WOTC5EEGTW)
- **Tentacle of the Deeps.** Long rest başına proficiency bonus kadar kullanılabilir. Bir dakika sürer. Haritaya koyduktan sonra menzildeki hedefi seçip Warlock’un Actions satırından **Attack** ve **DMG** kullan. İsabet hız düşüşü efektini ekler. Bonus action sırasında işaretçiyi elle taşı. [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/store/product.php?id=WOTC5ETCE)

Cannon, Echo, Tentacle ve Spirit Totem haritaya CT’den yerleştirilir ve bağımsız tur almaz. İki Cannon veya Echo açıkken ikincisini kullanmak için Shift’e basılı tut. Birini kaldırmak için önce onu hedefle.

### Beast Master, Drakewarden, Wildfire ve Homunculus

Belirtilen adla bir **Actions** satırı kullan. Sahibinin CT kaydı açık olmalı.

- **Ranger's Companion** doğrudan PHB 2014 seçim listesini açar. Yüklü NPC modüllerinden Medium veya daha küçük ve en fazla CR ¼ olan beast’ler gelir. Ranger’ın proficiency bonus’u kayda eklenir. Maksimum HP, kaynak kaydın HP’si ile Ranger seviyesinin dört katından büyük olanıdır. İlk bağ ve yeni beast ile sekiz saatlik bağ masada yönetilir. [Player’s Handbook (2014)](https://www.fantasygrounds.com/store/product.php?id=WOTC5EPHBDELUXE)
- **Primal Companion** doğrudan **Land / Sea / Sky** seçimini açar. Yüklüyse eşleşen NPC kaydı kullanılır. Üç temel stat bloğu modül olmadan da oluşabilir. HP, AC, saldırı ve save değerleri Ranger’a göre hesaplanır. Yeni çağrı long rest ile açılır. Ölen companion’ın slotla bir dakika içinde diriltilmesi masada çözülür. [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/store/product.php?id=WOTC5ETCE)
- **Drake Companion**, her çağrıda **Acid / Cold / Fire / Lightning / Poison** seçtirir. Kaynak **Drake Companion Template** kaydıdır. Essence bağışıklığı, hasarı ve token rengini belirler. Ranger 7 ve 15’te boyut, uçuş ve Bite güncellenir. Ranger 7’de drake aktifken aynı hasar türüne karşı direnç alır. Long rest’ten sonraki ilk çağrı ücretsizdir. Sonrakiler seçilen slotu harcar. Binek kuralları, Infused Strikes reaksiyon zamanı ve ayrı nefes özelliği masada yönetilir. [Fizban’s Treasury of Dragons](https://www.fantasygrounds.com/store/product.php?id=WOTC5EFTOD)
- **Summon Wildfire Spirit** veya **Wildfire Spirit**, yüklü **Wildfire Spirit** şablonundan bir saatlik summon oluşturur ve bir Wild Shape hakkı harcar. İlk harita yerleştirmesinde 10 ft. içinde Druid hariç dost, tarafsız ve düşman yaratıklar Dexterity save atar. Başarısız olanlar 2d6 fire hasarı alır. Token daha sonra taşındığında patlama tekrarlanmaz. İlk konumu ve Fiery Teleportation hareketini GM yönetir. [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/store/product.php?id=WOTC5ETCE)
- **Homunculus Servant**, yüklü **Homunculus Servant** şablonunu kullanır. HP, Force Strike ve proficiency değerleri Artificer’a göre hesaplanır. **Channel Magic** NPC’nin reaksiyonlarında yer alır. Infusion malzemesi ve belirli bir dokunma büyüsünün aktarılması masada yönetilir. [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/store/product.php?id=WOTC5ETCE)

## Süreler ve rest

- Süreli summon’ın üzerinde **Summoned Creature** efekti bulunur. Bu efekt bittiğinde veya kaldırıldığında summon CT’den ve bağlı NPC kaydından silinir. Süre FG turları ve rest komutlarıyla ilerler; gerçek zaman sayacı değildir.
- Sayaç initiative’i, reaksiyon cast’leri dahil, **cast başladığında CT’de aktif olan aktörden** alınır. Seçim penceresi açıkken tur değişse bile korunur. Spiritual Weapon tur sonunda bittiği için Initiative Adjust bu değerden **0,1** düşürülür: 13 → 12,9. Yeni cast’lerde uygulanır; mevcut sayaçların initiative’i korunur.
- Short rest **1 saat**, long rest **8 saat** düşürür. Toplu rest ve caster’ın kendi sayfasından yapılan rest desteklenir. Toplu rest aynı sayacı iki kez azaltmaz.
- **Conjure Elemental** ve **Conjure Fey** için caster’ın short/long rest’i önce konsantrasyonu bozar: yaratık CT’de hostile olarak kalır, Summoned Creature sayacı kaldırılır ve bağlı companion kaydı silinir. Toplu rest’in önce summon’a uğraması sonucu değiştirmez.
- Konsantrasyon bağlantısı caster’da kalır. Konsantrasyon kaybıyla hostile’a dönen yaratığın Summoned Creature efekti, **yaratık silinmeden** kaldırılır; kontrol DM’e geçer. Özel gecikmeli kaybolma durumları DM tarafından yönetilir.
- Kalıcı yaratıklar, familiar ve steed süre sayacı almaz. Gate kapanınca getirilen yaratık kalır. Animate Dead/Create Undead kontrol süresi, yaratığın ömründen ayrıdır. Druid Grove koruyucularında olağan 24 saat kullanılır; kalıcı grove ayrı yönetilir.
- `/reload`, mevcut summon sayfalarını kilitler ve Spiritual Weapon’ın eksik Incapacitated efektini tamamlar. Eski süre efekti bulunan summon’lara, kalan tur sayısı korunarak yeni sayaç eklenir.

[36 büyünün tam listesi ve kapsam](README.md#supported-spells). Kontrolü yenileme, konum, arazi, özel kontrol zarları ve Counterspell masada yönetilir. 2024 kural seti için ayrı otomasyon gerekir.

## Icons Preview

![Quick Summon’un 36 büyü ikonu](docs/assets/spell-icons-preview.png)

Chat ikonları 40 × 40 px, seçim penceresindekiler 96 × 96 px ve Spiritual Weapon harita token’ı 256 × 256 px’dir.

### Sınıf özelliği ikonları

Bu 19 sınıf aksiyonu, chat ve seçim penceresinde büyü ikonlarıyla aynı ölçülerde gösterilir.

|   |   |   |   |   |
| :---: | :---: | :---: | :---: | :---: |
| <img src="graphics/window_icons/animating_performance.png" alt="Animating Performance" width="64" /><br />Animating Performance | <img src="graphics/window_icons/steel_defender.png" alt="Steel Defender" width="64" /><br />Steel Defender | <img src="graphics/window_icons/ranger_s_companion.png" alt="Ranger’s Companion" width="64" /><br />Ranger’s Companion | <img src="graphics/window_icons/primal_companion.png" alt="Primal Companion" width="64" /><br />Primal Companion | <img src="graphics/window_icons/drake_companion.png" alt="Drake Companion" width="64" /><br />Drake Companion |
| <img src="graphics/window_icons/summon_wildfire_spirit.png" alt="Summon Wildfire Spirit" width="64" /><br />Summon Wildfire Spirit | <img src="graphics/window_icons/homunculus_servant.png" alt="Homunculus Servant" width="64" /><br />Homunculus Servant | <img src="graphics/window_icons/eldritch_cannon.png" alt="Eldritch Cannon" width="64" /><br />Eldritch Cannon | <img src="graphics/window_icons/manifest_echo.png" alt="Manifest Echo" width="64" /><br />Manifest Echo | <img src="graphics/window_icons/tentacle_of_the_deeps.png" alt="Tentacle of the Deeps" width="64" /><br />Tentacle of the Deeps |
| <img src="graphics/window_icons/spirit_totem.png" alt="Spirit Totem" width="64" /><br />Spirit Totem | <img src="graphics/window_icons/pact_of_the_chain.png" alt="Pact of the Chain" width="64" /><br />Pact of the Chain | <img src="graphics/window_icons/wild_companion.png" alt="Wild Companion" width="64" /><br />Wild Companion | <img src="graphics/window_icons/faithful_summons.png" alt="Faithful Summons" width="64" /><br />Faithful Summons | <img src="graphics/window_icons/undying_servitude.png" alt="Undying Servitude" width="64" /><br />Undying Servitude |
| <img src="graphics/window_icons/minions_of_chaos.png" alt="Minions of Chaos" width="64" /><br />Minions of Chaos | <img src="graphics/window_icons/limited_wish.png" alt="Limited Wish" width="64" /><br />Limited Wish | <img src="graphics/window_icons/arcane_abeyance.png" alt="Arcane Abeyance" width="64" /><br />Arcane Abeyance | <img src="graphics/window_icons/release_arcane_abeyance.png" alt="Release Arcane Abeyance" width="64" /><br />Release Arcane Abeyance |  |

### Pakette gelen NPC token ve portreleri

Bu görseller Quick Summon ile gelir. Eşleşen bir modül görseli varsa özelliğe göre o görsel kullanılabilir.

| Spiritual Weapon | Steel Defender | Eldritch Cannon | Tentacle of the Deeps | Wildfire Spirit |
| :---: | :---: | :---: | :---: | :---: |
| <img src="art/spiritual_weapon.png" alt="Spiritual Weapon" width="88" /> | <img src="art/steel_defender.png" alt="Steel Defender" width="88" /> | <img src="art/eldritch_cannon.png" alt="Eldritch Cannon" width="88" /> | <img src="art/tentacle_of_the_deeps.png" alt="Tentacle of the Deeps" width="88" /> | <img src="art/wildfire_spirit.png" alt="Wildfire Spirit" width="88" /> |

**Drake Companion**

| Acid | Cold | Fire | Lightning | Poison |
| :---: | :---: | :---: | :---: | :---: |
| <img src="art/drake_acid.png" alt="Acid" width="88" /> | <img src="art/drake_cold.png" alt="Cold" width="88" /> | <img src="art/drake_fire.png" alt="Fire" width="88" /> | <img src="art/drake_lightning.png" alt="Lightning" width="88" /> | <img src="art/drake_poison.png" alt="Poison" width="88" /> |

## Derleme ve katkı

`python build_release.py` komutu, kurulabilir eklentiyi, harita token’ını ve SHA-256 değerlerini `release/` klasörüne yazar.

Katkıda bulunmak için depoyu forklayıp değişikliklerini kendi fork’unda yap ve `main` dalına pull request aç. Sürümleri proje sahibi yayımlar.

[MIT lisansı](LICENSE).
