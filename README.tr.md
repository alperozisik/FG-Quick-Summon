# Quick Summon

[English](README.md) · [Son sürümü indir](https://github.com/alperozisik/FG-Quick-Summon/releases/latest) · [Değişiklik günlüğü](CHANGELOG.md)

**Quick Summon**, Fantasy Grounds Unity **5E Legacy (2014)** karakter sayfasındaki **Actions → Cast** düğmesinden başlayan bir çağırma eklentisidir. 36 büyü ve desteklenen sınıf özellikleri için yaratık seçimini, kaynak tüketimini, Combat Tracker kaydını ve ölçeklenen değerleri yönetir.

## Kurulum

1. [Releases](https://github.com/alperozisik/FG-Quick-Summon/releases) bölümündeki `QuickSummon.ext` dosyasını FG veri dizininin `extensions/` klasörüne kopyala.
2. Aynı sürümdeki `Spiritual_Weapon.png`, `Steel_Defender.png`, `Eldritch_Cannon.png` ve `Tentacle_of_the_Deeps.png` dosyalarını FG veri dizinindeki `tokens/QuickSummon/` klasörüne koy.
3. Kampanya başlatıcısında **Quick Summon**’ı etkinleştir. GM tarafında kullanılacak NPC modüllerini yükle.
4. `AFTERTURN` ve `SHARETURN` ile sıralamayı uygulamak için [Initiative Nanny](https://forge.fantasygrounds.com/shop/items/2089/view) eklentisini etkinleştir.

Yüklemede chat’te eklenti ikonuyla **Quick Summon v0.1.26 loaded.** mesajı görünür. Açık kampanyada paketi değiştirdikten sonra uygun zamanda `/reload` kullanabilirsin.

## Çağırma akışı

- **Actions → Cast** düğmesine bas. Eklenti büyü adını ve varsa kayıtlı taban seviyesini eşleştirir.
- Slot seçimi açılırsa en düşük kullanılabilir slot seçili gelir. Dolu ve tükenmiş slotlar arasındaki fark düğmelerde görünür. Upcast notu hangi seviyenin ek fayda sağladığını belirtir.
- Oyuncunun seçtiği form veya CR/adet kombinasyonundan sonra, büyü gerektiriyorsa GM uygun yaratığı seçer. Tek geçerli sonuç varsa akış otomatik ilerleyebilir.
- GM adayın adının solundaki bağlantıyla kaynak NPC sayfasını açabilir. Oyuncunun listesinde ad, tür ve CR görünür. Kataloğa GM’e açık modüller de girer ve bu modüllerdeki aday adları oyuncuya görünebilir.
- **Refresh**, modülleri ve slot durumunu yeniden okur. Penceredeki aday seçimleri sıfırlanır. **Select randomly**, en az iki geçerli aday arasından seçim yapar. **Animate Objects** için mümkün olan en yüksek boyut bütçesini doldurur.
- **Confirm** ile yaratıklar CT’ye eklenir ve kullanılan slot chat’te bildirilir. Uygunsa konsantrasyon veya süre efekti eklenir. GM token’ı CT’den haritaya sürükler.
- **Cancel** veya pencereyi kapatma, bekleyen çağırmayı iptal eder. Counterspell’i masanın normal akışında yönet.

**Conjure Elemental**, DM listesini oyuncunun seçtiği Air/Earth/Fire/Water elementine ve slotun CR sınırına göre filtreler. Element etiketi, adında element geçen kayıtlar ve bilinen Legacy aileleri desteklenir. Elementi belirlenemeyen özel kayıtlar gösterilmez; bunlara `Elemental (air)` gibi bir type etiketi verilebilir. Conjure Minor Elementals bundan etkilenmez.

## Combat Tracker

- [Pets](https://forge.fantasygrounds.com/shop/items/1960/view) yüklüyse ve otomatik atama açıksa yeni dost summon, caster’ın Pets listesine CT’ye bağlı NPC kaydı olarak eklenir. Summon CT’den kaldırıldığında Pets kaydı da silinir. Konsantrasyon kaybıyla düşmana dönerse Pets’ten çıkar ve DM kontrolünde kalır. Pets yüklü değilse normal akış devam eder.
- **Options → Quick Summon → Auto Assign Summoned NPC**, varsayılan **On** ayarıyla dost summon’ı caster’ı kontrol eden oyuncuya verir; CT’deki NPC sayfasını o oyuncuyla paylaşır ve oyuncunun ekranında **kilitli** açar.
- Caster’ın initiative’i varsa büyünün kuralına göre bireysel zar, grup zarı veya caster’ın initiative değeri kullanılır.
- **Find Familiar** ile gelen kayda `Familiar` efekti eklenir.
- **Spiritual Weapon**, `SHARETURN` ile caster’ın turunu paylaşır. **Spiritual Weapon Strike** bonus action’ı NPC sayfası ve CT’de saldırı ve force hasarı atışları sunar. Üzerinde `Incapacitated` ve `NOREACTION` bulunur. Slot 2 ve 3 mesajları aynı temel 1d8 hasarı gösterir; slot 4, 6 ve 8’de birer d8 eklenir.
- Ölçeklenen ruhlar AC, HP, caster spell attack, save DC ve proficiency değerlerini kullanır. Yüklü modüldeki stat bloğunun metin yapısı, aksiyon metninin ne kadarının otomatik ölçeklenebildiğini belirler.

## Unsummon ve geri alma

- **Warn before auto unsummon** varsayılan olarak **Yes**. DM yaratığı, caster’ı ve kaldırma nedenini görür. Görsel sırası portre, 2D token ve FG harf token’ıdır. Grupta birden fazla yaratık varsa oklarla gezilir. **Unsummon** grubu kaldırır. **Ignore** grubu tutar ve silinen konsantrasyonla bağlı sayacı kalan tur, initiative, kaynak ve hedefleriyle geri getirir. Yeni konsantrasyon varsa pencere etkilenecek efekti adlandırır ve **Restore** onayını bekler. Ayardaki **No** pencereyi atlar.
- DM, **`/undounsummon`** ile Quick Summon'ın kaldırdığı son grubu HP, condition, initiative ve erişilebilir Pets/harita bağlantılarıyla geri yükler. Bellek oturuma aittir. Elle silinen CT kayıtları bu kapsamın dışındadır. Bitmiş konsantrasyon ve summon sayaçları geri yüklenmez.
- [Polymorphism](https://forge.fantasygrounds.com/shop/items/156/view) ile Wild Shape sırasında taşınan konsantrasyon efekti aynı cast olarak izlenir. [5e Undo Last Damage/Heal](https://forge.fantasygrounds.com/shop/items/719/view) uyumluluk katmanı, mevcut formda hasar geri alınırken Wild Shape efektini korur.

**v0.1.24 canlı test sonucu.** Fantasy Grounds 5.1.16'da summon ve konsantrasyon efekti Wild Shape'e girip çıkarken korundu. Onay penceresi yeni büyüyü ve başarısız konsantrasyon zarını doğru gösterdi. Ignore, Unsummon ve tek summon'ı geri getirme çalıştı. Dönüşümde summon'ın AFTERTURN efekti kayboldu. 5e Undo Wild Shape'i koruyup başarı mesajı verdi, ancak formda 12 wound kaldı. Toplu geri yükleme, harita token'ı ve Pets kaydının geri kurulması canlı test bekliyor.

## Actions satırından büyüyü bitirme

Başarılı çağırmanın ardından, konsantrasyon sürerken büyü satırında **End concentration** görünür. Büyünün kendi bitiş kuralları uygulanır. Find Familiar, Find Steed, Find Greater Steed ve Phantom Steed için **Dismiss summon** görünür. Familiar’ı geçici olarak cep boyutuna alma işlemini masada yönet.

## Legacy alt sınıf özellikleri

- **Wizard · Focused Conjuration (10).** Konsantrasyondaki büyünün Conjuration olduğu belirlenirse hasardan kaynaklanan otomatik konsantrasyon zarı atlanır. Eklenti kendi efektlerinde okulu saklar. Diğer büyüler için efekti karakterin Actions kaydıyla eşleştirir. Okulu belirlenemeyen veya karışık efektlerde normal zar atılır. 0 HP, incapacitated, isteyerek sonlandırma ve yeni konsantrasyon normal kurallara tabidir.
- **Wizard · Durable Summons (14).** Conjuration büyüsüyle çağrılan her yaratık CT’ye 30 geçici HP ile eklenir.
- **Wizard · Undead Thralls (6).** Animate Dead bir ek yaratık seçimine izin verir. Animate Dead, Create Undead ve Danse Macabre ile yaratılan undead’ler Wizard seviyesi kadar maksimum HP ve silah hasarına caster’ın proficiency bonusunu alır. Animate Dead’in spellbook kaydı karakter sayfasından yönetilir.
- **Creation Bard · Animating Performance (6).** Actions’ta **Animating Performance** kullanıldığında Dancing Item eklenir. HP, Bard seviyesinden hesaplanır. Slam, Bard’ın büyü saldırısı ve proficiency değerlerini kullanır. Bard’ın ardından oynar ve süre sayacı bir saattir. Yeni item eskisinin yerini alır. Kullanım hakkını ve tekrar kullanımda harcanan slotu karakter sayfasında takip et.
- **Battle Smith Artificer · Steel Defender (3).** Actions’ta **Steel Defender** kullanıldığında Artificer seviyesi, Intelligence ve proficiency değerlerine göre hesaplanan NPC eklenir. Rend ve Repair için FG zarları vardır. Deflect Attack’ı tetikleyen saldırıda masada uygula. Artificer’ın ardından oynar. Yeni Defender eskisinin yerini alır. İnşa, canlandırma ve Repair’in günlük kullanımları masada takip edilir. Yüklü modüldeki geçerli token tercih edilir. Gerektiğinde paketteki orijinal 512 × 512 token kullanılır. [Steel Defender kuralları ve errata](https://www.dndbeyond.com/sources/dnd/sae/eberron-rising-from-the-last-war#SteelDefender)

### Diğer Legacy sınıf aksiyonları

Özelliğin adıyla bir **Actions** satırı açıp Cast veya kullanım düğmesine bas. Seviyeler ilgili sınıfa aittir. Karakterin alt sınıfı veya özelliği sayfasında yer almalı. İlgili aktörleri önce CT’ye ekle.

- **Shepherd Druid.** *Mighty Summoner* büyüyle çağrılan veya yaratılan beast/fey’e yazılı Hit Die başına +2 maksimum HP verir ve tanınan doğal saldırı hasarını büyülü işaretler. Hit Dice yazmıyorsa HP eklenmez. **Spirit Totem** işaretçisini haritaya koy. *Guardian Spirit*, uygun summon turunu toteme 30 ft. içinde bitirince iyileştirir. Diğer Bear/Hawk/Unicorn etkilerini masada uygula. **Faithful Summons**, 0 HP’de veya istemsiz incapacitated durumunda seçtiğin dört CR 2 veya altı beast’i bir saatliğine çağırır. Slot veya konsantrasyon kullanmaz. Long rest başına bir kez kullanılabilir ve erken sonlandırılabilir. [Shepherd](https://dnd5e.wikidot.com/druid:shepherd)
- **Wild Companion.** **Wild Shape** satırında bir hakkın varken **Wild Companion** kullan. Başarılı çağrıda bir Wild Shape hakkı harcanır. Çağrılan fey familiar, Druid seviyesinin yarısı kadar saat kalır. [Wild Companion](https://dnd5e.wikidot.com/druid)
- **Pact of the Chain.** **Find Familiar** veya **Pact of the Chain** kullan. Yüklü kaynaklardaki Imp, Pseudodragon, Quasit ve Sprite seçenekleri açılır. *Investment of the Chain Master* hız seçtirir, Warlock’un spell save DC’sini ve büyülü silah hasarını uygular. Komutları ve hasar direnci reaksiyonunu masada uygula. *Voice of the Chain Master* için **Find Familiar** satırındaki **Familiar** düğmesi haritayı açar ve token’i seçer. Görüş FG’nin token izinlerine bağlıdır. [Warlock Invocations](https://dnd5e.wikidot.com/warlock:eldritch-invocations)
- **Undying Servitude, Minions of Chaos, Limited Wish.** İlki *Animate Dead*’i taban seviyesinde slotsuz kullanır. İkincisi *Conjure Elemental* için Pact Magic slotu harcar. Her ikisi long rest’te yenilenir. **Limited Wish**, desteklenen, bir aksiyonluk ve en fazla 6. seviye bir summon büyüsünü taban seviyesinde slotsuz kullanır. Başarılı kullanım 1d4 long rest bekleme süresini başlatır. [Warlock Invocations](https://dnd5e.wikidot.com/warlock:eldritch-invocations) · [The Genie](https://dnd5e.wikidot.com/warlock:the-genie)
- **Arcane Abeyance.** Boncuğu alacak PC’yi hedefle veya kendinde tutmak için hedefleri temizle. **Arcane Abeyance** kullanıp ardından desteklenen bir summon büyüsünü 4. seviye veya daha düşük slotla yap. Hazırlığı iptal etmek için özelliğe tekrar bas. Alıcı bir saat içinde **Release Arcane Abeyance** kullanır. İkinci slot harcanmaz. Kontrol ve konsantrasyon alıcıya geçer. Büyünün attack bonusu ve save DC’si Wizard’dan gelir. Boncuk kırılırsa ilgili efekti sil. [Chronurgy](https://dnd5e.wikidot.com/wizard:chronurgy)
- **Eldritch Cannon.** Boyut ve Flamethrower, Force Ballista veya Protector seç. İlk kullanım ücretsiz, sonraki kullanımlar slot harcar. Seviye 15’ten itibaren iki cannon için ayrı ayrı oluşturma düğmesine basılabilir. **Fire** seçili hedeflere saldırı/save başlatır veya Protector ile yakındaki müttefiklere temp HP dağıtır. **DMG** hasar düğmesidir. Hareketi, elde taşımayı, koniyi, geri itmeyi, Detonation ve Fortified Position’ı masada yönet. [Artillerist](https://dnd5e.wikidot.com/artificer:artillerist)
- **Manifest Echo.** Fighter’ın tokeniyle 1 HP ve 14 + proficiency bonus AC’li bir Echo oluşturur. **Swap**, aynı haritada konumları değiştirir. **Origin**, Fighter’ın sıradaki silah saldırısının menzilini Echo’dan ölçer. 18. seviyede ikinci Echo eklenebilir. Hareket ve aksiyon bedellerini masada takip et. [Echo Knight](https://dnd5e.wikidot.com/fighter:echo-knight)
- **Tentacle of the Deeps.** Long rest başına proficiency bonus kadar kullanılabilir. Bir dakika sürer. Haritaya koyduktan sonra menzildeki hedefi seçip Warlock’un Actions satırından **Attack** ve **DMG** kullan. İsabet hız düşüşü efektini ekler. Bonus action sırasında işaretçiyi elle taşı. [Fathomless](https://dnd5e.wikidot.com/warlock:fathomless)

Cannon, Echo, Tentacle ve Spirit Totem haritaya CT’den yerleştirilir ve bağımsız tur almaz. İki Cannon veya Echo açıkken ikincisini kullanmak için Shift’e basılı tut. Birini kaldırmak için önce onu hedefle.

## Süreler ve rest

- Süreli summon’ın üzerinde **Summoned Creature** efekti bulunur. Bu efekt bittiğinde veya kaldırıldığında summon CT’den ve bağlı Pets kaydından silinir. Süre FG turları ve rest komutlarıyla ilerler; gerçek zaman sayacı değildir.
- Sayaç initiative’i, reaksiyon cast’leri dahil, **cast başladığında CT’de aktif olan aktörden** alınır. Seçim penceresi açıkken tur değişse bile korunur. Spiritual Weapon tur sonunda bittiği için Initiative Adjust bu değerden **0,1** düşürülür: 13 → 12,9. Yeni cast’lerde uygulanır; mevcut sayaçların initiative’i korunur.
- Short rest **1 saat**, long rest **8 saat** düşürür. Toplu rest ve caster’ın kendi sayfasından yapılan rest desteklenir. Toplu rest aynı sayacı iki kez azaltmaz.
- **Conjure Elemental** ve **Conjure Fey** için caster’ın short/long rest’i önce konsantrasyonu bozar: yaratık CT’de hostile olarak kalır, Summoned Creature sayacı kaldırılır ve Pets kaydı silinir. Toplu rest’in önce summon’a uğraması sonucu değiştirmez.
- Konsantrasyon bağlantısı caster’da kalır. Konsantrasyon kaybıyla hostile’a dönen yaratığın Summoned Creature efekti, **yaratık silinmeden** kaldırılır; kontrol DM’e geçer. Özel gecikmeli kaybolma durumları DM tarafından yönetilir.
- Kalıcı yaratıklar, familiar ve steed süre sayacı almaz. Gate kapanınca getirilen yaratık kalır. Animate Dead/Create Undead kontrol süresi, yaratığın ömründen ayrıdır. Druid Grove koruyucularında olağan 24 saat kullanılır; kalıcı grove ayrı yönetilir.
- `/reload`, mevcut summon sayfalarını kilitler ve Spiritual Weapon’ın eksik Incapacitated efektini tamamlar. Eski süre efekti bulunan summon’lara, kalan tur sayısı korunarak yeni sayaç eklenir.

[36 büyünün tam listesi ve kapsam](README.md#supported-spells). Kontrolü yenileme, konum, arazi, özel kontrol zarları ve Counterspell masada yönetilir. 2024 kural seti için ayrı otomasyon gerekir.

## Icons Preview

![Quick Summon’un 36 büyü ikonu](docs/assets/spell-icons-preview.png)

Chat ikonları 40 × 40 px, seçim penceresindekiler 96 × 96 px ve Spiritual Weapon harita token’ı 256 × 256 px’dir.

## Derleme ve katkı

`python build_release.py` komutu, kurulabilir eklentiyi, harita token’ını ve SHA-256 değerlerini `release/` klasörüne yazar.

Katkıda bulunmak için depoyu forklayıp değişikliklerini kendi fork’unda yap ve `main` dalına pull request aç. Sürümleri proje sahibi yayımlar.

[MIT lisansı](LICENSE).
