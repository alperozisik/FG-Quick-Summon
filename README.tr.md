# Quick Summon

<img src="art/branding/quick_summon.png" alt="Quick Summon" width="112" />

**Quick Summon**, Fantasy Grounds Unity’de **D&D 5E (2014)** ve **D&D 5.5E (2024)** için ücretsiz bir eklenti. Uygun NPC’yi aramak, değerlerini hesaplamak ve Combat Tracker’ı hazırlamak karmaşık bir çağırmada on dakikayı aşabilir. Quick Summon bu hazırlığı karakter kağıdından birkaç saniyede tamamlar. Gereken seçimler sırayla oyuncunun ve GM’in önüne gelir.

| 1 · Aksiyonu bul | 2 · Combat modunda kullan | 3 · Seçimleri yap | 4 · Hazır NPC’yi kullan | 5 · Ne zaman gideceğine karar ver |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/assets/flow-actions.png" alt="Actions sekmesinde summon aksiyonları" width="170" /> | <img src="docs/assets/flow-cast.png" alt="Use Power düğmesi" width="54" /> | <img src="docs/assets/flow-options.png" alt="GM seçim listesinde Invisible Stalker" width="170" /> | <img src="docs/assets/flow-tracker.png" alt="Combat Tracker’da çağrılan NPC" width="145" /> | <img src="docs/assets/flow-unsummon.png" alt="Unsummon düğmeleri" width="145" /> |
| Büyüyü veya sınıf özelliğini **Actions** altında aç. | **Use Power / Cast** düğmesine bas. | Oyuncu ve GM, büyü veya özelliğin kendilerine bıraktığı seçimleri yapar. | NPC, karaktere ve upcast dahil kullanılan büyü seviyesine göre hesaplanmış halde CT’ye eklenir. | Onay açıkken GM, **Unsummon** veya **Ignore** seçer. |

[Quick Summon’ı Forge’dan ücretsiz edin](https://forge.fantasygrounds.com/shop/items/3895/view) · [GitHub Releases](https://github.com/alperozisik/FG-Quick-Summon/releases) · [English](README.md) · [Değişiklik günlüğü](CHANGELOG.md)

## Playtest durumu

**v0.2.2 erken bir genel sürüm.** D&D 5E (2014)’te büyüyle summon etme akışları bu sürüm için yeterli canlı playtest gördü. Temel kaldırma akışları da test edildi. D&D 5.5E (2024) için otomatik testler çalıştırıldı ve ilk canlı playtest henüz yapılmadı. Sınıf özelliklerinde hem otomasyon hem de playtest sınırlı. Bu akışlarda bazı adımlar masada yönetiliyor ve erken hatalar veya anlaşılması zor etkileşimler olabilir.

Çalışan ve sorun çıkaran senaryoları Fantasy Grounds forumundaki Quick Summon başlığında paylaşabilirsin. Eklenti ve FG sürümlerini, kural sürümünü, büyüyü veya özelliği ve kaynağını belirt. Sorun bildiriyorsan GM veya oyuncu tarafında ne yaptığını, ne beklediğini ve ne olduğunu da yaz. [Quick Summon forum başlığı](https://www.fantasygrounds.com/forums/showthread.php?88748)

## Kurulum

### Fantasy Grounds Forge

**Forge’da yayında.** Forge şu anda v0.2.1’i kuruyor. On harita tokenını da içeren v0.2.2 için aşağıdaki [GitHub kurulumunu](#githubdan-elle-kurulum) kullan.

1. Ücretsiz eklentiyi, Fantasy Grounds başlatıcısında kullandığın hesabına ekle. [Forge’da Quick Summon](https://forge.fantasygrounds.com/shop/items/3895/view)
2. Fantasy Grounds başlatıcısında **Update** çalıştır ve eklentiyi kur. [Fantasy Grounds başlatıcı kılavuzu](https://fantasygroundsunity.atlassian.net/wiki/spaces/FGCP/pages/4065984513/Fantasy%2BGrounds%2BVTT%2BLauncher#The-Account-Menu)
3. 5E kampanyanın **Extensions** listesinde **Quick Summon**’ı etkinleştir.

### GitHub’dan elle kurulum

v0.2.2 için `QuickSummon.zip` dosyasını indir ve doğrudan Fantasy Grounds veri klasörüne aç. ZIP, `QuickSummon.ext` dosyasını `extensions/`, `QuickSummonTokens.mod` dosyasını `modules/` klasörüne yerleştirir. Ardından kampanyanda **Quick Summon**’ı etkinleştir. [v0.2.2’yi indir](https://github.com/alperozisik/FG-Quick-Summon/releases/tag/v0.2.2)

Kampanyanın **Game Version** ayarını seç ve kullanacağın NPC kaynak modüllerini GM tarafında yükle. Yüklemede chat’te Quick Summon ikonu ve kurulu sürüm görünür.

### İsteğe bağlı harita tokenı değişiklikleri

v0.2.2 kurulum ZIP’i on varsayılan harita tokenını da içerir. Fantasy Grounds, **Quick Summon Tokens** modülündeki görselleri otomatik olarak kullanıma sunar.

Bir tokenı değiştirmek için PNG dosyanı **GM’in Fantasy Grounds veri klasöründeki** `tokens/QuickSummon/` klasörüne koy. Gerekirse klasörü oluştur ve tablodaki dosya adını büyük ve küçük harfleriyle aynen kullan. Quick Summon her yeni çağırmada yalnızca o çağrıya ait dosyaya bakar. Fantasy Grounds görseli token olarak tanırsa onu kullanır. Aksi halde paketteki varsayılan token kullanılır. Önceki sürümlerde aynı klasöre kurduğun PNG’ler de otomatik olarak öncelik kazanır.

| Çağrılan varlık veya seçilen form | `tokens/QuickSummon/` içindeki tam dosya adı |
| --- | --- |
| Spiritual Weapon | `Spiritual_Weapon.png` |
| Steel Defender | `Steel_Defender.png` |
| Eldritch Cannon | `Eldritch_Cannon.png` |
| Tentacle of the Deeps | `Tentacle_of_the_Deeps.png` |
| Wildfire Spirit | `Wildfire_Spirit.png` |
| Drake Companion · Acid | `Drake_Acid.png` |
| Drake Companion · Cold | `Drake_Cold.png` |
| Drake Companion · Fire | `Drake_Fire.png` |
| Drake Companion · Lightning | `Drake_Lightning.png` |
| Drake Companion · Poison | `Drake_Poison.png` |

## Kampanya ayarları

GM, kampanya genelindeki ayarları **Options → Quick Summon** altında yönetir.

| Ayar | Seçenekler | Etkisi |
| --- | --- | --- |
| Auto Assign Summoned NPC | **On** (varsayılan), Off | On, uygun dost summon’ı caster’ı kontrol eden oyuncuya atar ve kilitli NPC sayfasını açar. Pets kuruluysa uygun summon orada da görünür. Off olduğunda GM atama ve paylaşımı elle yapar. |
| Warn before auto unsummon | **Yes** (varsayılan), No | Yes, Quick Summon’un otomatik kaldırma işlemleri için GM’e onay sorar. No olduğunda kaldırma hemen yapılır. |
| Short Rest Duration | 5 minutes, **1 hour** (varsayılan), 8 hours, Not managed | Short rest için yönetilen summon sayaçlarına ve bağlı konsantrasyona uygulanacak süre. |
| Long Rest Duration | 1 hour, **8 hours** (varsayılan), 7 days, Not managed | Long rest için yönetilen summon sayaçlarına ve bağlı konsantrasyona uygulanacak süre. |

**Not managed**, o dinlenme türü için geçen süreyi uygulamaz. Özellik kullanımlarının yenilenmesi ve 5.5E (2024) sürümünde Wild Companion’ın caster long rest yaptığında bitmesi gibi doğrudan rest kuralları uygulanır. **Show Templates** ve **Do not expend a spell slot** her çağırmada ayrı seçilir ve başlangıçta kapalıdır.

## Uyumlu eklentiler

Quick Summon tek başına çalışır. Bu entegrasyonlar ilgili CT, sahiplik veya efekt akışını kullanan bütün aksiyonlarda devreye girer.

| Eklenti | Ne yapar? |
| --- | --- |
| [Initiative Nanny](https://forge.fantasygrounds.com/shop/items/2089/view) | Quick Summon’ın bağladığı initiative sırasını uygular. `AFTERTURN` sahibin hemen ardından oynatır. `SHARETURN` ortak tur kullanan companion’ları bağlar. |
| [Pets](https://forge.fantasygrounds.com/shop/items/1960/view) | Otomatik atama açıkken yeni dost summon ve companion’ı sahibinin Pets listesine CT’ye bağlı kayıt olarak ekler. CT’den kaldırılınca kayıt da gider. Düşmana dönen yaratık listeden çıkar ve DM kontrolünde kalır. Geri alma, erişilebilir bağlantıyı geri kurabilir. |
| [Polymorphism](https://forge.fantasygrounds.com/shop/items/156/view) | Wild Shape sırasında CT kaydı değişse bile summon’ı aynı konsantrasyon kullanımına bağlı tutar. |
| [5e Undo Last Damage/Heal](https://forge.fantasygrounds.com/shop/items/719/view) | Mevcut formdaki hasar geri alınırken Wild Shape efektini korur. |

## Çağırma akışı

- **Actions → Cast** düğmesine bas. Eklenti büyü adını ve varsa kayıtlı taban seviyesini eşleştirir.
- Slot seçimi açılırsa en düşük kullanılabilir slot seçili gelir. Dolu ve tükenmiş slotlar arasındaki fark düğmelerde görünür. Upcast notu hangi seviyenin ek fayda sağladığını belirtir. **Do not expend a spell slot** kutusunu işaretlersen üst seviye dahil büyü seviyesini seçip slot harcamadan çağırabilirsin.
- Oyuncunun seçtiği form veya CR/adet kombinasyonundan sonra, büyü gerektiriyorsa GM uygun yaratığı seçer. Tek geçerli sonuç varsa akış otomatik ilerleyebilir.
- GM adayın adının solundaki bağlantıyla kaynak NPC sayfasını açabilir. Oyuncunun listesinde ad, tür ve CR görünür. Kataloğa GM’e açık modüller de girer ve bu modüllerdeki aday adları oyuncuya görünebilir.
- **Refresh**, modülleri ve slot durumunu yeniden okur. Penceredeki aday seçimleri sıfırlanır. **Select randomly**, en az iki geçerli aday arasından seçim yapar. **Animate Objects** için mümkün olan en yüksek boyut bütçesini doldurur.
- **Confirm** ile yaratıklar CT’ye eklenir ve büyü seviyesi ve slot harcanıp harcanmadığı chat’te bildirilir. Uygunsa konsantrasyon veya süre efekti eklenir. GM token’ı CT’den haritaya sürükler.
- **Cancel** veya pencereyi kapatma, bekleyen çağırmayı iptal eder. Counterspell’i masanın normal akışında yönet.

**Conjure Elemental**, DM listesini oyuncunun seçtiği Air/Earth/Fire/Water elementine ve slotun CR sınırına göre filtreler. Element etiketi, adında element geçen kayıtlar ve D&D 5E (2014)’teki bilinen elemental aileleri desteklenir. Elementi belirlenemeyen özel kayıtlar gösterilmez; bunlara `Elemental (air)` gibi bir type etiketi verilebilir. Conjure Minor Elementals bundan etkilenmez.

**Show Templates**, adı **(Template)** içeren uygun NPC kayıtlarını gösterir. Her summon için başlangıçta kapalıdır. Rastgele seçim yalnızca görünen seçenekleri kullanır.

### Oyun içi örnek · Conjure Elemental · 5E (2014)

**1. Oyuncu büyü seviyesini ve elementi seçer.** **Combat** modunda Conjure Elemental satırından **Cast** düğmesine bas. Bu örnekte oyuncu **Air** ve **6th level** seçiyor, **Do not expend a spell slot** kutusunu işaretliyor. **Confirm** ile yaratık seçimi GM’e geçiyor.

![Oyuncunun Conjure Elemental penceresinde Air ve 6. seviye seçili](docs/assets/conjure-elemental-player.png)

**2. GM yaratığı seçer.** Yüklü modüllerdeki uygun air elemental kayıtları listelenir. 6. seviyede CR üst sınırı 6’dır. GM **Invisible Stalker** seçip onaylar.

![GM penceresinde uygun air elemental kayıtları ve seçili Invisible Stalker](docs/assets/conjure-elemental-gm.png)

**3. Summon oyuna girer.** Quick Summon yaratığı CT’ye ekler, konsantrasyonu caster’a bağlar ve slot seçimini chat’te bildirir. GM token’ı haritaya yerleştirebilir.

![Combat Tracker’da Mira ve Invisible Stalker](docs/assets/conjure-elemental-tracker.png)

## Combat Tracker

- Otomatik atama, CT’ye bağlı NPC sayfasını oyuncuyla paylaşır ve oyuncunun ekranında kilitli açar. [Kampanya ayarları](#kampanya-ayarları).
- Caster’ın initiative’i varsa büyünün kuralına göre bireysel zar, grup zarı veya caster’ın initiative değeri kullanılır.
- **Find Familiar** ile gelen kayda `Familiar` efekti eklenir.
- **Spiritual Weapon**, `SHARETURN` ile caster’ın turunu paylaşır. **Spiritual Weapon Strike** bonus action’ı NPC sayfası ve CT’de saldırı ve force hasarı atışları sunar. Üzerinde `Incapacitated` ve `NOREACTION` bulunur. `Incapacitated`, FG’nin silahı yakındaki bir düşman sayıp bitişiğindeki düşmanın ranged attack zarına dezavantaj vermesini önler. Slot 2 ve 3 mesajları aynı temel 1d8 hasarı gösterir; slot 4, 6 ve 8’de birer d8 eklenir.
- Ölçeklenen ruhlar AC, HP, caster spell attack, save DC ve proficiency değerlerini kullanır. Yüklü modüldeki stat bloğunun metin yapısı, aksiyon metninin ne kadarının otomatik ölçeklenebildiğini belirler.

## Unsummon ve geri alma

![Çağrılan yaratığı, caster’ı ve Unsummon ile Ignore düğmelerini gösteren GM onay penceresi](docs/assets/confirm-unsummon.png)

- Onay penceresinde GM yaratığı, caster’ı ve kaldırma nedenini görür. Görsel sırası portre, 2D token ve FG harf token’ıdır. Grupta birden fazla yaratık varsa oklarla gezilir. **Unsummon** grubu kaldırır. **Ignore** grubu tutar ve silinen konsantrasyonla bağlı sayacı kalan tur, initiative, kaynak ve hedefleriyle geri getirir. Yeni konsantrasyon varsa pencere etkilenecek efekti adlandırır ve **Restore** onayını bekler.
- Geri alma için [Chat komutları](#chat-komutları) bölümüne bak. Elle silinen CT kayıtları kapsam dışıdır. Süresi bitmiş konsantrasyon ve summon sayaçları atlanır.

## Chat komutları

| Ad | Komut | Yetki | Ne yapar? |
| --- | --- | --- | --- |
| Undo Unsummon | `/undounsummon` | GM | Quick Summon’ın son kaldırma işlemindeki bütün yaratıkları HP, condition, initiative ve erişilebilir harita ve companion bağlantılarıyla geri getirir. Geri alma belleği açık GM oturumuna aittir. |

## Actions satırından büyüyü bitirme

Başarılı çağırmanın ardından, konsantrasyon sürerken büyü satırında **End concentration** görünür. Büyünün kendi bitiş kuralları uygulanır. Find Familiar, Find Steed, Find Greater Steed ve Phantom Steed için **Dismiss summon** görünür. Familiar’ı geçici olarak cep boyutuna alma işlemini masada yönet.

## D&D 5E (2014) alt sınıf özellikleri

Aşağıdaki kaynak bağlantıları [Fantasy Grounds Online Library](https://www.fantasygrounds.com/library/) içindeki kitapları ve ilgili kuralları açar.

- **Wizard · Focused Conjuration (10).** Konsantrasyondaki büyünün Conjuration olduğu belirlenirse hasardan kaynaklanan otomatik konsantrasyon zarı atlanır. Eklenti kendi efektlerinde okulu saklar. Diğer büyüler için efekti karakterin Actions kaydıyla eşleştirir. Okulu belirlenemeyen veya karışık efektlerde normal zar atılır. 0 HP, incapacitated, isteyerek sonlandırma ve yeni konsantrasyon normal kurallara tabidir.
- **Wizard · Durable Summons (14).** Conjuration büyüsüyle çağrılan her yaratık CT’ye 30 geçici HP ile eklenir.
- **Wizard · Undead Thralls (6).** Animate Dead bir ek yaratık seçimine izin verir. Animate Dead, Create Undead ve Danse Macabre ile yaratılan undead’ler Wizard seviyesi kadar maksimum HP ve silah hasarına caster’ın proficiency bonusunu alır. Animate Dead’in spellbook kaydı karakter sayfasından yönetilir.
- **Creation Bard · Animating Performance (6).** Actions’ta **Animating Performance** kullanıldığında Dancing Item eklenir. HP, Bard seviyesinden hesaplanır. Slam, Bard’ın büyü saldırısı ve proficiency değerlerini kullanır. Bard’ın ardından oynar ve süre sayacı bir saattir. Yeni item eskisinin yerini alır. Kullanım hakkını ve tekrar kullanımda harcanan slotu karakter sayfasında takip et.
- **Battle Smith Artificer · Steel Defender (3).** Actions’ta **Steel Defender** kullanıldığında Artificer seviyesi, Intelligence ve proficiency değerlerine göre hesaplanan NPC eklenir. Rend ve Repair için FG zarları vardır. Deflect Attack’ı tetikleyen saldırıda masada uygula. Artificer’ın ardından oynar. Yeni Defender eskisinin yerini alır. İnşa, canlandırma ve Repair’in günlük kullanımları masada takip edilir. Paketteki Steel Defender harita tokenı veya isteğe bağlı olarak eklediğin görsel kullanılır. [Tasha’s Cauldron of Everything · Steel Defender](https://www.fantasygrounds.com/library/dnd5e/dd-tashas-cauldron-of-everything/chapter-1-character-options#steel-defender)

### Diğer sınıf aksiyonları

Özelliğin adıyla bir **Actions** satırı açıp Cast veya kullanım düğmesine bas. Seviyeler ilgili sınıfa aittir. Karakterin alt sınıfı veya özelliği sayfasında yer almalı. İlgili aktörleri önce CT’ye ekle.

- **Shepherd Druid.** *Mighty Summoner* büyüyle çağrılan veya yaratılan beast/fey’e yazılı Hit Die başına +2 maksimum HP verir ve tanınan doğal saldırı hasarını büyülü işaretler. Hit Dice yazmıyorsa HP eklenmez. **Spirit Totem** işaretçisini haritaya koy. *Guardian Spirit*, uygun summon turunu toteme 30 ft. içinde bitirince iyileştirir. Diğer Bear/Hawk/Unicorn etkilerini masada uygula. **Faithful Summons**, 0 HP’de veya istemsiz incapacitated durumunda seçtiğin dört CR 2 veya altı beast’i bir saatliğine çağırır. Slot veya konsantrasyon kullanmaz. Long rest başına bir kez kullanılabilir ve erken sonlandırılabilir. [Xanathar’s Guide to Everything](https://www.fantasygrounds.com/library/dnd5e/dd-xanathars-guide-to-everything/)
- **Wild Companion.** **Wild Shape** satırında bir hakkın varken **Wild Companion** kullan. Başarılı çağrıda bir Wild Shape hakkı harcanır. Çağrılan fey familiar, Druid seviyesinin yarısı kadar saat kalır. [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/library/dnd5e/dd-tashas-cauldron-of-everything/)
- **Pact of the Chain.** **Find Familiar** veya **Pact of the Chain** kullan. Yüklü kaynaklardaki Imp, Pseudodragon, Quasit ve Sprite seçenekleri açılır. *Investment of the Chain Master* hız seçtirir, Warlock’un spell save DC’sini ve büyülü silah hasarını uygular. Komutları ve hasar direnci reaksiyonunu masada uygula. *Voice of the Chain Master* için **Find Familiar** satırındaki **Familiar** düğmesi haritayı açar ve token’i seçer. Görüş FG’nin token izinlerine bağlıdır. [Player’s Handbook (2014)](https://www.fantasygrounds.com/library/dnd5e/dd-players-handbook-legacy/) · [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/library/dnd5e/dd-tashas-cauldron-of-everything/)
- **Undying Servitude, Minions of Chaos.** İlki *Animate Dead*’i taban seviyesinde slotsuz kullanır. İkincisi *Conjure Elemental* için Pact Magic slotu harcar. Her ikisi long rest’te yenilenir. [Player’s Handbook (2014)](https://www.fantasygrounds.com/library/dnd5e/dd-players-handbook-legacy/) · [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/library/dnd5e/dd-tashas-cauldron-of-everything/)
- **Eldritch Cannon.** Boyut ve Flamethrower, Force Ballista veya Protector seç. İlk kullanım ücretsiz, sonraki kullanımlar slot harcar. Seviye 15’ten itibaren iki cannon için ayrı ayrı oluşturma düğmesine basılabilir. **Fire** seçili hedeflere saldırı/save başlatır veya Protector ile yakındaki müttefiklere temp HP dağıtır. **DMG** hasar düğmesidir. Hareketi, elde taşımayı, koniyi, geri itmeyi, Detonation ve Fortified Position’ı masada yönet. [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/library/dnd5e/dd-tashas-cauldron-of-everything/)
- **Manifest Echo.** Fighter’ın tokeniyle 1 HP ve 14 + proficiency bonus AC’li bir Echo oluşturur. **Swap**, aynı haritada konumları değiştirir. **Origin**, Fighter’ın sıradaki silah saldırısının menzilini Echo’dan ölçer. 18. seviyede ikinci Echo eklenebilir. Hareket ve aksiyon bedellerini masada takip et. [Explorer’s Guide to Wildemount](https://www.fantasygrounds.com/library/dnd5e/dd-explorers-guide-to-wildemount/)
- **Tentacle of the Deeps.** Long rest başına proficiency bonus kadar kullanılabilir. Bir dakika sürer. Haritaya koyduktan sonra menzildeki hedefi seçip Warlock’un Actions satırından **Attack** ve **DMG** kullan. İsabet hız düşüşü efektini ekler. Bonus action sırasında işaretçiyi elle taşı. [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/library/dnd5e/dd-tashas-cauldron-of-everything/)

Cannon, Echo, Tentacle ve Spirit Totem haritaya CT’den yerleştirilir ve bağımsız tur almaz. İki Cannon veya Echo açıkken ikincisini kullanmak için Shift’e basılı tut. Birini kaldırmak için önce onu hedefle.

### Beast Master, Drakewarden, Wildfire ve Homunculus

Belirtilen adla bir **Actions** satırı kullan. Sahibinin CT kaydı açık olmalı.

- **Ranger's Companion** doğrudan 5E (2014) Player’s Handbook seçim listesini açar. Yüklü NPC modüllerinden Medium veya daha küçük ve en fazla CR ¼ olan beast’ler gelir. Ranger’ın proficiency bonus’u kayda eklenir. Maksimum HP, kaynak kaydın HP’si ile Ranger seviyesinin dört katından büyük olanıdır. İlk bağ ve yeni beast ile sekiz saatlik bağ masada yönetilir. [Player’s Handbook (2014)](https://www.fantasygrounds.com/library/dnd5e/dd-players-handbook-legacy/)
- **Primal Companion** doğrudan **Land / Sea / Sky** seçimini açar. Yüklüyse eşleşen NPC kaydı kullanılır. Üç temel stat bloğu modül olmadan da oluşabilir. HP, AC, saldırı ve save değerleri Ranger’a göre hesaplanır. Yeni çağrı long rest ile açılır. Ölen companion’ın slotla bir dakika içinde diriltilmesi masada çözülür. [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/library/dnd5e/dd-tashas-cauldron-of-everything/)
- **Drake Companion**, her çağrıda **Acid / Cold / Fire / Lightning / Poison** seçtirir. Kaynak **Drake Companion Template** kaydıdır. Essence bağışıklığı, hasarı ve token rengini belirler. Ranger 7 ve 15’te boyut, uçuş ve Bite güncellenir. Ranger 7’de drake aktifken aynı hasar türüne karşı direnç alır. Long rest’ten sonraki ilk çağrı ücretsizdir. Sonrakiler seçilen slotu harcar. Binek kuralları, Infused Strikes reaksiyon zamanı ve ayrı nefes özelliği masada yönetilir. [Fizban’s Treasury of Dragons](https://www.fantasygrounds.com/library/dnd5e/dd-fizbans-treasury-of-dragons/)
- **Summon Wildfire Spirit** veya **Wildfire Spirit**, yüklü şablondan bir saatlik summon oluşturur ve bir Wild Shape hakkı harcar. İlk yerleştirmede 10 ft. içindeki etkilenecek yaratıkları hedefle. NPC sayfasındaki veya CT aksiyonlarındaki **Summoning Burst** ile Druid’in spell save DC’sine karşı Dexterity save aç ve başarısız olanlara 2d6 fire damage uygula. İlk konumu ve Fiery Teleportation hareketini GM yönetir. [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/library/dnd5e/dd-tashas-cauldron-of-everything/)
- **Homunculus Servant**, yüklü **Homunculus Servant** şablonunu kullanır. HP, Force Strike ve proficiency değerleri Artificer’a göre hesaplanır. **Channel Magic** NPC’nin reaksiyonlarında yer alır. Infusion malzemesi ve belirli bir dokunma büyüsünün aktarılması masada yönetilir. [Tasha’s Cauldron of Everything](https://www.fantasygrounds.com/library/dnd5e/dd-tashas-cauldron-of-everything/)

## Süreler ve rest

- Süreli summon’ın üzerinde **Summoned Creature** efekti bulunur. Bu efekt bittiğinde veya kaldırıldığında summon CT’den ve bağlı NPC kaydından silinir. Süre FG turları ve rest komutlarıyla ilerler; gerçek zaman sayacı değildir.
- Sayaç initiative’i, reaksiyon cast’leri dahil, **cast başladığında CT’de aktif olan aktörden** alınır. Seçim penceresi açıkken tur değişse bile korunur. Spiritual Weapon tur sonunda bittiği için Initiative Adjust bu değerden **0,1** düşürülür: 13 → 12,9. Yeni cast’lerde uygulanır; mevcut sayaçların initiative’i korunur.
- [Dinlenme ayarları](#kampanya-ayarları), toplu ve bireysel dinlenmeye uygulanır. Oyuncu kendi karakter kağıdından da dinlenme başlatabilir. Toplu dinlenme her sayaçtan seçilen süreyi bir kez düşürür.
- **Conjure Elemental** ve **Conjure Fey** için caster yönetilen bir short veya long rest aldığında önce konsantrasyon bozulur. Yaratık CT’de hostile olarak kalır, Summoned Creature sayacı kaldırılır ve bağlı companion kaydı silinir. Toplu rest’in önce summon’a uğraması sonucu değiştirmez.
- Konsantrasyon bağlantısı caster’da kalır. Konsantrasyon kaybıyla hostile’a dönen yaratığın Summoned Creature efekti, **yaratık silinmeden** kaldırılır; kontrol DM’e geçer. Özel gecikmeli kaybolma durumları DM tarafından yönetilir.
- Kalıcı yaratıklar, familiar ve steed süre sayacı almaz. Gate kapanınca getirilen yaratık kalır. Animate Dead/Create Undead kontrol süresi, yaratığın ömründen ayrıdır. Druid Grove koruyucularında olağan 24 saat kullanılır; kalıcı grove ayrı yönetilir.
- Kampanya açılırken mevcut summon sayfaları kilitlenir ve Spiritual Weapon’ın eksik Incapacitated efekti tamamlanır. Eski süre efekti bulunan summon’lara, kalan tur sayısı korunarak yeni sayaç eklenir.

[5E (2014) büyü listesi ve kapsamı](README.md#dd-5e-2014-spells). Kontrolü yenileme, konum, arazi, özel kontrol zarları ve Counterspell masada yönetilir.

## D&D 5.5E (2024)

Quick Summon aksiyonun veya kaynak kaydının sürümünü kullanır. Kaynak belirtilmemişse kampanyanın **Game Version** ayarını esas alır. 5E (2014) ek kitapları 5.5E (2024) kampanyasında kendi profilleriyle kullanılabilir. Aynı isim iki baskıda varsa 5.5E (2024) akışı güncel NPC kaydını tercih eder. Katalogdan seçilen NPC’ler için ilgili modülü yükle. Yerleşik şablonlar, eşleşen bir modülde resim varsa onu kullanır. [Fantasy Grounds D&D Library](https://www.fantasygrounds.com/library/dnd5e/)

| 5.5E (2024) akışı | Quick Summon’un hazırladığı |
| --- | --- |
| Summon Aberration, Beast, Celestial, Construct, Dragon, Elemental, Fey, Fiend ve Undead | Form, slot, saldırı bonusu, save DC, ölçeklenen AC ve HP, aksiyonlar ve konsantrasyon. Summon Dragon’da nefes hasarı ve caster direnci ayrı seçilir. |
| Giant Insect, Summon Dinosaur ve Summon Plant | Form ve slota göre NPC değerleri, hareket ve aksiyonlar. |
| Find Familiar, Find Steed ve Battle Familiar | CR 0 Beast seçenekleri ve sınıfa özel familiar’lar, üç Otherworldly Steed türü ve üç Battle Familiar formu. Battle Familiar mevcut familiar’ı dönüştürecekse o işlem masada yönetilir. |
| Animate Dead, Create Undead, Animate Objects, Planar Ally, Gate ve Phantom Steed | Sürüme uygun NPC seçimi. Animate Objects, caster modifier’ına göre boyut bütçesi hesaplar. Upcast Slam hasarını artırır. Gate, adı belirtilmiş yaratık kullanımı içindir. |
| Spiritual Weapon | Caster ile aynı turda kullanılan token, konsantrasyon ve 2. seviyenin üzerindeki her slot için +1d8. |
| Homunculus Servant | Eberron büyüsü slotla ölçeklenir ve ritüel yapılabilir. Tasha infusion’ı kendi profilini kullanır. |

- **PHB sınıf seçenekleri.** Wild Companion için Wild Shape veya slot seçilir. Familiar, caster long rest yaptığında gider. Pact of the Chain yeni familiar seçeneklerini açar. Primal Companion’da Wisdom, AC ve hasarı belirler. Faithful Steed, Fey Reinforcements, Dragon Companion, Phantasmal Creatures ve Create Thrall kullandıkları kaynağı, ek HP’yi, büyü okulunu ve süreyi gerektiğinde ayarlar.
- **Arcana Unleashed.** Focused Conjuration, hasardan kaynaklanan konsantrasyon zarını engeller. Durable Summons geçici HP ve direnç ekler. Splintered Summons ortak konsantrasyonla iki yarım HP’li summon oluşturur. Slotla yeniden kullanım masada takip edilir. Necromancer için Undead Familiar seçenekleri, Undead Thralls cast seçenekleri ve oluşturulan undead’in HP hesabı uygulanır. Spellbook ve duruma bağlı hasar etkileri masada yönetilir. Familiar feat’leri ek direnç ve ücretsiz cast seçenekleri getirir.
- **Eberron.** Steel Defender’ın AC, HP, Rend ve Repair hesabı ve tur sırası güncel kuralları kullanır. 5.5E (2024) sürümünde Eldritch Cannon’ın Protector seçeneği, caster’ın seçtiği hedeflere geçici HP verir. İnşa, canlandırma, tamir ve patlatma kararları masada yönetilir.
- **Ravenloft.** Beasts of Ill Omen, 3 Sorcery Point ve isteğe bağlı konsantrasyonsuz kısa süreyle Summon Beast yapar. Takip için Actions altında kullanımı sayılan **Sorcery Points** veya **Font of Magic** gerekir. NPC, yakındaki düşmanlara uygulanan save kuralını gösterir.

5.5E (2024) sürümünde **Conjure Animals, Conjure Celestial, Conjure Elemental, Conjure Fey, Conjure Minor Elementals ve Conjure Woodland Beings** büyü efektleri için FG’nin normal cast akışını kullanır. Simulacrum, Finger of Death ve Negative Energy Flood Quick Summon kapsamı dışındadır.

## Icons Preview

Chat ikonları 40 × 40 px, seçim penceresi ikonları 96 × 96 px.

### Spells

| | | | | | |
| :---: | :---: | :---: | :---: | :---: | :---: |
| <img src="graphics/window_icons/animate_dead.png" alt="Animate Dead" width="64" /><br />Animate Dead | <img src="graphics/window_icons/animate_objects.png" alt="Animate Objects" width="64" /><br />Animate Objects | <img src="graphics/window_icons/conjure_animals.png" alt="Conjure Animals" width="64" /><br />Conjure Animals | <img src="graphics/window_icons/conjure_celestial.png" alt="Conjure Celestial" width="64" /><br />Conjure Celestial | <img src="graphics/window_icons/conjure_elemental.png" alt="Conjure Elemental" width="64" /><br />Conjure Elemental | <img src="graphics/window_icons/conjure_fey.png" alt="Conjure Fey" width="64" /><br />Conjure Fey |
| <img src="graphics/window_icons/conjure_minor_elementals.png" alt="Conjure Minor Elementals" width="64" /><br />Conjure Minor Elementals | <img src="graphics/window_icons/conjure_woodland_beings.png" alt="Conjure Woodland Beings" width="64" /><br />Conjure Woodland Beings | <img src="graphics/window_icons/create_homunculus.png" alt="Create Homunculus" width="64" /><br />Create Homunculus | <img src="graphics/window_icons/create_magen.png" alt="Create Magen" width="64" /><br />Create Magen | <img src="graphics/window_icons/create_undead.png" alt="Create Undead" width="64" /><br />Create Undead | <img src="graphics/window_icons/danse_macabre.png" alt="Danse Macabre" width="64" /><br />Danse Macabre |
| <img src="graphics/window_icons/druid_grove.png" alt="Druid Grove" width="64" /><br />Druid Grove | <img src="graphics/window_icons/find_familiar.png" alt="Find Familiar" width="64" /><br />Find Familiar | <img src="graphics/window_icons/find_greater_steed.png" alt="Find Greater Steed" width="64" /><br />Find Greater Steed | <img src="graphics/window_icons/find_steed.png" alt="Find Steed" width="64" /><br />Find Steed | <img src="graphics/window_icons/flock_of_familiars.png" alt="Flock of Familiars" width="64" /><br />Flock of Familiars | <img src="graphics/window_icons/gate.png" alt="Gate" width="64" /><br />Gate |
| <img src="graphics/window_icons/infernal_calling.png" alt="Infernal Calling" width="64" /><br />Infernal Calling | <img src="graphics/window_icons/phantom_steed.png" alt="Phantom Steed" width="64" /><br />Phantom Steed | <img src="graphics/window_icons/planar_ally.png" alt="Planar Ally" width="64" /><br />Planar Ally | <img src="graphics/window_icons/spirit_of_death.png" alt="Spirit of Death" width="64" /><br />Spirit of Death | <img src="graphics/window_icons/spiritual_weapon.png" alt="Spiritual Weapon" width="64" /><br />Spiritual Weapon | <img src="graphics/window_icons/summon_aberration.png" alt="Summon Aberration" width="64" /><br />Summon Aberration |
| <img src="graphics/window_icons/summon_beast.png" alt="Summon Beast" width="64" /><br />Summon Beast | <img src="graphics/window_icons/summon_celestial.png" alt="Summon Celestial" width="64" /><br />Summon Celestial | <img src="graphics/window_icons/summon_construct.png" alt="Summon Construct" width="64" /><br />Summon Construct | <img src="graphics/window_icons/summon_draconic_spirit.png" alt="Summon Draconic Spirit" width="64" /><br />Summon Draconic Spirit | <img src="graphics/window_icons/summon_elemental.png" alt="Summon Elemental" width="64" /><br />Summon Elemental | <img src="graphics/window_icons/summon_fey.png" alt="Summon Fey" width="64" /><br />Summon Fey |
| <img src="graphics/window_icons/summon_fiend.png" alt="Summon Fiend" width="64" /><br />Summon Fiend | <img src="graphics/window_icons/summon_greater_demon.png" alt="Summon Greater Demon" width="64" /><br />Summon Greater Demon | <img src="graphics/window_icons/summon_lesser_demons.png" alt="Summon Lesser Demons" width="64" /><br />Summon Lesser Demons | <img src="graphics/window_icons/summon_shadowspawn.png" alt="Summon Shadowspawn" width="64" /><br />Summon Shadowspawn | <img src="graphics/window_icons/summon_undead.png" alt="Summon Undead" width="64" /><br />Summon Undead | <img src="graphics/window_icons/tiny_servant.png" alt="Tiny Servant" width="64" /><br />Tiny Servant |

### Class Features

| | | | | | |
| :---: | :---: | :---: | :---: | :---: | :---: |
| <img src="graphics/window_icons/animating_performance.png" alt="Animating Performance" width="64" /><br />Animating Performance | <img src="graphics/window_icons/steel_defender.png" alt="Steel Defender" width="64" /><br />Steel Defender | <img src="graphics/window_icons/ranger_s_companion.png" alt="Ranger’s Companion" width="64" /><br />Ranger’s Companion | <img src="graphics/window_icons/primal_companion.png" alt="Primal Companion" width="64" /><br />Primal Companion | <img src="graphics/window_icons/drake_companion.png" alt="Drake Companion" width="64" /><br />Drake Companion | <img src="graphics/window_icons/summon_wildfire_spirit.png" alt="Summon Wildfire Spirit" width="64" /><br />Summon Wildfire Spirit |
| <img src="graphics/window_icons/homunculus_servant.png" alt="Homunculus Servant" width="64" /><br />Homunculus Servant | <img src="graphics/window_icons/eldritch_cannon.png" alt="Eldritch Cannon" width="64" /><br />Eldritch Cannon | <img src="graphics/window_icons/manifest_echo.png" alt="Manifest Echo" width="64" /><br />Manifest Echo | <img src="graphics/window_icons/tentacle_of_the_deeps.png" alt="Tentacle of the Deeps" width="64" /><br />Tentacle of the Deeps | <img src="graphics/window_icons/spirit_totem.png" alt="Spirit Totem" width="64" /><br />Spirit Totem | <img src="graphics/window_icons/pact_of_the_chain.png" alt="Pact of the Chain" width="64" /><br />Pact of the Chain |
| <img src="graphics/window_icons/wild_companion.png" alt="Wild Companion" width="64" /><br />Wild Companion | <img src="graphics/window_icons/faithful_summons.png" alt="Faithful Summons" width="64" /><br />Faithful Summons | <img src="graphics/window_icons/undying_servitude.png" alt="Undying Servitude" width="64" /><br />Undying Servitude | <img src="graphics/window_icons/minions_of_chaos.png" alt="Minions of Chaos" width="64" /><br />Minions of Chaos |  |  |

### NPCs

Bunlar Quick Summon ile gelen varsayılan harita tokenları. Tam dosya adları [token tablosunda](#map-token-overrides) yer alır.

| Spiritual Weapon | Steel Defender | Eldritch Cannon | Tentacle of the Deeps | Wildfire Spirit |
| :---: | :---: | :---: | :---: | :---: |
| <img src="art/spiritual_weapon.png" alt="Spiritual Weapon" width="88" /> | <img src="art/steel_defender.png" alt="Steel Defender" width="88" /> | <img src="art/eldritch_cannon.png" alt="Eldritch Cannon" width="88" /> | <img src="art/tentacle_of_the_deeps.png" alt="Tentacle of the Deeps" width="88" /> | <img src="art/wildfire_spirit.png" alt="Wildfire Spirit" width="88" /> |

**Drake Companion**

| Acid | Cold | Fire | Lightning | Poison |
| :---: | :---: | :---: | :---: | :---: |
| <img src="art/drake_acid.png" alt="Acid" width="88" /> | <img src="art/drake_cold.png" alt="Cold" width="88" /> | <img src="art/drake_fire.png" alt="Fire" width="88" /> | <img src="art/drake_lightning.png" alt="Lightning" width="88" /> | <img src="art/drake_poison.png" alt="Poison" width="88" /> |

## Derleme ve katkı

`python build_release.py` komutu, kurulum ZIP’ini, eklentiyi, token modülünü ve SHA-256 değerlerini `release/` klasörüne yazar.

Katkıda bulunmak için depoyu forklayıp değişikliklerini kendi fork’unda yap ve `main` dalına pull request aç. Sürümleri proje sahibi yayımlar.

[MIT lisansı](LICENSE).
