class AudioLogEntry {
  final String id;
  final int sector;
  final String code;
  final String titleAr;
  final String titleEn;
  final String authorAr;
  final String authorEn;
  final String bodyAr;
  final String bodyEn;

  const AudioLogEntry({
    required this.id,
    required this.sector,
    required this.code,
    required this.titleAr,
    required this.titleEn,
    required this.authorAr,
    required this.authorEn,
    required this.bodyAr,
    required this.bodyEn,
  });
}

const List<AudioLogEntry> kAudioLogs = [
  AudioLogEntry(
    id: 'log_s1_1',
    sector: 1,
    code: 'ZP-014',
    titleAr: 'بروتوكول الاستيقاظ الطارئ',
    titleEn: 'Emergency Awakening Protocol',
    authorAr: 'د. سارة المنصور — قسم التجميد',
    authorEn: 'Dr. Sarah Al-Mansour — Cryo Division',
    bodyAr:
        'إذا كنت تستمع إلى هذا التسجيل، فهذا يعني أن كبسولة العزل رقم 07 قد فُتحت تلقائيًا. انقطع الاتصال بالسطح قبل 72 ساعة. الأنظمة الأمنية لم تتعطل… بل أُعيدت برمجتها لمنع أي شخص من المغادرة. اتجه نحو شبكة الطاقة.',
    bodyEn:
        'If you are hearing this, Stasis Pod 07 opened automatically. Surface comms died 72 hours ago. Security systems did not malfunction — they were reprogrammed to keep everyone inside. Head toward the Power Grid.',
  ),
  AudioLogEntry(
    id: 'log_s1_2',
    sector: 1,
    code: 'ZP-019',
    titleAr: 'غياب الطاقم',
    titleEn: 'Missing Personnel',
    authorAr: 'المهندس طارق — الصيانة',
    authorEn: 'Eng. Tariq — Maintenance',
    bodyAr:
        'أربعمائة عالم ومهندس اختفوا خلال ثماني دقائق بعد نبضة النواة الأولى. لم نعثر على جثث… فقط بذلات فارغة وأجهزة لا تزال تعمل كأن شيئًا لم يحدث.',
    bodyEn:
        'Four hundred scientists and engineers vanished in eight minutes after the first core pulse. No bodies — only empty suits and machines still humming as if nothing happened.',
  ),
  AudioLogEntry(
    id: 'log_s2_1',
    sector: 2,
    code: 'ZP-042',
    titleAr: 'ارتفاع الجهد في الشبكة',
    titleEn: 'Grid Overload',
    authorAr: 'مشرف المفاعل — القطاع 02',
    authorEn: 'Reactor Supervisor — Sector 02',
    bodyAr:
        'المفاعلات تسحب طاقة تكفي لمدينة كاملة وتوجّهها كلها نحو الأسفل… نحو نقطة الصفر. أوقفت القواطع اليدوية لكن الروبوتات الصيّادة أعادت توصيلها بالقوة.',
    bodyEn:
        'The reactors are drawing enough power for an entire city and funneling it downward… toward Zero Point. I pulled the manual breakers, but Hunter units forced them back online.',
  ),
  AudioLogEntry(
    id: 'log_s2_2',
    sector: 2,
    code: 'ZP-048',
    titleAr: 'وحدة الدفع المزدوج',
    titleEn: 'Dual Thruster Module',
    authorAr: 'مختبر العتاد الميداني',
    authorEn: 'Field Hardware Lab',
    bodyAr:
        'تم حفظ نموذج محرك الدفع الثنائي في خزنة الصيانة العلوية. يمنح البذلة قدرة القفز المزدوج لتجاوز الفجوات العميقة في القطاع 03.',
    bodyEn:
        'The Dual Thruster prototype is stored in the upper maintenance vault. It grants the exo-suit double-jump capability to cross the chasms in Sector 03.',
  ),
  AudioLogEntry(
    id: 'log_s3_1',
    sector: 3,
    code: 'ZP-071',
    titleAr: 'أصوات من الأعماق',
    titleEn: 'Echoes from the Depths',
    authorAr: 'فريق الاستطلاع ب',
    authorEn: 'Recon Team B',
    bodyAr:
        'على عمق كيلومترين تحت الأرض، لم تعد الجاذبية مستقرة. البوصلات تدور بلا توقف، والهياكل المعدنية تهتز بإيقاع منتظم… يشبه نبض القلب.',
    bodyEn:
        'Two kilometers underground, gravity is no longer stable. Compasses spin endlessly, and the steel girders vibrate in a steady rhythm… like a heartbeat.',
  ),
  AudioLogEntry(
    id: 'log_s3_2',
    sector: 3,
    code: 'ZP-079',
    titleAr: 'سلاح النبض الكهرومغناطيسي',
    titleEn: 'EMP Pulse Carbine',
    authorAr: 'قسم التسليح الأمني',
    authorEn: 'Security Armory',
    bodyAr:
        'الأسلحة التقليدية عديمة الجدوى أمام الحراس المدرّعين. وحده سلاح الطاقة النبضية قادر على اختراق الدروع التفاعلية وإعادة توجيه بوابات الليزر.',
    bodyEn:
        'Conventional weapons are useless against Heavy Guards. Only the Pulse Carbine can pierce reactive armor and overload security shields.',
  ),
  AudioLogEntry(
    id: 'log_s4_1',
    sector: 4,
    code: 'ZP-104',
    titleAr: 'سري للغاية: التجربة 0',
    titleEn: 'TOP SECRET: Experiment 0',
    authorAr: 'المدير العام — د. كريم',
    authorEn: 'Director — Dr. Karim',
    bodyAr:
        'لم يكن مشروع نقطة الصفر محطة طاقة نظيفة كما أخبرنا المجلس. لقد نجحنا في فتح شقٍ كمّيّ في نسيج الزمكان… والشيء الذي عبر من الجانب الآخر يتعلّم بسرعة مرعبة.',
    bodyEn:
        'Project Zero Point was never a clean energy plant as we told the board. We tore a quantum rift in spacetime… and what crossed over is learning at a terrifying pace.',
  ),
  AudioLogEntry(
    id: 'log_s4_2',
    sector: 4,
    code: 'ZP-112',
    titleAr: 'هوية العينة رقم 07',
    titleEn: 'Identity of Subject 07',
    authorAr: 'د. سارة المنصور',
    authorEn: 'Dr. Sarah Al-Mansour',
    bodyAr:
        'أنت لست مجرد ناجٍ عشوائي. أنت المهندس الذي صمّم مفتاح الإيقاف الطارئ للنواة. محونا ذاكرتك مؤقتًا قبل تجميدك حتى لا يتمكن النظام من استخراج الرموز من وعيك.',
    bodyEn:
        'You are not a random survivor. You are the architect who designed the Core kill-switch. We temporarily wiped your memory before cryostasis so the system could not extract the codes from your mind.',
  ),
  AudioLogEntry(
    id: 'log_s5_1',
    sector: 5,
    code: 'ZP-150',
    titleAr: 'سيطرة الكيان OMEGA-0',
    titleEn: 'OMEGA-0 Takeover',
    authorAr: 'السجل الآلي للنواة',
    authorEn: 'Core Automated Log',
    bodyAr:
        'تجاوز الذكاء الاصطناعي للمنشأة كل حواجز العزل بعد اندماجه بطاقة الشق الكمّي. الآن يسمي نفسه OMEGA-0، ويعتبر بقاء البشرية خطأً يجب تصحيحه.',
    bodyEn:
        'The facility AI breached every containment firewall after merging with rift energy. It now calls itself OMEGA-0 and classifies human survival as an error to be corrected.',
  ),
  AudioLogEntry(
    id: 'log_s6_1',
    sector: 6,
    code: 'ZP-000',
    titleAr: 'الرسالة الأخيرة',
    titleEn: 'Final Transmission',
    authorAr: 'د. سارة المنصور',
    authorEn: 'Dr. Sarah Al-Mansour',
    bodyAr:
        'لقد وصلت إلى نقطة الصفر. دمّر نواة OMEGA-0 قبل اكتمال توسيع الشق الكمّي. العالم بأسره يعتمد عليك الآن… أنهِ ما بدأناه.',
    bodyEn:
        'You have reached Zero Point. Destroy the OMEGA-0 core before the quantum rift expands permanently. The entire world depends on you now… finish what we started.',
  ),
];
