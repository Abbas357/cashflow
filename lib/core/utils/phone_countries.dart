/// How a country writes its phone numbers. The countries are those of `currencies`, read on 2026-12-30 in Google's data:
/// https://github.com/google/libphonenumber/blob/master/resources/PhoneNumberMetadata.xml
class PhoneCountry {
  final String code;
  final String name;
  final String calling;

  /// What a local number starts with and an international one leaves out. Empty where there is none, as in Ivory Coast: the 0 there is part of the number.
  final String trunk;

  /// How many digits a number has without both.
  final int shortest;
  final int longest;

  const PhoneCountry(this.code, this.name, this.calling, this.trunk, this.shortest, this.longest);

  String get label => '$name (+$calling)';

  bool _whole(String local) => local.length >= shortest && local.length <= longest;

  /// [digits], typed without a plus, as WhatsApp wants them. Null when no number here is that long: two in one field, for example.
  String? international(String digits) {
    final coded = digits.startsWith(calling) && _whole(digits.substring(calling.length));
    if (coded && digits.length >= 11) return digits;
    final local = [
      if (trunk.isNotEmpty && digits.startsWith(trunk)) digits.substring(trunk.length),
      // In Russia an area code can start with the 8 as well.
      if (trunk.isEmpty || trunk == '8' || !digits.startsWith(trunk)) digits,
    ].where(_whole).firstOrNull;
    if (local == null) return coded ? digits : null;
    // WhatsApp wants a 9 before an Argentine area code, and none is 15.
    if (code == 'AR' && local.length == 10) return local.startsWith('15') ? null : '549$local';
    return '$calling$local';
  }

  static PhoneCountry? byCode(String? code) => phoneCountries.where((c) => c.code == code).firstOrNull;
}

const phoneCountries = <PhoneCountry>[
  PhoneCountry('AF', 'Afghanistan', '93', '0', 9, 9),
  PhoneCountry('DZ', 'Algeria', '213', '0', 8, 9),
  PhoneCountry('AR', 'Argentina', '54', '0', 10, 11),
  PhoneCountry('AU', 'Australia', '61', '0', 9, 9),
  PhoneCountry('AT', 'Austria', '43', '0', 4, 13),
  PhoneCountry('BH', 'Bahrain', '973', '', 8, 8),
  PhoneCountry('BD', 'Bangladesh', '880', '0', 6, 10),
  PhoneCountry('BE', 'Belgium', '32', '0', 8, 9),
  PhoneCountry('BJ', 'Benin', '229', '', 10, 10),
  PhoneCountry('BT', 'Bhutan', '975', '', 7, 8),
  PhoneCountry('BR', 'Brazil', '55', '0', 10, 11),
  PhoneCountry('BF', 'Burkina Faso', '226', '', 8, 8),
  PhoneCountry('CA', 'Canada', '1', '1', 10, 10),
  PhoneCountry('CL', 'Chile', '56', '', 9, 9),
  PhoneCountry('CN', 'China', '86', '0', 7, 11),
  PhoneCountry('CO', 'Colombia', '57', '0', 8, 10),
  PhoneCountry('HR', 'Croatia', '385', '0', 8, 9),
  PhoneCountry('CY', 'Cyprus', '357', '', 8, 8),
  PhoneCountry('CZ', 'Czechia', '420', '', 9, 9),
  PhoneCountry('DK', 'Denmark', '45', '', 8, 8),
  PhoneCountry('EC', 'Ecuador', '593', '0', 8, 9),
  PhoneCountry('EG', 'Egypt', '20', '0', 8, 10),
  PhoneCountry('SV', 'El Salvador', '503', '', 8, 8),
  PhoneCountry('EE', 'Estonia', '372', '', 7, 8),
  PhoneCountry('ET', 'Ethiopia', '251', '0', 9, 9),
  PhoneCountry('FO', 'Faroe Islands', '298', '', 6, 6),
  PhoneCountry('FI', 'Finland', '358', '0', 5, 10),
  PhoneCountry('FR', 'France', '33', '0', 9, 9),
  PhoneCountry('DE', 'Germany', '49', '0', 5, 15),
  PhoneCountry('GH', 'Ghana', '233', '0', 9, 9),
  PhoneCountry('GR', 'Greece', '30', '', 10, 10),
  PhoneCountry('GL', 'Greenland', '299', '', 6, 6),
  PhoneCountry('GG', 'Guernsey', '44', '0', 10, 10),
  PhoneCountry('GN', 'Guinea', '224', '', 8, 9),
  PhoneCountry('GW', 'Guinea-Bissau', '245', '', 9, 9),
  PhoneCountry('HK', 'Hong Kong', '852', '', 8, 8),
  PhoneCountry('HU', 'Hungary', '36', '06', 8, 9),
  PhoneCountry('IN', 'India', '91', '0', 10, 10),
  PhoneCountry('ID', 'Indonesia', '62', '0', 7, 12),
  PhoneCountry('IR', 'Iran', '98', '0', 6, 10),
  PhoneCountry('IQ', 'Iraq', '964', '0', 8, 10),
  PhoneCountry('IE', 'Ireland', '353', '0', 7, 10),
  PhoneCountry('IM', 'Isle of Man', '44', '0', 10, 10),
  PhoneCountry('IL', 'Israel', '972', '0', 8, 12),
  PhoneCountry('IT', 'Italy', '39', '', 6, 12),
  PhoneCountry('CI', 'Ivory Coast', '225', '', 10, 10),
  PhoneCountry('JP', 'Japan', '81', '0', 9, 10),
  PhoneCountry('JE', 'Jersey', '44', '0', 10, 10),
  PhoneCountry('JO', 'Jordan', '962', '0', 8, 9),
  PhoneCountry('KZ', 'Kazakhstan', '7', '8', 10, 10),
  PhoneCountry('KE', 'Kenya', '254', '0', 7, 9),
  PhoneCountry('KW', 'Kuwait', '965', '', 8, 8),
  PhoneCountry('LV', 'Latvia', '371', '', 8, 8),
  PhoneCountry('LS', 'Lesotho', '266', '', 8, 8),
  PhoneCountry('LI', 'Liechtenstein', '423', '0', 7, 9),
  PhoneCountry('LT', 'Lithuania', '370', '0', 8, 8),
  PhoneCountry('LU', 'Luxembourg', '352', '', 4, 11),
  PhoneCountry('MY', 'Malaysia', '60', '0', 8, 10),
  PhoneCountry('ML', 'Mali', '223', '', 8, 8),
  PhoneCountry('MT', 'Malta', '356', '', 8, 8),
  PhoneCountry('MX', 'Mexico', '52', '', 10, 10),
  PhoneCountry('MC', 'Monaco', '377', '0', 8, 9),
  PhoneCountry('ME', 'Montenegro', '382', '0', 8, 8),
  PhoneCountry('MA', 'Morocco', '212', '0', 9, 9),
  PhoneCountry('MM', 'Myanmar', '95', '0', 6, 10),
  PhoneCountry('NA', 'Namibia', '264', '0', 8, 9),
  PhoneCountry('NP', 'Nepal', '977', '0', 8, 10),
  PhoneCountry('NL', 'Netherlands', '31', '0', 9, 11),
  PhoneCountry('NZ', 'New Zealand', '64', '0', 8, 10),
  PhoneCountry('NE', 'Niger', '227', '', 8, 8),
  PhoneCountry('NG', 'Nigeria', '234', '0', 10, 10),
  PhoneCountry('NO', 'Norway', '47', '', 8, 8),
  PhoneCountry('OM', 'Oman', '968', '', 8, 8),
  PhoneCountry('PK', 'Pakistan', '92', '0', 9, 10),
  PhoneCountry('PS', 'Palestine', '970', '0', 8, 9),
  PhoneCountry('PE', 'Peru', '51', '0', 8, 9),
  PhoneCountry('PH', 'Philippines', '63', '0', 6, 10),
  PhoneCountry('PL', 'Poland', '48', '', 7, 9),
  PhoneCountry('PT', 'Portugal', '351', '', 9, 9),
  PhoneCountry('PR', 'Puerto Rico', '1', '1', 10, 10),
  PhoneCountry('QA', 'Qatar', '974', '', 8, 8),
  PhoneCountry('RO', 'Romania', '40', '0', 6, 9),
  PhoneCountry('RU', 'Russia', '7', '8', 10, 10),
  PhoneCountry('SA', 'Saudi Arabia', '966', '0', 9, 9),
  PhoneCountry('SN', 'Senegal', '221', '', 9, 9),
  PhoneCountry('SG', 'Singapore', '65', '', 8, 8),
  PhoneCountry('SK', 'Slovakia', '421', '0', 6, 9),
  PhoneCountry('SI', 'Slovenia', '386', '0', 8, 8),
  PhoneCountry('ZA', 'South Africa', '27', '0', 5, 9),
  PhoneCountry('KR', 'South Korea', '82', '0', 5, 10),
  PhoneCountry('ES', 'Spain', '34', '', 9, 9),
  PhoneCountry('LK', 'Sri Lanka', '94', '0', 9, 9),
  PhoneCountry('SE', 'Sweden', '46', '0', 7, 9),
  PhoneCountry('CH', 'Switzerland', '41', '0', 9, 9),
  PhoneCountry('TW', 'Taiwan', '886', '0', 8, 9),
  PhoneCountry('TZ', 'Tanzania', '255', '0', 9, 9),
  PhoneCountry('TH', 'Thailand', '66', '0', 8, 9),
  PhoneCountry('TL', 'Timor-Leste', '670', '', 7, 8),
  PhoneCountry('TG', 'Togo', '228', '', 8, 8),
  PhoneCountry('TN', 'Tunisia', '216', '', 8, 8),
  PhoneCountry('TR', 'Turkey', '90', '0', 10, 10),
  PhoneCountry('UG', 'Uganda', '256', '0', 9, 9),
  PhoneCountry('UA', 'Ukraine', '380', '0', 9, 9),
  PhoneCountry('AE', 'United Arab Emirates', '971', '0', 8, 9),
  PhoneCountry('GB', 'United Kingdom', '44', '0', 9, 10),
  PhoneCountry('US', 'United States', '1', '1', 10, 10),
  PhoneCountry('UZ', 'Uzbekistan', '998', '', 9, 9),
  PhoneCountry('VN', 'Vietnam', '84', '0', 9, 10),
  PhoneCountry('ZW', 'Zimbabwe', '263', '0', 9, 9),
];
