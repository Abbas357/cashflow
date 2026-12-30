// The first day of the week and the clock of each country, read on 2026-12-30 in the Unicode data:
// https://github.com/unicode-org/cldr/blob/main/common/supplemental/supplementalData.xml
const _saturday = 'AF BH DJ DZ EG IQ IR JO KW LY OM QA SD SY';

const _sunday =
    'AG AS BD BR BS BT BW BZ CA CO DM DO ET GT GU HK HN ID IL IN IS JM JP KE KH KR LA MH MM MO MT MX MZ NI NP PA PE PH PK PR PT PY SA '
    'SG SV TH TT TW UM US VE VI WS YE ZA ZW';

const _twelveHours =
    'AE AG AL AS AU BB BD BH BM BN BO BS BT CA CO CR CU CY DJ DM DO DZ EC EG EH ER ET FJ FM GD GH GM GR GT GU GY HK HN IN IQ JM JO KH '
    'KI KN KP KR KW KY LB LC LR LS LY MH MO MP MR MW MX MY NA NI NZ OM PA PE PG PH PK PR PS PW QA SA SB SD SG SL SO SS SV SY SZ TC TD '
    'TN TO TT TW UM US VC VE VG VI VU WS YE 419';

bool _in(String countries, String country) => countries.split(' ').contains(country);

/// Monday where the data says nothing, and in the Maldives: they start on Friday, which Settings does not offer.
int weekStartIn(String country) => switch (country) {
  _ when _in(_sunday, country) => DateTime.sunday,
  _ when _in(_saturday, country) => DateTime.saturday,
  _ => DateTime.monday,
};

bool clock24In(String country) => !_in(_twelveHours, country);
