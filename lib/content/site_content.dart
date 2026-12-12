// All site copy lives here so it can be edited without touching layout code.
// Copy follows the Nikhil Cutz developer brief.
import 'package:material_ui/material_ui.dart';

class Contact {
  static const brand = 'Nikhil Cutz';
  static const email = 'nikhilcutz01@gmail.com';
  static const instagramHandle = '@nikhilcutz022';
  static const instagramUrl = 'https://www.instagram.com/nikhilcutz022/';
  static const whatsappDisplay = '+91 99444 06499';
  static const whatsappNumber = '919944406499';
  static const location = 'Salem, Tamil Nadu, India';
  static const availability = 'Worldwide remote projects';

  static String whatsappUrl([String text = '']) => 'https://wa.me/$whatsappNumber${text.isEmpty ? '' : '?text=${Uri.encodeComponent(text)}'}';
}

/// Optional form backend. Paste a Formspree / Web3Forms / Getform endpoint
/// here to receive enquiries by email. When empty, the form hands the
/// completed enquiry to WhatsApp (or email) so nothing is lost.
const String kEnquiryEndpoint = '';

class HeroCopy {
  static const eyebrow = 'Video Editor & Creative Storyteller';
  static const title = 'Crafting Videos That Capture Attention.';
  static const body =
      'I help content creators, personal brands, and businesses transform raw footage into engaging, '
      'high-quality videos that connect with audiences and strengthen their online presence.';
  static const services = ['Short-Form Video Editing', 'YouTube Editing', 'Podcast Editing', 'UGC Editing', 'Real-Estate Video Editing' , 'Brand Videos'];
  static const supporting = 'Available for projects worldwide.';
}

class Service {
  const Service(this.title, this.icon, this.summary, this.deliverables);
  final String title;
  final IconData icon;
  final String summary;
  final List<String> deliverables;
}

const services = <Service>[
  Service(
    'Real-Estate Video Editing',
    Icons.home_work_rounded,
    'Property listing reels, walkthrough edits and short promos for agents, builders and developers.',
    ['Listing reels', 'Walkthrough edits', 'Text callouts', 'Music sync', 'Contact CTA'],
  ),
  Service(
    'Short-Form Video Editing',
    Icons.smartphone_rounded,
    'Instagram Reels, YouTube Shorts, TikTok videos, talking-head reels, educational and business reels.',
    ['Captions', 'Engaging cuts', 'Zooms', 'B-rolls', 'Transitions', 'Sound effects'],
  ),
  Service('Podcast Video Editing', Icons.mic_rounded, 'Full podcast episodes, short clips, multi-camera editing and speaker-focused cuts.', [
    'Animated subtitles',
    'Audio cleanup',
    'Multi-cam',
    'B-rolls',
    'Short clips',
  ]),
  Service(
    'UGC & Video Ad Editing',
    Icons.shopping_bag_rounded,
    'UGC ads, product advertisements, testimonials, promotional reels and social media ad creatives.',
    ['Hook-focused editing', 'Product highlights', 'Captions', 'CTA integration'],
  ),
  Service(
    'Brand & Business Videos',
    Icons.business_center_rounded,
    'Business promos, product showcases, personal branding videos and corporate social content.',
    ['Promos', 'Product showcases', 'Personal branding', 'Corporate social'],
  ),
  Service(
    'YouTube Video Editing',
    Icons.smart_display_rounded,
    'Talking-head videos, educational content, vlogs, tutorials and repurposing long-form videos into Shorts.',
    ['Talking-head', 'Tutorials', 'Vlogs', 'Long-form to Shorts'],
  ),
];

const addOnServices = ['Advanced color grading', 'Sound design', 'Background replacement', 'Thumbnail design'];
const localShootNote = 'Local video shooting and on-location business promo shoots are available as an add-on in and around Salem, Tamil Nadu.';

class Project {
  const Project({
    required this.title,
    required this.category,
    required this.description,
    required this.style,
    required this.software,
    required this.videoUrl,
    this.sample = false,
  });
  final String title;
  final String category;
  final String description;
  final String style;
  final String software;

  /// A Google Drive link, YouTube link, or an MP4 (e.g. 'videos/my-edit.mp4').
  final String videoUrl;

  /// Shows a small "Sample" badge. Set to false for Nikhil's real work.
  final bool sample;
}

/// Extracts the file id from any Google Drive share link.
String? driveId(String url) {
  final m = RegExp(r'drive\.google\.com/(?:file/d/|open\?id=)([\w-]+)').firstMatch(url);
  return m?.group(1);
}

/// Extracts the video id from any YouTube or YouTube Shorts link.
String? youTubeId(String url) {
  final m = RegExp(r'(?:youtube\.com/(?:shorts/|watch\?v=|embed/)|youtu\.be/)([\w-]{11})').firstMatch(url);
  return m?.group(1);
}

/// Whether [url] should play inside an embedded iframe (Google Drive or YouTube).
bool isEmbeddableVideo(String url) => driveId(url) != null || youTubeId(url) != null;

/// Drive file IDs whose thumbnails are bundled locally under assets/thumbs/ to avoid Web CORS blocks.
const _bundledDriveThumbs = <String>{
  '1a5G_CB-kVhzCI1UNX4YfFZxtpsCNwVyX',
  '1B9gaXiJANJb7NONGiAPcnKU4hty4isuX',
  '1J4ZsWPzfjpSg5WAHj6YXeAwg0prs9fxq',
  '1zbNtauGtosF2-LI0dVHeTcjphOyGnndc',
  '1_clA5VsTConiTLWMPT2n2SaD9DjytBcC',
  '1xvI62xVaQJNHnipr2WEc9_kHHc1xBtLC',
  '1Wbqmx7KV4Prn2mVmd4IFiTNOLh-s-uOD',
  '1wrcs2ruv3_qMD4G381zO4ltQgqj_gh4X',
  '16fXbRvCVuxOsMD5gA9LJoZse2zLmXtuq',
  '1O7AEqRlQTej2BktPHmGewtwuAx8N8NT2',
  '1ylQ6-uGtBrMSbceo0SyCN7E-NZFLNfDe',
  '1r_KPh0eDYwXNfA1fKrOI-AYKgZqs7MDV',
};

/// Local bundled asset thumbnail path for a Drive project, or null if not bundled.
String? localThumbnailFor(String url) {
  final dId = driveId(url);
  if (dId != null && _bundledDriveThumbs.contains(dId)) return 'assets/thumbs/$dId.jpg';
  return null;
}

/// Remote thumbnail URL for a project (Google Drive or YouTube), or null for MP4 files.
String? thumbnailFor(String url) {
  final dId = driveId(url);
  if (dId != null) return 'https://drive.google.com/thumbnail?id=$dId&sz=w800';
  final ytId = youTubeId(url);
  return ytId == null ? null : 'https://i.ytimg.com/vi/$ytId/hqdefault.jpg';
}

const portfolioCategories = ['All', 'Talking-Head', 'Real Estate', 'UGC / Product Ads', 'Podcast', 'Business Reels', 'Raw & Final'];

const projects = <Project>[
  Project(
    title: 'Talking-Head Retention Edit I',
    category: 'Talking-Head',
    description: 'Punchy talking-head reel with a strong first-second hook, jump cuts, zooms and highlighted captions.',
    style: 'Fast cuts · Animated captions',
    software: 'Premiere Pro',
    videoUrl: 'https://drive.google.com/file/d/1J4ZsWPzfjpSg5WAHj6YXeAwg0prs9fxq/view?usp=drive_link',
  ),
  Project(
    title: 'Talking-Head Retention Edit II',
    category: 'Talking-Head',
    description: 'Story-driven talking-head footage elevated with B-roll, sound effects and kinetic captions.',
    style: 'Hook-first · B-roll',
    software: 'Premiere Pro · After Effects',
    videoUrl: 'https://drive.google.com/file/d/1zbNtauGtosF2-LI0dVHeTcjphOyGnndc/view?usp=drive_link',
  ),
  Project(
    title: 'Talking-Head Retention Edit III',
    category: 'Talking-Head',
    description: 'High-retention talking-head edit with crisp pacing, dynamic zooms, captions and sound design.',
    style: 'Pacing · Sound design',
    software: 'Premiere Pro · After Effects',
    videoUrl: 'https://drive.google.com/file/d/1_clA5VsTConiTLWMPT2n2SaD9DjytBcC/view?usp=drive_link',
  ),
  Project(
    title: 'Real Estate Property Reel I',
    category: 'Real Estate',
    description: 'Property showcase reel with smooth walkthrough cuts, text callouts, music sync and contact CTA.',
    style: 'Walkthrough · Callouts',
    software: 'Premiere Pro',
    videoUrl: 'https://drive.google.com/file/d/1a5G_CB-kVhzCI1UNX4YfFZxtpsCNwVyX/view?usp=drive_link',
  ),
  Project(
    title: 'Real Estate Property Reel II',
    category: 'Real Estate',
    description: 'Dynamic property listing edit paced to beat drops with clean transitions and feature highlights.',
    style: 'Pacing · Text highlights',
    software: 'Premiere Pro · After Effects',
    videoUrl: 'https://drive.google.com/file/d/1B9gaXiJANJb7NONGiAPcnKU4hty4isuX/view?usp=drive_link',
  ),
  Project(
    title: 'UGC Product Ad I',
    category: 'UGC / Product Ads',
    description: 'Hook-first UGC product ad with quick cuts, benefit captions and a clear call to action.',
    style: 'Hook-focused · CTA',
    software: 'Premiere Pro · CapCut',
    videoUrl: 'https://drive.google.com/file/d/1xvI62xVaQJNHnipr2WEc9_kHHc1xBtLC/view?usp=drive_link',
  ),
  Project(
    title: 'UGC Product Ad II',
    category: 'UGC / Product Ads',
    description: 'Scroll-stopping creator product ad paced with speed ramps, SFX and clean color grading.',
    style: 'Speed ramps · Music sync',
    software: 'CapCut · Premiere Pro',
    videoUrl: 'https://drive.google.com/file/d/1Wbqmx7KV4Prn2mVmd4IFiTNOLh-s-uOD/view?usp=drive_link',
  ),
  Project(
    title: 'Podcast to Short Clip',
    category: 'Podcast',
    description: 'Long-form podcast turned into an engaging vertical clip with dynamic captions, speaker cuts and audio polish.',
    style: 'Speaker cuts · Subtitles',
    software: 'Premiere Pro',
    videoUrl: 'https://drive.google.com/file/d/1wrcs2ruv3_qMD4G381zO4ltQgqj_gh4X/view?usp=drive_link',
  ),
  Project(
    title: 'Business Promo Reel I',
    category: 'Business Reels',
    description: 'Brand & business promotional reel with music-synced cuts, smooth transitions and warm color correction.',
    style: 'Music sync · Color',
    software: 'Premiere Pro · DaVinci Resolve',
    videoUrl: 'https://drive.google.com/file/d/16fXbRvCVuxOsMD5gA9LJoZse2zLmXtuq/view?usp=drive_link',
  ),
  Project(
    title: 'Business Promo Reel II',
    category: 'Business Reels',
    description: 'High-impact business showcase reel tailored for brand storytelling, social reach and conversions.',
    style: 'Brand promo · Pacing',
    software: 'Premiere Pro · DaVinci Resolve',
    videoUrl: 'https://drive.google.com/file/d/1O7AEqRlQTej2BktPHmGewtwuAx8N8NT2/view?usp=drive_link',
  ),
  Project(
    title: 'Raw to Final Edit Breakdown I',
    category: 'Raw & Final',
    description: 'Before-and-after transformation showing raw footage shaped with pacing, color, SFX and kinetic captions.',
    style: 'Before & after · SFX',
    software: 'Premiere Pro · After Effects',
    videoUrl: 'https://drive.google.com/file/d/1ylQ6-uGtBrMSbceo0SyCN7E-NZFLNfDe/view?usp=drive_link',
  ),
  Project(
    title: 'Raw to Final Edit Breakdown II',
    category: 'Raw & Final',
    description: 'Raw camera clips turned into a high-retention final cut with motion graphics and seamless transitions.',
    style: 'Motion graphics · Pacing',
    software: 'Premiere Pro · After Effects',
    videoUrl: 'https://drive.google.com/file/d/1r_KPh0eDYwXNfA1fKrOI-AYKgZqs7MDV/view?usp=drive_link',
  ),
];

class CaseStudy {
  const CaseStudy(this.title, this.category, this.brief, this.approach, this.output, this.videoUrl);
  final String title, category, brief, approach, output, videoUrl;
}

const caseStudies = <CaseStudy>[
  CaseStudy(
    'Property Listing Reel',
    'Real-Estate Video Editing',
    'A property listing needed a short reel that shows off the space and brings in enquiries.',
    'Cut the walkthrough footage to music, added text callouts for key features, smooth transitions, color correction and a contact CTA end card.',
    'A vertical listing reel ready for Instagram, YouTube Shorts and WhatsApp status.',
    'https://drive.google.com/file/d/1a5G_CB-kVhzCI1UNX4YfFZxtpsCNwVyX/view?usp=drive_link',
  ),
  CaseStudy(
    'Product Launch UGC Ad',
    'UGC & Video Ads',
    'A product brand had raw creator footage and needed an ad that stops the scroll.',
    'Rebuilt the edit around a hook in the first two seconds, product highlights, benefit captions and a CTA end card.',
    'Ad creative delivered in 9:16 and 1:1 for social placements.',
    'https://drive.google.com/file/d/1xvI62xVaQJNHnipr2WEc9_kHHc1xBtLC/view?usp=drive_link',
  ),
  CaseStudy(
    'Podcast Episode → Clip Series',
    'Podcast Editing',
    'A long podcast episode needed to become a set of short clips for Instagram and YouTube Shorts.',
    'Picked the strongest moments, cut multi-cam to the active speaker, added animated subtitles, B-roll and audio cleanup.',
    'Vertical clips with consistent caption styling, ready to post.',
    'https://drive.google.com/file/d/1wrcs2ruv3_qMD4G381zO4ltQgqj_gh4X/view?usp=drive_link',
  ),
];

class Feature {
  const Feature(this.title, this.body, this.icon);
  final String title, body;
  final IconData icon;
}

const whyChoose = <Feature>[
  Feature('Content-Focused Editing', "Every edit is tailored to the content's purpose, audience and platform.", Icons.center_focus_strong_rounded),
  Feature('Clear Communication', 'Simple communication and regular project updates throughout the process.', Icons.forum_rounded),
  Feature('Reliable Delivery', 'Clear timelines and organized delivery for every project.', Icons.schedule_rounded),
  Feature('Revision Support', 'Revisions based on the agreed project scope.', Icons.published_with_changes_rounded),
  Feature('Worldwide Collaboration', 'Remote editing services for clients across different countries.', Icons.public_rounded),
  Feature('Consistent Content', 'Ongoing editing support for creators and businesses.', Icons.all_inclusive_rounded),
];

const industries = <Feature>[
  Feature('Content Creators', 'YouTubers, influencers and personal brands.', Icons.videocam_rounded),
  Feature('Business Owners', 'Entrepreneurs, coaches and consultants.', Icons.work_rounded),
  Feature('E-commerce Brands', 'Product ads, UGC and promotional videos.', Icons.storefront_rounded),
  Feature('Real Estate', 'Property showcases and real estate reels.', Icons.home_work_rounded),
  Feature('Fitness & Lifestyle', 'Fitness coaches and lifestyle creators.', Icons.fitness_center_rounded),
  Feature('Agencies & Brands', 'Marketing agencies and growing businesses.', Icons.campaign_rounded),
];

const workflow = <Feature>[
  Feature('Project Discussion', "Understand the client's requirements, content style, target audience and expectations.", Icons.chat_bubble_rounded),
  Feature('Footage & Reference Collection', 'Receive raw footage, reference videos, brand assets and editing instructions.', Icons.cloud_upload_rounded),
  Feature('Editing & Production', 'Edit with appropriate cuts, captions, B-rolls, sound design and motion graphics.', Icons.movie_creation_rounded),
  Feature('Review & Feedback', 'Share a preview and collect client feedback.', Icons.rate_review_rounded),
  Feature('Final Delivery', 'Complete agreed revisions and deliver the final video in the required format.', Icons.rocket_launch_rounded),
];

class Software {
  const Software(this.name, this.short, this.area, this.color);
  final String name, short, area;
  final Color color;
}

const software = <Software>[
  Software('Adobe Premiere Pro', 'Pr', 'Video editing', Color(0xFF9999FF)),
  Software('Adobe After Effects', 'Ae', 'Motion graphics and animation', Color(0xFFCF96FD)),
  Software('DaVinci Resolve', 'DR', 'Color grading', Color(0xFFFF6B6B)),
  Software('CapCut', 'Cc', 'Short-form editing', Color(0xFFFFFFFF)),
];

// No testimonials yet, so the brief asks for "What You Can Expect".
const expectations = <Feature>[
  Feature('A clear brief, upfront', 'We agree on style, length, platform and timeline before any editing starts.', Icons.assignment_turned_in_rounded),
  Feature('Edits built for the platform', 'Hooks, captions and pacing that suit Reels, Shorts, YouTube or ads.', Icons.tune_rounded),
  Feature('Previews before final', 'You review a preview and share feedback before final delivery.', Icons.visibility_rounded),
  Feature('Files ready to post', 'Final videos delivered in the format and aspect ratio you need.', Icons.download_done_rounded),
];

class CurrencyOption {
  const CurrencyOption({
    required this.code,
    required this.symbol,
    required this.label,
    required this.countryLabel,
    required this.monthlyPrices,
    required this.singlePrices,
    required this.customMonthlyLabel,
  });
  final String code;
  final String symbol;
  final String label;
  final String countryLabel;
  final (String, String, String) monthlyPrices;
  final (String, String, String) singlePrices;
  final String customMonthlyLabel;
}

/// Official country/currency pricing table (Monthly 20 Reels & Single Reel).
const currencies = <CurrencyOption>[
  CurrencyOption(
    code: 'USD',
    symbol: '\$',
    label: 'USA – USD (\$)',
    countryLabel: 'United States (USD)',
    monthlyPrices: ('\$149', '\$229', '\$329'),
    singlePrices: ('\$10', '\$15', '\$22'),
    customMonthlyLabel: '\$330+',
  ),
  CurrencyOption(
    code: 'EUR',
    symbol: '€',
    label: 'Europe – EUR (€)',
    countryLabel: 'Europe (EUR)',
    monthlyPrices: ('€139', '€219', '€319'),
    singlePrices: ('€10', '€14', '€21'),
    customMonthlyLabel: '€320+',
  ),
  CurrencyOption(
    code: 'GBP',
    symbol: '£',
    label: 'UK – GBP (£)',
    countryLabel: 'United Kingdom (GBP)',
    monthlyPrices: ('£119', '£179', '£259'),
    singlePrices: ('£8', '£12', '£17'),
    customMonthlyLabel: '£260+',
  ),
  CurrencyOption(
    code: 'AED',
    symbol: 'AED ',
    label: 'UAE – AED',
    countryLabel: 'UAE (AED)',
    monthlyPrices: ('AED 549', 'AED 849', 'AED 1,199'),
    singlePrices: ('AED 37', 'AED 55', 'AED 81'),
    customMonthlyLabel: 'AED 1,200+',
  ),
  CurrencyOption(
    code: 'CAD',
    symbol: 'C\$',
    label: 'Canada – CAD (C\$)',
    countryLabel: 'Canada (CAD)',
    monthlyPrices: ('C\$219', 'C\$329', 'C\$479'),
    singlePrices: ('C\$14', 'C\$22', 'C\$32'),
    customMonthlyLabel: 'C\$480+',
  ),
  CurrencyOption(
    code: 'AUD',
    symbol: 'A\$',
    label: 'Australia – AUD (A\$)',
    countryLabel: 'Australia (AUD)',
    monthlyPrices: ('A\$229', 'A\$349', 'A\$499'),
    singlePrices: ('A\$15', 'A\$23', 'A\$34'),
    customMonthlyLabel: 'A\$500+',
  ),
  CurrencyOption(
    code: 'SGD',
    symbol: 'S\$',
    label: 'Singapore – SGD (S\$)',
    countryLabel: 'Singapore (SGD)',
    monthlyPrices: ('S\$199', 'S\$299', 'S\$429'),
    singlePrices: ('S\$13', 'S\$20', 'S\$29'),
    customMonthlyLabel: 'S\$430+',
  ),
  CurrencyOption(
    code: 'INR',
    symbol: '₹',
    label: 'India – INR (₹)',
    countryLabel: 'India (INR)',
    monthlyPrices: ('₹8,999', '₹14,999', '₹22,000'),
    singlePrices: ('₹499', '₹799', '₹1,499'),
    customMonthlyLabel: '₹22,000+',
  ),
];

CurrencyOption currencyForCountry(String? country) => switch (country) {
  'Germany' || 'France' || 'Netherlands' => currencies[1],
  'United Kingdom' => currencies[2],
  'United Arab Emirates' => currencies[3],
  'Canada' => currencies[4],
  'Australia' => currencies[5],
  'Singapore' => currencies[6],
  'India' => currencies[7],
  _ => currencies[0],
};

String priceForTier(String tierName, {required bool monthly, required CurrencyOption currency}) {
  final tuple = monthly ? currency.monthlyPrices : currency.singlePrices;
  return switch (tierName) {
    'Basic' => tuple.$1,
    'Standard' => tuple.$2,
    'Premium' => tuple.$3,
    _ => tuple.$1,
  };
}

List<String> budgetsFor({required CurrencyOption currency, required bool monthly}) {
  final m = currency.monthlyPrices;
  final s = currency.singlePrices;
  if (monthly) {
    return [
      '${m.$1} / month (Basic · 20 reels)',
      '${m.$2} / month (Standard · 20 reels)',
      '${m.$3} / month (Premium · 20 reels)',
      '${currency.customMonthlyLabel} / month (Custom retainer)',
      'Not sure yet',
    ];
  }
  return [
    '${s.$1} (Basic single reel)',
    '${s.$2} (Standard single reel)',
    '${s.$3} (Premium single reel)',
    '${s.$3} – ${m.$1} (Multi-reel / Custom edit)',
    'Not sure yet',
  ];
}

/// Shared pricing selection so Pricing and Enquiry Form stay in sync.
final selectedCurrencyNotifier = ValueNotifier<CurrencyOption>(currencies.first);
final selectedPlanNotifier = ValueNotifier<({bool monthly, String tierName})?>(null);

class PriceTier {
  const PriceTier(this.name, this.price, this.features, {this.highlight = false});
  final String name, price;
  final List<String> features;
  final bool highlight;
}

const monthlyPricing = <PriceTier>[
  PriceTier('Basic', '\$149', [
    '20 Reels per Month',
    'Clean cuts',
    'Simple captions',
    'Basic sound effects',
    'Basic transitions',
    'Up to 60 seconds each',
    '3 Revisions',
  ]),
  PriceTier('Standard', '\$229', [
    '20 Reels per Month',
    'Smooth transitions',
    'Basic color correction',
    'Sound effects',
    'Animated captions & highlighted words',
    'Up to 60 seconds each',
    '3 Revisions',
  ], highlight: true),
  PriceTier('Premium', '\$329', [
    '20 Reels per Month',
    'Advanced editing (fast cuts, zooms, effects, motion graphics)',
    'High-quality captions',
    'Professional color grading',
    'Sound effects & music sync',
    'Up to 60 seconds each',
    '3 Revisions',
  ]),
];

const singleReelPricing = <PriceTier>[
  PriceTier('Basic', '\$10', [
    'Clean cuts',
    'Simple captions',
    'Basic transitions',
    'Basic sound effects',
    'Up to 60 seconds per reel',
    '3 Revisions',
  ]),
  PriceTier('Standard', '\$15', [
    'Smooth transitions',
    'Animated captions & highlighted words',
    'Basic color correction',
    'Sound effects',
    'Up to 60 seconds per reel',
    '3 Revisions',
  ], highlight: true),
  PriceTier('Premium', '\$22', [
    'Advanced editing (fast cuts, zooms, effects, motion graphics)',
    'High-quality captions',
    'Professional color grading',
    'Sound effects & music sync',
    'Up to 60 seconds per reel',
    '3 Revisions',
  ]),
];

const faqs = <(String, String)>[
  ('Do you work with international clients?', 'Yes. I provide remote video editing services to clients worldwide.'),
  (
    'What type of videos do you edit?',
    'I specialize in real-estate videos, short-form videos, YouTube content, podcasts, UGC ads, talking-head videos and business promotional content.',
  ),
  ('How do I share my raw footage?', 'You can share your footage through Google Drive or another mutually agreed file-sharing platform.'),
  (
    'How long does video editing take?',
    'Delivery time depends on video duration, complexity and project requirements. The timeline will be discussed before starting.',
  ),
  ('Do you offer monthly editing packages?', 'Yes. Monthly editing packages are available for creators and businesses that need consistent video content.'),
  ('Do you provide revisions?', 'Yes. Revisions are provided according to the agreed project scope.'),
  ('How can I get started?', 'Contact me through the website or email with your project requirements.'),
];

const contactCta =
    "Have a project in mind? Whether you're a content creator, business owner or growing brand, I'd love to help "
    'bring your content to life through professional video editing. Tell me about your project, and let\'s create something impactful.';

const countries = [
  'United States',
  'India',
  'United Kingdom',
  'Canada',
  'Australia',
  'United Arab Emirates',
  'Singapore',
  'Germany',
  'France',
  'Netherlands',
  'New Zealand',
  'Malaysia',
  'Sri Lanka',
  'Saudi Arabia',
  'Other',
];
