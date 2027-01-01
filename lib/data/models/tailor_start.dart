import '../../l10n/tailor_texts.dart';

/// A picture of where the tape goes: which side of the figure it is on, and one line on how to take it.
class TailorPicture {
  final String Function(TailorTexts t) _label;
  final String Function(TailorTexts t) _how;
  final bool back;

  const TailorPicture(this._label, this._how, {this.back = false});

  String get label => _label(tailorWords);
  String get how => _how(tailorWords);
}

/// The code is the picture's file name in `assets/tailor/`, after the figure's.
final tailorPictures = <String, TailorPicture>{
  'kameez_length': TailorPicture((t) => t.partKameezLength, (t) => t.howKameezLength),
  'shirt_length': TailorPicture((t) => t.partShirtLength, (t) => t.howShirtLength),
  'waistcoat_length': TailorPicture((t) => t.partWaistcoatLength, (t) => t.howWaistcoatLength),
  'coat_length': TailorPicture((t) => t.partCoatLength, (t) => t.howCoatLength, back: true),
  'abaya_length': TailorPicture((t) => t.partAbayaLength, (t) => t.howAbayaLength),
  'shoulder': TailorPicture((t) => t.partShoulder, (t) => t.howShoulder, back: true),
  'chest': TailorPicture((t) => t.partChestOrBust, (t) => t.howChest),
  'waist': TailorPicture((t) => t.partWaist, (t) => t.howWaist),
  'hip': TailorPicture((t) => t.partHip, (t) => t.howHip),
  'hem': TailorPicture((t) => t.partHemWidth, (t) => t.howHem),
  'abaya_hem': TailorPicture((t) => t.partAbayaHemWidth, (t) => t.howAbayaHem),
  'sleeve': TailorPicture((t) => t.partSleeve, (t) => t.howSleeve),
  'armhole': TailorPicture((t) => t.partArmhole, (t) => t.howArmhole),
  'cuff': TailorPicture((t) => t.partCuff, (t) => t.howCuff),
  'neck': TailorPicture((t) => t.partNeck, (t) => t.howNeck),
  'neck_front': TailorPicture((t) => t.partFrontNeckDepth, (t) => t.howNeckFront),
  'neck_back': TailorPicture((t) => t.partBackNeckDepth, (t) => t.howNeckBack, back: true),
  'across_back': TailorPicture((t) => t.partAcrossTheBack, (t) => t.howAcrossBack, back: true),
  'trouser_waist': TailorPicture((t) => t.partTrouserWaist, (t) => t.howTrouserWaist),
  'leg_length': TailorPicture((t) => t.partTrouserLength, (t) => t.howLegLength),
  'inside_leg': TailorPicture((t) => t.partInsideLeg, (t) => t.howInsideLeg),
  'thigh': TailorPicture((t) => t.partThigh, (t) => t.howThigh),
  'knee': TailorPicture((t) => t.partKnee, (t) => t.howKnee),
  'rise': TailorPicture((t) => t.partRise, (t) => t.howRise),
  'shalwar_width': TailorPicture((t) => t.partShalwarWidth, (t) => t.howShalwarWidth),
  'bottom': TailorPicture((t) => t.partBottom, (t) => t.howBottom),
};

typedef StartField = (String code, String name, String picture);

/// What a new shop starts with. The codes make the ids, so they never change; the words can.
class StartGarment {
  final String code;
  final String name;
  final List<String> styles;
  final List<StartField> fields;

  const StartGarment(this.code, this.name, this.styles, this.fields);
}

/// Written in the language of the moment when the shop is set up; from then on they are the shop's own.
List<StartGarment> get tailorStart {
  final t = tailorWords;
  return [
    StartGarment(
      'kameez',
      t.startKameez,
      [t.styleCollarBan, t.styleCuffOpenSleeve, t.styleSidePockets, t.styleFrontPocket, t.styleRoundHemStraightHem, t.styleLooseFitted],
      [
        ('length', t.partLength, 'kameez_length'),
        ('shoulder', t.partShoulder, 'shoulder'),
        ('chest', t.partChest, 'chest'),
        ('waist', t.partWaist, 'waist'),
        ('hem', t.partHemWidth, 'hem'),
        ('sleeve', t.partSleeve, 'sleeve'),
        ('armhole', t.partArmhole, 'armhole'),
        ('cuff', t.partCuff, 'cuff'),
        ('neck', t.partNeck, 'neck'),
      ],
    ),
    StartGarment(
      'shalwar',
      t.startShalwar,
      [t.styleSidePocket, t.styleElasticDrawstring, t.styleLooseFitted],
      [
        ('length', t.partLength, 'leg_length'),
        ('waist', t.partWaist, 'trouser_waist'),
        ('width', t.partWidth, 'shalwar_width'),
        ('rise', t.partRise, 'rise'),
        ('bottom', t.partBottom, 'bottom'),
      ],
    ),
    StartGarment(
      'trousers',
      t.startTrousers,
      [t.stylePleatsFlatFront, t.styleSidePockets, t.styleBackPocket, t.styleTurnUp, t.styleLooseFitted],
      [
        ('length', t.partLength, 'leg_length'),
        ('inside_leg', t.partInsideLeg, 'inside_leg'),
        ('waist', t.partWaist, 'trouser_waist'),
        ('hip', t.partHip, 'hip'),
        ('thigh', t.partThigh, 'thigh'),
        ('knee', t.partKnee, 'knee'),
        ('rise', t.partRise, 'rise'),
        ('bottom', t.partBottom, 'bottom'),
      ],
    ),
    StartGarment(
      'shirt',
      t.startShirt,
      [t.styleFullSleeveHalfSleeve, t.styleFrontPocket, t.styleRoundHemStraightHem, t.styleLooseFitted],
      [
        ('length', t.partLength, 'shirt_length'),
        ('shoulder', t.partShoulder, 'shoulder'),
        ('chest', t.partChest, 'chest'),
        ('waist', t.partWaist, 'waist'),
        ('sleeve', t.partSleeve, 'sleeve'),
        ('cuff', t.partCuff, 'cuff'),
        ('neck', t.partNeck, 'neck'),
      ],
    ),
    StartGarment(
      'waistcoat',
      t.startWaistcoat,
      [t.styleBanVNeck, t.styleFrontPockets, t.styleBackStrap, t.styleLooseFitted],
      [
        ('length', t.partLength, 'waistcoat_length'),
        ('shoulder', t.partShoulder, 'shoulder'),
        ('chest', t.partChest, 'chest'),
        ('waist', t.partWaist, 'waist'),
        ('neck', t.partNeck, 'neck'),
      ],
    ),
    StartGarment(
      'coat',
      t.startCoat,
      [t.styleBanLapel, t.styleSingleBreastedDoubleBreasted, t.styleSideVentsBackVent, t.styleLooseFitted],
      [
        ('length', t.partLength, 'coat_length'),
        ('shoulder', t.partShoulder, 'shoulder'),
        ('chest', t.partChest, 'chest'),
        ('waist', t.partWaist, 'waist'),
        ('hip', t.partHip, 'hip'),
        ('sleeve', t.partSleeve, 'sleeve'),
        ('cuff', t.partCuff, 'cuff'),
        ('across_back', t.partAcrossTheBack, 'across_back'),
        ('neck', t.partNeck, 'neck'),
      ],
    ),
    StartGarment(
      'womens_suit',
      t.startWomensSuit,
      [t.styleRoundNeckVNeckBan, t.styleCuffOpenSleeve, t.styleSideSlits, t.styleRoundHemStraightHem, t.styleTrousersShalwar, t.styleLining, t.styleLooseFitted],
      [
        ('length', t.partLength, 'kameez_length'),
        ('shoulder', t.partShoulder, 'shoulder'),
        ('bust', t.partBust, 'chest'),
        ('waist', t.partWaist, 'waist'),
        ('hip', t.partHip, 'hip'),
        ('hem', t.partHemWidth, 'hem'),
        ('sleeve', t.partSleeve, 'sleeve'),
        ('armhole', t.partArmhole, 'armhole'),
        ('neck_front', t.partFrontNeckDepth, 'neck_front'),
        ('neck_back', t.partBackNeckDepth, 'neck_back'),
        ('trouser_length', t.partTrouserLength, 'leg_length'),
        ('bottom', t.partBottom, 'bottom'),
      ],
    ),
    StartGarment(
      'abaya',
      t.startAbaya,
      [t.styleOpenFrontClosedFront, t.styleCuffOpenSleeve, t.stylePockets, t.styleLining, t.styleLooseFitted],
      [
        ('length', t.partLength, 'abaya_length'),
        ('shoulder', t.partShoulder, 'shoulder'),
        ('bust', t.partBust, 'chest'),
        ('waist', t.partWaist, 'waist'),
        ('hip', t.partHip, 'hip'),
        ('sleeve', t.partSleeve, 'sleeve'),
        ('hem', t.partHemWidth, 'abaya_hem'),
      ],
    ),
  ];
}

/// The words tailors in Pakistan use, shown small beside the English there.
const _local = {
  'length': 'lambai',
  'shoulder': 'teera',
  'chest': 'chhati',
  'waist': 'kamar',
  'hem width': 'ghera',
  'width': 'ghera',
  'sleeve': 'bazu',
  'neck': 'gala',
  'rise': 'asan',
  'bottom': 'paincha',
};

String localWord(String field, String country) => country == 'PK' ? _local[field.trim().toLowerCase()] ?? '' : '';
