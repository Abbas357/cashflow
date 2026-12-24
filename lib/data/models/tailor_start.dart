/// A picture of where the tape goes: which side of the figure it is on, and one line on how to take it.
class TailorPicture {
  final String label;
  final bool back;
  final String how;

  const TailorPicture(this.label, this.how, {this.back = false});
}

/// The code is the picture's file name in `assets/tailor/`, after the figure's.
const tailorPictures = <String, TailorPicture>{
  'kameez_length': TailorPicture('Kameez length', 'From the top of the shoulder beside the neck, straight down the front to where the hem will end.'),
  'shirt_length': TailorPicture('Shirt length', 'From the top of the shoulder beside the neck, down the front to the bottom of the shirt.'),
  'waistcoat_length': TailorPicture('Waistcoat length', 'From the top of the shoulder beside the neck, down the front to just below the waist.'),
  'coat_length': TailorPicture('Coat length', 'From the bone at the base of the neck, straight down the middle of the back to where the coat will end.', back: true),
  'abaya_length': TailorPicture('Abaya length', 'From the top of the shoulder beside the neck, down the front to the ankle, standing straight.'),
  'shoulder': TailorPicture('Shoulder', 'Across the back, from the bone at the end of one shoulder to the other.', back: true),
  'chest': TailorPicture('Chest or bust', 'Around the fullest part of the chest, under the arms, one finger loose.'),
  'waist': TailorPicture('Waist', 'Around the narrowest part of the body, one finger loose. Do not hold the breath in.'),
  'hip': TailorPicture('Hip', 'Around the fullest part of the hips, feet together, one finger loose.'),
  'hem': TailorPicture('Hem width', 'Straight across the bottom of the kameez, from one side seam to the other.'),
  'abaya_hem': TailorPicture('Abaya hem width', 'Straight across the bottom of the abaya or frock, from one side to the other.'),
  'sleeve': TailorPicture('Sleeve', 'From the bone at the end of the shoulder, along the outside of the arm to the wrist.'),
  'armhole': TailorPicture('Armhole', 'Around the shoulder joint, over the top and under the arm, two fingers loose.'),
  'cuff': TailorPicture('Cuff', 'Around the wrist, with room for the hand to pass if there is no button.'),
  'neck': TailorPicture('Neck', 'Around the neck where the collar sits, with one finger inside the tape.'),
  'neck_front': TailorPicture('Front neck depth', 'From the top of the shoulder beside the neck, down the front to the lowest point of the neckline.'),
  'neck_back': TailorPicture('Back neck depth', 'From the bone at the base of the neck, down the back to the lowest point of the neckline.', back: true),
  'across_back': TailorPicture('Across the back', 'Across the shoulder blades, from one arm crease to the other, arms hanging loose.', back: true),
  'trouser_waist': TailorPicture('Trouser waist', 'Around the body where the trousers or shalwar will be worn, one finger loose.'),
  'leg_length': TailorPicture('Trouser length', 'From where the waistband sits, down the outside of the leg to the ankle.'),
  'inside_leg': TailorPicture('Inside leg', 'From the top of the inside of the leg, straight down to the ankle.'),
  'thigh': TailorPicture('Thigh', 'Around the fullest part of the thigh, one finger loose.'),
  'knee': TailorPicture('Knee', 'Around the knee, standing straight.'),
  'rise': TailorPicture('Rise', 'From the middle of the waistband at the front, down to the seam between the legs.'),
  'shalwar_width': TailorPicture('Shalwar width', 'Straight across the shalwar at its widest, from one side to the other.'),
  'bottom': TailorPicture('Bottom', 'Around the bottom of the leg opening, at the ankle.'),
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

const tailorStart = <StartGarment>[
  StartGarment(
    'kameez',
    'Kameez or kurta',
    ['Collar/Ban', 'Cuff/Open sleeve', 'Side pockets', 'Front pocket', 'Round hem/Straight hem', 'Loose/Fitted'],
    [
      ('length', 'Length', 'kameez_length'),
      ('shoulder', 'Shoulder', 'shoulder'),
      ('chest', 'Chest', 'chest'),
      ('waist', 'Waist', 'waist'),
      ('hem', 'Hem width', 'hem'),
      ('sleeve', 'Sleeve', 'sleeve'),
      ('armhole', 'Armhole', 'armhole'),
      ('cuff', 'Cuff', 'cuff'),
      ('neck', 'Neck', 'neck'),
    ],
  ),
  StartGarment(
    'shalwar',
    'Shalwar',
    ['Side pocket', 'Elastic/Drawstring', 'Loose/Fitted'],
    [
      ('length', 'Length', 'leg_length'),
      ('waist', 'Waist', 'trouser_waist'),
      ('width', 'Width', 'shalwar_width'),
      ('rise', 'Rise', 'rise'),
      ('bottom', 'Bottom', 'bottom'),
    ],
  ),
  StartGarment(
    'trousers',
    'Trousers',
    ['Pleats/Flat front', 'Side pockets', 'Back pocket', 'Turn up', 'Loose/Fitted'],
    [
      ('length', 'Length', 'leg_length'),
      ('inside_leg', 'Inside leg', 'inside_leg'),
      ('waist', 'Waist', 'trouser_waist'),
      ('hip', 'Hip', 'hip'),
      ('thigh', 'Thigh', 'thigh'),
      ('knee', 'Knee', 'knee'),
      ('rise', 'Rise', 'rise'),
      ('bottom', 'Bottom', 'bottom'),
    ],
  ),
  StartGarment(
    'shirt',
    'Shirt',
    ['Full sleeve/Half sleeve', 'Front pocket', 'Round hem/Straight hem', 'Loose/Fitted'],
    [
      ('length', 'Length', 'shirt_length'),
      ('shoulder', 'Shoulder', 'shoulder'),
      ('chest', 'Chest', 'chest'),
      ('waist', 'Waist', 'waist'),
      ('sleeve', 'Sleeve', 'sleeve'),
      ('cuff', 'Cuff', 'cuff'),
      ('neck', 'Neck', 'neck'),
    ],
  ),
  StartGarment(
    'waistcoat',
    'Waistcoat',
    ['Ban/V neck', 'Front pockets', 'Back strap', 'Loose/Fitted'],
    [
      ('length', 'Length', 'waistcoat_length'),
      ('shoulder', 'Shoulder', 'shoulder'),
      ('chest', 'Chest', 'chest'),
      ('waist', 'Waist', 'waist'),
      ('neck', 'Neck', 'neck'),
    ],
  ),
  StartGarment(
    'coat',
    'Coat or sherwani',
    ['Ban/Lapel', 'Single breasted/Double breasted', 'Side vents/Back vent', 'Loose/Fitted'],
    [
      ('length', 'Length', 'coat_length'),
      ('shoulder', 'Shoulder', 'shoulder'),
      ('chest', 'Chest', 'chest'),
      ('waist', 'Waist', 'waist'),
      ('hip', 'Hip', 'hip'),
      ('sleeve', 'Sleeve', 'sleeve'),
      ('cuff', 'Cuff', 'cuff'),
      ('across_back', 'Across the back', 'across_back'),
      ('neck', 'Neck', 'neck'),
    ],
  ),
  StartGarment(
    'womens_suit',
    "Women's suit",
    ['Round neck/V neck/Ban', 'Cuff/Open sleeve', 'Side slits', 'Round hem/Straight hem', 'Trousers/Shalwar', 'Lining', 'Loose/Fitted'],
    [
      ('length', 'Length', 'kameez_length'),
      ('shoulder', 'Shoulder', 'shoulder'),
      ('bust', 'Bust', 'chest'),
      ('waist', 'Waist', 'waist'),
      ('hip', 'Hip', 'hip'),
      ('hem', 'Hem width', 'hem'),
      ('sleeve', 'Sleeve', 'sleeve'),
      ('armhole', 'Armhole', 'armhole'),
      ('neck_front', 'Front neck depth', 'neck_front'),
      ('neck_back', 'Back neck depth', 'neck_back'),
      ('trouser_length', 'Trouser length', 'leg_length'),
      ('bottom', 'Bottom', 'bottom'),
    ],
  ),
  StartGarment(
    'abaya',
    'Abaya or frock',
    ['Open front/Closed front', 'Cuff/Open sleeve', 'Pockets', 'Lining', 'Loose/Fitted'],
    [
      ('length', 'Length', 'abaya_length'),
      ('shoulder', 'Shoulder', 'shoulder'),
      ('bust', 'Bust', 'chest'),
      ('waist', 'Waist', 'waist'),
      ('hip', 'Hip', 'hip'),
      ('sleeve', 'Sleeve', 'sleeve'),
      ('hem', 'Hem width', 'abaya_hem'),
    ],
  ),
];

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
