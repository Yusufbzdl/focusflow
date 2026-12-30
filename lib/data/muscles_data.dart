import '../models/fitness_models.dart';

const List<MuscleGroup> muscleGroupsData = [
  MuscleGroup(
    id: MuscleRegionId.headNeck,
    nameTr: 'Baş ve Boyun',
    latinName: 'Caput & Cervix',
    categoryTr: 'Postür & Stabilite',
    descriptionTr:
        'Boyun kasları başın pozisyonunu korur, servikal omurgayı destekler ve ileri baş postürünü düzeltir.',
    mev: 4,
    mav: 'Hafif, kontrollü',
    mrv: 14,
    recoveryHours: 48,
    keyTipTr:
        'Ani/sarsıntılı hareketlerden kaçının; kontrollü izometrik ve hafif direnç tercih edin.',
    subGroups: [
      MuscleSubGroup(
        id: 'scm',
        nameTr: 'Sternokleidomastoid',
        latinName: 'M. sternocleidomastoideus',
        functionTr: 'Boyun fleksiyonu ve rotasyon',
      ),
      MuscleSubGroup(
        id: 'scalenes',
        nameTr: 'Skalen Kasları',
        latinName: 'Mm. scaleni',
        functionTr: 'Lateral boyun fleksiyonu',
      ),
      MuscleSubGroup(
        id: 'splenius',
        nameTr: 'Boyun Ekstansörleri',
        latinName: 'M. splenius capitis',
        functionTr: 'Başın geriye alınması',
      ),
      MuscleSubGroup(
        id: 'masseter',
        nameTr: 'Çene & Yüz Kasları',
        latinName: 'M. masseter / temporalis',
        functionTr: 'Referans (ağırlık dışı)',
      ),
    ],
  ),
  MuscleGroup(
    id: MuscleRegionId.chest,
    nameTr: 'Göğüs',
    latinName: 'Pectoralis',
    categoryTr: 'İtiş (Push)',
    descriptionTr:
        'Üst gövde itiş kuvvetinin temelidir. Üst (klaviküler) ve orta-alt (sternal) liflerin dengeli çalışması gerekir.',
    mev: 8,
    mav: '8-12 başlangıç',
    mrv: 24,
    recoveryHours: 60,
    keyTipTr:
        'Kürek kemiklerini geriye ve aşağı sabitleyerek omuz eklemini koruyun.',
    subGroups: [
      MuscleSubGroup(
        id: 'pec_clav',
        nameTr: 'Üst Göğüs',
        latinName: 'Pars clavicularis',
        functionTr: 'Eğimli itiş ve omuz fleksiyonu',
      ),
      MuscleSubGroup(
        id: 'pec_stern',
        nameTr: 'Orta & Alt Göğüs',
        latinName: 'Pars sternocostalis',
        functionTr: 'Düz ve aşağı eğimli itiş',
      ),
      MuscleSubGroup(
        id: 'pec_min',
        nameTr: 'Pectoralis Minor',
        latinName: 'M. pectoralis minor',
        functionTr: 'Skapula stabilizasyonu',
      ),
      MuscleSubGroup(
        id: 'serratus',
        nameTr: 'Serratus Anterior',
        latinName: 'M. serratus anterior',
        functionTr: 'Skapula protraksiyonu',
      ),
    ],
  ),
  MuscleGroup(
    id: MuscleRegionId.shoulders,
    nameTr: 'Omuz (Deltoid)',
    latinName: 'Deltoideus',
    categoryTr: 'İtiş / Stabilizasyon',
    descriptionTr:
        'Üç boyutlu omuz görünümü ve üst vücut dengesi için ön, yan ve arka başıyla birlikte çalıştırılmalıdır.',
    mev: 8,
    mav: '8-12 başlangıç',
    mrv: 26,
    recoveryHours: 48,
    keyTipTr:
        'Yan ve arka deltoidlerde momentum yerine kontrollü negatif faz uygulayın.',
    subGroups: [
      MuscleSubGroup(
        id: 'ant_delt',
        nameTr: 'Ön Deltoid',
        latinName: 'Pars clavicularis',
        functionTr: 'Baş üstü ve öne kaldırma',
      ),
      MuscleSubGroup(
        id: 'lat_delt',
        nameTr: 'Yan Deltoid',
        latinName: 'Pars acromialis',
        functionTr: 'Kolun yana açılması',
      ),
      MuscleSubGroup(
        id: 'post_delt',
        nameTr: 'Arka Deltoid',
        latinName: 'Pars spinalis',
        functionTr: 'Yatay ekstansiyon',
      ),
    ],
  ),
  MuscleGroup(
    id: MuscleRegionId.rotatorCuff,
    nameTr: 'Rotator Cuff',
    latinName: 'SITS Grubu',
    categoryTr: 'Eklem Sağlığı',
    descriptionTr:
        'Humerus başının kontrolüne katkı veren dört derin kas. Hafif, kontrollü dirençle çalışılır; tek başına sakatlık önleme garantisi vermez.',
    mev: 4,
    mav: '4-8 destekleyici',
    mrv: 14,
    recoveryHours: 36,
    keyTipTr: 'Isınmada veya antrenman sonunda hafif dirençle uygulayın.',
    subGroups: [
      MuscleSubGroup(
        id: 'supra',
        nameTr: 'Supraspinatus',
        latinName: 'M. supraspinatus',
        functionTr: 'İlk 15° abduksiyon',
      ),
      MuscleSubGroup(
        id: 'infra',
        nameTr: 'Infraspinatus',
        latinName: 'M. infraspinatus',
        functionTr: 'Ana dış rotatör',
      ),
      MuscleSubGroup(
        id: 'tminor',
        nameTr: 'Teres Minor',
        latinName: 'M. teres minor',
        functionTr: 'Dış rotasyon desteği',
      ),
      MuscleSubGroup(
        id: 'subscap',
        nameTr: 'Subscapularis',
        latinName: 'M. subscapularis',
        functionTr: 'İç rotasyon ve stabilite',
      ),
    ],
  ),
  MuscleGroup(
    id: MuscleRegionId.upperBack,
    nameTr: 'Üst Sırt & Trapez',
    latinName: 'Trapezius & Rhomboidei',
    categoryTr: 'Çekiş (Pull)',
    descriptionTr:
        'Kürek kemiklerini geriye çekerek dik duruş ve sırt kalınlığı sağlar.',
    mev: 6,
    mav: '8-12 başlangıç',
    mrv: 24,
    recoveryHours: 48,
    keyTipTr: 'Her çekişte kürek kemiklerini birbirine sıkıştırın.',
    subGroups: [
      MuscleSubGroup(
        id: 'utrap',
        nameTr: 'Üst Trapez',
        latinName: 'Pars descendens',
        functionTr: 'Omuz elevasyonu',
      ),
      MuscleSubGroup(
        id: 'mtrap',
        nameTr: 'Orta Trapez',
        latinName: 'Pars transversa',
        functionTr: 'Skapula retraksiyonu',
      ),
      MuscleSubGroup(
        id: 'ltrap',
        nameTr: 'Alt Trapez',
        latinName: 'Pars ascendens',
        functionTr: 'Skapula depresyonu',
      ),
      MuscleSubGroup(
        id: 'rhomb',
        nameTr: 'Romboidler',
        latinName: 'Rhomboideus major/minor',
        functionTr: 'Postür ve çekiş desteği',
      ),
    ],
  ),
  MuscleGroup(
    id: MuscleRegionId.back,
    nameTr: 'Sırt (Kanat / Lat)',
    latinName: 'Latissimus Dorsi',
    categoryTr: 'Çekiş (Pull)',
    descriptionTr:
        'Vücudun en geniş üst gövde kas grubudur; dikey ve yatay çekişler birbirini tamamlar.',
    mev: 10,
    mav: '8-12 başlangıç',
    mrv: 26,
    recoveryHours: 60,
    keyTipTr:
        'Dirseklerinizi kalçanıza doğru sürerek kanat aktivasyonunu artırın.',
    subGroups: [
      MuscleSubGroup(
        id: 'lats',
        nameTr: 'Latissimus Dorsi',
        latinName: 'M. latissimus dorsi',
        functionTr: 'Omuz ekstansiyonu/adduksiyonu',
      ),
      MuscleSubGroup(
        id: 'tmaj',
        nameTr: 'Teres Major',
        latinName: 'M. teres major',
        functionTr: 'Latlara yardımcı çekiş kası',
      ),
    ],
  ),
  MuscleGroup(
    id: MuscleRegionId.biceps,
    nameTr: 'Ön Kol (Biceps)',
    latinName: 'Biceps Brachii',
    categoryTr: 'Çekiş / Kollar',
    descriptionTr:
        'Uzun ve kısa baş ile brakialis kası kolun tepe ve hacmini belirler.',
    mev: 6,
    mav: '8-12 başlangıç',
    mrv: 26,
    recoveryHours: 48,
    keyTipTr:
        'Supinasyonlu ve hammer (nötr) curl varyasyonlarını birlikte kullanın.',
    subGroups: [
      MuscleSubGroup(
        id: 'blong',
        nameTr: 'Uzun Baş',
        latinName: 'Caput longum',
        functionTr: 'Dış kontur ve tepe',
      ),
      MuscleSubGroup(
        id: 'bshort',
        nameTr: 'Kısa Baş',
        latinName: 'Caput breve',
        functionTr: 'İç dolgunluk',
      ),
      MuscleSubGroup(
        id: 'brach',
        nameTr: 'Brakialis',
        latinName: 'M. brachialis',
        functionTr: 'Saf dirsek fleksiyonu',
      ),
    ],
  ),
  MuscleGroup(
    id: MuscleRegionId.triceps,
    nameTr: 'Arka Kol (Triceps)',
    latinName: 'Triceps Brachii',
    categoryTr: 'İtiş / Kollar',
    descriptionTr:
        'Üst kol kütlesinin yaklaşık %60-65’ini oluşturur ve press kilitlenmesinde belirleyicidir.',
    mev: 6,
    mav: '6-10 başlangıç',
    mrv: 22,
    recoveryHours: 48,
    keyTipTr:
        'Uzun başı tam esnetmek için baş üstü triceps hareketleri ekleyin.',
    subGroups: [
      MuscleSubGroup(
        id: 'tlong',
        nameTr: 'Uzun Baş',
        latinName: 'Caput longum',
        functionTr: 'Baş üstünde maksimum gerilim',
      ),
      MuscleSubGroup(
        id: 'tlat',
        nameTr: 'Lateral Baş',
        latinName: 'Caput laterale',
        functionTr: 'Dış kol şekli',
      ),
      MuscleSubGroup(
        id: 'tmed',
        nameTr: 'Medial Baş',
        latinName: 'Caput mediale',
        functionTr: 'Sürekli dirsek ekstansiyonu',
      ),
    ],
  ),
  MuscleGroup(
    id: MuscleRegionId.forearms,
    nameTr: 'Ön Kol & Kavrama',
    latinName: 'Antebrachium',
    categoryTr: 'Kavrama',
    descriptionTr:
        'Deadlift ve barfiks gibi ağır çekişlerde kavrama sınırını yukarı çeker.',
    mev: 4,
    mav: '4-8 destekleyici',
    mrv: 20,
    recoveryHours: 36,
    keyTipTr:
        'Isınma ve ilk setlerde kayışsız çalışarak doğal kavrama gücü kazanın.',
    subGroups: [
      MuscleSubGroup(
        id: 'brachiorad',
        nameTr: 'Brakiyoradiyalis',
        latinName: 'M. brachioradialis',
        functionTr: 'Nötr dirsek fleksiyonu',
      ),
      MuscleSubGroup(
        id: 'wflex',
        nameTr: 'Bilek Fleksörleri',
        latinName: 'Flexor carpi',
        functionTr: 'Kavrama ve iç ön kol',
      ),
      MuscleSubGroup(
        id: 'wext',
        nameTr: 'Bilek Ekstansörleri',
        latinName: 'Extensor carpi',
        functionTr: 'Bilek dengesi',
      ),
    ],
  ),
  MuscleGroup(
    id: MuscleRegionId.core,
    nameTr: 'Karın & Derin Core',
    latinName: 'Abdominis',
    categoryTr: 'Merkez (Core)',
    descriptionTr:
        'Ağır bileşik hareketlerde omurgayı iç karın basıncıyla korur ve güç aktarır.',
    mev: 4,
    mav: '6-10 başlangıç',
    mrv: 22,
    recoveryHours: 36,
    keyTipTr:
        'Fleksiyon, asılarak bacak kaldırma ve anti-rotasyon hareketlerini birleştirin.',
    subGroups: [
      MuscleSubGroup(
        id: 'rectus',
        nameTr: 'Rectus Abdominis',
        latinName: 'M. rectus abdominis',
        functionTr: 'Gövde fleksiyonu',
      ),
      MuscleSubGroup(
        id: 'obliq',
        nameTr: 'Dış/İç Oblikler',
        latinName: 'Obliquus externus/internus',
        functionTr: 'Rotasyon ve yanal stabilite',
      ),
      MuscleSubGroup(
        id: 'tva',
        nameTr: 'Transversus Abdominis',
        latinName: 'M. transversus abdominis',
        functionTr: 'Doğal ağırlık kemeri',
      ),
    ],
  ),
  MuscleGroup(
    id: MuscleRegionId.lowerBack,
    nameTr: 'Bel & Omurga',
    latinName: 'Erector Spinae',
    categoryTr: 'Arka Zincir',
    descriptionTr:
        'Omurgayı dik tutan ve kalça menteşesi hareketlerinde gövdeyi koruyan temel kas grubudur.',
    mev: 4,
    mav: '6-10 başlangıç',
    mrv: 18,
    recoveryHours: 72,
    keyTipTr:
        'Toparlanma süresi uzundur; ağır deadlift ve squat günlerini iyi aralayın.',
    subGroups: [
      MuscleSubGroup(
        id: 'erector',
        nameTr: 'Erector Spinae',
        latinName: 'Iliocostalis/Longissimus/Spinalis',
        functionTr: 'Omurga ekstansiyonu',
      ),
      MuscleSubGroup(
        id: 'ql',
        nameTr: 'Quadratus Lumborum',
        latinName: 'M. quadratus lumborum',
        functionTr: 'Pelvis yan stabilitesi',
      ),
    ],
  ),
  MuscleGroup(
    id: MuscleRegionId.glutes,
    nameTr: 'Kalça & Pelvis',
    latinName: 'Glutei',
    categoryTr: 'Alt Vücut',
    descriptionTr:
        'Vücudun en güçlü itici gücüdür; sprint, sıçrama, squat ve deadlift performansını belirler.',
    mev: 6,
    mav: '8-12 başlangıç',
    mrv: 24,
    recoveryHours: 60,
    keyTipTr:
        'Hip thrust, RDL/Bulgarian Split Squat ve abduksiyonu aynı haftada birleştirin.',
    subGroups: [
      MuscleSubGroup(
        id: 'gmax',
        nameTr: 'Gluteus Maximus',
        latinName: 'M. gluteus maximus',
        functionTr: 'Kalça ekstansiyonu',
      ),
      MuscleSubGroup(
        id: 'gmed',
        nameTr: 'Gluteus Medius/Minimus',
        latinName: 'M. gluteus medius',
        functionTr: 'Abduksiyon ve pelvis dengesi',
      ),
      MuscleSubGroup(
        id: 'psoas',
        nameTr: 'Kalça Fleksörleri',
        latinName: 'M. iliopsoas / TFL',
        functionTr: 'Diz yukarı çekme',
      ),
    ],
  ),
  MuscleGroup(
    id: MuscleRegionId.quadriceps,
    nameTr: 'Ön Uyluk (Quad)',
    latinName: 'Quadriceps Femoris',
    categoryTr: 'Alt Vücut (İtiş)',
    descriptionTr:
        'Dört büyük baştan oluşur; diz ekstansiyonuna katkı verir ve çömelme ile sıçrama hareketlerinde çalışır.',
    mev: 8,
    mav: '8-12 başlangıç',
    mrv: 24,
    recoveryHours: 72,
    keyTipTr:
        'Diz fleksiyonunu artırmak için tam derinlikli squat ve leg extension kullanın.',
    subGroups: [
      MuscleSubGroup(
        id: 'rf',
        nameTr: 'Rectus Femoris',
        latinName: 'M. rectus femoris',
        functionTr: 'Diz ekstansiyonu + kalça fleksiyonu',
      ),
      MuscleSubGroup(
        id: 'vl',
        nameTr: 'Vastus Lateralis',
        latinName: 'M. vastus lateralis',
        functionTr: 'Dış uyluk genişliği',
      ),
      MuscleSubGroup(
        id: 'vm',
        nameTr: 'Vastus Medialis (VMO)',
        latinName: 'M. vastus medialis',
        functionTr: 'Patella stabilitesi',
      ),
      MuscleSubGroup(
        id: 'vi',
        nameTr: 'Vastus Intermedius',
        latinName: 'M. vastus intermedius',
        functionTr: 'Derin uyluk gücü',
      ),
    ],
  ),
  MuscleGroup(
    id: MuscleRegionId.hamstrings,
    nameTr: 'Arka Uyluk',
    latinName: 'Hamstrings',
    categoryTr: 'Alt Vücut (Arka Zincir)',
    descriptionTr:
        'En iyi gelişim için hinge (RDL) ve diz fleksiyonu (Leg Curl) birlikte yapılmalıdır.',
    mev: 6,
    mav: '6-10 başlangıç',
    mrv: 20,
    recoveryHours: 72,
    keyTipTr:
        'Seated leg curl ile esnetilmiş pozisyonda yüksek gerilim elde edin.',
    subGroups: [
      MuscleSubGroup(
        id: 'bf',
        nameTr: 'Biceps Femoris',
        latinName: 'M. biceps femoris',
        functionTr: 'Dış arka uyluk',
      ),
      MuscleSubGroup(
        id: 'st',
        nameTr: 'Semitendinosus',
        latinName: 'M. semitendinosus',
        functionTr: 'Patlayıcı koşu',
      ),
      MuscleSubGroup(
        id: 'sm',
        nameTr: 'Semimembranosus',
        latinName: 'M. semimembranosus',
        functionTr: 'Derin kalça ekstansiyonu',
      ),
    ],
  ),
  MuscleGroup(
    id: MuscleRegionId.adductors,
    nameTr: 'İç Uyluk',
    latinName: 'Adductores',
    categoryTr: 'Alt Vücut',
    descriptionTr:
        'Kalçayı içe yaklaştırmaya ve bazı derin squat varyasyonlarına katkı verir. Egzersiz tek başına kasık sakatlığını önlemez.',
    mev: 4,
    mav: '4-8 destekleyici',
    mrv: 16,
    recoveryHours: 48,
    keyTipTr:
        'Derin squatlara ek olarak adductor makinesi veya Copenhagen plank ekleyin.',
    subGroups: [
      MuscleSubGroup(
        id: 'amag',
        nameTr: 'Adductor Magnus',
        latinName: 'M. adductor magnus',
        functionTr: 'Güçlü kalça ekstansiyonu',
      ),
      MuscleSubGroup(
        id: 'along',
        nameTr: 'Adductor Longus/Brevis',
        latinName: 'M. adductor longus',
        functionTr: 'Uyluk adduksiyonu',
      ),
    ],
  ),
  MuscleGroup(
    id: MuscleRegionId.calves,
    nameTr: 'Baldır & Alt Bacak',
    latinName: 'Crus & Pes',
    categoryTr: 'Alt Vücut',
    descriptionTr:
        'Arka baldır (gastrocnemius/soleus) ve ön kaval (tibialis) birlikte geliştirilmelidir.',
    mev: 8,
    mav: '8-12 başlangıç',
    mrv: 24,
    recoveryHours: 48,
    keyTipTr:
        'Dip noktada 1-2 saniye esnetmede bekleyerek gerçek kas gerilimi üretin.',
    subGroups: [
      MuscleSubGroup(
        id: 'gastro',
        nameTr: 'Gastrocnemius',
        latinName: 'M. gastrocnemius',
        functionTr: 'Düz dizde baldır',
      ),
      MuscleSubGroup(
        id: 'soleus',
        nameTr: 'Soleus',
        latinName: 'M. soleus',
        functionTr: 'Bükülü dizde derin baldır',
      ),
      MuscleSubGroup(
        id: 'tib',
        nameTr: 'Tibialis Anterior',
        latinName: 'M. tibialis anterior',
        functionTr: 'Dorsifleksiyon ve kaval koruması',
      ),
    ],
  ),
];

final Map<MuscleRegionId, MuscleGroup> muscleMap = {
  for (final m in muscleGroupsData) m.id: m,
};
